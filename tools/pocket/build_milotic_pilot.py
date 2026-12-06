"""Sample complete 60-card Milotic decks for the headless battle pilot."""

import argparse
from collections import Counter
import json
from pathlib import Path
import random

from check_npc_deck_library import checked_counts, read


LEAD = "CSM1DC_060"
# Type, element and stage come from the launch catalogue. These are effect tags.
EFFECTS = {
    "CSM1DC_060": ("备战伤害", "混乱"),
    "CSM1DC_202": ("备战伤害",),
    "CSM1cC_015": ("抽牌", "麻痹"),
    "CSM1cC_026": ("备战伤害", "封锁特性"),
    "CSM1DC_121": ("检索", "回复"),
    "CSM1aC_077": ("检索",),
    "CSM1aC_118": ("抽牌",),
    "CSM1DC_225": ("换位",),
    "CSM1DC_228": ("检索", "能量"),
    "CSM1DC_230": ("回收", "能量"),
    "CSM1DC_237": ("回复",),
    "CSM1DC_240": ("检索",),
    "CSM1DC_247": ("检索",),
    "CSM1DC_249": ("检索",),
    "CSM1DC_252": ("弃牌",),
    "CSM1DC_255": ("检索",),
    "CSM1DC_257": ("换位",),
    "CSM1DC_264": ("回收",),
    "CSM1DC_269": ("增伤",),
    "CSM1DC_281": ("换位",),
    "CSM1DC_284": ("抽牌",),
    "CSM1DC_285": ("抽牌",),
    "CSM1DC_286": ("回复",),
    "CSM1DC_295": ("抽牌",),
    "CSM1DC_300": ("抽牌", "换位"),
    "CSM1DC_313": ("抽牌",),
    "CSM1DC_319": ("检索",),
    "CSM1aC_128": ("回复",),
    "CSM1aC_129": ("换位",),
}
PARTNERS = {
    "lapras": {"CSM1cC_015": 3},
    "kyurem": {"CSM1DC_202": 3},
    "glaceon": {"CSM1cC_101": 3, "CSM1cC_026": 3},
}
OPPONENTS = ("tapu-bulu-vikavolt", "zoroark-garbodor", "espeon-garbodor")


def tags_for(card, uid):
    tags = [card["sub"]]
    if card["kind"] == "训练家":
        tags.append("训练家")
    if card["kind"] == "宝可梦":
        tags.append(card["element"] + "属性")
        if card.get("rules", {}).get("rule", "").startswith("当宝可梦GX"):
            tags.append("GX")
        if card["sub"] != "基础":
            tags.append("进化")
    return tags + list(EFFECTS.get(uid, ()))


def add_copies(deck, pool, count, rng):
    if count > sum(4 - deck[uid] for uid in pool):
        raise ValueError("Tag group does not have enough distinct copies")
    for _ in range(count):
        available = [uid for uid in pool if deck[uid] < 4]
        deck[rng.choice(available)] += 1


def build_deck(partner, tags, rng, *, explore_high_trainers=False):
    deck = Counter({"CSM1DC_059": 4, LEAD: rng.choice([3, 4]), **PARTNERS[partner]})
    evolutions = sum(count for uid, count in deck.items() if "进化" in tags[uid])
    budgets = [
        (pokemon, energy, stadiums, equipment)
        for pokemon in range(14, 21)
        for energy in range(9, 12)
        for stadiums in range(1, 3)
        for equipment in range(19, 24)
        if 8 <= 60 - pokemon - energy - stadiums - equipment <= 15
        and 10 <= pokemon - evolutions <= 15
    ]
    budget = rng.choice(budgets)
    if not explore_high_trainers and 60 - budget[0] - budget[1] > 36:
        budget = rng.choice([entry for entry in budgets if 60 - entry[0] - entry[1] <= 36])
    pokemon, energy, stadiums, equipment = budget
    supporters = 60 - pokemon - energy - stadiums - equipment
    basic_support = [
        uid for uid, values in tags.items()
        if "基础" in values and {"抽牌", "检索"}.intersection(values)
    ]
    add_copies(deck, basic_support, pokemon - sum(deck.values()), rng)
    deck["CSM1DC_WAT"] = energy
    deck["CSM1DC_319"] = stadiums

    deck["CSM1DC_247"] = 3
    deck["CSM1DC_249"] = 3
    items = [uid for uid, values in tags.items() if "物品" in values]
    tools = [uid for uid, values in tags.items() if "宝可梦道具" in values]
    for role in ("换位", "检索", "能量", "回收", "回复"):
        add_copies(deck, [uid for uid in items if role in tags[uid]], 1, rng)
    tool_count = rng.randint(2, 5)
    add_copies(deck, tools, tool_count, rng)
    add_copies(deck, items, equipment - 11 - tool_count, rng)

    draw = [uid for uid, values in tags.items() if "支援者" in values and "抽牌" in values]
    all_supporters = [uid for uid, values in tags.items() if "支援者" in values]
    add_copies(deck, draw, 6, rng)
    add_copies(deck, [uid for uid in all_supporters if "换位" in tags[uid]], 2, rng)
    add_copies(deck, all_supporters, supporters - 8, rng)
    return dict(sorted(deck.items()))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--seeds", type=int, default=2, help="Paired seeds per phase")
    parser.add_argument("--seed", type=int, default=61202)
    args = parser.parse_args()
    if args.seeds < 1:
        parser.error("--seeds must be positive")
    expansion = read("game/launch-b.json")
    gallery = {card["id"]: card for card in read("game/gallery.json") + expansion["gallery"]}
    records = {
        f"{card['set_code']}_{card['card_index']}": card
        for card in read("game/data.json")["cards"] + expansion["cards"]
        if card.get("playable", True)
    }
    prints = {card["uid"]: card for card in gallery.values() if card["playable"]}
    pilot_uids = sorted({*EFFECTS, "CSM1DC_059", "CSM1DC_WAT",
                         *(uid for core in PARTNERS.values() for uid in core)})
    tags = {uid: tags_for(prints[uid], uid) for uid in pilot_uids}
    rng = random.Random(args.seed)
    candidates = {}
    for partner in PARTNERS:
        for number in (1, 2):
            deck = build_deck(partner, tags, rng, explore_high_trainers=(partner, number) == ("kyurem", 1))
            checked_counts({prints[uid]["id"]: count for uid, count in deck.items()}, gallery)
            names = {records[uid]["name"] for uid in deck}
            assert all(not records[uid]["evolves_from"] or records[uid]["evolves_from"] in names for uid in deck)
            assert deck["CSM1DC_WAT"] >= 3 and LEAD in deck
            candidates[f"{partner}-{number}"] = deck
    opponents = {}
    for name in OPPONENTS:
        deck = read(f"data/decks/npc/{name}-launch.json")["cards"]
        checked_counts(deck, gallery)
        counts = Counter()
        for print_id, count in deck.items():
            counts[gallery[print_id]["uid"]] += count
        opponents[name] = dict(counts)
    schedule = {
        "lead": LEAD,
        "seed": args.seed,
        "seeds_per_phase": args.seeds,
        "tags": {uid: {"name": prints[uid]["name"], "tags": values} for uid, values in tags.items()},
        "candidates": candidates,
        "opponents": opponents,
    }
    args.output.write_text(json.dumps(schedule, ensure_ascii=False, indent=2) + "\n")


if __name__ == "__main__":
    main()
