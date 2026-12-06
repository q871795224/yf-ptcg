"""Build same-type dual GX decks and compare them with archived single-GX builds."""

import argparse
from itertools import chain
from pathlib import Path
import random
import shutil
from statistics import median
from tempfile import TemporaryDirectory

from check_npc_deck_library import read
from discover_decks import card_pool, dual_energy_types, gx_pairs, label, prepare_project, sample_deck, write_json
from run_gx_ladder import fingerprint
from run_launch_round_robin import TOURNAMENT_IDS, card_usage_summary, report_matches, run_schedule, schedule_matches


PILOT_PAIRS = (
    ("CSM1cC_064", "CSM1cC_050"),  # Buzzwole / Lucario
    ("CSM1DC_195", "CSM1cC_076"),  # Xerneas / Gardevoir
    ("CSM1aC_014", "CSM1aC_024"),  # Ho-Oh / Reshiram
)


def attack_summary(matches, deck_id, cores):
    attacks = []
    for game in matches:
        side = game["candidate_side"]
        if game["opponent"] == deck_id:
            side = 1 - side
        elif game["candidate"] != deck_id:
            continue
        attacks.append(game["first_core_attacks"][side])
    summary = {}
    for uid in cores:
        turns = [game[uid] for game in attacks if uid in game]
        summary[uid] = {"games": len(turns), "median_first_turn": median(turns) if turns else None}
    return {
        "games": len(attacks),
        "cores": summary,
        "both_cores_attacked": sum(all(uid in game for uid in cores) for game in attacks),
    }


def run_phase(project, work, decks, sources, jobs, workers, cores, cards):
    results, engine = run_schedule(project, work, decks, "", jobs, workers, tracked_cores=sorted(cores),
                                   track_card_usage=True)
    report = report_matches(decks, sources, jobs, results, engine)
    for row in report["ladder"]:
        if row.get("cores"):
            row["attack_summary"] = attack_summary(report["matches"], row["id"], row["cores"])
    matches = report.pop("matches")
    report["card_usage"] = card_usage_summary(decks, matches, cards)
    report["games"] = len(matches)
    return report


def run(args, project, work, pairs, cards, pool):
    archive = read("data/decks/research/gx-exploration-ladder-93.json")
    historical = {row["lead"]: row for row in archive["ladder"] if row["origin"] == "self-built"}
    by_name = {cards[uid]["name"]: row for uid, row in historical.items()}
    baseline = {deck_id: archive["decks"][deck_id] for deck_id in TOURNAMENT_IDS}
    sources = {row["id"]: {"title": row["title"], "origin": "tournament"}
               for row in archive["ladder"] if row["id"] in baseline}
    comparison_ids = []
    for pair in pairs:
        rows = [by_name[cards[uid]["name"]] for uid in pair]
        comparison_ids.append([row["id"] for row in rows])
        for row in rows:
            baseline[row["id"]] = archive["decks"][row["id"]]
            sources[row["id"]] = {
                "title": row["title"], "origin": "original_gx", "cores": [row["lead"]],
                "archived_93_deck_rating": row["rating"],
            }

    rng = random.Random(args.seed)
    tags = {uid: label(cards[uid]) for uid in cards}
    decks = dict(baseline)
    groups = []
    for number, pair in enumerate(pairs, 1):
        candidates = []
        signatures = set()
        for _ in range(40 * args.candidates):
            deck = sample_deck(pair[0], cards, pool, tags, rng, partner=pair[1])
            signature = tuple(deck.items())
            if signature in signatures:
                continue
            signatures.add(signature)
            key = f"dual-{number}-{len(candidates) + 1}"
            candidates.append(key)
            decks[key] = deck
            sources[key] = {
                "title": "／".join(cards[uid]["name"] for uid in pair),
                "origin": "dual_gx", "cores": list(pair),
            }
            if len(candidates) == args.candidates:
                break
        if len(candidates) < args.candidates:
            raise ValueError(f"Could not sample enough distinct decks for {pair}")
        groups.append({"cores": list(pair), "originals": comparison_ids[number - 1], "candidates": candidates})

    cores = set(chain.from_iterable(source.get("cores", []) for source in sources.values()))
    screen_jobs = [
        job for job in schedule_matches(decks, args.seed, args.screen_seeds)
        if job["candidate"] in baseline
    ]
    print(f"DUAL_GX_SCREEN decks={len(decks)} games={len(screen_jobs)}", flush=True)
    screen = run_phase(project, work / "screen", decks, sources, screen_jobs, args.workers, cores, cards)
    ranked = {row["id"]: row for row in screen["ladder"]}
    final_decks = dict(baseline)
    for group in groups:
        candidates = [ranked[key] for key in group["candidates"]]
        eligible = [
            row for row in candidates if all(
                4 * core["games"] >= row["games"] for core in row["attack_summary"]["cores"].values()
            )
        ]
        best = max(eligible or candidates, key=lambda row: row["rating"])
        group.update(selected=best["id"], met_attack_threshold=bool(eligible))
        final_decks[best["id"]] = decks[best["id"]]

    holdout_seed = args.seed + args.screen_seeds
    holdout_jobs = schedule_matches(final_decks, holdout_seed, args.holdout_seeds)
    print(f"DUAL_GX_HOLDOUT decks={len(final_decks)} games={len(holdout_jobs)}", flush=True)
    holdout = run_phase(project, work / "holdout", final_decks, sources, holdout_jobs, args.workers, cores, cards)
    final_ranks = {row["id"]: row for row in holdout["ladder"]}
    for group in groups:
        dual = final_ranks[group["selected"]]
        group["rating_deltas"] = {
            key: round(dual["rating"] - final_ranks[key]["rating"], 1) for key in group["originals"]
        }

    screen.pop("head_to_head")
    holdout.pop("decks")
    assert screen["engine"] == holdout["engine"]
    report = {
        "schema": 1,
        "engine_sha256": fingerprint(project),
        "archive": "gx-exploration-ladder-93.json",
        "selection": "Highest screen rating with both GX each attacking in at least 25% of games; "
                     "highest screen rating overall if none qualify.",
        "screen_schedule": "Tournament and original GX decks play each other and every candidate. "
                           "Candidates do not play other candidates.",
        "groups": groups,
        "screen": {**screen, "seed": args.seed, "seeds_per_pair": args.screen_seeds},
        "holdout": {**holdout, "seed": holdout_seed, "seeds_per_pair": args.holdout_seeds},
    }
    write_json(args.output, report)
    print(f"DUAL_GX_LADDER_PASS groups={len(groups)} games={screen['games'] + holdout['games']}", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--list-pairs", action="store_true", help="List same-type GX pairs by rules identity")
    parser.add_argument("--pair", nargs=2, action="append", metavar=("GX1", "GX2"),
                        help="GX print UIDs (repeatable); defaults to the three pilot pairs")
    parser.add_argument("--project", type=Path, help="Optional prepared Godot project to copy for evaluation")
    parser.add_argument("--output", type=Path)
    parser.add_argument("--seed", type=int, default=61300)
    parser.add_argument("--screen-seeds", type=int, default=3)
    parser.add_argument("--holdout-seeds", type=int, default=8)
    parser.add_argument("--candidates", type=int, default=3)
    parser.add_argument("--workers", type=int, default=12)
    args = parser.parse_args()
    cards, pool = card_pool()
    available = list(gx_pairs(cards, pool))
    if args.list_pairs:
        for first, second in available:
            print(first, second, cards[first]["name"], cards[second]["name"], sep="\t")
        return
    if args.output is None or min(args.candidates, args.screen_seeds, args.holdout_seeds, args.workers) < 1:
        parser.error("Provide an output path and positive candidates, seeds and workers")
    representative = {cards[uid]["rule_identity"]: uid for uid in pool}
    pair_options = {frozenset(pair): pair for pair in available}
    pairs = []
    for first, second in args.pair or PILOT_PAIRS:
        if first not in cards or second not in cards:
            parser.error(f"Unknown card: {first} / {second}")
        key = frozenset(representative[cards[uid]["rule_identity"]] for uid in (first, second))
        pair = pair_options.get(key)
        if pair is None or pair in pairs:
            parser.error(f"Invalid or duplicate same-type GX pair: {first} / {second}")
        try:
            dual_energy_types(cards[pair[0]], cards[pair[1]])
        except ValueError as error:
            parser.error(f"{first} / {second}: {error}")
        pairs.append(pair)

    args.output.parent.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(prefix="yf-dual-gx-") as directory:
        work = Path(directory)
        project = work / "game"
        if args.project:
            shutil.copytree(args.project, project)
        else:
            prepare_project(project)
        run(args, project, work, pairs, cards, pool)


if __name__ == "__main__":
    main()
