"""Translate supported Godot card recipes into native battle data and audit the remainder."""

import argparse
import ast
from collections import Counter
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[2]
SYMBOLS = frozenset("GRWLPFDMYNC")
TRAINER_EFFECTS = "res://scripts/effects/trainer_effects/"


def game_catalog():
    launch_a = json.loads((ROOT / "game/data.json").read_text())
    launch_b = json.loads((ROOT / "game/launch-b.json").read_text())
    cards = launch_a["cards"] + [card for card in launch_b["cards"] if card["playable"]]
    return cards, {**launch_a["a_effects"], **launch_b["effects"]}


def ultra_beast_names():
    # LaunchCatalog adds these tags when building the actual Godot battle spec.
    source = (ROOT / "game/LaunchCatalog.gd").read_text()
    match = re.search(r"const ULTRA_BEAST_NAMES\s*:=\s*(\[.*?\])", source, re.S)
    if match is None:
        raise ValueError("LaunchCatalog Ultra Beast names are missing")
    return frozenset(ast.literal_eval(match.group(1)))


def uid(card):
    return card["set_code"] + "_" + card["card_index"]


DAMAGE_SCOPES = {"self": "own_active", "defender": "defender", "both_active": "both_active",
                 "own_bench": "own_bench", "opponent_bench": "opponent_bench", "both_bench": "both_bench",
                 "own_field": "own_field", "opponent_field": "opponent_field", "both_field": "both_field"}
CONDITIONS = {"poisoned", "burned", "asleep", "paralyzed", "confused"}
SIMPLE_DAMAGE_CHECKS = {
    "self_damaged", "self_undamaged", "bench_damaged", "defender_damaged", "defender_evolved",
    "defender_status", "defender_basic", "defender_gx", "defender_lower_hp", "own_hand_empty",
    "second_player_first_turn", "own_hand_larger", "supporter_played", "opponent_gx",
    "stadium", "tool", "opponent_ultra_beast", "entered_active", "fairy_charm", "lost_lightning", "own_attack_damage_knockout",
}


def damage_formula(damage):
    kind = damage["kind"]
    fields = set(damage) - {"kind", "base", "maximum"}
    metric = None
    per_unit = damage.get("per_unit")
    if kind == "opponent_prizes_last_turn" and fields == {"per_unit"}:
        metric = {"kind": "opponent_prizes_last_turn"}
    elif kind == "lost_pokemon" and fields == {"per_unit"}:
        metric = {"kind": "lost_pokemon"}
    elif kind == "self_damage" and fields == {"per_counter"}:
        metric, per_unit = {"kind": "counters", "scope": "own_active"}, damage["per_counter"]
    elif kind == "defender_energy" and fields == {"per_energy"}:
        metric, per_unit = {"kind": "energy", "scope": "defender"}, damage["per_energy"]
    elif kind == "own_basic_energy_cards" and fields == {"per_card", "type"} and damage["type"] in SYMBOLS:
        metric = {"kind": "energy", "scope": "own_active", "types": [damage["type"]], "basic": True, "count_cards": True}
        per_unit = damage["per_card"]
    elif kind == "energy_count" and {"scope", "per_unit"} <= fields <= {"scope", "per_unit", "type", "types", "basic"}:
        types = damage.get("types", [damage["type"]] if "type" in damage else [])
        if damage["scope"] in DAMAGE_SCOPES and set(types) <= SYMBOLS and not {"type", "types"} <= fields:
            metric = {"kind": "energy", "scope": DAMAGE_SCOPES[damage["scope"]],
                      "types": types, "basic": damage.get("basic", False)}
    elif kind == "counters" and fields == {"scope", "per_unit"} and damage["scope"] in DAMAGE_SCOPES:
        metric = {"kind": "counters", "scope": DAMAGE_SCOPES[damage["scope"]]}
    elif kind == "pokemon_count" and {"scope", "per_unit"} <= fields <= {"scope", "per_unit", "type", "name", "name_contains", "evolved", "ultra_beast"}:
        element = damage.get("type")
        if damage["scope"] in DAMAGE_SCOPES and (element is None or element in SYMBOLS):
            metric = {"kind": "pokemon", "scope": DAMAGE_SCOPES[damage["scope"]], "element": element,
                      "names": [damage["name"]] if "name" in damage else [], "evolved": damage.get("evolved", False),
                      "ultra_beast": damage.get("ultra_beast", False),
                      "name_contains": damage.get("name_contains")}
    elif kind == "prizes" and fields == {"per_unit", "side", "taken"} and damage["side"] in {"self", "opponent"}:
        metric = {"kind": "prizes", "opponent": damage["side"] == "opponent", "taken": damage["taken"]}
    elif kind in {"bench_types", "defender_retreat", "defender_statuses"} and fields == {"per_unit"}:
        metric = {"kind": kind}
    elif kind == "energy_types" and {"scope", "per_unit"} <= fields <= {"scope", "per_unit", "max_types"}:
        if damage["scope"] in {"self", "discard"}:
            metric = {"kind": "basic_energy_types", "discard": damage["scope"] == "discard",
                      "max_types": damage.get("max_types")}
    elif kind == "discard" and {"side", "per_unit"} <= fields <= {"side", "per_unit", "card_type", "name"}:
        if damage["side"] in {"self", "opponent"} and ("card_type" not in damage or damage["card_type"] in CARD_KINDS):
            metric = {"kind": "discard_cards", "opponent": damage["side"] == "opponent",
                      "card_type": CARD_KINDS.get(damage.get("card_type")), "name": damage.get("name")}
    elif kind == "hand_trainers" and fields == {"per_unit"}:
        metric = {"kind": "opponent_trainer_hand"}
    elif kind == "attached_tools" and fields == {"scope", "per_unit"} and damage["scope"] in DAMAGE_SCOPES:
        metric = {"kind": "attached_tools", "scope": DAMAGE_SCOPES[damage["scope"]]}
    elif kind == "opponent_hand" and fields == {"filter", "bonus"} and damage["filter"] in {"Energy", "Pokemon"}:
        metric = {"kind": "condition", "check": {"kind": "opponent_hand_" + damage["filter"].lower()}}
        per_unit = damage["bonus"]
    else:
        check = None
        if kind in {"defender_damaged", "defender_evolved"} and fields == {"bonus"}:
            check = {"kind": kind}
        elif kind == "condition":
            name = damage["condition"]
            if name in SIMPLE_DAMAGE_CHECKS and fields == {"condition", "bonus"}:
                check = {"kind": name}
            elif name in {"opponent_prizes_equal", "own_prizes_equal"} and fields == {"condition", "bonus", "count"}:
                check = {"kind": name, "count": damage["count"]}
            elif name in {"defender_type", "opponent_field_has_type"} and fields == {"condition", "bonus", "type"} and damage["type"] in SYMBOLS:
                check = {"kind": name, "element": damage["type"]}
            elif name == "defender_status_named" and fields == {"condition", "bonus", "status"} and damage["status"] in CONDITIONS:
                check = {"kind": name, "status": damage["status"]}
            elif name == "self_counter_threshold" and fields == {"condition", "bonus", "threshold"}:
                check = {"kind": name, "threshold": damage["threshold"]}
            elif name in {"supporter_played", "stadium_name"} and fields == {"condition", "bonus", "name"} and isinstance(damage["name"], str):
                check = {"kind": "named_supporter" if name == "supporter_played" else "stadium_name", "name": damage["name"]}
            elif name == "evolved_this_turn" and fields == {"condition", "bonus", "name"} and isinstance(damage["name"], str):
                check = {"kind": name, "name": damage["name"]}
        if check:
            metric, per_unit = {"kind": "condition", "check": check}, damage["bonus"]
    if metric is None:
        raise ValueError("variable damage formula or coin plan")
    return {"kind": "formula", "base": damage.get("base", 0), "per_unit": per_unit,
            "metric": metric, "maximum": damage.get("maximum")}


def counter_rule(effect):
    if not effect:
        return None
    if (set(effect) == {"script", "class", "args"} and effect["script"] == "res://BEffects.gd"
            and effect["class"] == "ActiveCounters" and len(effect["args"]) == 1
            and type(effect["args"][0]) is int and 0 < effect["args"][0] <= 100):
        return {"count": effect["args"][0], "scope": "active", "distributed": False}
    if set(effect) != {"script", "args"} or effect["script"] != "res://ACounterEffect.gd":
        return None
    args = effect["args"]
    if not 1 <= len(args) <= 3 or type(args[0]) is not int or not -2 <= args[0] <= 100:
        return None
    if any(type(value) is not bool for value in args[1:]):
        return None
    distributed = args[1] if len(args) >= 2 else False
    if distributed and len(args) == 3 and args[2]:
        return None
    if args[0] < 0 and not distributed:
        return None
    return {"count": args[0], "scope": "all" if len(args) == 3 and args[2] else "chosen", "distributed": distributed}


def attack_payment_rule(effect):
    if set(effect) != {"script", "args"}:
        return None
    script, args = effect["script"], effect["args"]
    if script == "res://ACostPower.gd" and 2 <= len(args) <= 3 and type(args[1]) is int and 0 <= args[1] <= 1000:
        source, bonus = args[:2]
        if source == "tools" and len(args) == 2:
            return {"source": "tools", "bonus": bonus, "limit": 60, "can_cancel": True}
        if source == "all_energy" and len(args) == 2:
            return {"source": "self_energy", "bonus": bonus, "limit": 60, "choice": "all_or_none", "can_cancel": True}
        if source == "typed_energy" and len(args) == 3 and args[2] in SYMBOLS:
            return {"source": "self_energy", "bonus": bonus, "limit": 60, "choice": "automatic", "element": args[2]}
    if script == "res://BCostDamage.gd" and len(args) == 5 and args[:4] == ["hand", 0, 1, "Item"] and type(args[4]) is int and 0 < args[4] <= 65535:
        return {"source": "hand", "bonus": 0, "limit": 1, "filter": "item", "target_damage": args[4]}
    if script == "res://BCostDamage.gd" and 2 <= len(args) <= 4:
        source, bonus, limit, criteria = [*args, *[None, None, 60, ""][len(args):]]
        if (source not in {"hand", "reveal", "self_energy", "field_energy", "bench"}
                or type(bonus) is not int or not 0 <= bonus <= 1000
                or type(limit) is not int or not 1 <= limit <= 60 or not isinstance(criteria, str)):
            return None
        result = {"source": source, "bonus": bonus, "limit": limit}
        if source == "reveal" and criteria:
            result["name"] = criteria
        elif criteria in {"", "basic", "Trainer", "Item"}:
            result["filter"] = criteria.lower() or "any"
        else:
            return None
        return result
    return None


def hand_rule(effect):
    if not effect or not set(effect) <= {"script", "args"} or effect.get("script") != "res://AHandEffect.gd":
        return None
    args = effect.get("args", [])
    if len(args) <= 4:
        operation, hidden, count, criteria = [*args, *["reveal", False, 0, ""][len(args):]]
        if operation == "shuffle_option" and (hidden or count != 0 or criteria):
            return None
        if (operation in {"reveal", "deck", "discard", "discard_all", "lost", "prize", "shuffle_option"} and type(hidden) is bool
                and type(count) is int and 0 <= count <= 60 and criteria in {"", "Energy", "Supporter", "Item"}):
            return {"operation": operation, "hidden": hidden, "count": count, "filter": criteria.lower() or None}
    return None


def field_motion_rule(effect):
    if not effect or set(effect) != {"script", "args"} or effect["script"] != "res://AFieldMotion.gd" or not 2 <= len(effect["args"]) <= 5:
        return None
    args = effect["args"]
    scope, destination, count, optional, coin = [*args, *[None, None, 1, False, False][len(args):]]
    scopes = {"self": "own_active", "opponent_active": "opponent_active", "opponent_active_with_bench": "opponent_active_with_bench",
              "opponent_active_status": "opponent_active_status", "opponent_basic": "opponent_basic", "opponent_bench": "opponent_bench",
              "own": "own", "own_damaged": "own_damaged", "own_all": "own_all"}
    if (scope not in scopes or destination not in {"hand", "deck", "discard", "knockout"}
            or type(count) is not int or not 1 <= count <= 6 or type(optional) is not bool or type(coin) is not bool):
        return None
    return {"scope": scopes[scope], "destination": destination, "count": count, "optional": optional, "coin": coin}


def attached_card_rule(effect):
    if not effect or set(effect) != {"script", "args"} or effect["script"] != "res://AAttachedCards.gd":
        return None
    args = effect["args"]
    if not 2 <= len(args) <= 6:
        return None
    scope, card_filter, count, destination, stage, opening_only = [*args, *[None, None, 1, "discard", "", False][len(args):]]
    scopes = {"self": "own", "opponent": "opponent", "both": "both", "opponent_active": "opponent_active", "both_active": "both_active"}
    filters = {"Tool": "tool", "Energy": "energy", "Special Energy": "special_energy", "ToolOrStadium": "tool_or_stadium", "ToolSpecialEnergyOrStadium": "tool_special_energy_or_stadium"}
    if (scope not in scopes or card_filter not in filters or type(count) is not int or not (count == -1 or 1 <= count <= 120)
            or destination not in {"discard", "hand", "lost", "deck", "deck_top"} or stage != "" or type(opening_only) is not bool):
        return None
    return {"filter": "field_cards", "scope": scopes[scope], "card_filter": filters[card_filter], "destination": destination,
            "all": count < 0, "limit": 120 if count < 0 else count, "optional": card_filter == "ToolOrStadium", "opening_only": opening_only}


def energy_transfer_rule(effect):
    if (effect and set(effect) == {"script", "args"}
            and effect["script"] == "res://scripts/effects/pokemon_effects/AttackMoveAttachedEnergyToOwnBench.gd"
            and len(effect["args"]) == 2 and type(effect["args"][0]) is int and 0 < effect["args"][0] <= 60
            and effect["args"][1] in SYMBOLS | {""}):
        return {"source": "self_only", "destination": "bench", "limit": effect["args"][0],
                "element": effect["args"][1] or None, "optional": False, "switch_after": False, "committed": True, "single_target": True}
    if (effect and set(effect) == {"script", "args"} and effect["script"] == "res://BEnergyMove.gd"
            and len(effect["args"]) <= 6):
        args = effect["args"]
        source, destination, element, limit, opponent, switch_after = [*args, *["bench", "self", "", 60, False, False][len(args):]]
        if (source in {"field", "bench"} and destination in {"self", "active"} and element in SYMBOLS | {""}
                and type(limit) is int and 1 <= limit <= 60 and opponent is False and type(switch_after) is bool):
            return {"source": source, "destination": "source" if destination == "self" else "active", "element": element or None,
                    "limit": limit, "optional": limit != 1, "switch_after": switch_after,
                    "switch_on_empty": switch_after, "committed": True}
        return None
    if not effect or set(effect) != {"script", "args"} or effect["script"] != "res://AEnergyMove.gd" or len(effect["args"]) > 6:
        return None
    args = effect["args"]
    source, destination, limit, element, optional, switch_after = [*args, *["field", "field", 1, "", False, False][len(args):]]
    if (source not in {"field", "bench", "self"} or destination not in {"field", "bench", "active", "source"}
            or type(limit) is not int or not (limit == -1 or 1 <= limit <= 60)
            or element not in SYMBOLS | {""} or type(optional) is not bool or type(switch_after) is not bool):
        return None
    return {"source": "self_only" if source == "self" else source, "destination": destination,
            "limit": limit, "element": element or None, "optional": optional, "switch_after": switch_after}


def deck_arrange_rule(effect):
    if (not effect or set(effect) != {"script", "args"} or effect["script"] != "res://ADeckArrange.gd"
            or not 1 <= len(effect["args"]) <= 2):
        return None
    args = effect["args"]
    if type(args[0]) is int and 0 < args[0] <= 60 and (len(args) == 1 or args[1] in {"order", "order_or_shuffle", "hiker"}):
        return {"count": args[0], "mode": args[1] if len(args) == 2 else "order"}
    return None


def healing_rule(effect):
    if not effect or set(effect) != {"script", "args"}:
        return None
    args = effect["args"]
    if effect["script"] == "res://scripts/effects/pokemon_effects/CSV9CSimpleHealOwnPokemon.gd" and args == [30]:
        return {"amount": 30, "active_only": False, "cures": 0, "coin": False, "discard_energy": False, "require_energy": False,
                "element": None, "max_remaining": None, "respect_lock": False}
    if effect["script"] != "res://AHeal.gd" or not 1 <= len(args) <= 6:
        return None
    amount, discard, active, cures, coin, filters = [*args, *[None, False, False, 0, False, {}][len(args):]]
    if (type(amount) is not int or not -1 <= amount <= 65535 or type(discard) is not bool or type(active) is not bool
            or type(cures) is not int or cures not in {-1, 0, 1} or type(coin) is not bool
            or not isinstance(filters, dict) or not set(filters) <= {"any_energy", "energy", "max_remaining"}
            or "any_energy" in filters and type(filters["any_energy"]) is not bool
            or "energy" in filters and filters["energy"] not in SYMBOLS
            or "max_remaining" in filters and (type(filters["max_remaining"]) is not int or not 0 <= filters["max_remaining"] <= 65535)):
        return None
    return {"amount": 65535 if amount == -1 else amount, "discard_energy": discard, "active_only": active, "cures": cures, "coin": coin,
            "require_energy": filters.get("any_energy", False), "element": filters.get("energy"), "max_remaining": filters.get("max_remaining"), "respect_lock": True}


def coin_branch_rule(effect):
    if not effect or set(effect) != {"script", "class", "args"} or effect["script"] != "res://AEffects.gd" or effect["class"] != "CoinOutcomes":
        return None
    args = effect["args"]
    if (not 3 <= len(args) <= 4 or type(args[0]) is not int or not 0 <= args[0] <= 65535
            or args[1] not in CONDITIONS | {""} or args[2] not in CONDITIONS | {""}
            or len(args) == 4 and (type(args[3]) is not int or not 0 <= args[3] <= 65535)):
        return None
    return {"kind": "coin_branch", "bonus": args[0], "heads": args[1] or None, "tails": args[2] or None, "recoil": args[3] if len(args) == 4 else 0}


def attack_rule(attack, recipe, index):
    if not {"damage", "effects", "coin_plan"} <= set(recipe) <= {"damage", "effects", "coin_plan", "allow_sleep", "only_second_player_first_turn", "combined_prize_limit", "requires_bench_types"}:
        raise ValueError("attack restriction or condition")
    if (any(type(recipe[key]) is not bool for key in ("allow_sleep", "only_second_player_first_turn") if key in recipe)
            or "combined_prize_limit" in recipe and (type(recipe["combined_prize_limit"]) is not int or not 0 <= recipe["combined_prize_limit"] <= 12)):
        raise ValueError("attack restriction or condition")
    if "requires_bench_types" in recipe and (not isinstance(recipe["requires_bench_types"], list) or not set(recipe["requires_bench_types"]) <= SYMBOLS):
        raise ValueError("attack restriction or condition")
    damage, coins = recipe["damage"], recipe["coin_plan"]
    kind = damage["kind"]
    payment = attack_payment_rule(recipe["effects"][0]) if len(recipe["effects"]) == 1 else None
    if payment and kind != "fixed":
        raise ValueError("variable cost with a damage formula")
    expected_coins = []
    if kind == "copy" and damage == {"kind": "copy", "base": 0}:
        native_damage = {"kind": "fixed", "amount": 0}
    elif kind == "fixed" and set(damage) == {"kind", "base"}:
        additional = len(recipe["effects"]) == 1 and (coin_branch_rule(recipe["effects"][0]) is not None
            or recipe["effects"][0] == {"script": "res://BRuleActions.gd", "class": "Eruption", "args": []})
        if attack["damage"] and not attack["damage"].isdigit() and payment is None and not additional:
            raise ValueError("printed damage needs an additional rule")
        native_damage = {"kind": "fixed", "amount": damage["base"]}
    elif (kind == "coin_energy" and set(damage) == {"kind", "base", "per_heads", "type"}
          and damage["type"] in SYMBOLS | {"ANY"} and all(type(damage[key]) is int and 0 <= damage[key] <= 65535 for key in ("base", "per_heads"))):
        expected_coins.append({"kind": "energy", "type": damage["type"]})
        native_damage = {"kind": "energy_coins", "base": damage["base"], "per_heads": damage["per_heads"], "element": None if damage["type"] == "ANY" else damage["type"]}
    elif kind == "coin" and set(damage) == {"kind", "base", "count", "per_heads"}:
        expected_coins.append({"kind": "fixed", "count": damage["count"]})
        native_damage = dict(damage)
    elif kind == "coin_until_tails" and set(damage) == {"kind", "base", "per_heads"}:
        expected_coins.append({"kind": "until_tails"})
        native_damage = dict(damage)
    elif (kind == "coin_table" and set(damage) == {"kind", "base", "bonuses"}
          and len(damage["bonuses"]) == 4 and all(type(value) is int and value >= 0 for value in damage["bonuses"])):
        expected_coins.append({"kind": "fixed", "count": 3})
        native_damage = dict(damage)
    else:
        native_damage = damage_formula(damage)
    effects, modifiers = [], {key: recipe[key] for key in ("allow_sleep", "only_second_player_first_turn", "combined_prize_limit", "requires_bench_types") if key in recipe}
    if attack["name"] == "快速充能" or "即使是先攻玩家的最初回合也可以使用" in attack["text"]:
        modifiers["allow_first_turn"] = True
    spread, zone = None, None
    dual_discard = recipe["effects"] == [
        {"script": "res://AEffects.gd", "class": "DiscardEnergy", "args": [1, "", False]},
        {"script": "res://AEffects.gd", "class": "DiscardEnergy", "args": [1, "", True]},
    ]
    for effect in recipe["effects"]:
        if kind == "fixed" and damage["base"] == 0 and len(recipe["effects"]) == 1 and effect in (
                {"script": "res://BSupporterCopy.gd", "args": ["$processor"]},
                {"script": "res://BSupporterCopy.gd", "args": ["$processor", True]}):
            effects.append({"kind": "copy_supporter", "discard_source": len(effect["args"]) == 2})
            continue
        if kind == "copy" and len(recipe["effects"]) == 1 and effect in (
                {"script": "res://ACopyAttack.gd", "args": ["$processor"]},
                {"script": "res://BLastAttack.gd", "args": ["$processor"]}):
            effects.append({"kind": "copy_previous_attack" if effect["script"].endswith("BLastAttack.gd") else "copy_opponent_attacks"})
            continue
        if effect == {"script": "res://BJirachi.gd", "args": []}:
            effects.append({"kind": "doom_dream"})
            continue
        if effect == {"script": "res://scripts/effects/pokemon_effects/AttackChosenDefenderAttackLockNextTurn.gd", "args": []} and len(recipe["effects"]) == 1:
            effects.append({"kind": "choose_defender_attack_lock"})
            continue
        if (effect.get("script") == "res://scripts/effects/pokemon_effects/AttackDelayedExtraPrizeNextOwnTurn.gd"
                and set(effect) == {"script", "args"} and len(effect["args"]) == 1
                and type(effect["args"][0]) is int and 0 < effect["args"][0] <= 6):
            effects.append({"kind": "delayed_extra_prizes", "count": effect["args"][0]})
            continue
        if effect == {"script": "res://BRuleActions.gd", "class": "SwapCounters", "args": []}:
            effects.append({"kind": "swap_active_counters"})
            continue
        if effect == {"script": "res://BEffects.gd", "class": "ActiveDevolve", "args": []}:
            effects.append({"kind": "devolve_defender"})
            continue
        if (set(effect) == {"script", "args"} and effect["script"] == "res://scripts/effects/pokemon_effects/AttackDrawToHandSize.gd"
                and len(effect["args"]) == 1 and type(effect["args"][0]) is int and 0 < effect["args"][0] <= 60
                and len(recipe["effects"]) == 1):
            effects.append({"kind": "draw_to_hand", "count": effect["args"][0]})
            continue
        if (set(effect) == {"script", "class", "args"} and effect["script"] == "res://BEffects.gd"
                and effect["class"] == "DiscardToDrawUp" and len(effect["args"]) == 1
                and type(effect["args"][0]) is int and 0 < effect["args"][0] <= 60 and len(recipe["effects"]) == 1):
            zone = {"supporter": False, "source": "hand", "destination": "discard", "limit": 60,
                    "up_to": True, "draw_to_hand": effect["args"][0], "can_cancel": False}
            continue
        if dual_discard:
            if not effects:
                effects.append({"kind": "discard_both_active_energy"})
            continue
        if kind == "fixed" and damage["base"] == 0 and len(recipe["effects"]) == 1 and (heal := healing_rule(effect)):
            effects.append({"kind": "healing", "rule": heal})
            if heal["coin"]: expected_coins.append({"kind": "fixed", "count": 1})
            continue
        if kind == "fixed" and len(recipe["effects"]) == 1 and (branch := coin_branch_rule(effect)):
            effects.append(branch)
            expected_coins.append({"kind": "fixed", "count": 1})
            continue
        if effect and effect.get("script") == "res://BPrism.gd" and effect.get("args") in (["dark_sleep"], ["infinity"], ["diamond_rain"]):
            effects.append({"kind": {"dark_sleep": "dark_sleep", "infinity": "recycle_basic_energy", "diamond_rain": "heal_own_bench"}[effect["args"][0]], **({"amount": 30} if effect["args"] == ["diamond_rain"] else {})})
            continue
        if effect == {"script": "res://BRuleActions.gd", "class": "Eruption", "args": []}:
            effects.append({"kind": "eruption"})
            continue
        if effect == {"script": "res://BRuleActions.gd", "class": "ExtraTurn", "args": []}:
            effects.append({"kind": "extra_turn"})
            continue
        if effect == {"script": "res://ACounterMove.gd", "args": []} and len(recipe["effects"]) == 1:
            effects.append({"kind": "magic_counters"})
            continue
        if effect == {"script": "res://ADarkDestruction.gd", "args": []} and len(recipe["effects"]) == 1:
            effects.append({"kind": "optional_dual_energy"})
            continue
        if effect == {"script": "res://BHoopa.gd", "args": []} and len(recipe["effects"]) == 1:
            spread = {"scope": "opponent_any", "count": 6, "amount": 30,
                      "ignore_affinity": True, "target_gx": True, "allow_repeat": True}
            continue
        if effect == {"script": "res://BEvolution.gd", "args": ["leafeon"]} and len(recipe["effects"]) == 1:
            zone = {"supporter": False, "source": "deck", "destination": "evolve", "limit": 5,
                    "field": "bench", "filter": {"card_type": ["pokemon"]}, "evolution_targets": "bench_basic"}
            continue
        if len(recipe["effects"]) == 1 and (look := deck_look_rule(effect)):
            zone = look
            continue
        if effect in ({"script": "res://BPrism.gd", "args": ["smokescreen"]}, {"script": "res://BPrism.gd", "args": ["no_prizes"]}):
            effects.append({"kind": "turn", "rule": "smokescreen" if effect["args"][0] == "smokescreen" else "no_prizes", "amount": 0})
            continue
        immediate = {
            "res://scripts/effects/pokemon_effects/AttackDiscardStadium.gd": "discard_stadium",
            "res://scripts/effects/pokemon_effects/AttackDiscardDefenderTool.gd": "discard_defender_tool",
        }
        if set(effect) == {"script", "args"} and effect["script"] in immediate and not effect["args"]:
            effects.append({"kind": immediate[effect["script"]]})
            continue
        if effect == {"script": "res://scripts/effects/pokemon_effects/AttackStadiumDamageAndDiscard.gd", "args": [0, 0]}:
            effects.append({"kind": "discard_stadium"})
            continue
        if (effect.get("script") == "res://BRuleActions.gd" and effect.get("class") == "TransferFieldCounters"
                and effect.get("args") in ([], [40])):
            effects.append({"kind": "transfer_field_counters", "maximum": 40 if effect["args"] else None})
            continue
        if effect == {"script": "res://BRuleActions.gd", "class": "SleepEnergyShuffle", "args": []}:
            effects.append({"kind": "sleep_energy_shuffle"})
            continue
        if effect == {"script": "res://BRuleActions.gd", "class": "ResetPrizes", "args": []}:
            effects.append({"kind": "reset_prizes"})
            continue
        if effect == {"script": "res://APrizeEffect.gd", "args": ["reveal"]}:
            effects.append({"kind": "reveal_prizes"})
            continue
        if effect == {"script": "res://APrizeEffect.gd", "args": ["peek"]} and len(recipe["effects"]) == 1:
            effects.append({"kind": "peek_opponent_prize"})
            continue
        if effect == {"script": "res://APrizeEffect.gd", "args": ["take"]} and len(recipe["effects"]) == 1:
            effects.append({"kind": "take_own_prize"})
            continue
        if effect == {"script": "res://APrizeEffect.gd", "args": ["add_opponent"]}:
            effects.append({"kind": "add_opponent_prizes", "count": 2})
            continue
        if effect == {"script": "res://BRuleActions.gd", "class": "IronRule", "args": []}:
            effects.append({"kind": "turn", "rule": "attack_lock", "amount": 0})
            continue
        if (effect.get("script") == "res://BEffects.gd" and effect.get("class") == "ActiveKnockout"
                and effect.get("args") in (["basic"], ["ultra_beast"], ["four_counters"])):
            effects.append({"kind": "knockout", "condition": effect["args"][0]})
            continue
        if set(effect) == {"script", "args"} and effect["script"] == "res://AUtility.gd":
            args = effect["args"]
            if args == ["optional_stadium", 0] and len(recipe["effects"]) == 1:
                effects.append({"kind": "optional_discard_stadium"})
                continue
            if len(args) == 2 and args[0] == "mill_accelerate" and type(args[1]) is int and 0 < args[1] <= 60:
                effects.append({"kind": "mill_attach_self", "count": args[1]})
                continue
            if args in (["discard_active_attachments", 0], ["return_self_energy", 0], ["transfer_self_counters", 0]):
                effects.append({"kind": {"discard_active_attachments": "discard_active_attachments", "return_self_energy": "return_self_energy", "transfer_self_counters": "transfer_self_counters"}[args[0]]})
                continue
            if len(args) == 2 and args[0] == "shell" and type(args[1]) is int and 0 <= args[1] <= 65535:
                effects.append({"kind": "turn", "rule": "shell", "amount": args[1]})
                continue
        if (set(effect) == {"script", "args"}
                and effect["script"] == "res://scripts/effects/pokemon_effects/AttackExtraPrize.gd"
                and len(effect["args"]) == 1 and type(effect["args"][0]) is int and 0 < effect["args"][0] <= 6):
            effects.append({"kind": "extra_prizes", "count": effect["args"][0]})
            continue
        if effect == {"script": "res://AUtility.gd", "args": ["draw_opponent", 1]}:
            effects.append({"kind": "draw_opponent", "count": 1})
            continue
        if (effect.get("script") == "res://AEffects.gd" and effect.get("class") == "ToxicPoison"
                and len(effect.get("args", [])) == 1 and type(effect["args"][0]) is int and 1 <= effect["args"][0] <= 100):
            effects.append({"kind": "toxic_poison", "counters": effect["args"][0]})
            continue
        if (effect.get("script") == "res://BEffects.gd" and effect.get("class") == "ActiveStatus"
                and 1 <= len(effect.get("args", [])) <= 3 and effect["args"][0] in CONDITIONS
                and all(type(count) is int and -1 <= count <= 60 for count in effect["args"][1:])):
            status, hand, prizes = [*effect["args"], *[None, -1, -1][len(effect["args"]):]]
            effects.append({"kind": "conditional_status", "status": status, "hand_size": None if hand < 0 else hand,
                            "prizes": None if prizes < 0 else prizes})
            continue
        if len(recipe["effects"]) == 1 and (motion := field_motion_rule(effect)):
            effects.append({"kind": "motion", "rule": motion})
            if motion["coin"]:
                expected_coins.append({"kind": "fixed", "count": 1})
            continue
        if len(recipe["effects"]) == 1 and (attached := attached_card_rule(effect)):
            effects.append({"kind": "attachments", "rule": attached})
            continue
        if (effect == {"script": "res://scripts/effects/pokemon_effects/AttackCoinFlipDiscardOpponentActiveEnergy.gd", "args": [-1, "$coin"]}
                and len(recipe["effects"]) == 1):
            effects.append({"kind": "coin_discard_energy"})
            expected_coins.append({"kind": "fixed", "count": 1})
            continue
        if effect == {"script": "res://BRuleActions.gd", "class": "Endure", "args": []}:
            effects.append({"kind": "endure"})
            expected_coins.append({"kind": "fixed", "count": 1})
            continue
        if (set(effect) == {"script", "args"} and effect["script"] == "res://ATurnEffect.gd"
                and 1 <= len(effect["args"]) <= 2 and effect["args"][0] in {"boost", "heal_lock", "outgoing_reduction", "special_energy_lock", "unlimited_attach"}
                and (len(effect["args"]) == 1 or type(effect["args"][1]) is int and 0 <= effect["args"][1] <= 65535)):
            effects.append({"kind": "turn", "rule": effect["args"][0], "amount": effect["args"][1] if len(effect["args"]) == 2 else 0})
            continue
        if effect == {"script": "res://scripts/effects/pokemon_effects/AttackItemLockNextTurn.gd", "args": [False, "$coin"]}:
            effects.append({"kind": "turn", "rule": "item_lock", "amount": 0})
            continue
        if effect == {"script": "res://BRuleActions.gd", "class": "TrainerLock", "args": []}:
            effects.append({"kind": "turn", "rule": "trainer_lock", "amount": 0})
            continue
        if len(recipe["effects"]) == 1 and (arrange := deck_arrange_rule(effect)):
            effects.append({"kind": "arrange", "rule": arrange})
            continue
        if len(recipe["effects"]) == 1 and (transfer := energy_transfer_rule(effect)):
            effects.append({"kind": "transfer", "rule": transfer})
            continue
        if len(recipe["effects"]) == 1 and effect in (
                {"script": "res://scripts/effects/pokemon_effects/AttackSwitchOpponentActive.gd", "args": []},
                {"script": "res://AGust.gd", "args": ["opponent", False]}):
            effects.append({"kind": "gust", "opponent_chooses": effect["script"] != "res://AGust.gd", "can_cancel": effect["script"] == "res://AGust.gd"})
            continue
        if (len(recipe["effects"]) == 1 and set(effect) == {"script", "args"}
                and effect["script"] == "res://AGust.gd" and len(effect["args"]) in {3, 4}
                and effect["args"][:2] == ["opponent", False]
                and type(effect["args"][2]) is int and 0 <= effect["args"][2] <= 65535
                and (len(effect["args"]) == 3 or isinstance(effect["args"][3], list) and set(effect["args"][3]) <= CONDITIONS)):
            effects.append({"kind": "gust", "opponent_chooses": False, "can_cancel": True,
                            "after_damage": effect["args"][2], "after_statuses": effect["args"][3] if len(effect["args"]) == 4 else []})
            continue
        if recipe["effects"] == [{"script": "res://AGust.gd", "args": ["opponent", False]},
                                  {"script": "res://scripts/effects/pokemon_effects/AttackSwitchSelfToBench.gd", "args": []}]:
            effects = [{"kind": "gust", "opponent_chooses": False, "can_cancel": True, "both": True}]
            break
        if len(recipe["effects"]) == 1 and (hand := hand_rule(effect)):
            effects.append({"kind": "hand", "rule": hand})
            continue
        if effect == {"script": "res://scripts/effects/pokemon_effects/AttackSelfSleep.gd", "args": []}:
            effects.append({"kind": "self_sleep"})
            continue
        if effect == {"script": "res://AUtility.gd", "args": ["clear_defender_status"]}:
            effects.append({"kind": "clear_defender_conditions"})
            continue
        if effect == {"script": "res://BRuleActions.gd", "class": "ConditionalMill", "args": []}:
            effects.append({"kind": "mill_self", "count": 10, "even_prizes": True})
            continue
        if effect == {"script": "res://AEffects.gd", "class": "SelfRecoilByCounters", "args": []}:
            effects.append({"kind": "self_recoil_counters"})
            continue
        if (set(effect) == {"script", "args"} and effect["script"] == "res://AUtility.gd" and effect["args"] == ["heal_fairy", 30]):
            effects.append({"kind": "heal_team", "amount": 30, "element": "Y"})
            continue
        if (set(effect) == {"script", "class", "args"} and effect["script"] == "res://BRuleActions.gd"
                and effect["class"] == "TeamHeal" and len(effect["args"]) == 1 and effect["args"][0] in SYMBOLS):
            effects.append({"kind": "heal_team_with_energy", "element": effect["args"][0]})
            continue
        if (set(effect) == {"script", "class", "args"} and effect["script"] == "res://BEffects.gd"
                and effect["class"] == "TeamCountDraw" and len(effect["args"]) <= 1
                and all(isinstance(value, str) for value in effect["args"])):
            effects.append({"kind": "team_draw", "name": effect["args"][0] if effect["args"] else None})
            continue
        if effect == {"script": "res://scripts/effects/pokemon_effects/AttackClearOwnStatus.gd", "args": []}:
            effects.append({"kind": "clear_self_conditions"})
            continue
        if payment:
            continue
        if len(recipe["effects"]) == 1 and (counters := counter_rule(effect)):
            effects.append({"kind": "counters", "rule": counters})
            continue
        if len(recipe["effects"]) == 1 and effect in (
                {"script": "res://AEffects.gd", "class": "OptionalSwitch", "args": []},
                {"script": "res://scripts/effects/pokemon_effects/AttackSwitchSelfToBench.gd", "args": []}):
            effects.append({"kind": "switch_self", "optional": effect["script"] == "res://AEffects.gd"})
            continue
        if (set(effect) == {"script", "args"}
                and effect["script"] == "res://scripts/effects/pokemon_effects/AttackDiscardHandDrawCards.gd"
                and len(effect["args"]) == 1 and type(effect["args"][0]) is int and 0 < effect["args"][0] <= 60):
            effects.append({"kind": "discard_hand_draw", "count": effect["args"][0]})
            continue
        if (set(effect) == {"script", "args"}
                and effect["script"] == "res://scripts/effects/pokemon_effects/AttackSearchBasicPokemonToBench.gd"
                and len(recipe["effects"]) == 1 and len(effect["args"]) == 1
                and type(effect["args"][0]) is int and 0 < effect["args"][0] <= 5):
            zone = {"supporter": False, "source": "deck", "destination": "bench", "limit": effect["args"][0],
                    "filter": {"card_type": ["pokemon"], "basic": True}}
            continue
        if (effect == {"script": "res://AFieldMotion.gd", "args": ["opponent_active", "discard"]}
                and len(recipe["effects"]) == 1):
            effects.append({"kind": "discard_defender"})
            continue
        if effect in ({"script": "res://AEvolveFromDeck.gd", "args": ["self"]},
                      {"script": "res://AEvolveFromDeck.gd", "args": ["field"]}) and len(recipe["effects"]) == 1:
            zone = {"supporter": False, "source": "deck", "destination": "evolve", "limit": 1,
                    "field": "active" if effect["args"] == ["self"] else "all",
                    "filter": {"card_type": ["pokemon"], **({"evolves_from_field": True} if effect["args"] == ["field"] else {})}}
            continue
        if (set(effect) == {"script", "args"}
                and effect["script"] == "res://scripts/effects/pokemon_effects/AttackCoinFlipOrFail.gd"
                and len(recipe["effects"]) == 1 and kind == "fixed"
                and effect["args"] == [damage["base"], "no_damage", "$coin"]):
            modifiers["fail_damage_on_tails"] = True
            expected_coins.append({"kind": "fixed", "count": 1})
            continue
        if effect == {"script": "res://BCallRetreat.gd", "args": []} and len(recipe["effects"]) == 1:
            zone = zone_rule("Item", {"script": "res://AZoneEffect.gd", "args": [
                "deck", "bench", 3, {"card_type": ["Pokemon"], "basic": True}, "field"]})
            zone["optional_switch"] = True
            continue
        if (effect.get("script") == "res://AZoneEffect.gd" and len(recipe["effects"]) == 1
                and (translated := zone_rule("Item", effect, attack=True))):
            zone = translated
            continue
        if (set(effect) == {"script", "args"} and effect["script"] == "res://AUtility.gd"
                and len(effect["args"]) == 2 and effect["args"][0] == "coin_draw"
                and type(effect["args"][1]) is int and effect["args"][1] > 0):
            effects.append({"kind": "coin_draw", "count": effect["args"][1]})
            expected_coins.append({"kind": "fixed", "count": 1})
            continue
        if set(effect) == {"script", "class", "args"} and effect["script"] == "res://AEffects.gd":
            class_name, args = effect["class"], effect["args"]
            if class_name == "TargetDamage" and 2 <= len(args) <= 4:
                scopes = {"opponent_any": "opponent_any", "opponent_bench": "opponent_bench", "own_bench": "own_bench",
                          "opponent_field_all": "opponent_field_all", "opponent_all": "opponent_bench_all",
                          "own_all": "own_bench_all", "both_field_all": "both_field_all"}
                scope, amount = args[:2]
                count = args[2] if len(args) > 2 else 1
                overrides = args[3] if len(args) > 3 else {}
                simple_spread = all(e == effect or e == {"script": "res://AEffects.gd", "class": "IgnoreDefense", "args": [True, True, False]} or (e.get("script") == "res://AEffects.gd" and e.get("class") == "DiscardEnergy" and e.get("args") in ([2, "W"], [-1, "L"])) for e in recipe["effects"])
                if (not simple_spread or scope not in scopes or type(count) is not int or not 1 <= count <= 6 or type(amount) is not int
                        or amount < 0 or not isinstance(overrides, dict)):
                    raise ValueError("attack target or spread rule")
                if overrides.get("kind") == "fixed":
                    amount = overrides.get("base", amount)
                    overrides = {k: v for k, v in overrides.items() if k not in {"kind", "base"}}
                energy_formula = None
                if overrides.get("kind") == "energy_count":
                    if (set(overrides) - {"kind", "scope", "base", "per_unit", "type", "maximum"} or overrides.get("scope") != "self"
                            or any(type(overrides.get(key)) is not int or not 0 <= overrides[key] <= 65535 for key in ("base", "per_unit"))
                            or "type" in overrides and overrides["type"] not in SYMBOLS
                            or "maximum" in overrides and (type(overrides["maximum"]) is not int or not 0 <= overrides["maximum"] <= 65535)):
                        raise ValueError("spread-specific damage formula or target filter")
                    energy_formula = {"base": overrides["base"], "per_unit": overrides["per_unit"], "element": overrides.get("type"), "maximum": overrides.get("maximum")}
                    overrides = {}
                if (not set(overrides) <= {"ignore_weakness_resistance", "ignore_defender_effects", "target_with_energy", "target_mechanics", "target_damaged"}
                        or ("target_mechanics" in overrides and (overrides["target_mechanics"] != ["GX", "EX"] or scope not in {"opponent_field_all", "both_field_all"}))
                        or ("target_damaged" in overrides and type(overrides["target_damaged"]) is not bool)
                        or ("target_with_energy" in overrides and
                            (type(overrides["target_with_energy"]) is not bool or scope != "opponent_field_all"))):
                    raise ValueError("spread-specific damage formula or target filter")
                spread = {"scope": scopes[scope], "amount": amount, "count": count,
                          "after_payment": any(e.get("class") == "DiscardEnergy" for e in recipe["effects"]),
                          "ignore_affinity": overrides.get("ignore_weakness_resistance", False),
                          "ignore_effects": overrides.get("ignore_defender_effects", False),
                          "target_with_energy": overrides.get("target_with_energy", False),
                          "target_gx": "target_mechanics" in overrides,
                          "target_damaged": overrides.get("target_damaged", False),
                          "energy_formula": energy_formula}
                continue
            if class_name == "AttackCondition" and len(args) == 1 and args[0] in {"defender_damaged", "stadium", "asleep", "not_evolved_this_turn", "five_grass_bench"}:
                if "damage_condition" in modifiers:
                    raise ValueError("multiple attack damage conditions")
                modifiers["damage_condition"] = args[0]
                continue
            if class_name == "ShuffleHand" and len(args) == 2 and type(args[0]) is int and 0 <= args[0] <= 60 and args[1] in {"self", "opponent"}:
                effects.append({"kind": "shuffle_hand", "count": args[0], "opponent": args[1] == "opponent"})
                continue
            if class_name == "AttackHeal" and args == ["drain", 0]:
                effects.append({"kind": "drain_self"})
                continue
            if class_name == "AttackHeal" and len(args) == 2 and args[0] == "all" and type(args[1]) is int and -1 <= args[1] <= 1000:
                effects.append({"kind": "heal_team", "amount": 65535 if args[1] == -1 else args[1], "element": None})
                continue
            if class_name == "CoinOutcomes" and len(args) == 3 and args[0] == 0 and args[1] in CONDITIONS and args[2] in CONDITIONS and kind == "fixed":
                effects.append({"kind": "coin_status", "heads": args[1], "tails": args[2]})
                expected_coins.append({"kind": "fixed", "count": 1})
                continue
            if (class_name == "CoinOutcomes" and len(args) == 4 and args[:3] == [0, "", ""]
                    and type(args[3]) is int and args[3] > 0 and kind == "fixed"
                    and not any(e["kind"] == "recoil_on_tails" for e in effects)):
                effects.append({"kind": "recoil_on_tails", "amount": args[3]})
                expected_coins.append({"kind": "fixed", "count": 1})
                continue
            if class_name == "AttackHeal" and len(args) == 2 and args[0] == "self" and type(args[1]) is int and -1 <= args[1] <= 1000:
                effects.append({"kind": "heal_self", "amount": 65535 if args[1] == -1 else args[1]})
                continue
            if class_name == "AttackHeal" and args == ["bench_select", -1, 2] and len(recipe["effects"]) == 1:
                effects.append({"kind": "heal_bench", "count": 2})
                continue
            if class_name == "DiscardEnergy" and len(args) <= 4:
                units, energy, opponent, basic = [*args, *[1, "", False, False][len(args):]]
                if (type(units) is not int or units not in {-1, 1, 2, 3, 4}
                        or energy not in SYMBOLS | {"", "SPECIAL"}
                        or type(opponent) is not bool or type(basic) is not bool
                        or (basic and energy == "SPECIAL")
                        or any(e["kind"] == "discard_energy" for e in effects)):
                    raise ValueError("attack energy discard rule")
                effects.append({"kind": "discard_energy", "rule": {
                    "units": units, "opponent": opponent, "element": energy if energy in SYMBOLS else None,
                    "class": "basic" if basic else "special" if energy == "SPECIAL" else "any"}})
                continue
            if (class_name == "Protection" and len(args) <= 4 and all(type(x) is bool for x in args[:3])
                    and (len(args) < 4 or args[3] in {"", "gx", "dragon", "ability"})):
                coin, block_effects, basic = [*args[:3], *[False, True, False][len(args[:3]):]]
                effects.append({"kind": "protect", "coin": coin, "prevent_effects": block_effects, "basic_only": basic,
                                **({"attacker_filter": args[3]} if len(args) == 4 and args[3] else {})})
                if coin:
                    expected_coins.append({"kind": "fixed", "count": 1})
                continue
        if (set(effect) == {"script", "class", "args"} and effect["script"] == "res://AEffects.gd"
                and effect["class"] == "IgnoreDefense" and len(effect["args"]) == 3
                and all(type(arg) is bool for arg in effect["args"])):
            for key, value in zip(("ignore_weakness", "ignore_resistance", "ignore_defender_effects"), effect["args"], strict=True):
                modifiers[key] = value or modifiers.get(key, False)
            continue
        if (set(effect) == {"script", "args"}
                and effect["script"] == "res://scripts/effects/pokemon_effects/EffectApplyStatus.gd"):
            args = effect["args"]
            if (not 1 <= len(args) <= 3 or args[0] not in CONDITIONS
                    or (len(args) >= 2 and type(args[1]) is not bool)
                    or (len(args) == 3 and args[2] not in {-1, index})):
                raise ValueError("special condition arguments")
            coin = args[1] if len(args) >= 2 else False
            effects.append({"kind": "condition", "status": args[0], "coin": coin})
            if coin:
                expected_coins.append({"kind": "fixed", "count": 1})
            continue
        if set(effect) <= {"script", "args"}:
            script, args = effect.get("script"), effect.get("args", [])
            if script in {"res://scripts/effects/pokemon_effects/AttackIgnoreDefenderEffects.gd",
                          "res://scripts/effects/pokemon_effects/AttackIgnoreResistance.gd",
                          "res://scripts/effects/pokemon_effects/AttackSelfLockNextTurn.gd",
                          "res://scripts/effects/pokemon_effects/AttackSelfAllAttacksLockNextTurn.gd",
                          "res://scripts/effects/pokemon_effects/AttackDefenderRetreatLockNextTurn.gd"} and (
                    not args or len(args) == 1 and args[0] in {-1, index}):
                if script.endswith("AttackSelfLockNextTurn.gd"):
                    effects.append({"kind": "lock_next_turn"})
                elif script.endswith("AttackSelfAllAttacksLockNextTurn.gd"):
                    effects.append({"kind": "lock_all_next_turn"})
                elif script.endswith("AttackDefenderRetreatLockNextTurn.gd"):
                    effects.append({"kind": "lock_defender_retreat"})
                elif script.endswith("AttackIgnoreResistance.gd"):
                    modifiers["ignore_resistance"] = True
                else:
                    modifiers["ignore_defender_effects"] = True
                continue
        names = {
            "res://scripts/effects/pokemon_effects/AttackDrawCards.gd": ("draw", "count", 1),
            "res://scripts/effects/pokemon_effects/CSV9CSimpleHealSelfAfterAttack.gd": ("heal_self", "amount", 30),
            "res://scripts/effects/pokemon_effects/EffectSelfDamage.gd": ("recoil", "amount", 30),
            "res://scripts/effects/pokemon_effects/AttackReduceDamageNextTurn.gd": ("reduce_damage", "amount", 80),
            "res://scripts/effects/pokemon_effects/AttackMillOpponentDeck.gd": ("mill_opponent", "count", 1),
            "res://scripts/effects/pokemon_effects/AttackMillSelfDeck.gd": ("mill_self", "count", 2),
        }
        if (not set(effect) <= {"script", "args"} or effect.get("script") not in names):
            raise ValueError("attack effect")
        effect_kind, key, default = names[effect["script"]]
        args = effect.get("args", [])
        if (len(args) > 2 or (args and (type(args[0]) is not int or args[0] < 0))
                or (len(args) == 2 and args[1] not in {-1, index})):
            raise ValueError("attack effect arguments")
        effects.append({"kind": effect_kind, key: args[0] if args else default, **({"even_prizes": False} if effect_kind == "mill_self" else {})})
    if coins != expected_coins:
        raise ValueError("unmatched coin plan")
    cost = "" if attack["cost"] == "0" else attack["cost"]
    if not set(cost) <= SYMBOLS:
        raise ValueError("attack cost symbols")
    if spread and modifiers.get("ignore_weakness") and modifiers.get("ignore_resistance"):
        spread["ignore_affinity"] = True
    coin_plan = [{"kind": group["kind"], **({"count": group["count"]} if group["kind"] == "fixed" else {}),
                  **({"element": None if group["type"] == "ANY" else group["type"]} if group["kind"] == "energy" else {})}
                 for group in coins]
    return {"name": attack["name"], "cost": list(cost), "damage": native_damage, "effects": effects,
            **({"coin_plan": coin_plan} if coin_plan else {}),
            "target": "active", "gx": bool(attack["is_gx_attack"]), **modifiers,
            "no_printed_damage": not attack["damage"] and kind in {"fixed", "copy"}, "spread": spread,
            **({"zone": zone} if zone else {}), **({"payment_bonus": payment} if payment else {})}


def trainer_rule(kind, effect):
    if not effect:
        return None
    script, args = effect.get("script"), effect.get("args", [])
    if kind in {"Item", "Supporter"} and (heal := healing_rule(effect)) and (heal["coin"] or heal["cures"] != 0):
        return {"kind": "healing", "supporter": kind == "Supporter", "rule": heal}
    if kind == "Supporter" and effect == {"script": "res://BTrainer.gd", "args": ["morty"]}:
        return {"kind": "hand", "supporter": True, "rule": {"operation": "deck", "hidden": False, "count": 2, "filter": None, "knockout_type": "P"}}
    if kind in {"Item", "Supporter"} and (motion := field_motion_rule(effect)):
        return {"kind": "motion", "rule": motion, "supporter": kind == "Supporter"}
    if (kind in {"Item", "Supporter"} and set(effect) == {"discard_cost", "effect"} and effect["discard_cost"] == 2
            and (attached := attached_card_rule(effect["effect"]))):
        attached.update({"supporter": kind == "Supporter", "hand_cost": 2})
        return {"kind": "discard_attachments", "rule": attached}
    if kind in {"Item", "Supporter"} and (attached := attached_card_rule(effect)):
        attached["supporter"] = kind == "Supporter"
        return {"kind": "discard_attachments", "rule": attached}
    if kind in {"Item", "Supporter"} and (arrange := deck_arrange_rule(effect)):
        return {"kind": "arrange", "rule": arrange, "supporter": kind == "Supporter"}
    if kind in {"Item", "Supporter"} and (hand := hand_rule(effect)):
        return {"kind": "hand", "rule": hand, "supporter": kind == "Supporter"}
    if script == "res://AGust.gd" and ((kind == "Item" and args in (["both", True], ["opponent", True]))
                                       or (kind == "Supporter" and args == ["both", False])):
        return {"kind": "field_switch", "rule": {"both": args[0] == "both",
                "opponent_chooses": args[1], "supporter": kind == "Supporter"}}
    if kind == "Item":
        if effect == {"script": "res://ACounterMove.gd", "args": ["trainer"]}:
            return {"kind": "move_counters"}
        if effect == {"script": "res://BEnergyMove.gd", "args": ["field", "other", "special", 1, True]}:
            return {"kind": "transfer", "rule": {"source": "field", "destination": "field", "limit": 1,
                    "element": None, "optional": False, "switch_after": False, "committed": True,
                    "opponent": True, "special_only": True}}
        if effect == {"script": "res://BExchange.gd", "args": ["brush"]}:
            return {"kind": "rainbow_brush"}
        if effect == {"script": "res://APrizeEffect.gd", "args": ["reset"]}:
            return {"kind": "rotom_dex"}
        if effect == {"script": TRAINER_EFFECTS + "EffectEnergySwitch.gd", "args": []}:
            return {"kind": "energy_switch"}
        if effect == {"script": "res://AEnergyMove.gd", "args": ["bench", "active", 1]}:
            return {"kind": "multi_switch"}
        if effect == {"script": "res://BEffects.gd", "class": "WaterSwitch", "args": []}:
            return {"kind": "field_switch", "rule": {"both": False, "opponent_chooses": False,
                    "supporter": False, "own_only": True, "active_type": "W", "heal_old_active": 30}}
        if effect == {"script": TRAINER_EFFECTS + "EffectCounterCatcher.gd", "args": []}:
            return {"kind": "field_switch", "rule": {"both": False, "opponent_chooses": False,
                    "supporter": False, "prize_deficit": True}}
        if effect == {"script": TRAINER_EFFECTS + "EffectPokemonCatcher.gd", "args": ["$coin"]}:
            return {"kind": "field_switch", "rule": {"both": False, "opponent_chooses": False,
                    "supporter": False, "coin": True}}
        if effect == {"script": TRAINER_EFFECTS + "EffectCrushingHammer.gd", "args": ["$coin"]}:
            return {"kind": "discard_attachments", "rule": {"filter": "opponent_energy", "limit": 1,
                    "optional": False, "coin": True}}
        if effect == {"script": "res://BBeastBall.gd", "args": []}:
            return {"kind": "beast_ball"}
        if effect == {"script": "res://AAttachedCards.gd", "args": ["both", "ToolOrStadium", 2]}:
            return {"kind": "discard_attachments", "rule": {"filter": "tool_or_stadium", "limit": 2, "optional": True}}
        if effect == {"script": TRAINER_EFFECTS + "EffectEnhancedHammer.gd", "args": []}:
            return {"kind": "discard_attachments", "rule": {"filter": "opponent_special_energy", "limit": 1, "optional": False}}
        if effect == {"discard_cost": 1, "discard_filter": {"card_type": ["Pokemon"], "type": "D"},
                      "effect": {"script": "res://AAttachedCards.gd", "args": ["opponent", "ToolSpecialEnergyOrStadium"]}}:
            return {"kind": "discard_attachments", "rule": {"filter": "opponent_tool_energy_or_stadium", "limit": 1,
                    "optional": False, "cost_dark_pokemon": True}}
        if effect == {"script": "res://BTrainer.gd", "args": ["energy_recycle"]}:
            return {"kind": "energy_recycle"}
        if effect == {"script": "res://ARescueStretcher.gd", "args": []}:
            return {"kind": "rescue_stretcher"}
        if effect == {"script": "res://BPairedItem.gd", "args": [True]}:
            return {"kind": "mixed_herb"}
        if effect == {"script": "res://BPairedItem.gd", "args": []}:
            return {"kind": "custom_catcher"}
        if script == TRAINER_EFFECTS + "EffectRecoverBasicEnergy.gd" and args in ([1], [2], [1, 0], [2, 0]):
            return {"kind": "recover_discard", "filter": "basic_energy", "count": args[0],
                    "shuffle": False, "optional": True}
        if script == "res://AZoneEffect.gd" and args == ["discard", "deck", 2, {"card_type": ["Supporter"]}, "field"]:
            return {"kind": "recover_discard", "filter": "supporter", "count": 2,
                    "shuffle": True, "optional": False}
        if script == TRAINER_EFFECTS + "EffectNestBall.gd" and not args:
            return {"kind": "search_basic_to_bench"}
        if script == "res://AEffects.gd" and effect.get("class") == "Potion" and not args:
            return {"kind": "heal", "amount": 30, "discard_energy": False}
        if script == "res://BMoomooMilk.gd" and not args:
            return {"kind": "heal", "amount": 0, "discard_energy": False, "coin_heal": [2, 30]}
        if script == "res://AHeal.gd" and args == [-1, True]:
            return {"kind": "heal", "amount": 65535, "discard_energy": True}
        if script == "res://AHeal.gd" and args == [120, False, False, 0, False, {"max_remaining": 30}]:
            return {"kind": "heal", "amount": 120, "discard_energy": False, "max_remaining": 30}
    elif kind == "Supporter" and effect == {"script": "res://AEffects.gd", "class": "Lillie", "args": []}:
        return {"kind": "lillie"}
    elif kind == "Supporter" and script == "res://AHeal.gd" and args == [80, False, False, 0, False, {"energy": "G"}]:
        return {"kind": "heal", "amount": 80, "discard_energy": False, "supporter": True, "energy": "G"}
    elif kind == "Supporter" and script == "res://ATrainer.gd" and len(args) == 1 and args[0] in {"hala", "ilima", "kukui", "breeder", "lana"}:
        return {"kind": args[0]}
    elif (kind == "Supporter" and script == "res://BEffects.gd" and effect.get("class") == "ConditionalDraw"
          and len(args) == 1 and args[0] in {"blaine", "oak", "whitney", "copycat", "lookers_bottom"}):
        return {"kind": "conditional_draw", "rule": args[0]}
    elif kind == "Supporter" and effect == {"script": "res://BTrainer.gd", "args": ["tate_liza"]}:
        return {"kind": "tate_liza"}
    elif kind == "Supporter" and effect == {"script": "res://BTrainer.gd", "args": ["tv"]}:
        return {"kind": "tv_reporter"}
    elif kind == "Supporter" and effect == {"script": "res://BTrainer.gd", "args": ["mars"]}:
        return {"kind": "mars"}
    elif kind == "Supporter" and effect == {"script": "res://BTrainer.gd", "args": ["ingo_emmet"]}:
        return {"kind": "ingo_emmet"}
    elif kind == "Supporter" and effect == {"script": "res://BTrainer.gd", "args": ["kahili"]}:
        return {"kind": "kahili"}
    elif kind == "Supporter" and effect == {"script": "res://BTrainer.gd", "args": ["bonnie"]}:
        return {"kind": "bonnie"}
    elif kind == "Supporter" and effect == {"script": "res://BExchange.gd", "args": ["nanu"]}:
        return {"kind": "nanu"}
    elif kind == "Supporter" and effect == {"script": "res://BFieldEffects.gd", "args": ["lusamine"]}:
        return {"kind": "lusamine"}
    elif kind == "Supporter" and effect == {"script": "res://APrizeEffect.gd", "args": ["gladion"]}:
        return {"kind": "gladion"}
    elif kind == "Supporter" and effect == {"script": "res://BFieldEffects.gd", "args": ["cyrus"]}:
        return {"kind": "cyrus"}
    elif kind == "Supporter" and set(effect) <= {"script", "args"}:
        if script == TRAINER_EFFECTS + "EffectDrawCards.gd" and len(args) == 2 and args[1] is True:
            if type(args[0]) is int and args[0] > 0:
                return {"kind": "discard_draw", "count": args[0]}
        if script == TRAINER_EFFECTS + "EffectShuffleDrawCards.gd" and len(args) <= 3:
            count, by_prizes, both = [*args, *[-1, False, False][len(args):]]
            if type(count) is int and count >= -1 and type(by_prizes) is bool and type(both) is bool:
                return {"kind": "shuffle_draw", "count": count if count >= 0 else None,
                        "by_prizes": by_prizes, "both": both}
    return None


CARD_KINDS = {
    "Pokemon": "pokemon", "Basic Energy": "basic_energy", "Special Energy": "special_energy",
    "Item": "item", "Supporter": "supporter", "Tool": "tool", "Stadium": "stadium",
}
ZONE_FILTERS = {"basic", "basic_if_pokemon", "evolved", "type", "types", "name",
                "names", "name_contains", "mechanic", "max_hp", "opponent_field_type", "ultra_beast"}


def deck_look_rule(effect, *, supporter=False):
    if not effect or set(effect) != {"script", "args"} or effect["script"] != "res://BDeckLook.gd" or not 2 <= len(effect["args"]) <= 8:
        return None
    look, limit, filters, dest, rest, field, bottom, sleep = [*effect["args"], *[None, None, {}, "hand", "shuffle", "field", False, False][len(effect["args"]):]]
    if (type(look) is not int or not 1 <= look <= 60 or type(limit) is not int or not 1 <= limit <= 60
            or type(bottom) is not bool or sleep is not False or rest not in {"shuffle", "stay", "discard", "order_top", "order_bottom"}
            or type(filters.get("opponent_deck", False)) is not bool):
        return None
    opponent = filters.get("opponent_deck", False)
    if opponent and dest != "discard":
        return None
    filters = {key: value for key, value in filters.items() if key != "opponent_deck"}
    rule = zone_rule("Supporter" if supporter else "Item", {"script": "res://AZoneEffect.gd", "args": ["deck", dest, limit, filters, field]}, attack=True)
    if rule is None:
        return None
    rule.update({"look_top": look, "look_bottom": bottom, "opponent": opponent,
                 "order_top": rest == "order_top", "order_bottom": rest == "order_bottom", "discard_rest": rest == "discard", "stay_rest": rest == "stay"})
    return rule


def zone_rule(kind, effect, *, attack=False):
    if (kind not in {"Item", "Supporter"} or not effect
            or set(effect) != {"script", "args"} or effect["script"] != "res://AZoneEffect.gd"):
        return None
    args = effect["args"]
    if not 3 <= len(args) <= 5:
        return None
    source, destination, limit = args[:3]
    filters = args[3] if len(args) > 3 else {}
    field = args[4] if len(args) > 4 else "field"
    if (source not in ({"deck", "discard", "hand"} if attack else {"deck", "discard"})
            or destination not in {"hand", "bench", "deck", "deck_top", "deck_bottom", "discard", "attach", "lost"}
            or type(limit) is not int or not 0 < limit <= 60
            or field not in ({"field", "bench", "active", "one_field", "one_bench", "self"} if attack else {"field", "bench", "active", "one_field", "one_bench"})
            or (field == "self" and destination != "attach")
            or not set(filters) <= ZONE_FILTERS | {"card_type", "target_type", "target_ultra_beast", "target_attack", "one_per_target", "opponent_prizes", "private", "required", "up_to", "end_turn", "second_player_first_turn_max", "one_each", "one_each_type", "own_field_name", "limit_to_opponent_bench"}):
        return None
    if ("target_attack" in filters and (destination != "attach" or not isinstance(filters["target_attack"], str) or not filters["target_attack"])
            or "one_per_target" in filters and (destination != "attach" or type(filters["one_per_target"]) is not bool)):
        return None
    if "private" in filters and (type(filters["private"]) is not bool or source != "deck" or destination not in {"hand", "deck_top"}):
        return None
    if any(type(filters[key]) is not bool for key in ("ultra_beast", "target_ultra_beast") if key in filters):
        return None
    if "opponent_prizes" in filters and (not isinstance(filters["opponent_prizes"], list)
            or not filters["opponent_prizes"]
            or any(type(count) is not int or not 0 <= count <= 6 for count in filters["opponent_prizes"])):
        return None
    chosen = {key: value for key, value in filters.items() if key in ZONE_FILTERS}
    if not set(filters.get("card_type", [])) <= CARD_KINDS.keys():
        return None
    if any(not set(filters.get(key, [])) <= allowed for key, allowed in (
        ("types", SYMBOLS), ("mechanic", {"GX", "EX", ""}),
    )):
        return None
    if any(filters[key] not in SYMBOLS for key in ("type", "target_type") if key in filters):
        return None
    if "mechanic" in chosen:
        chosen["mechanic"] = [value or "Regular" for value in chosen["mechanic"]]
    chosen["card_type"] = [CARD_KINDS[key] for key in filters.get("card_type", [])]
    if destination == "attach" and set(chosen["card_type"]) - {"basic_energy", "special_energy"}:
        return None
    if destination == "attach" and not chosen["card_type"]:
        return None
    return {
        "supporter": kind == "Supporter", "source": source, "destination": destination,
        "limit": limit, "filter": chosen, "field": "all" if field == "field" else "source" if field == "self" else field,
        **{key: value for key, value in filters.items()
           if key in {"target_type", "target_ultra_beast", "target_attack", "one_per_target", "opponent_prizes", "required", "up_to", "end_turn", "second_player_first_turn_max", "one_each", "one_each_type", "own_field_name", "limit_to_opponent_bench"}},
    }


def passive_rule(effect):
    if effect == {"script": "res://BPrism.gd", "args": ["origin"]}: return {"kind": "effect_shield"}
    if effect == {"script": "res://BPrism.gd", "args": ["princess"]}: return {"kind": "princess"}

    if effect and set(effect) == {"script", "args"}:
        args = effect["args"]
        if (effect["script"] == "res://scripts/effects/pokemon_effects/AbilityTypeTeamDamageBoost.gd"
                and len(args) == 2 and type(args[0]) is int and 0 <= args[0] <= 65535
                and isinstance(args[1], list) and len(args[1]) == 2 and set(args[1]) <= SYMBOLS):
            return {"kind": "multi_type_bonus", "amount": args[0], "elements": args[1]}
        if (effect["script"] == "res://scripts/effects/pokemon_effects/AbilityDamageModifier.gd"
                and len(args) == 3 and type(args[0]) is int and -65535 <= args[0] <= 0
                and args[1:] == ["defense", True]):
            return {"kind": "damage_reduction", "amount": -args[0], "requires_basic": False}
    if not effect or set(effect) != {"script", "class", "args"}:
        return None
    script, name, args = effect["script"], effect["class"], effect["args"]
    if effect == {"script": "res://AEffects.gd", "class": "FlowerVeil", "args": []}:
        return {"kind": "status_shield", "element": "Y"}
    if effect == {"script": "res://AEffects.gd", "class": "Roadblock", "args": []}:
        return {"kind": "roadblock"}
    if effect == {"script": "res://AEffects.gd", "class": "VictoryStar", "args": []}:
        return {"kind": "victory_star"}
    if effect == {"script": "res://BEffects.gd", "class": "TrainerImmunity", "args": []}:
        return {"kind": "trainer_immunity"}
    if effect == {"script": "res://BPassive.gd", "class": "MysteriousBuzz", "args": []}:
        return {"kind": "mysterious_buzz"}
    if effect == {"script": "res://BPassive.gd", "class": "DoubleTools", "args": []}:
        return {"kind": "double_tools"}
    if effect == {"script": "res://BPassive.gd", "class": "MetalSymbol", "args": []}:
        return {"kind": "status_shield", "element": "M"}
    if script == "res://AEffects.gd":
        names = {"DenseJungle": "dense_jungle", "FirstTurnRetreat": "first_turn_retreat", "RetreatLockAura": "retreat_lock",
                 "BasicAttackLock": "basic_attack_lock", "BenchShield": "bench_shield", "Fluffy": "fluffy",
                 "IntimidatingPattern": "intimidating_pattern", "AbsoluteSleep": "absolute_sleep"}
        if name in names and not args:
            return {"kind": names[name]}
        if name == "EnergyHeal" and not args:
            return {"kind": "energy_heal"}
        if name == "DamageShield" and len(args) == 1 and args[0] in {"colorless", "gx", "bench", "special_energy"}:
            return {"kind": "damage_shield", "against": args[0]}
        if name == "PoisonBonus" and not args:
            return {"kind": "poison_bonus"}
        if name == "RetreatAura" and len(args) == 1 and args[0] in {"basic_free", "opponent_plus"}:
            return {"kind": "retreat_aura", "mode": args[0]}
    if script == "res://BPassive.gd" and name in {"Sturdy", "TyrantHeart", "UltraBeastShield", "BurningSpirit", "MetagrossExtend"} and not args:
        return {"kind": {"Sturdy": "sturdy", "TyrantHeart": "tyrant_heart", "UltraBeastShield": "ultra_beast_shield", "BurningSpirit": "burning_spirit", "MetagrossExtend": "metagross_extend"}[name]}
    if script == "res://BPassive.gd" and name == "FreezingGaze" and not args:
        return {"kind": "freezing_gaze"}
    if script == "res://BPassive.gd" and name == "VoltageStart" and not args:
        return {"kind": "voltage_start"}
    if script == "res://BPassive.gd" and name == "Harmonics" and not args:
        return {"kind": "harmonics"}
    if script == "res://BPassive.gd" and name == "Schooling" and not args:
        return {"kind": "schooling"}
    if script == "res://BPassive.gd" and name == "EarthAura" and not args:
        return {"kind": "ignore_affinity"}
    if script == "res://BPassive.gd" and name == "WeatherGuard" and not args:
        return {"kind": "weather_guard"}
    if script == "res://BEffects.gd":
        if name == "DamageStatus" and len(args) == 1 and args[0] in CONDITIONS:
            return {"kind": "damage_status", "status": args[0]}
        if (name == "ReactiveCounters" and len(args) in {1, 2} and type(args[0]) is int
                and 0 < args[0] <= 100 and (len(args) == 1 or args[1] in SYMBOLS or args[1] == "")):
            return {"kind": "reactive_counters", "count": args[0], "element": args[1] or None if len(args) == 2 else None}
        if (name == "LowHPBonus" and len(args) in {2, 3}
                and all(type(value) is int and 0 <= value <= 65535 for value in args[:2])
                and (len(args) == 2 or type(args[2]) is bool)):
            return {"kind": "low_hp_bonus", "amount": args[0], "threshold": args[1],
                    "requires_damage": args[2] if len(args) == 3 else False}
        names = {"UltraBeastDefense": "ultra_beast_defense", "LowEnergyDamageShield": "low_energy_shield",
                 "FreeRetreatNonGX": "non_gx_free_retreat"}
        if name in names and not args:
            return {"kind": names[name]}
        if name in {"TypeDamageShield", "ActiveTypeAttackBonus"} and args and args[0] in SYMBOLS:
            if name == "TypeDamageShield" and len(args) == 1:
                return {"kind": "type_shield", "element": args[0]}
            if name == "ActiveTypeAttackBonus" and len(args) == 2 and type(args[1]) is int and 0 <= args[1] <= 65535:
                return {"kind": "type_bonus", "element": args[0], "amount": args[1]}
        if (name == "DamageReduction" and len(args) in {1, 2} and type(args[0]) is int and 0 <= args[0] <= 65535
                and (len(args) == 1 or type(args[1]) is bool)):
            return {"kind": "damage_reduction", "amount": args[0], "requires_basic": args[1] if len(args) == 2 else False}
        no_args = {"FreeRetreatAgainstGX": "free_retreat_against_gx", "FirstTurnEvolution": "first_turn_evolution",
                   "OpponentAttackTax": "opponent_attack_tax", "GXCountBonus": "gx_count_bonus",
                   "ToolDiscardAttackCost": "tool_discard_attack_cost"}
        if name in no_args and not args:
            return {"kind": no_args[name]}
        if name == "FreeRetreatWithEnergy" and (not args or len(args) == 1 and (args[0] in SYMBOLS or args[0] == "")):
            return {"kind": "free_retreat_with_energy", "element": args[0] or None if args else None}
    return None


def ability_rule(effect):
    if effect == {"script": "res://AShadowHunt.gd", "args": []}:
        return {"kind": "shadow_hunt"}
    if effect == {"ability_effect": {"script": "res://BShedinja.gd", "args": []}, "once": True, "trigger": "normal"}:
        return {"kind": "life_vessel"}
    if effect == {"script": "res://BJirachi.gd", "args": []}:
        return {"kind": "prize_bench"}
    if effect == {"ability_effect": {"script": "res://ACulling.gd", "args": []}, "once": True, "trigger": "normal"}:
        return {"kind": "culling"}
    if effect == {"ability_effect": {"script": "res://BEnergyBomb.gd", "args": []},
                  "once": True, "trigger": "normal"}:
        return {"kind": "energy_bomb"}
    if effect == {"ability_effect": {"script": "res://BEvolution.gd", "args": ["meganium"]},
                  "once": True, "trigger": "normal"}:
        return {"kind": "zone", "trigger": "normal", "once": True, "rule": {
            "supporter": False, "source": "hand", "destination": "evolve", "limit": 1,
            "filter": {"card_type": ["pokemon"]}, "evolution_targets": "field_stage_two"}}
    if effect == {"ability_effect": {"script": "res://BEvolution.gd", "args": ["skiploom"]},
                  "once": True, "trigger": "normal"}:
        return {"kind": "zone", "trigger": "normal", "once": True, "rule": {
            "supporter": False, "source": "deck", "destination": "replace_lost", "limit": 1,
            "filter": {"card_type": ["pokemon"], "name": "毽子棉"}}}
    if effect == {"ability_effect": {"script": "res://AZoneEffect.gd", "args": [
            "discard", "bench", 1, {"card_type": ["Pokemon"], "basic": True, "opponent_side": True}, "field"]},
            "once": True, "trigger": "evolve"}:
        return {"kind": "zone", "trigger": "evolve", "once": True, "rule": {
            "supporter": False, "opponent": True, "source": "discard", "destination": "bench", "limit": 1,
            "filter": {"card_type": ["pokemon"], "basic": True}}}
    paid_abilities = {
        ("W", 1, "discard", "switch_opponent"): {
            "ability_effect": {"discard_cost": 1,
                "discard_filter": {"card_type": ["Basic Energy", "Special Energy"], "type": "W"},
                "effect": {"script": "res://AGust.gd", "args": ["opponent", True]}},
            "once": True, "trigger": "normal"},
        ("L", 2, "lost", "paralyze_opponent"): {
            "ability_effect": {"discard_cost": 2, "cost_destination": "lost",
                "discard_filter": {"card_type": ["Basic Energy", "Special Energy"], "type": "L"},
                "effect": {"script": "res://BEffects.gd", "class": "ActiveStatus", "args": ["paralyzed"]}},
            "once": True, "trigger": "normal"},
    }
    for (element, count, destination, followup), recipe in paid_abilities.items():
        if effect == recipe:
            return {"kind": "zone", "trigger": "normal", "once": True, "rule": {
                "supporter": False, "source": "hand", "destination": destination, "limit": count,
                "filter": {"card_type": ["basic_energy", "special_energy"], "type": element},
                "required": True, "requires_full_selection": True, "ability_followup": followup}}
    if effect == {"script": "res://BHandAbility.gd", "args": ["minior"]}:
        return {"kind": "minior_hand"}
    if effect == {"script": "res://BHandAbility.gd", "args": ["trumbeak"]}:
        return {"kind": "trumbeak_hand"}
    if effect == {"script": "res://ARevival.gd", "args": []}:
        return {"kind": "revival"}
    if effect == {"ability_effect": {"script": "res://BFieldEffects.gd", "args": ["shady"]}, "once": True, "trigger": "active"}:
        return {"kind": "shady"}
    if effect == {"ability_effect": {"script": "res://AUtility.gd", "args": ["devolve"]}, "once": True, "trigger": "evolve"}:
        return {"kind": "devolve_on_evolution"}
    if effect == {"script": "res://scripts/effects/pokemon_effects/AbilityBenchShuffleIntoDeck.gd", "args": []}:
        return {"kind": "bench_shuffle"}
    if effect == {"ability_effect": {"script": "res://BPassive.gd", "class": "BurningEnergy", "args": []}, "once": True, "trigger": "normal"}:
        return {"kind": "burning_energy"}

    if (effect and set(effect) == {"ability_effect", "once", "trigger"}
            and effect["trigger"] in {"normal", "active", "bench", "evolve"} and type(effect["once"]) is bool
            and (heal := healing_rule(effect["ability_effect"]))):
        return {"kind": "healing", "trigger": effect["trigger"], "once": effect["once"], "rule": heal}
    if (effect and set(effect) == {"ability_effect", "once", "trigger"}
            and effect["trigger"] in {"normal", "active", "bench", "evolve"} and type(effect["once"]) is bool
            and (look := deck_look_rule(effect["ability_effect"]))):
        return {"kind": "zone", "trigger": effect["trigger"], "once": effect["once"], "rule": look}
    if (effect and set(effect) == {"ability_effect", "once", "trigger"}
            and effect["trigger"] in {"normal", "active", "bench", "evolve", "charm"} and type(effect["once"]) is bool):
        inner = effect["ability_effect"]
        if (inner.get("script") == "res://BEffects.gd" and inner.get("class") == "ActiveStatus"
                and len(inner.get("args", [])) == 1 and inner["args"][0] in CONDITIONS):
            return {"kind": "status", "trigger": effect["trigger"], "once": effect["once"], "statuses": inner["args"], "both": False}
        if (inner.get("script") == "res://AEffects.gd" and inner.get("class") == "ActiveStatuses"
                and len(inner.get("args", [])) in {1, 2} and set(inner["args"][0]) <= CONDITIONS
                and (len(inner["args"]) == 1 or type(inner["args"][1]) is bool)):
            return {"kind": "status", "trigger": effect["trigger"], "once": effect["once"], "statuses": inner["args"][0],
                    "both": inner["args"][1] if len(inner["args"]) == 2 else False}
    if (effect and set(effect) == {"ability_effect", "once", "trigger"}
            and effect["trigger"] in {"normal", "active", "bench", "evolve"} and type(effect["once"]) is bool
            and (attached := attached_card_rule(effect["ability_effect"]))):
        return {"kind": "attachments", "trigger": effect["trigger"], "once": effect["once"], "rule": attached}

    if effect == {"ability_effect": {"script": "res://ATimerBall.gd", "args": ["discard", 1, {"card_type": ["Item"]}, "deck_top"]}, "once": True, "trigger": "normal"}:
        return {"kind": "zone", "trigger": "normal", "once": True, "rule": {
            "supporter": False, "source": "discard", "destination": "deck_top", "limit": 1,
            "filter": {"card_type": ["item"]}, "coin_flips": 1, "can_cancel": False}}

    if (effect and set(effect) == {"ability_effect", "once", "trigger"}
            and effect["trigger"] in {"normal", "active", "bench", "evolve"} and type(effect["once"]) is bool
            and (arrange := deck_arrange_rule(effect["ability_effect"]))):
        return {"kind": "arrange", "trigger": effect["trigger"], "once": effect["once"], "rule": arrange}

    if (effect and set(effect) == {"ability_effect", "once", "trigger"}
            and effect["trigger"] in {"normal", "active", "bench", "evolve", "promote"} and type(effect["once"]) is bool
            and (transfer := energy_transfer_rule(effect["ability_effect"]))):
        return {"kind": "transfer", "trigger": effect["trigger"], "once": effect["once"], "rule": transfer}

    if (effect and set(effect) == {"ability_effect", "once", "trigger"}
            and effect["trigger"] in {"normal", "active", "bench", "evolve"} and type(effect["once"]) is bool):
        nested = effect["ability_effect"]
        if nested and set(nested) == {"script", "args"} and nested["script"] == "res://AGust.gd" and 1 <= len(nested["args"]) <= 2:
            args = nested["args"]
            if args[0] in {"self", "opponent", "both"} and (len(args) == 1 or type(args[1]) is bool):
                rule = {"both": args[0] == "both", "opponent_chooses": args[1] if len(args) == 2 else False,
                        "own_only": args[0] == "self", "supporter": False}
                return {"kind": "field_switch", "trigger": effect["trigger"], "once": effect["once"], "rule": rule}

    if effect and set(effect) == {"script", "args"} and len(effect["args"]) == 1 and type(effect["args"][0]) is int and 0 < effect["args"][0] <= 60:
        script, count = effect["script"], effect["args"][0]
        if script == "res://scripts/effects/pokemon_effects/AbilityDiscardDrawAny.gd":
            return {"kind": "zone", "trigger": "normal", "once": True, "rule": {
                "supporter": False, "source": "hand", "destination": "discard", "limit": 1, "required": True, "draw_after": count}}
        if script == "res://scripts/effects/pokemon_effects/AbilityDrawToN.gd":
            return {"kind": "draw", "trigger": "normal", "once": True, "mode": "to_hand", "count": count}
    if (effect and set(effect) == {"script", "class", "args"} and effect["script"] == "res://AEffects.gd"
            and effect["class"] == "DrawCards" and len(effect["args"]) == 1 and type(effect["args"][0]) is int and 0 < effect["args"][0] <= 60):
        return {"kind": "draw", "trigger": "normal", "once": True, "mode": "fixed", "count": effect["args"][0]}
    if (effect and set(effect) == {"ability_effect", "once", "trigger"}
            and effect["trigger"] in {"normal", "active", "bench", "evolve"} and type(effect["once"]) is bool):
        nested = effect["ability_effect"]
        if nested == {"script": "res://ATrainer.gd", "args": ["let_loose"]}:
            return {"kind": "draw", "trigger": effect["trigger"], "once": effect["once"], "mode": "shuffle_both", "count": 4}
        if (set(nested) == {"script", "class", "args"} and nested["script"] == "res://BEffects.gd"
                and nested["class"] == "DiscardHandDraw" and len(nested["args"]) == 1 and type(nested["args"][0]) is int and 0 < nested["args"][0] <= 60):
            return {"kind": "draw", "trigger": effect["trigger"], "once": effect["once"], "mode": "discard_hand", "count": nested["args"][0]}

    if (effect and set(effect) == {"ability_effect", "once", "trigger"}
            and effect["trigger"] in {"normal", "active", "bench", "evolve"} and type(effect["once"]) is bool
            and (hand := hand_rule(effect["ability_effect"]))):
        return {"kind": "hand", "trigger": effect["trigger"], "once": effect["once"], "rule": hand}

    if (effect and set(effect) == {"script", "class", "args"}
            and effect["script"] == "res://BPassive.gd" and effect["class"] == "UnownVictory"
            and effect["args"] in (["hand"], ["damage"], ["lost"])):
        return {"kind": "unown_victory", "condition": effect["args"][0]}

    if (effect and set(effect) == {"ability_effect", "once", "trigger"}
            and effect["trigger"] in {"normal", "active", "bench", "evolve"} and type(effect["once"]) is bool
            and (rule := counter_rule(effect["ability_effect"]))):
        return {"kind": "counters", "trigger": effect["trigger"], "once": effect["once"], "rule": rule}

    if (effect and set(effect) == {"ability_effect", "once", "trigger"}
            and effect["trigger"] in {"normal", "active", "bench", "evolve"} and type(effect["once"]) is bool
            and set(effect["ability_effect"]) == {"script", "args"}
            and effect["ability_effect"]["script"] == "res://BMillAttach.gd"):
        args = effect["ability_effect"]["args"]
        if (len(args) == 2 and type(args[0]) is int and 0 < args[0] <= 60
                and args[1] in {"fire_self", "top_basic", "discard_basic"}):
            return {"kind": "mill_attach", "trigger": effect["trigger"], "once": effect["once"],
                    "count": args[0], "mode": args[1]}
    if effect == {"ability_effect": {"script": "res://BDeckLook.gd", "args": [
            5, 1, {"card_type": ["Item", "Tool", "Supporter", "Stadium"]},
            "hand", "shuffle", "field", False, True]}, "once": True, "trigger": "active"}:
        return {"kind": "stellar_wish"}
    if effect == {"ability_effect": {"script": "res://AEvolveFromDeck.gd", "args": ["self", True]},
                  "once": False, "trigger": "energy"}:
        return {"kind": "energy_evolution"}
    if effect == {"ability_effect": {"script": "res://AZoneEffect.gd", "args": [
            "deck", "hand", 1, {"card_type": ["Supporter"]}, "field"]},
                  "once": True, "trigger": "bench"}:
        return {"kind": "bench_supporter_search"}
    if (effect and set(effect) == {"ability_effect", "once", "trigger"}
            and effect["trigger"] in {"normal", "active", "bench", "evolve"}
            and type(effect["once"]) is bool
            and (rule := zone_rule("Item", effect["ability_effect"], attack=True))):
        return {"kind": "zone", "trigger": effect["trigger"], "once": effect["once"], "rule": rule}
    return None


def pokemon_rule(card, recipe, beast_names, tag_overrides):
    passive = passive_rule(recipe["ability"])
    ability = ability_rule(recipe["ability"])
    if (card["abilities"] or recipe["ability"]) and (not (passive or ability) or len(card["abilities"]) != 1):
        raise ValueError("Pokémon ability")
    if card["stage"] not in {"Basic", "Stage 1", "Stage 2"} or card["mechanic"] not in {"", "GX"}:
        raise ValueError("Pokémon stage or prize mechanic")
    if card["stage"] != "Basic" and not card["evolves_from"]:
        raise ValueError("evolution entry")
    if card["weakness_energy"] and card["weakness_value"] != "×2":
        raise ValueError("weakness formula")
    if card["resistance_energy"] and card["resistance_value"] not in {"-20", "−20"}:
        raise ValueError("resistance formula")
    attacks = [attack_rule(attack, data, index) for index, (attack, data) in
               enumerate(zip(card["attacks"], recipe["attacks"], strict=True))]
    return {"prism_star": bool(card.get("prism_star")), "hp": card["hp"], "mechanic": card["mechanic"] or "Regular", "element": card["energy_type"],
            "weakness": card["weakness_energy"] or None, "resistance": card["resistance_energy"] or None,
            "retreat": int(card["retreat_cost"]), "attacks": attacks,
            "evolution_stage": {"Basic": 0, "Stage 1": 1, "Stage 2": 2}[card["stage"]],
            "passive": passive,
            "ability": ability,
            "ultra_beast": (card["name"].removesuffix("GX") in beast_names
                            or "Ultra Beast" in card.get("is_tags", [])
                            or card.get("label", "").strip() == "Ultra Beast"
                            or "Ultra Beast" in tag_overrides.get(uid(card), []))}


def tool_rule(effect):
    if effect == {"script": "res://scripts/effects/tool_effects/EffectExpShare.gd", "args": []}:
        return {"kind": "exp_share"}
    if effect == {"script": "res://AEffects.gd", "class": "WishfulBaton", "args": []}:
        return {"kind": "wishful_baton"}
    if effect == {"script": "res://BSpellTag.gd", "args": []}:
        return {"kind": "spell_tag"}
    if not effect or set(effect) != {"script", "class", "args"}:
        return None
    script, name, args = effect["script"], effect["class"], effect["args"]
    if script == "res://AEffects.gd" and name == "Memory" and len(args) == 1 and args[0] in SYMBOLS:
        return {"kind": "memory", "element": args[0]}
    if script == "res://AEffects.gd" and not args:
        known = {"ChoiceBand": "choice_band", "WeaknessPolicy": "weakness_policy",
                 "BodybuildingDumbbells": "bodybuilding_dumbbells", "PoisonBarb": "poison_barb",
                 "DashPouch": "dash_pouch"}
        return {"kind": known[name]} if name in known else None
    if script == "res://BEffects.gd":
        if name == "ReactiveCounters" and args == [3, "N"]:
            return {"kind": "reactive_counters", "count": 3, "element": "N"}
        if name == "EscapeBoard" and not args:
            return {"kind": "escape_board"}
        if name == "CounterGain" and not args:
            return {"kind": "counter_gain"}
        if name == "FairyCharm" and len(args) == 1 and args[0] in SYMBOLS:
            return {"kind": "fairy_charm", "element": args[0]}
        if name == "ToolDefense" and len(args) == 1 and args[0] in {"helmet", "pan", "goggles"}:
            return {"kind": "defense", "rule": args[0]}
        if (name == "LowHPBonus" and len(args) in {2, 3} and all(type(x) is int and x >= 0 for x in args[:2])
                and (len(args) == 2 or type(args[2]) is bool)):
            return {"kind": "low_hp_bonus", "amount": args[0], "threshold": args[1],
                    "requires_damage": args[2] if len(args) == 3 else False}
    return None


def stadium_rule(effect):
    if effect == {"script": "res://BStadium.gd", "args": ["market"]}:
        return "black_market"
    if effect == {"script": "res://BStadium.gd", "args": ["forest"]}:
        return "life_forest"
    if effect == {"script": "res://BStadium.gd", "args": ["mountain"]}:
        return "thunder_mountain"
    if effect == {"script": "res://BStadium.gd", "args": ["factory"]}:
        return "heat_factory"
    if effect == {"script": "res://scripts/effects/stadium_effects/EffectJammingTower.gd", "args": []}:
        return "jamming_tower"
    if effect == {"script": "res://BEffects.gd", "class": "BurnRecoveryStadium", "args": []}:
        return "volcano"
    if effect == {"script": "res://BEffects.gd", "class": "SkyPillar", "args": []}:
        return "sky_pillar"
    if effect == {"script": "res://AZoneEffect.gd", "args": ["deck", "bench", 1, {"card_type": ["Pokemon"], "basic": True, "types": ["W", "F"]}, "field"]}:
        return "brooklet_hill"
    if effect == {"script": "res://AZoneEffect.gd", "args": ["deck", "hand", 1, {"card_type": ["Pokemon"], "ultra_beast": True}, "field"]}:
        return "ultra_space"
    if (effect and set(effect) == {"script", "class", "args"} and effect["class"] == "StadiumPassive"
            and effect["script"] == "res://AEffects.gd" and len(effect["args"]) == 1
            and effect["args"][0] in {"sea", "aether", "moon", "sun", "po_town", "mountain"}):
        return effect["args"][0]
    return None


def compile_catalog():
    cards, recipes = game_catalog()
    beast_names = ultra_beast_names()
    override_path = ROOT / "game/scripts/data/card_tag_overrides.json"
    tag_overrides = json.loads(override_path.read_text()) if override_path.is_file() else {}
    rules = {"prism_stars": [], "pokemon": {}, "basic_energy": {}, "colorless_energy": {}, "special_energy": {}, "switch_items": [],
             "rare_candy_items": [],
             "draw_supporters": {}, "trainers": {}, "card_names": {}, "card_effect_ids": {},
             "zone_trainers": {}, "card_kinds": {}, "tools": {}, "stadiums": {}}
    excluded, evolutions, species = {}, {}, {}
    for card in cards:
        key = uid(card)
        recipe = recipes.get(card["effect_id"])
        try:
            if recipe is None or recipe["pending"]:
                raise ValueError("unresolved or special card rule")
            kind = card["card_type"]
            effect = recipe["card_effect"]
            if kind == "Basic Energy" and card["energy_provides"] in SYMBOLS and not effect:
                rules["basic_energy"][key] = card["energy_provides"]
            elif kind == "Special Energy" and effect == {
                    "script": "res://scripts/effects/energy_effects/EffectDoubleColorless.gd", "args": [2]}:
                rules["colorless_energy"][key] = 2
            elif kind == "Special Energy" and effect == {"script": "res://BEffects.gd", "class": "MemoryEnergy", "args": ["$processor"]}:
                rules["special_energy"][key] = "memory"
            elif kind == "Special Energy" and effect in (
                    {"script": "res://AEffects.gd", "class": "RainbowEnergy", "args": []},
                    {"script": "res://AEffects.gd", "class": "CounterEnergy", "args": []},
                    {"script": "res://AEffects.gd", "class": "WarpEnergy", "args": []}):
                rules["special_energy"][key] = {"RainbowEnergy": "rainbow", "CounterEnergy": "counter", "WarpEnergy": "warp"}[effect["class"]]
            elif kind == "Special Energy" and effect in (
                    {"script": "res://BPrism.gd", "args": ["beast_energy"]},
                    {"script": "res://BPrism.gd", "args": ["super_boost"]}):
                rules["special_energy"][key] = effect["args"][0]
            elif (kind == "Item" and card.get("field_pokemon_hp") == 60
                  and effect == {"script": "res://BFossil.gd", "args": []}):
                rules["pokemon"][key] = {"field_item": True, "hp": 60, "mechanic": "Regular", "element": "C",
                                         "attacks": [], "ability": {"kind": "discard_fossil"}}
                rules["trainers"][key] = {"kind": "fossil"}
                species.setdefault(card["name"], []).append(key)
            elif kind == "Pokemon" and not effect:
                rules["pokemon"][key] = pokemon_rule(card, recipe, beast_names, tag_overrides)
                if (rules["pokemon"][key].get("ability") or {}).get("kind") == "life_vessel":
                    rules["tools"][key] = {"kind": "life_vessel"}
                if card["stage"] != "Basic":
                    evolutions[key] = card["evolves_from"]
                species.setdefault(card["name"], []).append(key)
            elif kind == "Item" and effect == {"script": TRAINER_EFFECTS + "EffectSwitchPokemon.gd", "args": ["self"]}:
                rules["switch_items"].append(key)
            elif kind == "Item" and effect == {"script": TRAINER_EFFECTS + "EffectRareCandy.gd", "args": []}:
                rules["rare_candy_items"].append(key)
            elif kind == "Item" and effect == {"script": TRAINER_EFFECTS + "EffectUltraBall.gd", "args": []}:
                rules["zone_trainers"][key] = {
                    "supporter": False, "source": "deck", "destination": "hand", "limit": 1,
                    "filter": {"card_type": ["pokemon"]}, "discard_cost": 2,
                }
            elif kind == "Item" and effect == {"script": "res://AEffects.gd", "class": "CoinSearch", "args": ["$coin"]}:
                rules["zone_trainers"][key] = {
                    "supporter": False, "source": "deck", "destination": "hand", "limit": 1,
                    "filter": {"card_type": ["pokemon"]}, "coin_flips": 1,
                }
            elif (kind == "Item" and effect and effect.get("script") == TRAINER_EFFECTS + "EffectLookTopCards.gd"
                  and effect.get("args") in ([7, "Energy"], [7, "Pokemon"])):
                card_types = ["basic_energy", "special_energy"] if effect["args"][1] == "Energy" else ["pokemon"]
                rules["zone_trainers"][key] = {
                    "supporter": False, "source": "deck", "destination": "hand", "limit": 1,
                    "filter": {"card_type": card_types}, "required": True, "look_top": 7,
                }
            elif kind == "Item" and effect == {"script": "res://ADeckArrange.gd", "args": [2, "keep_then_discard"]}:
                rules["zone_trainers"][key] = {
                    "supporter": False, "source": "deck", "destination": "hand", "limit": 1,
                    "filter": {"card_type": []}, "required": True, "look_top": 2, "discard_rest": True,
                }
            elif (kind == "Item" and effect and effect.get("script") == "res://ATimerBall.gd"
                  and effect.get("args") in ([], ["deck", 1, {"card_type": ["Item"]}],
                                             ["discard", 3, {"card_type": ["Pokemon"], "evolved": True}])):
                source, flips, filters = effect["args"] or ("deck", 2, {"card_type": ["Pokemon"], "evolved": True})
                zone = zone_rule(kind, {"script": "res://AZoneEffect.gd", "args": [source, "hand", flips, filters, "field"]})
                zone["coin_flips"] = flips
                rules["zone_trainers"][key] = zone
            elif (kind == "Item" and effect == {"script": "res://BDeckLook.gd", "args": [3, 1,
                    {"card_type": ["Pokemon", "Basic Energy", "Special Energy"]}, "hand", "order_top"]}):
                rules["zone_trainers"][key] = {
                    "supporter": False, "source": "deck", "destination": "hand", "limit": 1,
                    "filter": {"card_type": ["pokemon", "basic_energy", "special_energy"]},
                    "look_top": 3, "order_top": True,
                }
            elif kind in {"Item", "Supporter"} and (look := deck_look_rule(effect, supporter=kind == "Supporter")):
                rules["zone_trainers"][key] = look
            elif kind == "Supporter" and effect == {"script": TRAINER_EFFECTS + "EffectCiphermaniac.gd", "args": []}:
                rules["zone_trainers"][key] = {"supporter": True, "source": "deck", "destination": "deck_top", "limit": 2,
                    "filter": {}, "required": True, "can_cancel": True}
            elif kind == "Supporter" and effect == {"script": "res://BTrainer.gd", "args": ["diantha"]}:
                rules["zone_trainers"][key] = {"supporter": True, "source": "discard", "destination": "hand", "limit": 2,
                    "filter": {}, "requires_opponent_knockout": True, "requires_knockout_type": "Y"}
            elif kind == "Supporter" and effect == {"script": "res://BTrainer.gd", "args": ["zinnia"]}:
                rules["zone_trainers"][key] = {
                    "supporter": True, "source": "hand", "destination": "attach", "limit": 2,
                    "filter": {"card_type": ["basic_energy"]}, "field": "one_field", "target_type": "N",
                    "up_to": True, "requires_opponent_knockout": True,
                }
            elif kind == "Supporter" and effect == {"script": "res://BEffects.gd", "class": "DiscardToDrawUp", "args": [5]}:
                rules["zone_trainers"][key] = {
                    "supporter": True, "source": "hand", "destination": "discard", "limit": 60,
                    "up_to": True, "draw_to_hand": 5, "can_cancel": False,
                }
            elif kind == "Supporter" and effect == {"script": "res://ATrainer.gd", "args": ["sophocles"]}:
                rules["zone_trainers"][key] = {
                    "supporter": True, "source": "hand", "destination": "discard", "limit": 1,
                    "discard_cost": 2, "skip_zone_selection": True, "draw_after": 4,
                }
            elif kind == "Item" and effect == {"discard_cost": 2, "cost_destination": "lost",
                    "effect": {"script": TRAINER_EFFECTS + "EffectDrawCards.gd", "args": [1]}}:
                rules["zone_trainers"][key] = {
                    "supporter": False, "source": "hand", "destination": "discard", "limit": 1,
                    "discard_cost": 2, "cost_destination": "lost", "skip_zone_selection": True, "draw_after": 1,
                }
            elif (kind == "Supporter" and effect == {"discard_cost": 1, "cost_destination": "deck",
                    "effect": {"script": TRAINER_EFFECTS + "EffectDrawCards.gd", "args": [3]}}):
                rules["zone_trainers"][key] = {
                    "supporter": True, "source": "hand", "destination": "discard", "limit": 1,
                    "discard_cost": 1, "cost_destination": "deck", "skip_zone_selection": True, "draw_after": 3,
                }
            elif (kind == "Supporter" and effect == {"discard_cost": 2,
                    "discard_filter": {"card_type": ["Basic Energy", "Special Energy"], "type": "W"},
                    "effect": {"script": "res://AZoneEffect.gd", "args": ["deck", "hand", 2, {"private": True}, "field"]}}):
                rules["zone_trainers"][key] = {"supporter": True, "source": "deck", "destination": "hand", "limit": 2,
                    "filter": {}, "discard_cost": 2,
                    "cost_filter": {"card_type": ["basic_energy", "special_energy"], "type": "W"}}
            elif (effect and set(effect) == {"discard_cost", "effect"}
                  and effect["discard_cost"] == 2 and (zone := zone_rule(kind, effect["effect"]))):
                zone["discard_cost"] = 2
                rules["zone_trainers"][key] = zone
            elif (kind == "Supporter" and effect and set(effect) == {"script", "args"}
                  and effect["script"] == TRAINER_EFFECTS + "EffectDrawCards.gd"
                  and len(effect["args"]) == 1 and type(effect["args"][0]) is int and effect["args"][0] > 0):
                rules["draw_supporters"][key] = effect["args"][0]
            elif kind == "Tool" and (tool := tool_rule(effect)):
                rules["tools"][key] = tool
            elif kind == "Stadium" and (stadium := stadium_rule(effect)):
                rules["stadiums"][key] = stadium
            elif translated := trainer_rule(kind, effect):
                rules["trainers"][key] = translated
            elif zone := zone_rule(kind, effect):
                rules["zone_trainers"][key] = zone
            else:
                raise ValueError(f"{kind} effect")
        except ValueError as error:
            excluded[key] = str(error)
        else:
            rules["card_names"][key] = card["name"]
            rules["card_effect_ids"][key] = card["effect_id"]
            rules["card_kinds"][key] = CARD_KINDS[kind]
            if card.get("prism_star"): rules["prism_stars"].append(key)

    # An evolution can only enter through a predecessor whose rules also translated.
    while True:
        orphaned = []
        for key, name in evolutions.items():
            if key not in rules["pokemon"]:
                continue
            parents = [parent for parent in species.get(name, []) if parent in rules["pokemon"]]
            if parents:
                rules["pokemon"][key]["evolves_from"] = parents
            else:
                orphaned.append(key)
        if not orphaned:
            break
        for key in orphaned:
            rules["pokemon"].pop(key)
            rules["card_names"].pop(key)
            rules["card_effect_ids"].pop(key)
            rules["card_kinds"].pop(key)
            excluded[key] = "unsupported evolution predecessor"
    rules["catalog_order"] = [uid(card) for card in cards if uid(card) in rules["card_names"]]
    return rules, excluded


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--rules", action="store_true", help="Print the translated rules instead of the audit")
    parser.add_argument("--decks", type=Path, help="Audit decks from an existing ladder archive")
    args = parser.parse_args()
    rules, excluded = compile_catalog()
    result = rules if args.rules else {
        "translated_cards": len(rules["card_names"]),
        "pending_cards": len(excluded),
        "pending_by_rule": Counter(excluded.values()),
        "pending": excluded,
    }
    if args.decks:
        if args.rules:
            parser.error("--decks is an audit option")
        archive = json.loads(args.decks.read_text())
        missing = {name: sorted(set(deck) - rules["card_names"].keys())
                   for name, deck in archive["decks"].items()}
        result["ladder"] = {
            "total_decks": len(missing),
            "supported_decks": [name for name, cards in missing.items() if not cards],
            "unsupported_cards_by_deck": {name: cards for name, cards in missing.items() if cards},
        }
    print(json.dumps(result, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
