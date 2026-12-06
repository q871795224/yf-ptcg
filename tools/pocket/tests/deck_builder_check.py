"""Regression checks for the dual-GX constructor."""

from pathlib import Path
import random
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from discover_decks import card_pool, label, sample_deck, trainer_fits, validate_deck


def main():
    cards, pool = card_pool()
    for uid, card in cards.items():
        if card["name"] == "打火石":
            assert not trainer_fits(uid, cards, {"G"}, {"G"})
            assert trainer_fits(uid, cards, {"G", "R"}, {"G"})
        if card["name"] == "水补丁":
            assert not trainer_fits(uid, cards, {"G"}, {"W"})
            assert not trainer_fits(uid, cards, {"W"}, {"G"})
            assert trainer_fits(uid, cards, {"W"}, {"W"})

    tags = {uid: label(card) for uid, card in cards.items()}
    pair = ("CSM1bC_034", "CSM1bC_040")
    for seed in range(40):
        single = sample_deck(pair[0], cards, pool, tags, random.Random(seed))
        assert not {"打火石", "水补丁"} & {cards[uid]["name"] for uid in single}

        deck = sample_deck(pair[0], cards, pool, tags, random.Random(seed), partner=pair[1])
        validate_deck(deck, cards)
        assert all(deck[uid] >= 2 for uid in pair)
        assert not {"打火石", "水补丁", "大岩蛇", "洛奇亚"} & {cards[uid]["name"] for uid in deck}
        assert sum(n == 1 for uid, n in deck.items() if "训练家" in tags[uid]) <= 3
    print("DECK_BUILDER_CHECK_PASS")


if __name__ == "__main__":
    main()
