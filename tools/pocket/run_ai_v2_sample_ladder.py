"""Compare rank-modulo samples under V1 and V2 against one fixed V1 field."""

import argparse
from concurrent.futures import ThreadPoolExecutor, as_completed
from itertools import product, zip_longest
import json
from pathlib import Path
import shutil
from statistics import mean
import subprocess
import sys

from check_npc_deck_library import ROOT, read
from discover_decks import prepare_project, write_json
from run_gx_ladder import file_sha256, fingerprint
from run_launch_round_robin import report_matches, run_shard


RANK_ARCHIVE = "data/decks/research/gx-exploration-ladder-93.json"
FIELD_ARCHIVE = "data/decks/research/gx-exploration-ladder-126.json"
BATCH_SIZE = 8


def manifest(seed):
    ranked, field = read(RANK_ARCHIVE), read(FIELD_ARCHIVE)
    samples = [(rank, row) for rank, row in enumerate(ranked["ladder"], 1) if rank % 10 == 0]
    decks = {f"field/{uid}": deck for uid, deck in field["decks"].items()}
    opponents = list(decks)
    sources = {f"field/{row['id']}": {"title": row["title"]} for row in field["ladder"]}
    jobs = []
    for rank, row in samples:
        for version in (2, 1):
            candidate = f"sample/{row['id']}/v{version}"
            decks[candidate] = ranked["decks"][row["id"]]
            sources[candidate] = {"title": row["title"], "archive_rank": rank, "ai_version": version}
            for opponent, match_seed, side in product(opponents, range(seed, seed + 2), (0, 1)):
                jobs.append({
                    "id": len(jobs), "candidate": candidate, "opponent": opponent,
                    "candidate_side": side, "seed": match_seed,
                    "ai_versions": [version, 1] if side == 0 else [1, version],
                })
    return {
        "seed": seed, "decks": decks, "sources": sources, "jobs": jobs,
        "samples": [{"archive_rank": rank, "deck": row["id"]} for rank, row in samples],
        "rank_archive": {"path": RANK_ARCHIVE, "sha256": file_sha256(ROOT / RANK_ARCHIVE)},
        "field_archive": {"path": FIELD_ARCHIVE, "sha256": file_sha256(ROOT / FIELD_ARCHIVE)},
    }


def atomic_json(path, value):
    temporary = path.with_suffix(".tmp")
    temporary.write_text(json.dumps(value, ensure_ascii=False, separators=(",", ":")) + "\n")
    temporary.replace(path)


def run_batch(project, folder, payload, jobs):
    folder.mkdir(parents=True, exist_ok=True)
    checkpoint = folder / "complete.json"
    expected = [row["id"] for row in jobs]
    if checkpoint.exists():
        result = json.loads(checkpoint.read_text())
        assert sorted(row["id"] for row in result["matches"] + result["failures"]) == sorted(expected)
        return result
    try:
        result = {**run_shard(project, folder, 0, payload, jobs), "failures": []}
    except RuntimeError as error:
        if len(jobs) == 1:
            attempt = folder / "retry"
            attempt.mkdir(exist_ok=True)
            try:
                result = {**run_shard(project, attempt, 0, payload, jobs), "failures": []}
            except RuntimeError as retry_error:
                result = {"godot": None, "matches": [], "failures": [
                    {**jobs[0], "reason": str(retry_error), "log": str(attempt / "shard-00.log")}
                ]}
                print(f"AI_V2_SAMPLE_FAILED id={jobs[0]['id']} {error}", flush=True)
        else:
            middle = len(jobs) // 2
            first = run_batch(project, folder / "first", payload, jobs[:middle])
            second = run_batch(project, folder / "second", payload, jobs[middle:])
            assert not first["godot"] or not second["godot"] or first["godot"] == second["godot"]
            result = {"godot": first["godot"] or second["godot"],
                      "matches": first["matches"] + second["matches"],
                      "failures": first["failures"] + second["failures"]}
    atomic_json(checkpoint, result)
    return result


def batch_plan(jobs):
    baseline, candidates = [], {}
    for row in jobs:
        if 2 in row["ai_versions"]:
            candidates.setdefault(row["candidate"], []).append(row)
        else:
            baseline.append(row)
    def batches(rows):
        return [rows[index:index + BATCH_SIZE] for index in range(0, len(rows), BATCH_SIZE)]

    return batches(baseline) + [batch for group in zip_longest(*(batches(rows) for rows in candidates.values()))
                                for batch in group if batch]


def build_report(data, results, failures, engine, project):
    def paired_key(job):
        return (job["candidate"].rsplit("/", 1)[0], job["opponent"], job["seed"], job["candidate_side"])

    missing = {paired_key(row) for row in failures}
    jobs = [job for job in data["jobs"] if paired_key(job) not in missing]
    ids = {row["id"] for row in jobs}
    results = [row for row in results if row["id"] in ids]
    report = report_matches(data["decks"], data["sources"], jobs, results, engine)
    rows = {row["id"]: row for row in report["ladder"]}
    comparisons = []
    for sample in data["samples"]:
        stem = f"sample/{sample['deck']}"
        first, second = rows[f"{stem}/v1"], rows[f"{stem}/v2"]
        assert first["games"] == second["games"]
        comparisons.append({**sample, "title": first["title"], "v1": first, "v2": second,
                            "rating_delta": round(second["rating"] - first["rating"], 1)})
    timing = {row["id"]: row for row in results if "decision_time_usec" in row}
    for row in report["matches"]:
        if row["id"] in timing:
            actual = timing[row["id"]]
            row.update(decision_time_usec=actual["decision_time_usec"], decision_count=actual["decision_count"])
    report.update(
        policy="Same 126 V1 opponents, mirrored seats on two seeds for each V1 and V2 sample",
        engine_sha256=fingerprint(project), selection="1-indexed V1 archive rank modulo 10 equals 0",
        seed=data["seed"], rank_archive=data["rank_archive"], field_archive=data["field_archive"],
        planned_games=len(data["jobs"]), scored_games=len(jobs), technical_failures=failures,
        matched_exclusions=len(data["jobs"]) - len(jobs), comparison=comparisons,
        mean_rating_delta=round(mean(row["rating_delta"] for row in comparisons), 1),
    )
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--work", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--seed", type=int, default=64510)
    parser.add_argument("--workers", type=int, default=14)
    parser.add_argument("--rust-kernel", action="store_true",
                        help="Run the V2.1 planner and attack math through the staged Rust extension on macOS")
    args = parser.parse_args()
    if args.workers < 1:
        parser.error("--workers must be positive")
    work = args.work.resolve()
    work.mkdir(parents=True, exist_ok=True)
    project = work / "game"
    manifest_path = work / "manifest.json"
    data = manifest(args.seed)
    native_library = project / "lib/libptcg_godot.dylib"
    if manifest_path.exists():
        if args.rust_kernel:
            if not native_library.is_file():
                parser.error("Existing checkpoint is missing its staged Rust extension")
            data["rust_kernel_sha256"] = file_sha256(native_library)
        if json.loads(manifest_path.read_text()) != data:
            parser.error("Existing checkpoint has a different schedule or archive")
    else:
        prepare_project(project)
        if args.rust_kernel:
            subprocess.run([sys.executable, str(ROOT / "tools/rust-engine/verify.py"),
                            "--stage-desktop", str(project)], check=True)
            data["rust_kernel_sha256"] = file_sha256(native_library)
        (project / "tests").mkdir(exist_ok=True)
        for name in ("standard_a_theme_check.gd", "milotic_pilot.gd", "ai_v2_check.gd"):
            shutil.copyfile(ROOT / "tools/pocket/tests" / name, project / "tests" / name)
        atomic_json(manifest_path, data)
    jobs = data["jobs"]
    batches = batch_plan(jobs)
    payload = {"decks": data["decks"], "lead": "", "track_lead": True}
    if args.rust_kernel:
        payload["require_rust_kernel"] = True
    print(f"AI_V2_SAMPLE_START samples={len(data['samples'])} games={len(jobs)} batches={len(batches)}", flush=True)
    complete, failures, engines = [], [], set()
    with ThreadPoolExecutor(max_workers=args.workers) as pool:
        futures = [
            pool.submit(run_batch, project, work / "batches" / f"{i:04}", payload, batch)
            for i, batch in enumerate(batches)
        ]
        for index, future in enumerate(as_completed(futures), 1):
            result = future.result()
            complete.extend(result["matches"])
            failures.extend(result["failures"])
            if result["godot"]:
                engines.add(result["godot"])
            if index % 25 == 0 or index == len(batches):
                print(f"AI_V2_SAMPLE_PROGRESS complete={len(complete) + len(failures)}/{len(jobs)} "
                      f"failures={len(failures)}", flush=True)
    assert len(engines) == 1 and len(complete) + len(failures) == len(jobs)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    report = build_report(data, complete, failures, engines.pop(), project)
    if args.rust_kernel:
        report["rust_kernel_sha256"] = data["rust_kernel_sha256"]
    write_json(args.output, report)
    print(f"AI_V2_SAMPLE_PASS verified={len(complete)} failures={len(failures)} output={args.output}", flush=True)


if __name__ == "__main__":
    main()
