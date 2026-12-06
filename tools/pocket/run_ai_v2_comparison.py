"""Run an opt-in Godot comparison of V2 and V1 on mirrored, identical deck lists."""

import argparse
from pathlib import Path
from tempfile import TemporaryDirectory

from check_npc_deck_library import read
from discover_decks import prepare_project, write_json
from run_gx_ladder import fingerprint
from run_launch_round_robin import report_matches, run_schedule


ARCHIVE = "data/decks/research/gx-exploration-ladder-126.json"
PILOT = "data/decks/research/dual-gx-v11-lurantis-golisopod.json"
DECKS = ("lurantis-golisopod", "shenzhen-1", "nanjing-1", "shanghai-1")


def run(work, seed, seeds, workers):
    archive = read(ARCHIVE)
    decks = {key: archive["decks"][key] for key in DECKS[1:]}
    decks[DECKS[0]] = read(PILOT)["holdout"]["decks"]["v1.1"]
    jobs, scheduled_decks = [], {}
    for key, deck in decks.items():
        for version in ("v1", "v2"):
            scheduled_decks[f"{key}/{version}"] = deck
        for game_seed in range(seed, seed + seeds):
            for side in (0, 1):
                jobs.append({
                    "id": len(jobs), "candidate": f"{key}/v2", "opponent": f"{key}/v1",
                    "candidate_side": side, "seed": game_seed,
                    "ai_versions": [2, 1] if side == 0 else [1, 2],
                })
    project = work / "game"
    prepare_project(project)
    print(f"AI_V2_COMPARISON games={len(jobs)} seed={seed}", flush=True)
    results, engine = run_schedule(project, work / "matches", scheduled_decks, "", jobs, workers,
                                   tracked_cores=("CSM1bC_034", "CSM1bC_040"))
    report = report_matches(scheduled_decks, {key: {} for key in scheduled_decks}, jobs, results, engine)
    by_id = {result["id"]: result for result in results}
    for row in report["matches"]:
        result = by_id[row["id"]]
        row.update(decision_time_usec=result["decision_time_usec"], decision_count=result["decision_count"])
    report.update(seed=seed, seeds_per_deck=seeds, engine_sha256=fingerprint(project),
                  policy="V1 versus fixed-budget V2 Alpha-Beta on identical lists")
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--seed", type=int, default=64410)
    parser.add_argument("--seeds", type=int, default=8)
    parser.add_argument("--workers", type=int, default=8)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    if min(args.seeds, args.workers) < 1:
        parser.error("--seeds and --workers must be positive")
    with TemporaryDirectory(prefix="yf-ai-v2-") as directory:
        report = run(Path(directory), args.seed, args.seeds, args.workers)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    write_json(args.output, report)
    print(f"AI_V2_COMPARISON_PASS games={len(report['matches'])}", flush=True)


if __name__ == "__main__":
    main()
