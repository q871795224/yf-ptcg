"""Compare Godot and Rust V2.1 on full matches with identical seeds and decks."""

import argparse
from pathlib import Path
import shutil
from tempfile import mkdtemp
from time import perf_counter

from verify import WORK, build_cargo, prepare_project, stage_desktop
from discover_decks import write_json
from run_ai_v2_comparison import ARCHIVE, PILOT, DECKS, read
from run_launch_round_robin import run_schedule


CASE_DECKS = ("gx-csm1ac_093", "gx-csm1dc_200")


def compare(work, seed, seeds, workers, rust_first):
    archive = read(ARCHIVE)
    decks = {key: archive["decks"][key] for key in (*DECKS[1:], *CASE_DECKS)}
    decks[DECKS[0]] = read(PILOT)["holdout"]["decks"]["v1.1"]
    pairs = [(deck, DECKS[(index + 1) % len(DECKS)]) for index, deck in enumerate(DECKS)]
    pairs.extend([CASE_DECKS, CASE_DECKS[::-1]])
    jobs = []
    for candidate, opponent in pairs:
        for value in range(seed, seed + seeds):
            for side in (0, 1):
                jobs.append(dict(id=len(jobs), candidate=candidate, opponent=opponent,
                                 candidate_side=side, seed=value, trace_replay=True,
                                 ai_versions=[2, 1] if side == 0 else [1, 2]))

    build_cargo(release=True)
    projects = {engine: work / f"game-{engine}" for engine in ("godot", "rust")}
    prepare_project(projects["godot"])
    shutil.copytree(projects["godot"], projects["rust"])
    stage_desktop(projects["rust"], "release")
    order = ("rust", "godot") if rust_first else ("godot", "rust")
    trials = {}
    for engine in order:
        print(f"PLANNER_TRIAL engine={engine} games={len(jobs)} workers={workers}", flush=True)
        began = perf_counter()
        matches, version = run_schedule(projects[engine], work / engine, decks, "", jobs, workers)
        trials[engine] = dict(godot=version, wall_seconds=perf_counter() - began,
                              matches={row["id"]: row for row in matches})
        if not all(row["rust_planner_loaded"] == (engine == "rust") for row in matches):
            raise RuntimeError(f"Unexpected GDExtension state for {engine} trial")

    compared = ("replay_sha256", "winner", "turns", "ending", "rng_events", "decision_count")
    mismatches = []
    for job in jobs:
        reference = trials["godot"]["matches"][job["id"]]
        native = trials["rust"]["matches"][job["id"]]
        fields = [key for key in compared if reference[key] != native[key]]
        if fields:
            mismatches.append(dict(job=job, fields=fields))

    for trial in trials.values():
        trial["game_time_usec"] = sum(row["game_time_usec"] for row in trial["matches"].values())
        trial["v21_decision_time_usec"] = sum(
            trial["matches"][job["id"]]["decision_time_usec"][job["candidate_side"]] for job in jobs
        )
    report = dict(games_per_engine=len(jobs), seed=seed, seeds_per_matchup=seeds, workers=workers,
                  jobs=jobs, engine_order=order, compared=compared, mismatches=mismatches, trials=trials)
    report_path = work / "report.json"
    write_json(report_path, report)
    if mismatches:
        raise RuntimeError(f"{len(mismatches)} different replays. See {report_path}")
    print(f"PLANNER_PARITY_PASS games={len(jobs)} report={report_path}", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--seed", type=int, default=64410)
    parser.add_argument("--seeds", type=int, default=2)
    parser.add_argument("--workers", type=int, default=2)
    parser.add_argument("--rust-first", action="store_true", help="Time the Rust trial before Godot")
    args = parser.parse_args()
    if min(args.seeds, args.workers) < 1:
        parser.error("--seeds and --workers must be positive")
    WORK.mkdir(parents=True, exist_ok=True)
    work = Path(mkdtemp(prefix="planner-compare-", dir=WORK))
    print(f"PLANNER_COMPARE_WORK {work}", flush=True)
    compare(work, args.seed, args.seeds, args.workers, args.rust_first)


if __name__ == "__main__":
    main()
