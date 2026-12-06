"""Run and score the seven launch-era tournament lists and six Milotic decks in Godot."""

import argparse
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from itertools import combinations
import json
from pathlib import Path
import shutil
import subprocess

from build_npc_halves import ratings
from check_npc_deck_library import ROOT, read


TOURNAMENT_IDS = (
    "shenzhen-1", "shenzhen-2", "shenzhen-3", "shenzhen-4",
    "nanjing-1", "shanghai-1", "shanghai-7-2",
)
PARTNER_NAMES = {"lapras": "拉普拉斯GX", "kyurem": "酋雷姆", "glaceon": "冰伊布GX"}
# Both source images show the Fairy-type Ninetales with 神奇指引.
PRINT_CHOICES = {"阿罗拉 九尾GX": "CSM1cC_068", "小枫与小南": "CSM1DC_300"}


def load_decks():
    archive = read("data/decks/research/hengkong-2022-qualifiers.json")["decks"]
    assert len(archive) == len(TOURNAMENT_IDS)
    base = read("game/data.json")
    b_launch = read("game/launch-b.json")
    records = {
        f"{card['set_code']}_{card['card_index']}": card
        for card in base["cards"] + b_launch["cards"] if card.get("playable", True)
    }
    effects = {**base["a_effects"], **b_launch["effects"]}
    decks = {}
    sources = {}
    for key, source in zip(TOURNAMENT_IDS, archive, strict=True):
        cards = Counter()
        for row in source["cards"]:
            options = [uid for uid in row["matching_launch_uids"] if uid in records]
            assert options, (key, row["name"])
            choice = PRINT_CHOICES.get(row["name"])
            if choice is None:
                assert len({records[uid]["rule_identity"] for uid in options}) == 1, (key, row["name"], options)
                choice = min(options)
            assert choice in options, (key, row["name"], choice, options)
            if row["name"] == "小枫与小南":
                assert all(effects[records[uid]["effect_id"]] == effects[records[choice]["effect_id"]] for uid in options)
            cards[choice] += row["count"]
        decks[key] = dict(cards)
        sources[key] = {"title": source["event"] + " · " + source["archetype"], "article": source["article"]}
    pilot = read("data/decks/research/milotic-pilot-results.json")["schedule"]
    for key, cards in pilot["candidates"].items():
        partner, number = key.split("-")
        decks[key] = cards
        sources[key] = {"title": f"美纳斯／{PARTNER_NAMES[partner]} {number}", "source": "milotic-pilot-results.json"}
    for key, deck in decks.items():
        assert sum(deck.values()) == 60 and all(type(n) is int and n > 0 for n in deck.values()), key
        names = Counter()
        for uid, count in deck.items():
            card = records[uid]
            if card["card_type"] != "Basic Energy":
                names[card["name"]] += count
                assert names[card["name"]] <= (1 if card.get("prism_star") else 4), (key, uid)
        assert any(records[uid]["card_type"] == "Pokemon" and records[uid]["stage"] == "Basic" for uid in deck), key
    return decks, sources, pilot["lead"]


def schedule_matches(decks, seed, seeds):
    jobs = []
    for candidate, opponent in combinations(decks, 2):
        for match_seed in range(seed, seed + seeds):
            for side in (0, 1):
                jobs.append({
                    "id": len(jobs), "candidate": candidate, "opponent": opponent,
                    "candidate_side": side, "seed": match_seed,
                })
    return jobs


def run_shard(project, work, index, schedule, jobs):
    name = f"shard-{index:02}"
    job_file = work / f"{name}.json"
    result_file = work / f"{name}-results.json"
    job_file.write_text(json.dumps({**schedule, "jobs": jobs}))
    log_path = work / f"{name}.log"
    with log_path.open("w") as log:
        process = subprocess.run(
            ["godot", "--headless", "--path", str(project), "--script", "res://tests/milotic_pilot.gd",
             "--", str(job_file), str(result_file)],
            stdout=log, stderr=subprocess.STDOUT, check=False,
        )
    failures = [line for line in log_path.read_text().splitlines() if line.startswith(("ERROR:", "SCRIPT ERROR:"))]
    if process.returncode or failures or not result_file.is_file():
        details = "\n".join(failures[:4] or log_path.read_text().splitlines()[-8:])
        raise RuntimeError(f"{name} did not finish cleanly:\n{details}")
    result = json.loads(result_file.read_text())
    assert {row["id"] for row in result["matches"]} == {job["id"] for job in jobs}
    return result


def report_matches(decks, sources, jobs, results, godot):
    by_id = {row["id"]: row for row in results}
    assert len(by_id) == len(results) == len(jobs)
    rows = []
    pairings = {}
    wins = Counter()
    draws = Counter()
    for job in jobs:
        result = by_id[job["id"]]
        row = {**job, "winner": result["winner"], "turns": result["turns"]}
        if "first_lead_attack" in result:
            row["first_lead_attack"] = result["first_lead_attack"]
        if "first_core_attacks" in result:
            row["first_core_attacks"] = result["first_core_attacks"]
        if "card_usage" in result:
            row["card_usage"] = result["card_usage"]
        candidate, opponent = row["candidate"], row["opponent"]
        winner = row["winner"]
        assert winner in (-1, 0, 1)
        pair = pairings.setdefault((candidate, opponent), {"a": candidate, "b": opponent, "a_wins": 0, "b_wins": 0, "draws": 0})
        if winner < 0:
            row["winner"] = None
            pair["draws"] += 1
            draws.update((candidate, opponent))
        elif winner == row["candidate_side"]:
            pair["a_wins"] += 1
            wins[candidate] += 1
        else:
            pair["b_wins"] += 1
            wins[opponent] += 1
        rows.append(row)
    ladder = ratings(rows, shared_pool=True)
    for entry in ladder:
        key = entry["id"]
        entry.update(sources[key], wins=wins[key], draws=draws[key],
                     losses=entry["games"] - wins[key] - draws[key])
    return {
        "engine": godot, "policy": "Match.opponent_action",
        "rating": "Regularized Bradley–Terry, Elo scale, centered at 1000",
        "decks": decks, "ladder": ladder, "head_to_head": list(pairings.values()), "matches": rows,
    }


def card_usage_summary(decks, matches, cards):
    games = Counter()
    seen = {deck_id: Counter() for deck_id in decks}
    used = {deck_id: Counter() for deck_id in decks}
    for match in matches:
        if "card_usage" not in match:
            continue
        for deck_id, side in ((match["candidate"], match["candidate_side"]),
                              (match["opponent"], 1 - match["candidate_side"])):
            usage = match["card_usage"][side]
            games[deck_id] += 1
            seen[deck_id].update(set(usage["seen_in_hand"]) & decks[deck_id].keys())
            used[deck_id].update(set(usage["used"]) & decks[deck_id].keys())
    return {
        deck_id: {
            "tracked_games": games[deck_id],
            "never_used": [
                {"uid": uid, "name": cards[uid]["name"], "copies": count,
                 "games_seen_in_hand": seen[deck_id][uid]}
                for uid, count in sorted(deck.items()) if not used[deck_id][uid]
            ],
        }
        for deck_id, deck in decks.items() if games[deck_id]
    }


def run_schedule(project, work, decks, lead, jobs, workers, *, track_lead=False, tracked_cores=(),
                 track_card_usage=False):
    work.mkdir(parents=True, exist_ok=True)
    (project / "tests").mkdir(exist_ok=True)
    for name in ("standard_a_theme_check.gd", "milotic_pilot.gd"):
        shutil.copyfile(ROOT / "tools/pocket/tests" / name, project / "tests" / name)
    versions = set()
    matches = []
    schedule = {"decks": decks, "lead": lead, "track_lead": track_lead}
    if tracked_cores:
        schedule["tracked_cores"] = tracked_cores
    if track_card_usage:
        schedule["track_card_usage"] = True
    with ThreadPoolExecutor(max_workers=workers) as pool:
        tasks = [
            pool.submit(run_shard, project, work, index, schedule, jobs[index::workers])
            for index in range(min(workers, len(jobs)))
        ]
        for task in tasks:
            result = task.result()
            versions.add(result["godot"])
            matches.extend(result["matches"])
    assert len(versions) == 1
    return matches, versions.pop()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--project", required=True, type=Path, help="Isolated Godot project with imported scripts")
    parser.add_argument("--work", required=True, type=Path, help="Directory for shard logs and results")
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--seed", type=int, default=61220)
    parser.add_argument("--seeds", type=int, default=4)
    parser.add_argument("--workers", type=int, default=12)
    args = parser.parse_args()
    if min(args.seeds, args.workers) < 1:
        parser.error("--seeds and --workers must be positive")
    project, work = args.project.resolve(), args.work.resolve()
    work.mkdir(parents=True, exist_ok=True)
    decks, sources, lead = load_decks()
    jobs = schedule_matches(decks, args.seed, args.seeds)
    matches, godot = run_schedule(project, work, decks, lead, jobs, args.workers)
    report = report_matches(decks, sources, jobs, matches, godot)
    report.update(seed=args.seed, seeds_per_pair=args.seeds, print_choices=PRINT_CHOICES)
    args.output.write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n")
    print(f"LAUNCH_ROUND_ROBIN_PASS decks={len(decks)} pairs={len(report['head_to_head'])} games={len(matches)}")


if __name__ == "__main__":
    main()
