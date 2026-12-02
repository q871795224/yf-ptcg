"""CSM1.5C effect recipes for testing in an isolated match."""

from launch_attack_recipes import ability, local, shared, zone
from prepare_b_launch import battle_effect


CARD_EFFECTS = {
    "040": {
        "discard_cost": 1,
        "effect": zone("deck", "hand", 1, {"card_type": ["Pokemon"], "types": ["P", "N"]}),
    },
    "043": battle_effect("FairyCharm", "F"),
    "044": zone("deck", "hand", 3, {"card_type": ["Pokemon"], "max_hp": 60}),
    "047": zone("deck", "hand", 2, {"card_type": ["Item"], "name_contains": "球"}),
    "051": zone("deck", "hand", 2, {"opponent_active_stage": "Stage 2"}),
    "052": shared("ATrainer", "draw_four", "Stage 1"),
    "053": shared("AAttachedCards", "opponent_active", "Energy", 1, "deck_top", "Basic"),
    "054": battle_effect("StadiumGXCheckup"),
    "055": battle_effect("StadiumActiveBonus", ["D", "N"], 10),
    "056": zone("discard", "hand", 2, {"card_type": ["Basic Energy"], "type": "M"}),
    "058": local("TypedEnergy", ["G", "R", "W"]),
    "059": local("TypedEnergy", ["L", "P", "M"]),
    "060": local("TypedEnergy", ["F", "D", "Y"]),
}

ABILITIES = {
    "008": {"蹭脸集会": ability(zone("deck", "hand", 1, {"card_type": ["Pokemon"], "attack_name": "蹭蹭脸颊"}))},
    "021": {"入侵": ability(shared("AGust", "source"))},
    "028": {"狂徒防守": local("DamageShield", "gx")},
}
