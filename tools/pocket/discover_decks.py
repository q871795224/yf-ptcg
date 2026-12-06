"""Generate and evolve 60-card launch decks from a lead card, then rank them in Godot."""

import argparse
from collections import Counter
from itertools import combinations
import json
from pathlib import Path
import random
import re
import shutil
from statistics import median
import subprocess
from tempfile import TemporaryDirectory

from check_npc_deck_library import ROOT, read
from run_launch_round_robin import TOURNAMENT_IDS, report_matches, run_schedule, schedule_matches


TYPES = {"Pokemon": "宝可梦", "Supporter": "支援者", "Item": "物品",
         "Tool": "道具", "Stadium": "竞技场", "Basic Energy": "基本能量",
         "Special Energy": "特殊能量"}
ELEMENTS = {
    "G": "草", "R": "火", "W": "水", "L": "雷", "P": "超", "F": "斗",
    "D": "恶", "M": "钢", "Y": "妖", "N": "龙", "C": "无色",
}
BASIC_ENERGY_TYPES = frozenset("GRWLPFDMY")


def write_json(path, value):
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n")


def label(card):
    texts = [card["description"], *(a["text"] for a in card["attacks"] + card["abilities"])]
    tags = [TYPES[card["card_type"]]]
    if card["card_type"] in ("Supporter", "Item", "Tool", "Stadium"):
        tags.append("训练家")
    if card["card_type"] == "Pokemon":
        tags += [ELEMENTS[card["energy_type"]] + "属性", "基础" if card["stage"] == "Basic" else "进化"]
        if card["name"].endswith("GX"):
            tags.append("GX")
    if any("抽取" in text for text in texts):
        tags.append("抽牌")
    if any("牌库" in text and ("放于备战区" in text or "加入手牌" in text) for text in texts):
        tags.append("检索")
    if any("附着" in text and "能量" in text and re.search(r"将[^。]*(牌库|手牌|弃牌区)[^。]*附着", text) for text in texts):
        tags.append("供能")
    if any("HP" in text and "回复" in text for text in texts):
        tags.append("回复")
    if any("互换" in text for text in texts):
        tags.append("换位")
    if any("备战" in text and "造成" in text and "伤害" in text for text in texts):
        tags.append("备战伤害")
    return tags


def card_pool():
    base = read("game/data.json")
    expansion = read("game/launch-b.json")
    # Keep one copy of each rules identity for sampling, but accept any playable lead UID.
    cards = {
        f"{card['set_code']}_{card['card_index']}": card
        for card in base["cards"] + expansion["cards"] if card.get("playable", True)
    }
    names = {}
    for uid, card in cards.items():
        names.setdefault(card["rule_identity"], uid)
    return cards, sorted(names.values())


def compatible(card, symbols):
    cost_options = [attack["cost"] for attack in card["attacks"] if not attack.get("is_gx_attack")]
    return any(set(cost) <= (symbols | {"C"}) for cost in cost_options)


def validate_deck(deck, cards):
    if sum(deck.values()) != 60 or any(not 1 <= count for count in deck.values()):
        raise ValueError("Deck must contain 60 positive card counts")
    names = Counter()
    pokemon = [cards[uid] for uid in deck if cards[uid]["card_type"] == "Pokemon"]
    if not any(card["stage"] == "Basic" for card in pokemon):
        raise ValueError("Deck needs a Basic Pokémon")
    pokemon_names = {card["name"] for card in pokemon}
    for uid, count in deck.items():
        card = cards[uid]
        if card["card_type"] != "Basic Energy":
            names[card["name"]] += count
            if names[card["name"]] > (1 if card.get("prism_star") else 4):
                raise ValueError(f"Too many copies of {card['name']}")
        if card["evolves_from"] and card["evolves_from"] not in pokemon_names:
            raise ValueError(f"Missing prerequisite for {card['name']}")


def gx_pairs(cards, pool):
    """Enumerate unordered, same-type pairs of distinct GX names."""
    gx = [uid for uid in pool if cards[uid].get("mechanic") == "GX"]
    return (
        (first, second) for first, second in combinations(gx, 2)
        if cards[first]["name"] != cards[second]["name"]
        and cards[first]["energy_type"] == cards[second]["energy_type"]
    )


def dual_energy_types(first, second):
    """Pick a basic Energy mix that covers the most ordinary attacks on both GX."""
    costs = [
        [set(move["cost"]) - {"C"} for move in card["attacks"] if not move.get("is_gx_attack")]
        for card in (first, second)
    ]
    used = set().union(*costs[0], *costs[1]) & BASIC_ENERGY_TYPES
    if not used:
        used = {first["energy_type"]} & BASIC_ENERGY_TYPES or {"G"}
    options = []
    for size in (1, 2):
        for option in combinations(sorted(used), size):
            colors = set(option)
            coverage = [sum(cost <= colors for cost in moves) for moves in costs]
            if all(coverage):
                options.append((sum(coverage), -size, colors))
    if not options:
        raise ValueError("Both GX need an ordinary attack payable with up to two basic Energy types")
    return max(options, key=lambda option: option[:2])[2]


def add_evolution_line(deck, uid, cards, pool, colors, *, dual=False):
    parent = cards[uid]["evolves_from"]
    while parent:
        parents = [candidate for candidate in pool if cards[candidate]["name"] == parent]
        if not parents:
            raise ValueError(f"No playable launch printing for prerequisite {parent}")
        uid = next((candidate for candidate in parents if cards[candidate]["energy_type"] in colors), parents[0])
        count = 4
        if dual:
            count = 3 if cards[uid]["stage"] == "Basic" else 2
        deck[uid] = max(deck[uid], count)
        parent = cards[uid]["evolves_from"]


def trainer_fits(uid, cards, energy_types, pokemon_types):
    """Check hard requirements for energy-specific search and acceleration."""
    identity = cards[uid]["rule_identity"]
    if identity == cards["CSM1DC_251"]["rule_identity"]:  # Fiery Flint
        return "R" in energy_types
    if identity == cards["CSM1DC_223"]["rule_identity"]:  # Aqua Patch
        return "W" in energy_types and "W" in pokemon_types
    return True


def fill_dual_deck(deck, cards, pool, colors, rng):
    names = {cards[uid]["name"] for uid in deck}
    basics = sum(n for uid, n in deck.items() if cards[uid]["stage"] == "Basic")
    helpers = []
    for uid in pool:
        card = cards[uid]
        if (card["card_type"] != "Pokemon" or card["stage"] != "Basic"
                or card.get("mechanic") == "GX" or card["name"] in names):
            continue
        utility = any(("抽取" in ability["text"] or "加入手牌" in ability["text"])
                      and not (element_symbols(ability["text"]) - colors)
                      for ability in card["abilities"])
        cheap_attack = any(
            len(move["cost"]) <= 2 and set(move["cost"]) <= (colors | {"C"})
            and (card["energy_type"] in colors or int(card["retreat_cost"]) == 0)
            and (move["damage"] or "附着" in move["text"] or "加入手牌" in move["text"])
            for move in card["attacks"]
        )
        if utility or cheap_attack:
            helpers.append(uid)
    rng.shuffle(helpers)
    target_basics = max(8, basics + 2)
    for uid in helpers:
        if basics >= target_basics:
            break
        if cards[uid]["name"] in names:
            continue
        count = min(target_basics - basics, 1 if cards[uid].get("prism_star") else 2)
        deck[uid] = count
        basics += count
        names.add(cards[uid]["name"])

    energies = [uid for uid in pool if cards[uid]["card_type"] == "Basic Energy"
                and cards[uid]["energy_provides"] in colors]
    for index in range(rng.randint(10, 12)):
        deck[energies[index % len(energies)]] += 1

    # Repeat key search, draw, and switching effects, then vary support slots in groups.
    deck.update({
        "CSM1DC_247": 4, "CSM1DC_249": 4,  # Nest Ball, Ultra Ball
        "CSM1DC_285": 4, "CSM1DC_313": 4,  # Cynthia, Lillie
        "CSM1DC_281": rng.choice((3, 4)), "CSM1DC_257": rng.choice((3, 4)),
    })
    pokemon_types = {cards[uid]["energy_type"] for uid in deck if cards[uid]["card_type"] == "Pokemon"}
    support = [
        "CSM1aC_129", "CSM1DC_269", "CSM1DC_264", "CSM1DC_252",
        "CSM1bC_120", "CSM1DC_232", "CSM1bC_119", "CSM1bC_142",
        "CSM1DC_223", "CSM1DC_251",
    ]
    if any(cards[uid]["stage"] in ("Stage 1", "Stage 2") for uid in deck):
        support.append("CSM1DC_243")
    if any(cards[uid]["stage"] == "Stage 2" for uid in deck):
        deck["CSM1DC_253"] = 2
    if "G" in colors:
        support.append("CSM1bC_122")
    rng.shuffle(support)
    for uid in support:
        remaining = 60 - sum(deck.values())
        if not remaining:
            break
        if trainer_fits(uid, cards, colors, pokemon_types):
            count = min(rng.choice((2, 3, 4)), remaining)
            deck[uid] = min(4, count + 1) if remaining - count == 1 else count


def sample_deck(lead, cards, pool, tags, rng, *, partner=None):
    main = cards[lead]
    dual = partner is not None
    if dual:
        other = cards[partner]
        if main.get("mechanic") != "GX" or other.get("mechanic") != "GX" \
                or main["name"] == other["name"] or main["energy_type"] != other["energy_type"]:
            raise ValueError("Choose two distinct same-type GX Pokémon")
        colors = dual_energy_types(main, other)
        deck = Counter({lead: rng.choice((2, 3)), partner: rng.choice((2, 3))})
        add_evolution_line(deck, partner, cards, pool, colors, dual=True)
    else:
        colors = set().union(*(set(move["cost"]) for move in main["attacks"] if not move.get("is_gx_attack"))) - {"C"}
        if not colors:
            colors = {main["energy_type"] if main["energy_type"] in BASIC_ENERGY_TYPES else "G"}
        if len(colors) > 2 or not colors <= BASIC_ENERGY_TYPES:
            raise ValueError("Choose a lead with up to two standard Energy types")
        deck = Counter({lead: 1 if main.get("prism_star") else rng.choice((3, 4))})
    add_evolution_line(deck, lead, cards, pool, colors, dual=dual)
    if dual:
        fill_dual_deck(deck, cards, pool, colors, rng)
        validate_deck(deck, cards)
        return dict(sorted(deck.items()))

    def fill(options, count):
        for _ in range(count):
            copies = Counter()
            for uid, n in deck.items():
                copies[cards[uid]["name"]] += n
            available = [uid for uid in options if copies[cards[uid]["name"]] < (1 if cards[uid].get("prism_star") else 4)]
            if not available:
                raise ValueError(f"Card group ran out of available copies for {main['name']}")
            deck[rng.choice(available)] += 1

    def matching(type_name, *roles):
        return [uid for uid in pool if cards[uid]["card_type"] == type_name
                and all(role in tags[uid] for role in roles)]

    evolving = sum(n for uid, n in deck.items() if cards[uid]["stage"] in ("Stage 1", "Stage 2"))
    budgets = [
        (p, e, i, s)
        for p in range(14, 21) for e in range(8, 12) for i in range(19, 24) for s in range(3)
        if 29 <= 60 - p - e <= 36 and 8 <= 60 - p - e - i - s <= 15
        and 10 <= p - evolving <= 15
    ]
    pokemon, energy, equipment, stadiums = rng.choice(budgets)
    # Same-color attackers complement the lead; abilities can provide color-independent support.
    helpers = [uid for uid in matching("Pokemon", "基础") if cards[uid]["name"] != main["name"] and (
        (cards[uid]["energy_type"] in colors and compatible(cards[uid], colors))
        or (cards[uid]["abilities"] and {"抽牌", "检索"}.intersection(tags[uid]))
    )]
    core_names = {cards[uid]["name"] for uid in deck}
    partners = [uid for uid in helpers if cards[uid]["energy_type"] in colors
                and compatible(cards[uid], colors) and cards[uid]["name"] not in core_names]
    if partners:
        partner = rng.choice(partners)
        deck[partner] = 1 if cards[partner].get("prism_star") else 3
    fill(helpers, pokemon - sum(deck.values()))
    energies = sorted(uid for uid in matching("Basic Energy") if cards[uid]["energy_provides"] in colors)
    for index in range(energy):
        deck[energies[index % len(energies)]] += 1

    pokemon_types = {cards[uid]["energy_type"] for uid in deck if cards[uid]["card_type"] == "Pokemon"}
    pool = [uid for uid in pool if trainer_fits(uid, cards, colors, pokemon_types)]

    # Shared launch staples make generated lists comparable. Randomize the remaining slots.
    deck.update({"CSM1DC_247": 3, "CSM1DC_249": 3})
    fill(matching("Item", "换位"), 2)
    fill(matching("Item", "检索"), 2)
    supply = [
        uid for uid in matching("Supporter", "供能")
        if not (element_symbols(cards[uid]["description"]) - colors)
    ]
    if supply:
        fill(supply, 2)
    fill(matching("Supporter", "抽牌"), 6)
    fill(matching("Supporter"), 60 - pokemon - energy - equipment - stadiums - 6 - (2 if supply else 0))
    fill(matching("Stadium"), stadiums)
    tool_count = rng.randint(2, 5)
    fill(matching("Tool"), tool_count)
    fill(matching("Item"), equipment - 10 - tool_count)
    validate_deck(deck, cards)
    return dict(sorted(deck.items()))


def element_symbols(text):
    return {key for key, value in ELEMENTS.items() if f"【{value}】能量" in text}


def mutate(parent, cards, pool, tags, rng):
    trainer_types = {"Item", "Supporter", "Stadium", "Tool"}
    # One or two role-preserving swaps; retain the parent’s Pokémon and energy budgets.
    deck = Counter(parent)
    energy_types = {cards[uid]["energy_provides"] for uid in parent if cards[uid]["card_type"] == "Basic Energy"}
    pokemon_types = {cards[uid]["energy_type"] for uid in parent if cards[uid]["card_type"] == "Pokemon"}
    old_options = [uid for uid in parent if cards[uid]["card_type"] in trainer_types]
    for old in rng.sample(old_options, rng.choice((1, 2))):
        role = set(tags[old]) - {TYPES[cards[old]["card_type"]], "训练家"}
        alternatives = [
            uid for uid in pool if cards[uid]["card_type"] == cards[old]["card_type"]
            and cards[uid]["name"] != cards[old]["name"]
            and trainer_fits(uid, cards, energy_types, pokemon_types)
            and (role.intersection(tags[uid]) or (not role and len(tags[uid]) == 2))
            and element_symbols(cards[uid]["description"]) == element_symbols(cards[old]["description"])
        ]
        rng.shuffle(alternatives)
        for uid in alternatives:
            child = deck.copy()
            child.subtract({old: 1})
            child[uid] += 1
            child = {key: n for key, n in child.items() if n}
            try:
                validate_deck(child, cards)
            except ValueError:
                continue
            deck = Counter(child)
            break
    return dict(sorted(deck.items()))


def prepare_project(project):
    cache = ROOT / "game/.godot/global_script_class_cache.cfg"
    ignored = (".godot", "assets", "print_art") if cache.is_file() else (".godot", "print_art")
    shutil.copytree(ROOT / "game", project, ignore=shutil.ignore_patterns(*ignored))
    if cache.is_file():
        (project / ".godot").mkdir()
        shutil.copyfile(cache, project / ".godot" / cache.name)
    else:
        subprocess.run(["godot", "--headless", "--editor", "--path", str(project), "--import"], check=True)


def discover(args, project, work):
    cards, pool = card_pool()
    if args.lead not in cards or cards[args.lead]["card_type"] != "Pokemon":
        raise ValueError("--lead must be a playable launch Pokémon UID")
    tags = {uid: label(card) for uid, card in cards.items()}
    reference = read("data/decks/research/launch-round-robin-results.json")
    archived = {}
    for path in sorted((ROOT / "data/decks/discovery").glob("*.json")):
        for entry in json.loads(path.read_text())["decks"]:
            if entry["status"] != "selected":
                continue
            name = entry["id"]
            if name in archived or name in TOURNAMENT_IDS or re.fullmatch(r"g\d+-\d+", name):
                raise ValueError(f"Duplicate or reserved archive ID: {name}")
            validate_deck(entry["cards"], cards)
            archived[name] = entry
    decks = {key: archived[key]["cards"] if key in archived else deck for key, deck in reference["decks"].items()
             if key in TOURNAMENT_IDS or key in archived}
    decks.update({name: entry["cards"] for name, entry in archived.items()})
    sources = {entry["id"]: {"title": entry["title"], "origin": "baseline"}
               for entry in reference["ladder"] if entry["id"] in TOURNAMENT_IDS}
    sources.update({name: {"title": entry["name"], "origin": "baseline"} for name, entry in archived.items()})
    baseline = set(decks)
    seen = {tuple(sorted(deck.items())) for deck in decks.values()}
    rng = random.Random(args.seed)
    history = []
    previous = {}
    parent_name = None
    for generation in range(1, args.rounds + 1):
        count = 0
        for _ in range(args.candidates * 40):
            if count == args.candidates:
                break
            deck = sample_deck(args.lead, cards, pool, tags, rng) if parent_name is None else mutate(decks[parent_name], cards, pool, tags, rng)
            signature = tuple(sorted(deck.items()))
            if signature in seen:
                continue
            seen.add(signature)
            count += 1
            name = f"g{generation}-{count}"
            decks[name] = deck
            sources[name] = {"title": f"{cards[args.lead]['name']} 第{generation}轮-{count}",
                             "origin": "generated", "parent": parent_name}
        if count != args.candidates:
            raise ValueError("Could not find enough distinct candidates")
        jobs = schedule_matches(decks, args.seed, args.seeds)
        key = lambda job: (job["candidate"], job["opponent"], job["seed"], job["candidate_side"])
        missing = [job for job in jobs if key(job) not in previous]
        results, engine = run_schedule(project, work / f"round-{generation}", decks, args.lead, missing,
                                       args.workers, track_lead=True)
        by_id = {result["id"]: result for result in results}
        previous.update({key(job): by_id[job["id"]] for job in missing})
        report = report_matches(decks, sources, jobs, [{**previous[key(job)], "id": job["id"]} for job in jobs], engine)
        generated = [row for row in report["ladder"] if row["id"] not in baseline]
        for row in generated:
            name = row["id"]
            versus_baseline = []
            lead_turns = []
            for match in report["matches"]:
                a, b = match["candidate"], match["opponent"]
                if name not in (a, b) or baseline.isdisjoint((a, b)):
                    continue
                side = match["candidate_side"] if a == name else 1 - match["candidate_side"]
                versus_baseline.append(match["winner"] == side)
                turn = match["first_lead_attack"][side]
                if turn is not None:
                    lead_turns.append(turn)
            row.update(baseline_games=len(versus_baseline), baseline_wins=sum(versus_baseline),
                       lead_attack_games=len(lead_turns), median_first_lead_attack_turn=median(lead_turns) if lead_turns else None)
        active_lead = [row for row in generated if 2 * row["lead_attack_games"] >= row["baseline_games"]]
        parent = active_lead[0] if active_lead else max(generated, key=lambda row: row["lead_attack_games"])
        parent_name = parent["id"]
        history.append({"round": generation, "played": len(missing),
                        "reused": len(jobs) - len(missing), "best_generated": generated[0]["id"],
                        "selected_for_evolution": parent_name})
        report.update(lead=args.lead, seed=args.seed, seeds_per_pair=args.seeds, rounds=history,
                      selection_rule="Rank first among builds whose lead attacked in at least half of the baseline matches. "
                                     "If none qualify, select the build with the most games using the lead.",
                      tags={uid: {"name": cards[uid]["name"], "tags": tags[uid]} for uid in sorted(
                          {uid for name, deck in decks.items() if name not in baseline for uid in deck}
                      )})
        write_json(args.output, report)
        print(f"DECK_DISCOVERY round={generation} decks={len(decks)} played={len(missing)} "
              f"reused={len(jobs) - len(missing)} best={generated[0]['id']} parent={parent_name}", flush=True)
    holdout_seed = args.seed + args.seeds
    holdout = [
        {"id": 2 * index + side, "candidate": parent_name, "opponent": opponent,
         "seed": holdout_seed, "candidate_side": side}
        for index, opponent in enumerate(key for key in decks if key in baseline) for side in (0, 1)
    ]
    results, holdout_engine = run_schedule(project, work / "holdout", decks, args.lead, holdout,
                                           args.workers, track_lead=True)
    assert holdout_engine == engine
    by_id = {result["id"]: result for result in results}
    games = [{**job, **by_id[job["id"]]} for job in holdout]
    report["holdout"] = {
        "candidate": parent_name, "seed": holdout_seed, "games": games,
        "wins": sum(game["winner"] == game["candidate_side"] for game in games),
        "lead_attack_games": sum(game["first_lead_attack"][game["candidate_side"]] is not None for game in games),
    }
    write_json(args.output, report)
    print(f"DECK_DISCOVERY holdout={parent_name} wins={report['holdout']['wins']}/{len(games)}", flush=True)
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--lead", required=True, help="Playable launch card UID, e.g. CSM1aC_014")
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--seed", type=int, default=61260)
    parser.add_argument("--seeds", type=int, default=2)
    parser.add_argument("--candidates", type=int, default=3, help="New builds per round")
    parser.add_argument("--rounds", type=int, default=2, help="Initial generation plus mutation rounds")
    parser.add_argument("--workers", type=int, default=8)
    args = parser.parse_args()
    if min(args.seeds, args.candidates, args.rounds, args.workers) < 1:
        parser.error("Seeds, candidates, rounds and workers must be positive")
    args.output.parent.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(prefix="yf-deck-discovery-") as path:
        work = Path(path)
        project = work / "game"
        prepare_project(project)
        discover(args, project, work)


if __name__ == "__main__":
    main()
