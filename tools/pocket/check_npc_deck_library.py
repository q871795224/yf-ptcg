"""Check archived tournament lists and their separate launch-pool adaptations."""

import argparse
from collections import Counter
import json

from prepare_full_launch_catalog import ROOT


def read(path):
    return json.loads((ROOT / path).read_text())


def checked_counts(cards, gallery):
    names = Counter()
    for print_id, count in cards.items():
        card = gallery[print_id]
        assert card["playable"] and type(count) is int and count > 0, card
        if card["sub"] != "基本能量":
            names[card["name"]] += count
            assert names[card["name"]] <= (1 if card.get("prism_star") else 4), card
    assert sum(cards.values()) == 60
    assert any(gallery[pid]["kind"] == "宝可梦" and gallery[pid]["sub"] == "基础" for pid in cards)

def is_legal_promo(card, scope):
    prefix = {"PR-XY": "XY", "PR-SM": "SM"}.get(card["set"])
    if prefix is None:
        return False
    minimum = scope.get("promos", {}).get(prefix + "_min")
    number = card["number"]
    suffix = number.removeprefix(prefix)
    return minimum is not None and number.startswith(prefix) and suffix.isdecimal() and int(suffix) >= minimum


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write-game", action="store_true", help="Export validated NPC assignments to the game")
    args = parser.parse_args()
    launch = read("game/data.json")
    b_launch = read("game/launch-b.json")
    gallery = {c["id"]: c for c in read("game/gallery.json") + b_launch["gallery"]}
    records = {f"{c['set_code']}_{c['card_index']}": c for c in launch["cards"] + b_launch["cards"]}
    expansion_uids = {
        uid for path in (ROOT / "data/catalog/expansions").glob("CS*.json")
        for uid in json.loads(path.read_text())["cards"]
    }
    original_paths = sorted((ROOT / "data/decks/original").glob("*.json"))
    npc_paths = sorted((ROOT / "data/decks/npc").glob("*.json"))
    originals = {}
    assignments = {}
    for path in original_paths:
        data = json.loads(path.read_text())
        assert data["id"] not in originals and data["sources"] and data["date_range"] and data["format"]
        assert type(data["place"]) is int and data["place"] > 0 and data["player"]
        cards = data["cards"]
        assert sum(c["count"] for c in cards) == 60
        counts = Counter()
        seen = set()
        legal_sets = set(data["format_scope"]["legal_expansions"])
        for card in cards:
            key = (card["set"], card["number"])
            assert key not in seen and type(card["count"]) is int and card["count"] > 0
            seen.add(key)
            if card.get("basic_energy"):
                assert card["type"] == "energy", card
            elif card["set"] not in legal_sets and not is_legal_promo(card, data["format_scope"]):
                equivalent = card["format_equivalent"]
                assert equivalent["set"] in legal_sets and equivalent["number"] and equivalent["source"], card
            if not card.get("basic_energy"):
                counts[card["name"]] += card["count"]
                assert counts[card["name"]] <= (1 if card.get("prism_star") else 4), card
            mapping = card["mapping"]
            if mapping["status"] == "launch_equivalent":
                assert mapping["basis"] and gallery[mapping["print_id"]]["uid"] == mapping["uid"], card
            elif mapping["status"] == "later_expansion":
                assert mapping["uid"] in expansion_uids, card
            else:
                assert mapping["status"] == "unmapped", card
        originals[data["id"]] = cards
    for path in npc_paths:
        data = json.loads(path.read_text())
        actual = Counter()
        originals_by_print = {f"{c['set']}/{c['number']}": c for c in originals[data["source_id"]]}
        replacements = {c["original"]: c for c in data["replacements"]}
        assert len(replacements) == len(data["replacements"]) and replacements.keys() <= originals_by_print.keys()
        for key, card in originals_by_print.items():
            if key in replacements:
                changes = replacements[key]
                assert changes["reason"] and sum(changes["cards"].values()) == card["count"]
                actual.update(changes["cards"])
            else:
                mapped = card["mapping"]
                assert mapped["status"] == "launch_equivalent" and gallery[mapped["print_id"]]["uid"] == mapped["uid"]
                actual[mapped["print_id"]] += card["count"]
        assert actual == data["cards"], data["id"]
        checked_counts(data["cards"], gallery)
        deck = [records[gallery[pid]["uid"]] for pid in actual]
        pokemon = {c["name"] for c in deck if c["card_type"] == "Pokemon"}
        assert all(not c["evolves_from"] or c["evolves_from"] in pokemon for c in deck)
        if "assignment" in data:
            chapter, step = data["assignment"]["chapter"], data["assignment"]["step"]
            assert 2 <= chapter <= 8 and step in (2, 3, 5, 6), data["assignment"]
            npc_cards = assignments.setdefault(str(chapter), {})
            assert str(step) not in npc_cards, data["assignment"]
            npc_cards[str(step)] = data["cards"]
    output = ROOT / "game/adventure-npc-decks.json"
    if args.write_game:
        output.write_text(json.dumps(assignments, ensure_ascii=False, indent=2) + "\n")
    else:
        assert read(output) == assignments, "Regenerate the game NPC assignments using --write-game"
    print(f"NPC_DECK_LIBRARY_PASS originals={len(original_paths)} adaptations={len(npc_paths)} "
          f"assigned={sum(map(len, assignments.values()))}")


if __name__ == "__main__":
    main()
