"""Check representative launch GX mechanics in the independent match runner."""

from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from build_npc_halves import launch_catalog, read, to_uid
from run_npc_ladder import Match, Pokemon, SUPPORTED, run


def main():
    gallery, records = launch_catalog()
    data = {card: records[gallery[card]["uid"]] for card in SUPPORTED}
    bulu = read("data/decks/npc/tapu-bulu-vikavolt-launch.json")["cards"]
    zoroark = read("data/decks/npc/zoroark-garbodor-launch.json")["cards"]
    battle = Match([bulu, zoroark], data, 4120, 0, "472")
    p, o = battle.players
    assert battle.cost_paid(["1411"], "CC")
    assert not battle.cost_paid(["1411"], "PP")
    assert battle.cost_paid(["251", "1", "4"], "GGC")
    assert not battle.cost_paid(["251", "4", "4"], "GGC")

    p.active, o.active = Pokemon(["472"], 0), Pokemon(["521", "1245"], 0)
    p.bench = []
    p.hand, p.deck = ["1382"], ["1"] * 5
    battle.turn = 1
    battle.support(p, o)
    assert p.hand == ["1382"]
    battle.turn = 2
    battle.support(p, o)
    assert p.hand == ["1"] * 3
    p.hand.clear()

    p.bench = [Pokemon(["462", "495", "496"], 0)]
    p.deck = ["1", "1", "4", "4"]
    battle.turn = 3
    battle.develop(p, o)
    battle.develop(p, o)
    assert sorted(p.deck) == ["1", "4"]
    assert sorted(e for mon in p.field() for e in mon.energy) == ["1", "4"]
    assert battle.damage(p, o, p.active, "472", 1, bonus=True) == 180
    p.active.tool = "1356"
    assert battle.damage(p, o, p.active, "472", 1, bonus=True) == 210
    p.active = Pokemon(["146", "147"], 0)
    o.active = Pokemon(["472"], 0)
    o.discard = ["1336", "1334", "1400", "1356"]
    assert battle.damage(p, o, p.active, "147", 0) == 40

    p.active = Pokemon(["856"], battle.turn)
    p.deck = ["272", "5"]
    battle.attach(p, "5", p.active, True)
    assert p.active.stack == ["856", "272"]
    o.active = Pokemon(["472"], 0, energy=["1411"])
    assert battle.damage(p, o, p.active, "272", 1) == 120
    p.active = Pokemon(["855"], 0, damage=50)
    assert battle.damage(p, o, p.active, "855", 2) == 150
    o.bench = [Pokemon(["462"], 0), Pokemon(["218"], 0)]
    p.active, p.hand = Pokemon(["1229"], 0), ["1230"]
    battle.evolve(p, p.active, "1230")
    assert o.active.card == "462"
    assert battle.damage(p, o, p.active, "1230", 1) == 100

    uid = gallery["472"]["uid"]
    a, b = to_uid(bulu, gallery), to_uid(zoroark, gallery)
    schedule = {"schedule_id": "offline-test", "jobs": [
        {"id": seat, "seed": 4120, "candidate_side": seat, "lead": uid,
         "decks": [b, a] if seat else [a, b]}
        for seat in (0, 1)
    ]}
    results = run(schedule)
    assert results == run(schedule)
    assert all(row["status"] == "completed" and row["turns"] > 1 for row in results["matches"])
    bad_deck = dict(a)
    bad_deck["TEST_unknown"] = 1
    schedule["jobs"][0]["decks"] = [bad_deck, b]
    try:
        run(schedule)
    except ValueError as error:
        assert "TEST_unknown" in str(error)
    else:
        raise AssertionError("Unsupported cards must reject the entire schedule")
    print("NPC_OFFLINE_RULE_CHECK_PASS")


if __name__ == "__main__":
    main()
