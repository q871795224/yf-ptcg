"""Screen nine dual GX pairs per type, then extend the archived 93-deck ladder."""

import argparse
from collections import defaultdict
from concurrent.futures import ThreadPoolExecutor, as_completed
import fcntl
from itertools import combinations
import json
import os
from pathlib import Path
import plistlib
import random
import re
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory

from check_npc_deck_library import ROOT, read
from discover_decks import card_pool, dual_energy_types, ELEMENTS, gx_pairs, label, sample_deck
from run_dual_gx_ladder import attack_summary
from run_gx_ladder import (
    BATCH_SIZE, ENGINE_NAME, OUTPUT as ARCHIVE, PREPARED, RESEARCH, WORKERS,
    checked_chunk, file_sha256, fingerprint, manifest, match_failure, schedule, write_json,
)
from run_launch_round_robin import card_usage_summary, report_matches, run_shard


WORK = ROOT / ".local/gx-ladder-126"
SERVICE = "io.yifei.ptcg.gx-ladder-126"
SCREEN_REPORT = RESEARCH / "gx-expansion-screen-99.json"
FINAL_REPORT = RESEARCH / "gx-exploration-ladder-126.json"
SCREEN_SEEDS = (61400, 61401, 61402)
BUILD_SEED = 61400
TEST_SCRIPTS = ("milotic_pilot.gd", "standard_a_theme_check.gd")
CALL_RETREAT_REPLAY = "call-retreat-replay"


def sample_roster(cards, pool, baseline):
    pairs_by_type = defaultdict(lambda: defaultdict(list))
    for first, second in gx_pairs(cards, pool):
        try:
            dual_energy_types(cards[first], cards[second])
        except ValueError:
            continue
        names = tuple(sorted((cards[first]["name"], cards[second]["name"])))
        pairs_by_type[cards[first]["energy_type"]][names].append((first, second))

    rng = random.Random(BUILD_SEED)
    tags = {uid: label(card) for uid, card in cards.items()}
    decks, sources = {}, {}
    for element, pairs in sorted(pairs_by_type.items()):
        for index, names in enumerate(rng.sample(sorted(pairs), 9), 1):
            first, second = rng.choice(pairs[names])
            deck_id = f"dual-{element.lower()}-{index:02}"
            assert deck_id not in baseline
            decks[deck_id] = sample_deck(first, cards, pool, tags, rng, partner=second)
            sources[deck_id] = {
                "title": "／".join(names), "origin": "dual_gx", "type": ELEMENTS[element],
                "cores": [first, second],
            }
    assert len(pairs_by_type) == 11 and len(decks) == 99
    return decks, sources


def screen_jobs(candidates, baseline):
    jobs = []
    for candidate in candidates:
        for index, opponent in enumerate(baseline):
            for game, seed in enumerate(SCREEN_SEEDS):
                jobs.append({"id": len(jobs), "candidate": candidate, "opponent": opponent,
                             "seed": seed, "candidate_side": (index + game) % 2})
    return jobs


def added_jobs(decks, baseline, seeds, start):
    jobs = []
    for first, second in combinations(decks, 2):
        if first in baseline and second in baseline:
            continue
        for seed in seeds:
            for side in (0, 1):
                jobs.append({"id": start + len(jobs), "candidate": first, "opponent": second,
                             "seed": seed, "candidate_side": side})
    return jobs


def checked_archive():
    archive = read(ARCHIVE)
    frozen = manifest()
    project = PREPARED / "godot"
    binary = Path(frozen["godot_path"])
    if (fingerprint(project) != archive["engine_sha256"]
            or file_sha256(binary) != archive["godot_sha256"]
            or frozen["decks"] != archive["decks"] or frozen["seeds"] != archive["seeds"]):
        raise RuntimeError("The engine, Godot binary or roster differs from the archived ladder")
    jobs = schedule(archive["decks"], archive["seeds"])
    if len(jobs) != 42780 or len(archive["matches"]) != len(jobs) or any(
        any(match[key] != value for key, value in job.items())
        for match, job in zip(archive["matches"], jobs, strict=True)
    ):
        raise ValueError("The archived ladder does not cover its original schedule")
    return archive, binary


def prepare():
    archive, binary = checked_archive()
    WORK.mkdir(parents=True, exist_ok=True)
    lock = (WORK / "run.lock").open("a")
    with lock:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        path = WORK / "manifest.json"
        if path.exists():
            data = read(path)
            prepare_call_retreat_replay(data, path)
            return data
        cards, pool = card_pool()
        candidates, sources = sample_roster(cards, pool, archive["decks"])
        diagnostics = PREPARED.parent / "diagnosis" / "restoration-fix"
        changed = archive["replay_provenance"]["changed_scripts_sha256"]
        for name, checksum in changed.items():
            if file_sha256(diagnostics / name) != checksum:
                raise ValueError(f"Historical replay script changed: {name}")
        for directory in ("godot", "replay"):
            project = WORK / directory
            shutil.copytree(PREPARED / "godot", project, dirs_exist_ok=True)
            for name in TEST_SCRIPTS:
                shutil.copyfile(ROOT / "tools/pocket/tests" / name, project / "tests" / name)
            if directory == "replay":
                for name in changed:
                    shutil.copyfile(diagnostics / name, project / name)
        data = {
            "archive_sha256": file_sha256(ARCHIVE), "godot": str(binary),
            "godot_sha256": archive["godot_sha256"], "baseline_engine_sha256": archive["engine_sha256"],
            "runner_sha256": {key: fingerprint(WORK / key) for key in ("godot", "replay")},
            "decks": candidates, "sources": sources, "build_seed": BUILD_SEED,
            "screen_games": 27621, "new_final_games": 35970,
        }
        prepare_call_retreat_replay(data, path)
        return data


def prepare_call_retreat_replay(data, manifest_path):
    if CALL_RETREAT_REPLAY in data["runner_sha256"]:
        return
    if fingerprint(WORK / "godot") != data["runner_sha256"]["godot"]:
        raise RuntimeError("Prepared simulation inputs changed")
    source = ROOT / "game/BCallRetreat.gd"
    destination = WORK / CALL_RETREAT_REPLAY
    if not destination.exists():
        with TemporaryDirectory(dir=WORK, prefix="prepare-call-retreat-") as directory:
            stage = Path(directory) / CALL_RETREAT_REPLAY
            shutil.copytree(WORK / "godot", stage)
            shutil.copyfile(source, stage / source.name)
            stage.rename(destination)
    if file_sha256(source) != file_sha256(destination / source.name):
        raise RuntimeError("Prepared Call and Retreat replay uses a different fix")
    data["runner_sha256"][CALL_RETREAT_REPLAY] = fingerprint(destination)
    data["call_retreat_patch_sha256"] = file_sha256(source)
    write_json(manifest_path, data)


def expansion_match_failure(log, jobs):
    failure = match_failure(log, jobs, log_root=WORK)
    if failure is not None:
        return failure
    by_id = {job["id"]: job for job in jobs}
    job = None
    lines = log.read_text().splitlines()
    for index, line in enumerate(lines):
        if started := re.match(r"^LEAGUE_JOB (\d+) ", line):
            job = by_id.get(int(started[1]))
        elif line.startswith(("ERROR:", "SCRIPT ERROR:")):
            if (job is not None and line == "ERROR: Attempted to append_array an object into a TypedArray, "
                    "that does not inherit from 'GDScript'."
                    and any("build_ucis_followup_attack_interaction_steps_spec_steps (res://BCallRetreat.gd:" in frame
                            for frame in lines[index + 1:index + 5])):
                return {**job, "status": "technical_failure", "reason": "Call and Retreat mixed candidate types",
                        "log": str(log.relative_to(WORK)), "repair": CALL_RETREAT_REPLAY}
            break
    return None


def run_batch(directory, payload, jobs):
    directory.mkdir(exist_ok=True)
    checkpoint = directory / "verified.json"
    if checkpoint.is_file():
        batch = read(checkpoint)
        assert jobs == batch["jobs"]
        result_ids = [row["id"] for key in ("matches", "failures") for row in batch[key]]
        assert sorted(result_ids) == [job["id"] for job in jobs]
        return batch

    remaining = list(jobs)
    failures, recovered, matches = [], [], []
    attempt_number = max((int(path.name.split("-")[1]) for path in directory.glob("attempt-*")), default=-1) + 1
    while remaining:
        attempt = directory / f"attempt-{attempt_number:03}"
        attempt.mkdir()
        try:
            result = run_shard(WORK / "godot", attempt, 0, payload, remaining)
            matches.extend(checked_chunk(result, remaining))
            break
        except RuntimeError:
            entry = expansion_match_failure(attempt / "shard-00.log", remaining)
            if entry is None:
                raise
            job = next(job for job in remaining if job["id"] == entry["id"])
            retry = directory / f"replay-{job['id']}-{attempt_number:03}"
            retry.mkdir()
            try:
                project = WORK / entry.get("repair", "replay")
                matches.extend(checked_chunk(run_shard(project, retry, 0, payload, [job]), [job]))
                recovered.append(entry)
            except RuntimeError:
                failure = expansion_match_failure(retry / "shard-00.log", [job])
                if failure is None:
                    raise
                failures.append({**failure, "original_log": entry["log"]})
            remaining = [row for row in remaining if row["id"] != job["id"]]
            attempt_number += 1
    batch = {"jobs": jobs, "matches": matches, "failures": failures, "recovered": recovered}
    write_json(checkpoint, batch)
    return batch


def run_phase(phase, decks, sources, jobs):
    folder = WORK / phase
    folder.mkdir(exist_ok=True)
    tracked = sorted({uid for source in sources.values() for uid in source.get("cores", [])})
    payload = {"decks": decks, "lead": "", "tracked_cores": tracked, "track_card_usage": True}
    batches = [jobs[i:i + BATCH_SIZE] for i in range(0, len(jobs), BATCH_SIZE)]
    results, failures, recovered = [], [], []
    with ThreadPoolExecutor(max_workers=WORKERS) as pool:
        futures = [pool.submit(run_batch, folder / f"{i:04}", payload, batch) for i, batch in enumerate(batches)]
        try:
            for future in as_completed(futures):
                batch = future.result()
                results.extend(batch["matches"])
                failures.extend(batch["failures"])
                recovered.extend(batch["recovered"])
                write_json(WORK / "status.json", {
                    "phase": phase, "completed": len(results), "unscored": len(failures),
                    "replayed": len(recovered), "scheduled": len(jobs),
                })
        finally:
            for future in futures:
                future.cancel()
    assert len(results) + len(failures) == len(jobs)
    return results, sorted(failures, key=lambda row: row["id"]), sorted(recovered, key=lambda row: row["id"])


def run():
    with (WORK / "run.lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        if FINAL_REPORT.exists():
            return
        try:
            run_ladders()
        except Exception as error:
            status = WORK / "status.json"
            write_json(status, {**(read(status) if status.exists() else {}), "error": str(error), "failed": True})
            raise


def run_ladders():
    data = read(WORK / "manifest.json")
    binary = Path(data["godot"])
    if (file_sha256(ARCHIVE) != data["archive_sha256"] or file_sha256(binary) != data["godot_sha256"]
            or any(fingerprint(WORK / key) != digest for key, digest in data["runner_sha256"].items())):
        raise RuntimeError("Prepared simulation inputs changed")
    executable_dir = WORK / "bin"
    executable_dir.mkdir(exist_ok=True)
    shim = executable_dir / "godot"
    if not shim.exists():
        shim.symlink_to(binary)
    if shim.resolve() != binary.resolve():
        raise RuntimeError("Godot launcher does not match the archived binary")
    os.environ["PATH"] = str(executable_dir) + os.pathsep + os.environ.get("PATH", os.defpath)

    archive = read(ARCHIVE)
    cards, _ = card_pool()
    baseline = archive["decks"]
    old_sources = {
        row["id"]: {key: row[key] for key in ("title", "origin", "lead") if key in row}
        for row in archive["ladder"]
    }
    sources = {**old_sources, **data["sources"]}
    decks = {**baseline, **data["decks"]}
    jobs = screen_jobs(data["decks"], baseline)
    assert len(jobs) == data["screen_games"]
    results, failures, recovered = run_phase("screen", decks, sources, jobs)
    failed = {row["id"] for row in failures}
    screen = report_matches(decks, sources, [job for job in jobs if job["id"] not in failed], results, ENGINE_NAME)
    tracks = defaultdict(list)
    for match in screen["matches"]:
        tracks[match["candidate"]].append(match)
    groups = defaultdict(list)
    for row in screen["ladder"]:
        if row["origin"] == "dual_gx":
            row["score_rate"] = (row["wins"] + row["draws"] / 2) / row["games"]
            row["attack_summary"] = attack_summary(tracks[row["id"]], row["id"], row["cores"])
            groups[row["type"]].append(row)
    leaders = {}
    for element, rows in groups.items():
        assert len(rows) == 9
        rows.sort(key=lambda row: (-row["score_rate"], -row["attack_summary"]["both_cores_attacked"], row["id"]))
        leaders[element] = [row["id"] for row in rows[:3]]
    selected = {deck_id: decks[deck_id] for group in leaders.values() for deck_id in group}
    assert len(selected) == 33
    write_json(SCREEN_REPORT, {
        "engine": ENGINE_NAME, "build_seed": data["build_seed"], "seeds": SCREEN_SEEDS,
        "scheduled": len(jobs), "completed": len(results), "baseline_archive_sha256": data["archive_sha256"],
        "selection": "Win plus half draw rate, then games in which both cores attacked, then deck ID.",
        "selected": leaders, "by_type": groups, "decks": data["decks"],
        "card_usage": card_usage_summary(decks, screen["matches"], cards),
        "technical_failures": failures, "recovered": recovered,
    })
    del tracks, screen, results

    final_decks = {**baseline, **selected}
    historical = archive["matches"]
    jobs = added_jobs(final_decks, baseline, archive["seeds"], len(historical))
    assert len(jobs) == data["new_final_games"]
    results, failures, recovered = run_phase("final", final_decks, sources, jobs)
    failed = {row["id"] for row in failures}
    scored_jobs = [job for job in jobs if job["id"] not in failed]
    prior = [{**row, "winner": -1 if row["winner"] is None else row["winner"]} for row in historical]
    final = report_matches(final_decks, sources, historical + scored_jobs, prior + results, ENGINE_NAME)
    final["card_usage"] = card_usage_summary(final_decks, final["matches"], cards)
    final["head_to_head"] = merge_unscored_pairs(final["head_to_head"], final_decks, failures, len(archive["seeds"]))
    for row in final["matches"]:
        row.pop("card_usage", None)
        row.pop("first_core_attacks", None)
    final.update(seeds=archive["seeds"], selected=leaders, reused_matches=len(historical), new_matches=len(results),
                 baseline_archive_sha256=data["archive_sha256"], engine_sha256=data["baseline_engine_sha256"],
                 godot_sha256=data["godot_sha256"], runner_sha256=data["runner_sha256"],
                 technical_failures=failures, recovered=recovered, baseline_replay_provenance=archive["replay_provenance"],
                 call_retreat_patch_sha256=data["call_retreat_patch_sha256"])
    write_json(FINAL_REPORT, final)
    write_json(WORK / "status.json", {"phase": "complete", "reused": len(historical), "completed": len(results),
                                    "unscored": len(failures), "report": str(FINAL_REPORT)})


def merge_unscored_pairs(rows, decks, failures, seeds_per_pair):
    by_pair = {(row["a"], row["b"]): row for row in rows}
    for failure in failures:
        first, second = failure["candidate"], failure["opponent"]
        row = by_pair.setdefault((first, second), {"a": first, "b": second, "a_wins": 0, "b_wins": 0, "draws": 0})
        row["technical_failures"] = row.get("technical_failures", 0) + 1
    result = [by_pair[pair] for pair in combinations(decks, 2)]
    assert all(row["a_wins"] + row["b_wins"] + row["draws"] + row.get("technical_failures", 0)
               == 2 * seeds_per_pair for row in result)
    return result


def start():
    domain = f"gui/{os.getuid()}"
    service = f"{domain}/{SERVICE}"
    if FINAL_REPORT.exists():
        print(f"Complete: {FINAL_REPORT}")
        return
    present = subprocess.run(["launchctl", "print", service], capture_output=True, text=True)
    if not present.returncode and "state = running" in present.stdout:
        print(f"Already running: {service}")
        return
    prepare()
    plist = WORK / f"{SERVICE}.plist"
    plist.write_bytes(plistlib.dumps({
        "Label": SERVICE,
        "ProgramArguments": ["/usr/bin/caffeinate", "-i", sys.executable, "-u", str(Path(__file__).resolve()), "worker"],
        "WorkingDirectory": str(ROOT),
        "StandardOutPath": str(WORK / "run.log"),
        "StandardErrorPath": str(WORK / "run.log"),
        "EnvironmentVariables": {"PYTHONDONTWRITEBYTECODE": "1"},
    }))
    if present.returncode:
        subprocess.run(["launchctl", "bootstrap", domain, str(plist)], check=True)
    subprocess.run(["launchctl", "kickstart", service], check=True)
    print(f"Started {service}; progress: {WORK / 'status.json'}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("command", choices=("prepare", "start", "status", "worker"))
    command = parser.parse_args().command
    if command == "start":
        start()
    elif command == "worker":
        run()
    elif command == "status":
        path = WORK / "status.json"
        if path.exists():
            status = read(path)
        else:
            service = f"gui/{os.getuid()}/{SERVICE}"
            launch = subprocess.run(["launchctl", "print", service], capture_output=True, text=True)
            status = {"phase": "starting" if "state = running" in launch.stdout else "not_started"}
        print(json.dumps(status, ensure_ascii=False))
    else:
        data = prepare()
        print(f"Prepared {len(data['decks'])} decks, {data['screen_games']} screening games, "
              f"{data['new_final_games']} new final games")


if __name__ == "__main__":
    main()
