"""Generate candidate half decks and score a schedule of offline TCG matches."""

import argparse
from collections import Counter
import hashlib
import json
import math
from pathlib import Path
import random

from check_npc_deck_library import checked_counts, read


def launch_catalog():
    base = read("game/data.json")
    expansion = read("game/launch-b.json")
    gallery = {card["id"]: card for card in read("game/gallery.json") + expansion["gallery"]}
    records = {
        f"{card['set_code']}_{card['card_index']}": card
        for card in base["cards"] + expansion["cards"]
        if card.get("playable", True)
    }
    return gallery, records


def validate(cards, gallery, records):
    checked_counts(cards, gallery)
    entries = [records[gallery[card_id]["uid"]] for card_id in cards]
    pokemon_names = {entry["name"] for entry in entries if entry["card_type"] == "Pokemon"}
    for entry in entries:
        parent = entry["evolves_from"]
        assert not parent or parent in pokemon_names, f"{entry['name']} lacks {parent}"


def split(cards, locked, gallery):
    front = Counter({card_id: cards[card_id] for card_id in locked})
    if sum(front.values()) > 30:
        raise ValueError("The locked cards exceed 30 copies")
    for kind, target in (("宝可梦", 10), ("训练家", 14), ("能量", 6)):
        need = target - sum(count for card_id, count in front.items() if gallery[card_id]["kind"] == kind)
        for card_id in sorted(cards):
            if need <= 0 or sum(front.values()) == 30:
                break
            if gallery[card_id]["kind"] != kind:
                continue
            copies = min(cards[card_id] - front[card_id], need, 30 - sum(front.values()))
            if copies:
                front[card_id] += copies
                need -= copies
    for card_id in sorted(cards):
        copies = min(cards[card_id] - front[card_id], 30 - sum(front.values()))
        if copies:
            front[card_id] += copies
    back = Counter(cards) - front
    assert sum(front.values()) == sum(back.values()) == 30 and front + back == cards
    return front, back


def variants(front, back, locked, gallery, records, references, count, rng):
    # Change individual trainer copies using cards seen in the supplied reference decks.
    # Leave Pokemon, Energy and declared core cards intact in this pilot.
    choices = sorted({card_id for deck in references for card_id in deck})
    moves = [
        (removed, added)
        for removed in sorted(back)
        if gallery[removed]["kind"] == "训练家"
        for added in choices
        if added not in locked and gallery[added]["kind"] == "训练家"
        and gallery[added]["sub"] == gallery[removed]["sub"]
        and gallery[added]["uid"] != gallery[removed]["uid"]
    ]
    result = [{"id": "original", "cards": dict(back), "changes": []}]
    seen = {tuple(sorted(back.items()))}
    for attempt in range(count * 80):
        if not moves or len(result) > count:
            break
        candidate = back.copy()
        changes = []
        for _ in range(1 + attempt % 3):
            removed, added = rng.choice(moves)
            if candidate[removed] == 0:
                continue
            candidate[removed] -= 1
            if candidate[removed] == 0:
                del candidate[removed]
            candidate[added] += 1
            changes.append({"remove": removed, "add": added})
        key = tuple(sorted(candidate.items()))
        if key in seen:
            continue
        try:
            validate(front + candidate, gallery, records)
        except AssertionError:
            continue
        seen.add(key)
        result.append({"id": f"variant-{len(result)}", "cards": dict(candidate), "changes": changes})
    return result


def to_uid(cards, gallery):
    result = Counter()
    for card_id, count in cards.items():
        result[gallery[card_id]["uid"]] += count
    return dict(result)


def read_results(path, schedule):
    response = json.loads(path.read_text())
    if response.get("schedule_id") != schedule["schedule_id"]:
        raise ValueError("Results belong to a different schedule")
    if not response.get("engine") or not response.get("policy"):
        raise ValueError("Results must identify the engine and AI policy versions")
    matches = {}
    for result in response["matches"]:
        job_id = result["id"]
        if type(job_id) is not int or job_id in matches:
            raise ValueError(f"Invalid or duplicate job ID: {job_id}")
        if result["status"] != "completed":
            raise ValueError(f"Match {job_id} did not complete: {result['status']}")
        winner = result["winner"]
        if winner is not None and (type(winner) is not int or winner not in (0, 1)):
            raise ValueError(f"Invalid winner for match {job_id}")
        matches[job_id] = result
    if set(matches) != {job["id"] for job in schedule["jobs"]}:
        raise ValueError("Results must include every scheduled match exactly once")
    rows = [
        {**matches[job["id"]], **{key: value for key, value in job.items() if key not in ("decks", "lead")}}
        for job in schedule["jobs"]
    ]
    return rows, {"engine": response["engine"], "policy": response["policy"]}


def ratings(rows, shared_pool=False):
    """Regularized Bradley–Terry fit, centered at 1000 on the Elo scale."""
    scores = {}
    for row in rows:
        player = ("deck" if shared_pool else "candidate", row["candidate"])
        opponent = ("deck" if shared_pool else "reference", row["opponent"])
        pair = scores.setdefault((player, opponent), [0, 0.0])
        pair[0] += 1
        pair[1] += 0.5 if row["winner"] is None else float(row["winner"] == row["candidate_side"])
    games = Counter()
    for (player, opponent), (count, _) in scores.items():
        games[player] += count
        games[opponent] += count
    skill = dict.fromkeys(sorted(games), 0.0)
    for _ in range(300):
        gradients = {key: -skill[key] for key in skill}
        for (player, opponent), (count, points) in sorted(scores.items()):
            expected = 1 / (1 + math.exp(skill[opponent] - skill[player]))
            error = points - count * expected
            gradients[player] += error
            gradients[opponent] -= error
        for key in skill:
            skill[key] += gradients[key] / (games[key] + 1)
    center = sum(skill.values()) / len(skill)
    table = [
        {"kind": kind, "id": name, "rating": round(1000 + (value - center) * 400 / math.log(10), 1),
         "games": games[kind, name]}
        for (kind, name), value in skill.items()
    ]
    return sorted(table, key=lambda row: (-row["rating"], row["kind"], row["id"]))


def score(results):
    starts = [row["first_lead_attack"] for row in results if row.get("first_lead_attack", 0) > 0]
    return {
        "games": len(results),
        "wins": sum(row["winner"] == row["candidate_side"] for row in results),
        "draws": sum(row["winner"] is None for row in results),
        "lead_attacks": len(starts) if all("first_lead_attack" in row for row in results) else None,
        "mean_first_lead_attack_turn": round(sum(starts) / len(starts), 2) if starts else None,
        "redraws": (sum(row["redraws"][row["candidate_side"]] for row in results)
                    if all("redraws" in row for row in results) else None),
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("deck", type=Path, help="Launch-format adaptation with id, source_id and cards")
    parser.add_argument("--lead", required=True, help="Main attacker launch print ID")
    parser.add_argument("--lock", nargs="*", default=[], help="Additional core print IDs to keep in the front")
    parser.add_argument("--reference", type=Path, action="append", required=True)
    parser.add_argument("--variants", type=int, default=6)
    parser.add_argument("--seeds", type=int, default=6, help="Seed pairs per opponent in each phase")
    parser.add_argument("--seed", type=int, default=4120)
    parser.add_argument("--results", type=Path, help="Score a versioned offline result file for this schedule")
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    if args.variants < 1 or args.seeds < 1:
        parser.error("--variants and --seeds must be positive")
    gallery, records = launch_catalog()
    original = json.loads(args.deck.read_text())
    references = [json.loads(path.read_text()) for path in args.reference]
    if len({entry["id"] for entry in references}) != len(references):
        parser.error("reference deck IDs must be distinct")
    for entry in [original, *references]:
        validate(Counter(entry["cards"]), gallery, records)
    if not original.get("source_id"):
        parser.error("deck must record its tournament source_id")
    cards = Counter(original["cards"])
    locked = {args.lead, *args.lock}
    if not locked <= cards.keys():
        parser.error("lead and locked cards must exist in the source deck")
    if gallery[args.lead]["kind"] != "宝可梦":
        parser.error("--lead must be a Pokémon")
    # A clean split keeps the complete evolution chain of any locked Pokemon in front.
    for card_id in list(locked):
        parent = records[gallery[card_id]["uid"]]["evolves_from"]
        while parent:
            parents = {pid for pid in cards if gallery[pid]["name"] == parent}
            locked.update(parents)
            parent = records[gallery[min(parents)]["uid"]]["evolves_from"]
    front, back = split(cards, locked, gallery)
    candidates = variants(front, back, locked, gallery, records, [cards, *(entry["cards"] for entry in references)],
                          args.variants, random.Random(args.seed))
    jobs = []
    for phase, offset in (("development", 0), ("holdout", args.seeds)):
        for candidate in candidates:
            deck = to_uid(front + Counter(candidate["cards"]), gallery)
            for opponent in references:
                other = to_uid(opponent["cards"], gallery)
                for seed in range(args.seed + offset, args.seed + offset + args.seeds):
                    for seat in (0, 1):
                        jobs.append({
                            "id": len(jobs), "phase": phase, "candidate": candidate["id"],
                            "opponent": opponent["id"], "seed": seed, "candidate_side": seat,
                            "lead": gallery[args.lead]["uid"], "decks": [other, deck] if seat else [deck, other],
                        })
    schedule = {
        "schema_version": 1,
        "source_id": original["source_id"], "input_deck": original["id"],
        "lead": args.lead, "locked": sorted(locked), "front": dict(front), "backs": candidates,
        "references": [entry["id"] for entry in references], "seed": args.seed,
        "seeds_per_phase": args.seeds, "jobs": jobs,
    }
    schedule["schedule_id"] = hashlib.sha256(
        json.dumps(schedule, sort_keys=True, ensure_ascii=False).encode()
    ).hexdigest()
    output = schedule
    if args.results:
        results, versions = read_results(args.results, schedule)
        phases = {phase: [row for row in results if row["phase"] == phase] for phase in ("development", "holdout")}
        for candidate in candidates:
            candidate["scores"] = {
                phase: score([row for row in rows if row["candidate"] == candidate["id"]])
                for phase, rows in phases.items()
            }
        baseline = candidates[0]["scores"]
        for candidate in candidates:
            checks = [
                (candidate["scores"][phase][metric], baseline[phase][metric])
                for phase in phases for metric in ("wins", "lead_attacks")
            ]
            candidate["passes_screen"] = (
                all(value >= reference for value, reference in checks)
                if all(value is not None and reference is not None for value, reference in checks)
                else None
            )
        output = {key: value for key, value in schedule.items() if key != "jobs"}
        output.update(versions, matches=results, ladder={phase: ratings(rows) for phase, rows in phases.items()})
    args.output.write_text(json.dumps(output, ensure_ascii=False, indent=2) + "\n")
    print(f"NPC_HALVES_{'SCORED' if args.results else 'SCHEDULED'} games={len(jobs)} output={args.output}")


if __name__ == "__main__":
    main()
