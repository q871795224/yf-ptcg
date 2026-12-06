"""Run offline matches for the supported launch-format archetypes."""

import argparse
from collections import Counter
from dataclasses import dataclass, field
import hashlib
from itertools import combinations
import json
from pathlib import Path
import random
import re

from build_npc_halves import launch_catalog, ratings, to_uid, validate
from check_npc_deck_library import ROOT


POKEMON = {"146", "147", "193", "218", "272", "274", "462", "472", "495", "496", "521",
           "605", "855", "856", "1208", "1229", "1230", "1245"}
ENERGY = {"1": "G", "4": "L", "5": "P", "6": "F", "7": "D", "251": "*", "1411": "CC"}
BASIC_ENERGY = {card for card, symbol in ENERGY.items() if symbol not in {"*", "CC"}}
SUPPORTERS = {"1368", "1371", "1372", "1382", "1391", "1392", "1400"}
ITEMS = {"222", "1317", "1320", "1330", "1334", "1336", "1339", "1340", "1344", "1351"}
TOOLS = {"229", "1356"}
LELE = {"274", "1208"}
SUPPORTED = POKEMON | ENERGY.keys() | SUPPORTERS | ITEMS | TOOLS | {"1405"}
FOCUS = {"472": 8, "1245": 8, "272": 8, "1230": 8, "856": 7, "521": 7, "1229": 6,
         "496": 6, "462": 5, "147": 5, "495": 5, "1208": 4, "274": 4, "146": 4,
         "605": 4, "855": 4, "218": 3}


@dataclass(eq=False)
class Pokemon:
    stack: list
    entered: int
    damage: int = 0
    energy: list = field(default_factory=list)
    tool: str | None = None
    paralyzed: bool = False
    confused: bool = False
    ability_turn: int = -1

    @property
    def card(self):
        return self.stack[-1]

    def cards(self):
        return self.stack + self.energy + ([self.tool] if self.tool else [])


@dataclass
class Player:
    deck: list
    original: Counter
    hand: list = field(default_factory=list)
    prizes: list = field(default_factory=list)
    discard: list = field(default_factory=list)
    active: Pokemon | None = None
    bench: list = field(default_factory=list)
    gx: bool = False
    mulligans: int = 0

    def field(self):
        return ([self.active] if self.active else []) + self.bench


class Match:
    def __init__(self, decks, records, seed, candidate, lead):
        self.rng = random.Random(seed)
        self.records = records
        self.players = [Player(list(Counter(deck).elements()), Counter(deck)) for deck in decks]
        self.candidate = candidate
        self.lead = lead
        self.turn = 0
        self.first_attack = 0
        self.winner = None
        self.terminal = False
        self.reason = None
        self.stadium_owner = None
        self.setup()

    def finish(self, winner, reason):
        self.terminal, self.winner, self.reason = True, winner, reason

    def draw(self, p, n):
        for _ in range(min(n, len(p.deck))):
            p.hand.append(p.deck.pop())

    def basic(self, card):
        return card in POKEMON and not self.records[card]["evolves_from"]

    def rank(self, card):
        if card in ENERGY:
            return 2
        return FOCUS.get(card, {"1334": 8, "1336": 7, "1340": 7, "1372": 7, "1400": 7}.get(card, 1))

    def setup(self):
        for p in self.players:
            while True:
                self.rng.shuffle(p.deck)
                self.draw(p, 7)
                basics = [c for c in p.hand if self.basic(c)]
                if basics:
                    break
                p.mulligans += 1
                p.deck.extend(p.hand)
                p.hand.clear()
            opening = max(basics, key=lambda c: (c in {"472", "856", "1208", "274", "218"}, self.rank(c)))
            p.hand.remove(opening)
            p.active = Pokemon([opening], 0)
            for c in sorted(p.hand[:], key=self.rank, reverse=True):
                if self.basic(c) and len(p.bench) < 4 and c not in LELE | {"193"}:
                    p.hand.remove(c)
                    p.bench.append(Pokemon([c], 0))
            p.prizes = [p.deck.pop() for _ in range(6)]
        for side, p in enumerate(self.players):
            self.draw(p, max(0, self.players[1 - side].mulligans - p.mulligans))

    def search(self, p, predicate, count=1):
        found = sorted(filter(predicate, p.deck), key=self.rank, reverse=True)[:count]
        for card in found:
            p.deck.remove(card)
        self.rng.shuffle(p.deck)
        return found

    def bench(self, p, o, card, came_from_hand=True):
        p.bench.append(Pokemon([card], self.turn))
        if card in LELE and came_from_hand:
            p.hand.extend(self.search(p, SUPPORTERS.__contains__))
        if card == "193" and came_from_hand:
            self.remove_energy(o, special=True)

    def remove_energy(self, p, special=False, field_wide=True):
        for pokemon in p.field() if field_wide else [p.active]:
            choices = [e for e in pokemon.energy if not special or e in {"251", "1411"}]
            if choices:
                card = max(choices, key=lambda e: len(ENERGY[e]))
                pokemon.energy.remove(card)
                p.discard.append(card)
                return True
        return False

    def cost_paid(self, cards, cost):
        supply = Counter(symbol for card in cards for symbol in ENERGY[card])
        if sum(supply.values()) < len(cost):
            return False
        demand = Counter(cost)
        missing = sum(max(0, n - supply[symbol]) for symbol, n in demand.items() if symbol != "C")
        return missing <= supply["*"]

    def evolution(self, mon, card, candy=False):
        if self.turn <= 2 or mon.entered == self.turn or card not in POKEMON:
            return False
        parent = self.records[card]["evolves_from"]
        if not candy:
            return parent == self.records[mon.card]["name"]
        return card == "496" and mon.card == "462"

    def evolve(self, p, mon, card, from_hand=True):
        if from_hand:
            p.hand.remove(card)
        mon.stack.append(card)
        mon.entered = self.turn
        mon.paralyzed = False
        mon.confused = False
        if card == "1230" and from_hand:
            opponent = self.players[1] if p is self.players[0] else self.players[0]
            if opponent.bench:
                target = min(opponent.bench, key=lambda m: self.records[m.card]["hp"] - m.damage)
                if self.records[target.card]["hp"] - target.damage < self.records[opponent.active.card]["hp"] - opponent.active.damage:
                    self.switch(opponent, target)

    def usefulness(self, p, mon, card):
        old = len([a for a in self.records[mon.card]["attacks"] if self.cost_paid(mon.energy, a["cost"])])
        new = len([a for a in self.records[mon.card]["attacks"] if self.cost_paid(mon.energy + [card], a["cost"])])
        attack_needs = "".join(a["cost"] for a in self.records[mon.card]["attacks"])
        color = ENERGY[card]
        match_color = color in attack_needs or color in {"*", "CC"}
        energy_evolution = mon.card == "856" and color == "P" and card in BASIC_ENERGY
        return ((new - old) * 6 + 3 * (mon is p.active) + 3 * match_color + self.rank(mon.card)
                - 3 * len(mon.energy) - 5 * (mon.card == "462") - 3 * bool(mon.paralyzed)
                + 8 * energy_evolution)

    def attach(self, p, card, mon, manual):
        mon.energy.append(card)
        if manual and card == "251":
            mon.damage += 10
            self.knockouts()
        if manual and mon.card == "856" and card in BASIC_ENERGY:
            evolutions = self.search(p, lambda candidate: candidate == "272" and ENERGY[card] == "P")
            if evolutions:
                self.evolve(p, mon, evolutions[0], from_hand=False)

    def support(self, p, o):
        if self.turn == 1:
            return
        for card in ("1368", "1400", "1372", "1371", "1391", "1382", "1392"):
            if card not in p.hand:
                continue
            hand_size = len(p.hand) - 1
            if card == "1368":
                ready = [m for m in p.bench if self.attack_options(p, o, m)]
                exposed = [m for m in o.bench if self.records[m.card]["hp"] - m.damage <= 100]
                if not ready or not exposed:
                    continue
                self.switch(o, min(exposed, key=lambda m: self.records[m.card]["hp"] - m.damage))
                self.switch(p, max(ready, key=lambda m: self.attack_options(p, o, m)[-1][0]))
            elif card == "1400":
                target = 8 if self.turn <= 2 else 6
                if hand_size >= target or len(p.deck) <= target - hand_size:
                    continue
                self.draw(p, target - hand_size)
            elif card in {"1372", "1371"}:
                n = 6 if card == "1372" else 4
                if hand_size >= n:
                    continue
                p.hand.remove(card)
                for target in ([p, o] if card == "1371" else [p]):
                    target.deck.extend(target.hand)
                    target.hand.clear()
                    self.rng.shuffle(target.deck)
                    self.draw(target, n)
                p.discard.append(card)
                return
            elif card == "1391":
                if hand_size < 2 or hand_size > 5 or len(p.deck) <= 4:
                    continue
                p.hand.remove(card)
                self.discard_hand(p, 2)
                self.draw(p, 4)
                p.discard.append(card)
                return
            elif card == "1382":
                if len(p.deck) <= 3:
                    continue
                self.draw(p, 3)
            else:
                if len(p.deck) < 2 or hand_size > 3:
                    continue
                chosen = self.search(p, lambda c: True, 2)
                p.deck.extend(reversed(chosen))
            p.hand.remove(card)
            p.discard.append(card)
            return

    def discard_hand(self, p, count):
        for card in sorted(p.hand, key=lambda c: (p.hand.count(c) == 1, self.rank(c)))[:count]:
            p.hand.remove(card)
            p.discard.append(card)

    def items(self, p, o):
        for card in p.hand[:]:
            if card not in p.hand:
                continue
            if card == "1334" and len(p.bench) < 5 and any(map(self.basic, p.deck)):
                self.bench(p, o, self.search(p, self.basic)[0], False)
            elif card == "1336" and len(p.hand) >= 3 and any(c in POKEMON for c in p.deck):
                p.hand.remove(card)
                self.discard_hand(p, 2)
                p.hand.extend(self.search(p, POKEMON.__contains__))
                p.discard.append(card)
                continue
            elif card == "1330" and any(c in POKEMON and not self.basic(c) for c in p.deck):
                heads = sum(self.rng.randrange(2) for _ in range(2))
                p.hand.extend(self.search(p, lambda c: c in POKEMON and not self.basic(c), heads))
            elif card == "1340" and "496" in p.hand and (target := next(
                (m for m in p.field() if self.evolution(m, "496", candy=True)), None
            )):
                self.evolve(p, target, "496")
            elif card in {"1317", "1320"}:
                n = 2 if card == "1317" else 5
                chosen = [c for c in p.discard if c in BASIC_ENERGY][:n]
                if len(chosen) != n:
                    continue
                for energy in chosen:
                    p.discard.remove(energy)
                if card == "1317":
                    p.hand.extend(chosen)
                else:
                    p.deck.extend(chosen)
                    self.rng.shuffle(p.deck)
            elif card == "1351" and (target := next((c for c in p.discard if c in POKEMON), None)):
                p.discard.remove(target)
                p.hand.append(target)
            elif card == "222" and self.remove_energy(o, special=True):
                pass
            elif card == "1339" and ((targets := [m for m in o.field() if m.tool][:2])
                                     or self.stadium_owner is o):
                for target in targets:
                    o.discard.append(target.tool)
                    target.tool = None
                if len(targets) < 2 and self.stadium_owner is o:
                    o.discard.append("1405")
                    self.stadium_owner = None
            elif card == "1405" and self.stadium_owner is None:
                self.stadium_owner = p
                p.hand.remove(card)
                continue
            elif card == "1344" and (target := self.preferred_switch(p, o)):
                self.switch(p, target)
            elif card in TOOLS and (target := next(
                (m for m in p.field() if not m.tool and
                 (card == "229" or m.card in {"472", "1245", "147", "272", "1230"} | LELE)),
                None
            )):
                target.tool = card
                p.hand.remove(card)
                continue
            else:
                continue
            p.hand.remove(card)
            p.discard.append(card)

    def develop(self, p, o):
        for card in sorted(p.hand[:], key=self.rank, reverse=True):
            if self.basic(card) and len(p.bench) < 5 and card in p.hand:
                p.hand.remove(card)
                self.bench(p, o, card)
        for mon in p.field():
            evolution = next((c for c in p.hand if self.evolution(mon, c)), None)
            if evolution:
                self.evolve(p, mon, evolution)
        for mon in p.field():
            if mon.ability_turn == self.turn:
                continue
            if mon.card == "496":
                found = [next((c for c in p.deck if c == energy), None) for energy in ("1", "4")]
                for card in filter(None, found):
                    p.deck.remove(card)
                    target = max(p.field(), key=lambda m: self.usefulness(p, m, card))
                    self.attach(p, card, target, False)
                self.rng.shuffle(p.deck)
            elif mon.card == "1245" and p.hand and len(p.deck) > 2:
                self.discard_hand(p, 1)
                self.draw(p, 2)
            elif mon.card == "218" and len(p.hand) < 3 and len(p.deck) > 3 - len(p.hand):
                self.draw(p, 3 - len(p.hand))
            else:
                continue
            mon.ability_turn = self.turn

    def switch(self, p, mon):
        p.active.paralyzed = False
        p.active.confused = False
        p.bench[p.bench.index(mon)] = p.active
        p.active = mon

    def preferred_switch(self, p, o):
        current = self.attack_options(p, o, p.active)
        ready = [(self.attack_options(p, o, m), m) for m in p.bench]
        choices = [(moves[-1][0], mon) for moves, mon in ready if moves]
        if not choices:
            return None
        strength, mon = max(choices, key=lambda choice: choice[0])
        if current and strength < current[-1][0] + (0 if p.active.confused else 25):
            return None
        return mon

    def retreat(self, p, o):
        active = p.active
        if active.paralyzed and active.tool != "229":
            return
        altar = self.stadium_owner is not None and any(ENERGY[e] in {"P", "D", "*"} for e in active.energy)
        cost = max(0, int(self.records[active.card]["retreat_cost"]) - (active.tool == "229") - 2 * altar)
        if not self.cost_paid(active.energy, "C" * cost) or not (mon := self.preferred_switch(p, o)):
            return
        if cost:
            payments = [
                cards for count in range(1, min(cost, len(active.energy)) + 1)
                for cards in combinations(active.energy, count)
                if sum(len(ENERGY[card]) for card in cards) >= cost
            ]
            payment = min(payments, key=lambda cards: (sum(len(ENERGY[card]) for card in cards), len(cards)))
            for energy in payment:
                active.energy.remove(energy)
                p.discard.append(energy)
        self.switch(p, mon)

    def damage(self, p, o, mon, source, index, bonus=False):
        attack = self.records[source]["attacks"][index]
        value = int(attack["damage"].rstrip("+×") or 0)
        if source == "147" and index == 0:
            value = 20 * sum(c in ITEMS for c in o.discard)
        elif source == "218":
            value += 20 * sum(len(ENERGY[e]) for e in o.active.energy)
        elif source == "472" and index == 1 and bonus:
            value += 60
        elif source in LELE and index == 0:
            value = 20 * sum(len(ENERGY[e]) for e in mon.energy + o.active.energy)
        elif source == "1245" and index == 0:
            value = 20 * len(p.field())
        elif source == "272" and index == 1:
            value += 30 * sum(len(ENERGY[e]) for e in o.active.energy)
        elif source == "605" and index == 1:
            value += 70 * any(m.damage for m in p.bench)
        elif source == "855":
            if index == 0:
                value += mon.damage
            elif index == 2:
                value = mon.damage * 3
        elif source == "1230" and index == 1:
            value = 50 * len(o.bench)
        if not value:
            return 0
        defender = self.records[o.active.card]
        element = self.records[mon.card]["energy_type"]
        if mon.tool == "1356" and defender["name"].endswith("GX"):
            value += 30
        if source not in LELE or index != 0:
            if defender["weakness_energy"] == element:
                value *= 2
            if defender["resistance_energy"] == element:
                value -= abs(int(defender["resistance_value"] or 0))
        return max(0, value)

    def attack_options(self, p, o, mon):
        if mon.paralyzed or not o.active:
            return []
        options = []
        for index, attack in enumerate(self.records[mon.card]["attacks"]):
            gx = attack.get("is_gx_attack", False)
            if gx and p.gx or not self.cost_paid(mon.energy, attack["cost"]):
                continue
            if (mon.card, index) == ("1245", 1):
                sources = [(target.card, i) for target in o.field()
                           for i in range(len(self.records[target.card]["attacks"]))
                           if (target.card, i) != ("1245", 1)]
            else:
                sources = [(mon.card, index)]
            for source, move in sources:
                damage = self.damage(p, o, mon, source, move)
                ko_needed = self.records[o.active.card]["hp"] - o.active.damage
                boost = source == "472" and move == 1 and damage < ko_needed <= self.damage(p, o, mon, source, move, True)
                value = self.damage(p, o, mon, source, move, boost)
                score = value + 100 * (value >= ko_needed) - 12 * gx
                if (source, move) == ("193", 1):
                    score = 200 if len(p.prizes) == 1 else 45
                if (source, move) == ("472", 2):
                    score += min(mon.damage, 60)
                if (source, move) == ("272", 2):
                    score = 98 + 75 * (min(self.records[m.card]["hp"] - m.damage for m in o.field()) <= 100)
                if (source, move) == ("605", 2) and len(p.deck) > 12:
                    score = 75 if len(p.hand) <= 2 else 25
                options.append((score, source, move, gx, boost))
        return sorted(options)

    def take_prizes(self, p, count):
        for _ in range(min(count, len(p.prizes))):
            p.hand.append(p.prizes.pop())

    def knockouts(self):
        reasons = [None, None]
        for side, p in enumerate(self.players):
            for mon in p.field():
                if mon.damage < self.records[mon.card]["hp"]:
                    continue
                p.discard.extend(mon.cards())
                if mon is p.active:
                    p.active = None
                else:
                    p.bench.remove(mon)
                self.take_prizes(self.players[1 - side], 2 if self.records[mon.card]["name"].endswith("GX") else 1)
            if p.active is None and p.bench:
                next_mon = max(p.bench, key=lambda m: 5 * len(m.energy) + self.rank(m.card))
                p.bench.remove(next_mon)
                p.active = next_mon
            if not p.active:
                reasons[1 - side] = "no_pokemon"
        for side, p in enumerate(self.players):
            if not p.prizes:
                reasons[side] = "prizes"
        if all(reasons):
            self.finish(None, "simultaneous_win")
        elif any(reasons):
            winner = 0 if reasons[0] else 1
            self.finish(winner, reasons[winner])

    def attack(self, side, p, o):
        mon = p.active
        options = self.attack_options(p, o, mon)
        if self.turn == 1 or not options:
            return
        _, source, index, gx, boost = options[-1]
        if mon.confused and not self.rng.randrange(2):
            mon.damage += 30
            self.knockouts()
            return
        if side == self.candidate and mon.card == self.lead and not self.first_attack:
            self.first_attack = self.turn
        p.gx |= gx
        target = o.active
        target.damage += self.damage(p, o, mon, source, index, boost)
        if (source, index) == ("146", 0) and o.deck:
            o.discard.append(o.deck.pop())
        elif (source, index) == ("147", 1) and self.rng.randrange(2):
            self.remove_energy(o, field_wide=False)
        elif (source, index) == ("495", 0) and self.rng.randrange(2):
            target.paralyzed = True
        elif (source, index) == ("496", 0):
            for _ in range(3):
                if mon.energy:
                    p.discard.append(mon.energy.pop())
        elif (source, index) == ("472", 1) and boost:
            p.discard.extend(mon.energy)
            mon.energy.clear()
        elif (source, index) == ("472", 2):
            mon.damage = 0
        elif (source, index) == ("193", 1):
            self.take_prizes(p, 1)
        elif (source, index) == ("193", 0) and p.bench and mon.damage >= 60:
            p.deck.extend(mon.cards())
            self.rng.shuffle(p.deck)
            p.active = p.bench.pop(0)
        elif source in LELE and index == 1:
            for other in sorted(p.bench, key=lambda m: m.damage, reverse=True)[:2]:
                other.damage = 0
        elif (source, index) == ("272", 0):
            target.confused = True
        elif (source, index) == ("272", 2):
            remaining = 100
            for victim in sorted(o.field(), key=lambda m: self.records[m.card]["hp"] - m.damage):
                applied = min(remaining, self.records[victim.card]["hp"] - victim.damage)
                victim.damage += applied
                remaining -= applied
                if remaining == 0:
                    break
        elif (source, index) == ("605", 0):
            self.remove_energy(o, special=True, field_wide=False)
        elif (source, index) == ("605", 2):
            p.deck.extend(p.hand)
            p.hand.clear()
            self.rng.shuffle(p.deck)
            self.draw(p, 10)
        elif source == "856" and self.rng.randrange(2):
            self.draw(p, 1)
        self.knockouts()

    def audit(self):
        for p in self.players:
            zones = p.deck + p.hand + p.prizes + p.discard
            if self.stadium_owner is p:
                zones.append("1405")
            for mon in p.field():
                zones.extend(mon.cards())
            if Counter(zones) != p.original:
                raise RuntimeError(f"Card conservation failed at turn {self.turn}")

    def play(self):
        self.audit()
        for self.turn in range(1, 301):
            side = (self.turn - 1) % 2
            p, o = self.players[side], self.players[1 - side]
            if not p.deck:
                self.finish(1 - side, "deck_out")
                break
            self.draw(p, 1)
            incapacitated = p.active
            self.develop(p, o)
            self.items(p, o)
            self.develop(p, o)
            self.support(p, o)
            self.items(p, o)
            self.develop(p, o)
            choices = [(self.usefulness(p, mon, card), card, mon) for mon in p.field()
                       for card in p.hand if card in ENERGY]
            if choices:
                _, card, mon = max(choices, key=lambda choice: choice[0])
                p.hand.remove(card)
                self.attach(p, card, mon, True)
            if not self.terminal:
                self.retreat(p, o)
                self.attack(side, p, o)
            incapacitated.paralyzed = False
            self.audit()
            if self.terminal:
                break
        if not self.terminal:
            raise RuntimeError("Match exceeded the 300-turn limit")
        return {"status": "completed", "winner": self.winner, "reason": self.reason, "turns": self.turn,
                "first_lead_attack": self.first_attack, "redraws": [p.mulligans for p in self.players]}


def run(schedule):
    gallery, records = launch_catalog()
    supported = {gallery[card]["uid"]: card for card in SUPPORTED}
    if len(supported) != len(SUPPORTED):
        raise ValueError("Pilot cards must have distinct rule IDs")
    data = {card: records[uid] for uid, card in supported.items()}
    missing = sorted({uid for job in schedule["jobs"] for deck in job["decks"] for uid in deck} - supported.keys())
    if missing:
        raise ValueError(f"Unsupported offline rule IDs: {', '.join(missing)}")
    matches = []
    for job in schedule["jobs"]:
        decks = [{supported[uid]: copies for uid, copies in deck.items()} for deck in job["decks"]]
        for deck in decks:
            validate(deck, gallery, records)
        match = Match(decks, data, job["seed"], job["candidate_side"], supported[job["lead"]])
        matches.append({"id": job["id"], **match.play()})
    return {"schedule_id": schedule["schedule_id"], "engine": "yf-ptcg-offline-pilot-v2",
            "policy": "yf-ptcg-heuristic-pilot-v2", "matches": matches}


def game_champion():
    source = (ROOT / "game/AdventureRoute.gd").read_text()
    match = re.search(r"const CHAMPION_DECK\s*:?=\s*(\{[^}]+\})", source)
    if not match:
        raise ValueError("Could not find the game champion's deck")
    return {"id": "adventure-champion-blue", "cards": json.loads(re.sub(r",\s*}", "}", match[1]))}


def round_robin(decks, seed, seeds):
    ids = {deck["id"] for deck in decks}
    if len(ids) != len(decks) or len(decks) < 2 or seeds < 1:
        raise ValueError("The league requires at least two distinct decks and positive seed count")
    gallery, records = launch_catalog()
    for deck in decks:
        validate(deck["cards"], gallery, records)
    jobs = []
    for a, b in combinations(decks, 2):
        first, second = to_uid(a["cards"], gallery), to_uid(b["cards"], gallery)
        lead = next(uid for uid in first if records[uid]["card_type"] == "Pokemon")
        for match_seed in range(seed, seed + seeds):
            for seat in (0, 1):
                jobs.append({"id": len(jobs), "seed": match_seed, "candidate_side": seat, "lead": lead,
                             "candidate": a["id"], "opponent": b["id"],
                             "decks": [second, first] if seat else [first, second]})
    schedule_id = hashlib.sha256(json.dumps(jobs, sort_keys=True).encode()).hexdigest()
    report = run({"schedule_id": schedule_id, "jobs": jobs})
    summaries = {}
    for job, result in zip(jobs, report["matches"]):
        result.update({key: job[key] for key in ("seed", "candidate", "opponent", "candidate_side")})
        key = (job["candidate"], job["opponent"])
        summary = summaries.setdefault(key, {"a": key[0], "b": key[1], "a_wins": 0, "b_wins": 0, "draws": 0})
        if result["winner"] is None:
            summary["draws"] += 1
        elif result["winner"] == job["candidate_side"]:
            summary["a_wins"] += 1
        else:
            summary["b_wins"] += 1
    report.update(seed=seed, seeds_per_pair=seeds, head_to_head=list(summaries.values()),
                  ladder=ratings(report["matches"], shared_pool=True))
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("schedule", type=Path, nargs="?")
    parser.add_argument("--deck", type=Path, action="append", default=[], help="Deck to enter in a round robin")
    parser.add_argument("--game-champion", action="store_true", help="Enter AdventureRoute's champion")
    parser.add_argument("--seed", type=int, default=4120)
    parser.add_argument("--seeds", type=int, default=64)
    parser.add_argument("--output", required=True, type=Path)
    args = parser.parse_args()
    if args.schedule and (args.deck or args.game_champion):
        parser.error("Choose a schedule file or a round robin")
    if args.schedule:
        results = run(json.loads(args.schedule.read_text()))
    else:
        decks = [json.loads(path.read_text()) for path in args.deck]
        if args.game_champion:
            decks.append(game_champion())
        results = round_robin(decks, args.seed, args.seeds)
    args.output.write_text(json.dumps(results, indent=2) + "\n")
    print(f"NPC_OFFLINE_MATCHES_PASS games={len(results['matches'])} output={args.output}")


if __name__ == "__main__":
    main()
