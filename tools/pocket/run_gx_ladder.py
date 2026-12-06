"""Prepare and run the 93-deck GX ladder under the macOS user launchd service."""

import argparse
from collections import Counter
from concurrent.futures import ThreadPoolExecutor, as_completed
import fcntl
import hashlib
from itertools import combinations
import json
import os
from pathlib import Path
import plistlib
import re
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory

from check_npc_deck_library import ROOT, read
from discover_decks import card_pool, prepare_project, validate_deck
from run_launch_round_robin import TOURNAMENT_IDS, report_matches, run_shard

RESEARCH = ROOT / "data/decks/research"
WORK = ROOT / ".local/gx-ladder-93"
PREPARED = WORK / "prepared"
OUTPUT = RESEARCH / "gx-exploration-ladder-93.json"
LABEL = "io.yifei.ptcg.gx-ladder-93"
SEEDS = (61260, 61264, 61265, 61266, 61267)
BATCH_SIZE = 120
WORKERS = 12
ENGINE_NAME = "4.6.2-stable (official)"


def write_json(path, data):
    temp = path.with_suffix(".tmp")
    temp.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n")
    temp.replace(path)


def roster():
    archive = read(RESEARCH / "gx-exploration.json")
    legacy = read(RESEARCH / "gx-exploration-ladder-59.json")
    cards, _ = card_pool()
    decks = {key: legacy["decks"][key] for key in TOURNAMENT_IDS}
    sources = {key: {"title": archive["baseline"][key], "origin": "baseline"} for key in decks}
    leads = set()
    for entry in archive["entries"]:
        key, deck, lead = entry["id"], entry["cards"], entry["lead"]
        name = cards[lead]["name"]
        assert key not in decks and name not in leads and lead in deck and cards[lead]["mechanic"] == "GX"
        validate_deck(deck, cards)
        decks[key] = deck
        sources[key] = {"title": name, "origin": "self-built", "lead": lead}
        leads.add(name)
    expected = {card["name"] for card in cards.values() if card.get("mechanic") == "GX"}
    assert leads == expected and len(leads) == 86 and len(decks) == 93
    seen = set()
    for deck in decks.values():
        assert sum(deck.values()) == 60 and all(type(n) is int and n > 0 for n in deck.values())
        assert any(cards[k]["stage"] == "Basic" and cards[k]["card_type"] == "Pokemon" for k in deck)
        names, rules = Counter(), Counter()
        for key, count in deck.items():
            card = cards[key]
            rules[card["rule_identity"]] += count
            if card["card_type"] != "Basic Energy":
                names[card["name"]] += count
                assert names[card["name"]] <= (1 if card.get("prism_star") else 4)
        signature = tuple(sorted(rules.items()))
        assert signature not in seen
        seen.add(signature)
    return decks, sources


def schedule(decks, seeds):
    return [
        {"id": index, "candidate": a, "opponent": b, "seed": seed, "candidate_side": side}
        for index, (a, b, seed, side) in enumerate(
            (a, b, seed, side)
            for a, b in combinations(decks, 2)
            for seed in seeds
            for side in (0, 1)
        )
    ]


def fingerprint(project):
    digest = hashlib.sha256()
    for path in sorted(p for p in project.rglob("*") if p.is_file() and ".godot" not in p.relative_to(project).parts):
        if path.suffix in {".gd", ".json", ".godot", ".tscn", ".tres"}:
            digest.update(path.relative_to(project).as_posix().encode() + b"\0")
            digest.update(hashlib.sha256(path.read_bytes()).digest())
    return digest.hexdigest()


def file_sha256(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def manifest():
    return read(PREPARED / "manifest.json")


def summary(data):
    size = len(data["decks"])
    pairs = size * (size - 1) // 2
    per_pair = 2 * len(data["seeds"])
    return {"decks": size, "pairs": pairs, "per_pair": per_pair, "total": pairs * per_pair,
            "per_deck": (size - 1) * per_pair, "seeds": data["seeds"],
            "workers": data["workers"], "engine": data["engine"],
            "snapshot": data["engine_sha256"]}


def prepare():
    if PREPARED.exists():
        print(json.dumps(summary(manifest()), ensure_ascii=False))
        return
    godot_cmd = shutil.which("godot")
    if godot_cmd is None:
        raise RuntimeError("Godot is not on PATH")
    godot = Path(godot_cmd).resolve()
    version = subprocess.check_output([godot, "--version"], text=True).strip()
    if not version.startswith("4.6.2.stable.official"):
        raise RuntimeError(f"Expected Godot 4.6.2-stable (official), got {version}")
    decks, sources = roster()
    jobs = schedule(decks, SEEDS)
    assert len(jobs) == 42780
    WORK.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(prefix="prepare-", dir=WORK) as temp:
        stage = Path(temp) / "prepared"
        stage.mkdir()
        project = stage / "godot"
        prepare_project(project)
        tests = project / "tests"
        tests.mkdir(exist_ok=True)
        for name in ("standard_a_theme_check.gd", "milotic_pilot.gd"):
            shutil.copyfile(ROOT / "tools/pocket/tests" / name, tests / name)
        data = {
            "decks": decks, "sources": sources, "seeds": SEEDS,
            "workers": WORKERS, "batch_size": BATCH_SIZE,
            "engine": version, "engine_sha256": fingerprint(project),
            "godot_path": str(godot), "godot_sha256": file_sha256(godot),
        }
        write_json(stage / "manifest.json", data)
        stage.rename(PREPARED)
    print(json.dumps(summary(data), ensure_ascii=False))


def checked_chunk(result, jobs):
    expected = {job["id"] for job in jobs}
    matches = result["matches"]
    if (len(matches) != len(jobs) or {row["id"] for row in matches} != expected
            or any(type(row["winner"]) is not int or row["winner"] not in (-1, 0, 1)
                   or type(row["turns"]) is not int or row["turns"] <= 0 for row in matches)):
        raise ValueError("Shard contains missing, duplicate or invalid results")
    if result["godot"] != ENGINE_NAME:
        raise ValueError(f"Unexpected engine: {result['godot']}")
    return matches


def match_failure(log, jobs, *, log_root=WORK):
    by_id = {job["id"]: job for job in jobs}
    job = None
    for line in log.read_text().splitlines():
        if started := re.match(r"^LEAGUE_JOB (\d+) ", line):
            job = by_id.get(int(started[1]))
        elif line.startswith(("ERROR:", "SCRIPT ERROR:")):
            if job is not None and re.match(
                r"^ERROR: A_THEME_FAILED (AI action accepted:|AI supplies an action|both decks conserve cards|match terminates)",
                line,
            ):
                return {**job, "status": "technical_failure",
                        "reason": line.removeprefix("ERROR: A_THEME_FAILED "),
                        "log": str(log.relative_to(log_root))}
            break
    return None


def failed_jobs(directory, jobs):
    failed = {}
    for job in jobs:
        path = directory / f"job-{job['id']}.json"
        if not path.is_file():
            continue
        entry = read(path)
        if any(entry.get(key) != value for key, value in job.items()) or entry.get("status") != "technical_failure":
            raise ValueError(f"Invalid failure record: {path}")
        failed[job["id"]] = entry
    return failed


def run_batch(project, shards, failures, index, payload, batch, known):
    remaining = [job for job in batch if job["id"] not in known]
    while remaining:
        # A failed engine process may lose the in-memory prefix. Replay the
        # remaining jobs in a fresh process while retaining all attempt logs.
        attempt = shards / f"batch-{index:03}-attempt-{len(known):03}"
        attempt.mkdir(exist_ok=True)
        try:
            return run_shard(project, attempt, 0, payload, remaining)
        except RuntimeError:
            log = attempt / "shard-00.log"
            entry = match_failure(log, remaining) if log.is_file() else None
            if entry is None:
                raise
            uid = entry["id"]
            write_json(failures / f"job-{uid}.json", entry)
            known[uid] = entry
            remaining = [job for job in remaining if job["id"] != uid]
            print(f"GX_LADDER_SKIPPED id={uid} {entry['reason']}", flush=True)
    return {"godot": ENGINE_NAME, "matches": []}


def final_report(data, jobs, completed, failures, details):
    by_id = {entry["id"] for entry in completed}
    assert len(by_id) == len(completed) and not by_id.intersection(failures)
    assert by_id.union(failures) == {job["id"] for job in jobs}
    scored_jobs = [job for job in jobs if job["id"] in by_id]
    if scored_jobs:
        report = report_matches(data["decks"], data["sources"], scored_jobs, completed, ENGINE_NAME)
    else:
        report = {"engine": ENGINE_NAME, "policy": "Match.opponent_action",
                  "decks": data["decks"], "ladder": [], "head_to_head": [], "matches": []}
    pairwise = {(pair["a"], pair["b"]): pair for pair in report["head_to_head"]}
    unscored = Counter((entry["candidate"], entry["opponent"]) for entry in failures.values())
    report["head_to_head"] = []
    for a, b in combinations(data["decks"], 2):
        pair = pairwise.get((a, b), {"a": a, "b": b, "a_wins": 0, "b_wins": 0, "draws": 0})
        pair["technical_failures"] = unscored[a, b]
        assert pair["a_wins"] + pair["b_wins"] + pair["draws"] + pair["technical_failures"] == details["per_pair"]
        report["head_to_head"].append(pair)
    report.update(seeds=data["seeds"], seeds_per_pair=len(data["seeds"]),
                  engine_sha256=data["engine_sha256"], godot_sha256=data["godot_sha256"],
                  technical_failures=[failures[uid] for uid in sorted(failures)])
    return report


def run():
    with (WORK / "run.lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        data = manifest()
        status_file = WORK / "status.json"
        details = summary(data)
        completed = []
        state = {"phase": "running", "games": 0, "skipped": 0, "total": details["total"]}
        try:
            write_json(status_file, state)
            project = PREPARED / "godot"
            godot = Path(data["godot_path"])
            if fingerprint(project) != data["engine_sha256"] or file_sha256(godot) != data["godot_sha256"]:
                raise RuntimeError("Prepared engine snapshot changed")
            executable_dir = WORK / "bin"
            executable_dir.mkdir(exist_ok=True)
            binary = executable_dir / "godot"
            if not binary.exists():
                binary.symlink_to(godot)
            if binary.resolve() != godot:
                raise RuntimeError("The launcher Godot shim does not match the frozen binary")
            os.environ["PATH"] = str(executable_dir) + os.pathsep + os.environ.get("PATH", os.defpath)
            jobs = schedule(data["decks"], data["seeds"])
            assert len(jobs) == details["total"] == 42780
            payload = {"decks": data["decks"], "lead": "", "track_lead": False}
            shards = WORK / "shards"
            shards.mkdir(exist_ok=True)
            failures = WORK / "failures"
            failures.mkdir(exist_ok=True)
            batches = list(enumerate(jobs[i:i + data["batch_size"]] for i in range(0, len(jobs), data["batch_size"])))
            skipped = failed_jobs(failures, jobs)
            pending = []
            for index, batch in batches:
                checkpoint = shards / f"verified-{index:03}.json"
                try:
                    completed.extend(checked_chunk(read(checkpoint), [job for job in batch if job["id"] not in skipped]))
                except (FileNotFoundError, ValueError, KeyError, TypeError):
                    pending.append((index, batch))
            state.update(games=len(completed), skipped=len(skipped))
            write_json(status_file, state)

            def execute(index, batch):
                known = {job["id"]: skipped[job["id"]] for job in batch if job["id"] in skipped}
                result = run_batch(project, shards, failures, index, payload, batch, known)
                matches = checked_chunk(result, [job for job in batch if job["id"] not in known])
                write_json(shards / f"verified-{index:03}.json", result)
                return matches, known

            pool = ThreadPoolExecutor(max_workers=data["workers"])
            try:
                futures = [pool.submit(execute, index, batch) for index, batch in pending]
                for future in as_completed(futures):
                    matches, known = future.result()
                    completed.extend(matches)
                    skipped.update(known)
                    state.update(games=len(completed), skipped=len(skipped))
                    write_json(status_file, state)
                    print(f"GX_LADDER_PROGRESS {len(completed)}/{len(jobs)}", flush=True)
            finally:
                pool.shutdown(wait=True, cancel_futures=True)
            report = final_report(data, jobs, completed, skipped, details)
            write_json(OUTPUT, report)
            state["phase"] = "complete"
            write_json(status_file, state)
            print(f"GX_LADDER_PASS pairs={details['pairs']} matches={len(completed)}", flush=True)
        except Exception as exc:
            state.update(phase="failed", error=str(exc))
            write_json(status_file, state)
            raise


def start():
    manifest()
    if OUTPUT.exists():
        raise RuntimeError(f"The full ladder is already saved at {OUTPUT}")
    plist = WORK / f"{LABEL}.plist"
    domain = f"gui/{os.getuid()}"
    service = f"{domain}/{LABEL}"
    plist.write_bytes(plistlib.dumps({
        "Label": LABEL,
        "ProgramArguments": [sys.executable, "-u", str(Path(__file__).resolve()), "worker"],
        "WorkingDirectory": str(ROOT),
        "StandardOutPath": str(WORK / "run.log"),
        "StandardErrorPath": str(WORK / "run.log"),
        "EnvironmentVariables": {"PYTHONDONTWRITEBYTECODE": "1"},
    }))
    present = subprocess.run(["launchctl", "print", service], capture_output=True)
    if present.returncode:
        subprocess.run(["launchctl", "bootstrap", domain, str(plist)], check=True)
    elif b"state = running" in present.stdout:
        print(f"Already running: {service}")
        return
    subprocess.run(["launchctl", "kickstart", service], check=True)
    print(f"Started {service}; log: {WORK / 'run.log'}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("command", choices=("prepare", "status", "start", "worker"))
    args = parser.parse_args()
    if args.command == "prepare":
        prepare()
    elif args.command == "status":
        status = WORK / "status.json"
        print(json.dumps(read(status) if status.exists() else {"phase": "prepared", "games": 0,
                                                               **summary(manifest())}, ensure_ascii=False))
    elif args.command == "start":
        start()
    else:
        run()


if __name__ == "__main__":
    main()
