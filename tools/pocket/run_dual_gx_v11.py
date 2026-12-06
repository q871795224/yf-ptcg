"""Compare the archived Lurantis/Golisopod deck, Flint fix, and dual-GX V1.1."""

import argparse
from collections import Counter
from itertools import product
from pathlib import Path
import random
from tempfile import TemporaryDirectory

from check_npc_deck_library import ROOT, read
from discover_decks import card_pool, label, prepare_project, sample_deck, validate_deck, write_json
from run_dual_gx_ladder import attack_summary
from run_gx_ladder import file_sha256, fingerprint
from run_launch_round_robin import TOURNAMENT_IDS, card_usage_summary, report_matches, run_schedule


ARCHIVE = Path("data/decks/research/gx-exploration-ladder-126.json")
BASELINE_ID = "dual-g-08"
CORES = ("CSM1bC_034", "CSM1bC_040")
BUILD_SEED = 63411
SCREEN_SEED = 63412
FINAL_SEED = 63413


def evaluate(project, work, decks, sources, candidates, opponents, seed, workers):
    jobs = [
        {"id": index, "candidate": candidate, "opponent": opponent, "seed": seed, "candidate_side": side}
        for index, (candidate, opponent, side) in enumerate(product(candidates, opponents, (0, 1)))
    ]
    print(f"DUAL_GX_V11 {work.name} games={len(jobs)}", flush=True)
    results, engine = run_schedule(project, work, decks, "", jobs, workers,
                                   tracked_cores=CORES, track_card_usage=True)
    return report_matches(decks, sources, jobs, results, engine)


def run(project, work, archive, workers):
    cards, pool = card_pool()
    tags = {uid: label(card) for uid, card in cards.items()}
    sources = {row["id"]: {"title": row["title"], "origin": row["origin"]} for row in archive["ladder"]}
    baseline = archive["decks"][BASELINE_ID]
    opponents = {uid: deck for uid, deck in archive["decks"].items() if uid != BASELINE_ID}
    rng = random.Random(BUILD_SEED)
    candidates = {}
    for number in range(1, 5):
        candidate = f"v1.1-{number}"
        candidates[candidate] = sample_deck(CORES[0], cards, pool, tags, rng, partner=CORES[1])
        sources[candidate] = {"title": candidate, "origin": "experiment"}

    screen = evaluate(project, work / "screen", {**opponents, **candidates}, sources,
                      candidates, TOURNAMENT_IDS, SCREEN_SEED, workers)
    ranked = [row for row in screen["ladder"] if row["id"] in candidates]
    chosen = ranked[0]["id"]
    print(f"DUAL_GX_V11 selected={chosen} wins={ranked[0]['wins']}", flush=True)

    # Keep the energy search slot and change exactly one card for the bug-only comparison.
    fixed = Counter(baseline)
    assert fixed.pop("CSM1DC_251") == 1
    fixed["CSM1DC_228"] += 1
    validate_deck(fixed, cards)
    variants = {"v1.0": baseline, "flint-fix": dict(sorted(fixed.items())), "v1.1": candidates[chosen]}
    sources.update({key: {"title": key, "origin": "experiment"} for key in variants})
    final = evaluate(project, work / "holdout", {**opponents, **variants}, sources,
                     variants, opponents, FINAL_SEED, workers)

    # Reuse archived opponent-vs-opponent results as rating anchors. Every result
    # involving an experimental list comes from the fresh, identical schedule.
    anchors = [row for row in archive["matches"] if row["candidate"] in opponents and row["opponent"] in opponents]
    fresh = final["matches"]
    combined = [*anchors, *fresh]
    jobs = [{key: row[key] for key in ("candidate", "opponent", "seed", "candidate_side")}
            | {"id": index} for index, row in enumerate(combined)]
    results = [{"id": index, "winner": -1 if row["winner"] is None else row["winner"], "turns": row["turns"]}
               for index, row in enumerate(combined)]
    ladder = report_matches(final["decks"], sources, jobs, results, final["engine"])["ladder"]
    for rank, row in enumerate(ladder, 1):
        row["rank"] = rank
    anchors_by_id = {row["id"]: row for row in ladder}
    comparison = []
    for row in final["ladder"]:
        key = row["id"]
        if key not in variants:
            continue
        trainer_counts = [n for uid, n in variants[key].items() if "训练家" in tags[uid]]
        comparison.append({
            **row, "rating": anchors_by_id[key]["rating"], "rank": anchors_by_id[key]["rank"],
            "trainer_names": len(trainer_counts), "one_of_trainers": trainer_counts.count(1),
            "cores": attack_summary(fresh, key, CORES),
        })
    return {
        "archive": str(ARCHIVE), "archive_sha256": file_sha256(ROOT / ARCHIVE),
        "reference_games": len(anchors), "engine": final["engine"], "policy": final["policy"],
        "engine_sha256": fingerprint(project), "rating": final["rating"],
        "build_seed": BUILD_SEED,
        "screen": {"seed": SCREEN_SEED, "opponents": list(TOURNAMENT_IDS), "candidates": candidates,
                   "ladder": ranked, "selected": chosen},
        "holdout": {"seed": FINAL_SEED, "opponents": list(opponents), "comparison": comparison,
                    "decks": variants, "matches": fresh, "head_to_head": final["head_to_head"],
                    "card_usage": {key: usage for key, usage in
                                   card_usage_summary(final["decks"], fresh, cards).items() if key in variants}},
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--workers", type=int, default=12)
    args = parser.parse_args()
    if args.workers < 1:
        parser.error("--workers must be positive")
    with TemporaryDirectory(prefix="yf-dual-gx-v11-") as directory:
        work = Path(directory)
        project = work / "game"
        prepare_project(project)
        report = run(project, work, read(str(ARCHIVE)), args.workers)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    write_json(args.output, report)
    print(f"DUAL_GX_V11_PASS games={len(report['holdout']['matches'])} output={args.output}", flush=True)


if __name__ == "__main__":
    main()
