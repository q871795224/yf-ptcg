"""Build B-mark runtime records from the checked-in catalog and its pinned print source."""

import argparse
from hashlib import sha256
import json
from pathlib import Path

from launch_attack_recipes import ability, attack_recipe, b_effect as battle_effect, effect, local, shared, zone
from prepare_full_launch_catalog import DATASET_BASE, DATASET_SHA, ENERGY, ROOT, normalize_texts

KINDS = {
    "宝可梦": "Pokemon", "物品": "Item", "支援者": "Supporter", "宝可梦道具": "Tool",
    "竞技场": "Stadium", "基本能量": "Basic Energy", "特殊能量": "Special Energy",
}
ELEMENTS = dict(zip("GRWLPFDMYNC", "草火水雷超斗恶钢妖龙无"))
# The reverse-foil texts differ only in the wording of these two clauses.
PRINT_TEXT_CORRECTIONS = {"336": "135", "741": "565"}


def trainer(name, *args):
    return effect(name, *args, folder="trainer_effects")


def passive(name, *args):
    return {"script": "res://BPassive.gd", "class": name, "args": list(args)}


def action(name, *args):
    return {"script": "res://BRuleActions.gd", "class": name, "args": list(args)}


def move(damage=0, *effects, **rules):
    return {"damage": damage if isinstance(damage, dict) else {"kind": "fixed", "base": damage},
            "effects": list(effects), "coin_plan": [], **rules}


def look(*args):
    return shared("BDeckLook", *args)


PRISM_READY = {"CSM1aC_078", "CSM1cC_085", "CSM1aC_148", "CSM1bC_147", "CSM1bC_148", "CSM1bC_149", "CSM1aC_145", "CSM1bC_113", "CSM1cC_033", "CSM1cC_136", "CSM1aC_023", "CSM1aC_043", "CSM1bC_027", "CSM1bC_087", "CSM1cC_055", "CSM1cC_097", "CSM1aC_150", "CSM1cC_150"}

# Explicit source-number overrides are propagated only to identical rules keys.
ATTACK_EFFECTS = {
    ("CSM1aC_078", "毁灭之梦"): move(10, shared("BJirachi")),
    ("CSM1DC_208", "相似临摹"): move(0, shared("BSupporterCopy", "$processor")),
    ("CSM1cC_082", "使眼色"): move(0, shared("BSupporterCopy", "$processor", True)),
    ("CSM1cC_092", "仿效"): move({"kind":"copy", "base":0}, shared("BLastAttack", "$processor")),
    ("CSM1bC_025", "绚丽绽放GX"): move(0, shared("BEvolution", "leafeon")),
    ("CSM1DC_207", "呼唤撤退"): move(0, shared("BCallRetreat")),
    ("CSM1bC_059", "蹭蹭发电"): move(0, zone("deck", "attach", 5, {"card_type":["Basic Energy","Special Energy"],"type":"L","target_attack":"蹭蹭脸颊","one_per_target":True}, "bench")),
    ("CSM1bC_098", "魔神之手GX"): move(0, shared("BHoopa")),
    ("CSM1bC_113", "三重之星"): move(30, zone("deck", "attach", 3, {"card_type":["Basic Energy"]}), requires_bench_types=["G","W","L"]),
    ("CSM1aC_091", "月帆"): move(160),
    ("CSM1aC_040", "敌阵陈列"): move(0, shared("ACounterEffect", -2, True)),
    ("CSM1bC_087", "深渊沉眠"): move(120, shared("BPrism", "dark_sleep")),
    ("CSM1aC_007", "烟幕"): move(10, shared("BPrism", "smokescreen")),
    ("CSM1aC_061", "重获新生"): move(0, shared("BPrism", "no_prizes")),
    ("CSM1aC_023", "无限"): move({"kind":"discard", "side":"self", "card_type":"Basic Energy", "base":0, "per_unit":20}, shared("BPrism", "infinity")),
    ("CSM1bC_027", "鲜花风暴"): move({"kind":"energy_count", "scope":"own_field", "basic":True, "base":0, "per_unit":30}),
    ("CSM1cC_097", "飞龙舰队"): move({"kind":"pokemon_count", "scope":"own_field", "type":"N", "evolved":True, "base":0, "per_unit":50}),
    ("CSM1cC_055", "钻石雨"): move(90, shared("BPrism", "diamond_rain")),
    ("CSM1bC_115", "资源管理"): move(0, zone("discard", "deck_bottom", 3)),
    ("CSM1DC_035", "喷火"): move(80, action("Eruption")),
    ("CSM1DC_160", "垃圾坠落"): move(0, shared("BCostDamage", "hand", 0, 1, "Item", 60)),
    ("CSM1aC_012", "熔岩流"): move(50, shared("BCostDamage", "self_energy", 50, 60, "basic")),
    ("CSM1aC_041", "暗影咒文"): move({"kind": "discard", "side": "self", "card_type": "Supporter", "base": 30, "per_unit": 10, "maximum": 130}),
    ("CSM1aC_045", "灵魂杂耍"): move(10, shared("BCostDamage", "bench", 30)),
    ("CSM1aC_085", "铁律GX"): move(0, action("IronRule")),
    ("CSM1aC_009", "放逐火焰"): move(120, shared("AAttachedCards", "opponent_active", "Energy", 2, "lost")),
    ("CSM1bC_050", "粉碎燃烧GX"): move(30, shared("BCostDamage", "field_energy", 50)),
    ("CSM1bC_076", "胡乱丢弃"): move(0, shared("BCostDamage", "hand", 40, 2)),
    ("CSM1bC_109", "牛奶炮"): move(0, shared("BCostDamage", "reveal", 60, 60, "哞哞鲜奶")),
    ("CSM1cC_071", "乱扔"): move(0, shared("BCostDamage", "hand", 20, 2, "Trainer")),
    # The pinned Chinese source truncates the beginning of Cell Connector.
    # Zygarde-GX FLI 73: attach two Fighting Energy from the discard pile.
    ("CSM1cC_054", "细胞连接"): move(50, zone("discard", "attach", 2, {"card_type": ["Basic Energy", "Special Energy"], "type": "F"}, "self")),
    ("CSM1cC_029", "空间操控"): move(0, shared("BEnergyMove")),
    ("CSM1aC_063", "异兽突袭"): move({"kind": "pokemon_count", "scope": "own_field", "ultra_beast": True, "base": 0, "per_unit": 20}),
    ("CSM1aC_063", "针刺GX"): move(0, action("ResetPrizes")),
    ("CSM1bC_104", "巨龙破坏"): move({"kind": "energy_count", "scope": "own_field", "basic": True, "types": ["G", "L"], "base": 0, "per_unit": 30}),
    ("CSM1bC_104", "狂风大作GX"): move(0, effect("AttackDiscardHandDrawCards", 10)),
    ("CSM1DC_175", "炼钢厂"): move(0, look(4, 4, {"card_type": ["Basic Energy", "Special Energy"], "type": "M"}, "attach", "shuffle", "one_field")),
    ("CSM1DC_185", "水珠搜寻"): move(0, look(8, 8, {"card_type": ["Basic Energy", "Special Energy"]}, "attach")),
    ("CSM1DC_212", "外出狩猎"): move(0, look(6, 6, {"card_type": ["Pokemon"]}, "hand", "discard")),
    ("CSM1DC_017", "微风拂过GX"): move(0, shared("AFieldMotion", "own_all", "hand", 6, True)),
    ("CSM1DC_108", "伤害搬运"): move(0, action("TransferFieldCounters", 40)),
    ("CSM1DC_109", "新月折返"): move(0, action("SwapCounters")),
    ("CSM1DC_140", "钻石之门"): move(0, zone("deck", "hand", 2, {"card_type": ["Supporter", "Stadium"], "one_each_type": True})),
    ("CSM1DC_141", "和平捍卫者"): move({"kind": "condition", "condition": "opponent_ultra_beast", "base": 30, "bonus": 30}),
    ("CSM1DC_192", "奇迹之光"): move(30, local("Protection", False, True, False, "ability")),
    ("CSM1DC_195", "圣域GX"): move(0, action("TransferFieldCounters")),
    ("CSM1DC_197", "接触梦境"): move(50, action("SleepEnergyShuffle")),
    ("CSM1aC_029", "支配獠牙"): move({"kind": "condition", "condition": "stadium_name", "name": "弗拉达利研究所", "base": 80, "bonus": 60}),
    ("CSM1aC_032", "放逐行军"): move({"kind": "lost_pokemon", "base": 0, "per_unit": 20}),
    ("CSM1bC_012", "放逐行军"): move({"kind": "lost_pokemon", "base": 0, "per_unit": 20}),
    ("CSM1aC_033", "能量凝视"): move({"kind": "opponent_hand", "filter": "Energy", "base": 30, "bonus": 60}, shared("AHandEffect")),
    ("CSM1aC_081", "校准"): move(0, effect("AttackDrawToHandSize", 6)),
    ("CSM1aC_081", "永恒GX"): move(150, action("ExtraTurn")),
    ("CSM1aC_083", "铁盘投掷"): move(80, local("TargetDamage", "opponent_bench", 0, 1, {"kind": "energy_count", "scope": "self", "type": "M", "base": 0, "per_unit": 20, "maximum": 100})),
    ("CSM1aC_108", "强力巴掌"): move({"kind": "coin_energy", "type": "ANY", "base": 0, "per_heads": 80}, coin_plan=[{"kind": "energy", "type": "ANY"}]),
    ("CSM1bC_018", "绿叶旋风"): move(130, effect("AttackMoveAttachedEnergyToOwnBench", 1, "G")),
    ("CSM1bC_018", "丛林治疗GX"): move(0, action("TeamHeal", "G")),
    ("CSM1bC_055", "强力充能"): move(30, zone("discard", "hand", 60, {"name": "电气能量管"})),
    ("CSM1bC_056", "放逐电压"): move({"kind": "condition", "condition": "lost_lightning", "base": 30, "bonus": 90}),
    ("CSM1bC_099", "国王山谷"): move(160, action("ConditionalMill")),
    ("CSM1bC_103", "龙转乾坤GX"): move(0, zone("discard", "bench", 3, {"card_type": ["Pokemon"], "type": "N"})),
    ("CSM1cC_038", "挺住"): move(0, action("Endure"), coin_plan=[{"kind": "fixed", "count": 1}]),
    ("CSM1cC_070", "装饰巴掌"): move({"kind": "condition", "condition": "fairy_charm", "base": 70, "bonus": 70}),
    ("CSM1cC_103", "大声哭泣"): move(0, action("TrainerLock"), only_second_player_first_turn=True),
    ("CSM1cC_113", "彻底查明"): move({"kind": "opponent_hand", "filter": "Pokemon", "base": 20, "bonus": 80}, shared("AHandEffect")),
}


# Reviewed against the printed B card numbers below. Higher-rarity variants are
# linked by their source rules key, so similarly named versions keep their effects.
CARD_EFFECTS = {
    "CSM1cC_125": shared("BFossil"),
    "CSM1aC_119": shared("BBeastBall"),
    "CSM1aC_133": shared("BSpellTag"),
    "CSM1aC_148": shared("BStadium", "factory"),
    "CSM1bC_147": shared("BStadium", "mountain"),
    "CSM1bC_148": shared("BStadium", "market"),
    "CSM1bC_149": shared("BStadium", "forest"),
    "CSM1aC_145": shared("BFieldEffects", "lusamine"),
    "CSM1cC_136": shared("BFieldEffects", "cyrus"),
    "CSM1DC_282": shared("BExchange", "nanu"),
    "CSM1bC_135": shared("BExchange", "nanu"),
    "CSM1DC_263": shared("BExchange", "brush"),
    "CSM1aC_187": shared("BTrainer", "tate_liza"),
    "CSM1aC_150": shared("BPrism", "beast_energy"),
    "CSM1cC_150": shared("BPrism", "super_boost"),
    "CSM1DC_231": shared("BTrainer", "energy_recycle"),
    "CSM1DC_259": shared("BPairedItem", True),
    "CSM1DC_277": shared("BTrainer", "kahili"),
    "CSM1DC_278": shared("BTrainer", "diantha"),
    "CSM1DC_291": shared("BTrainer", "tv"),
    "CSM1DC_294": shared("BTrainer", "ingo_emmet"),
    "CSM1DC_298": shared("BTrainer", "zinnia"),
    "CSM1DC_300": shared("BTrainer", "tate_liza"),
    "CSM1DC_303": shared("BTrainer", "mars"),
    "CSM1DC_308": shared("BTrainer", "morty"),
    "CSM1bC_120": shared("BPairedItem"),
    "CSM1bC_125": shared("BMoomooMilk"),
    "CSM1cC_145": shared("BTrainer", "bonnie"),
    "CSM1DC_229": shared("BEnergyMove", "field", "other", "special", 1, True),
    "CSM1DC_256": look(3, 1, {"card_type": ["Pokemon", "Basic Energy", "Special Energy"]}, "hand", "order_top"),
    "CSM1DC_289": look(4, 2, {}, "hand", "order_bottom", "field", True),
    "CSM1bC_145": zone("deck", "hand", 1, {"card_type": ["Pokemon"], "ultra_beast": True}),
    "CSM1DC_224": shared("AAttachedCards", "opponent", "Energy", 1, "discard", "", True),
    "CSM1DC_227": battle_effect("WaterSwitch"),
    "CSM1DC_235": shared("ATimerBall", "deck", 1, {"card_type": ["Item"]}),
    "CSM1DC_238": shared("AHeal", 120, False, False, 0, False, {"max_remaining": 30}),
    "CSM1DC_242": shared("ADeckArrange", 2, "keep_then_discard"),
    "CSM1DC_245": {"discard_cost": 1, "discard_filter": {"card_type": ["Pokemon"], "type": "D"},
                   "effect": shared("AAttachedCards", "opponent", "ToolSpecialEnergyOrStadium")},
    "CSM1DC_246": zone("discard", "deck", 2, {"card_type": ["Supporter"]}),
    "CSM1DC_250": zone("deck", "hand", 2, {"name": "帅哥"}),
    "CSM1DC_251": {"discard_cost": 2, "effect": zone("deck", "hand", 4, {"card_type": ["Basic Energy", "Special Energy"], "type": "R"})},
    "CSM1DC_254": shared("AHeal", 60, False, False, -1, True),
    "CSM1DC_255": zone("deck", "hand", 1, {"card_type": ["Pokemon"], "opponent_field_type": True}),
    "CSM1DC_262": shared("ATimerBall", "discard", 3, {"card_type": ["Pokemon"], "evolved": True}),
    "CSM1DC_267": battle_effect("CounterGain"),
    "CSM1DC_270": battle_effect("ToolDefense", "helmet"),
    "CSM1DC_276": battle_effect("ConditionalDraw", "blaine"),
    "CSM1DC_279": battle_effect("DiscardToDrawUp", 5),
    "CSM1DC_284": trainer("EffectShuffleDrawCards", 4, False, True),
    "CSM1DC_285": trainer("EffectShuffleDrawCards", 6),
    "CSM1DC_288": zone("deck", "hand", 3, {"end_turn": True}),
    "CSM1DC_290": zone("discard", "hand", 4, {"card_type": ["Basic Energy"]}),
    "CSM1DC_292": shared("AHeal", 80, False, False, 0, False, {"energy": "G"}),
    "CSM1DC_293": battle_effect("ConditionalDraw", "oak"),
    "CSM1DC_297": battle_effect("ConditionalDraw", "lookers_bottom"),
    "CSM1DC_301": zone("deck", "hand", 2, {"card_type": ["Pokemon"], "basic": True}),
    "CSM1DC_306": {"discard_cost": 2, "discard_filter": {"card_type": ["Basic Energy", "Special Energy"], "type": "W"},
                   "effect": zone("deck", "hand", 2, {"private": True})},
    "CSM1DC_307": {"discard_cost": 1, "cost_destination": "deck", "effect": trainer("EffectDrawCards", 3)},
    "CSM1DC_309": zone("deck", "attach", 1, {"card_type": ["Basic Energy", "Special Energy"], "type": "Y"}),
    "CSM1DC_310": zone("deck", "hand", 1, {"card_type": ["Pokemon"], "type": "M", "second_player_first_turn_max": 5}),
    "CSM1DC_311": battle_effect("ConditionalDraw", "copycat"),
    "CSM1DC_315": battle_effect("BurnRecoveryStadium"),
    "CSM1DC_320": battle_effect("SkyPillar"),
    "CSM1aC_129": battle_effect("EscapeBoard"),
    "CSM1aC_125": zone("deck", "attach", 2, {"card_type": ["Basic Energy"], "opponent_prizes": [3, 4], "target_ultra_beast": True}, "one_field"),
    "CSM1aC_131": battle_effect("ToolDefense", "pan"),
    "CSM1aC_134": battle_effect("LowHPBonus", 60, 30, True),
    "CSM1aC_135": battle_effect("ToolDefense", "goggles"),
    "CSM1aC_136": zone("deck", "hand", 4, {"card_type": ["Basic Energy"]}),
    "CSM1aC_139": shared("AAttachedCards", "opponent", "ToolSpecialEnergyOrStadium", 1, "lost"),
    "CSM1aC_149": effect("EffectJammingTower", folder="stadium_effects"),
    "CSM1bC_119": zone("deck", "hand", 1, {"card_type": ["Basic Energy"], "second_player_first_turn_max": 3}),
    "CSM1bC_122": zone("deck", "hand", 1, {"card_type": ["Pokemon", "Basic Energy", "Special Energy"], "type": "G", "basic_if_pokemon": True}),
    "CSM1bC_124": zone("deck", "hand", 2, {"card_type": ["Tool"]}),
    "CSM1bC_127": {"discard_cost": 2, "cost_destination": "lost", "effect": trainer("EffectDrawCards", 1)},
    "CSM1bC_133": battle_effect("ReactiveCounters", 3, "N"),
    "CSM1bC_134": battle_effect("ConditionalDraw", "whitney"),
    "CSM1cC_128": {"script": "res://AEffects.gd", "class": "Memory", "args": ["W"]},
    "CSM1cC_133": battle_effect("FairyCharm", "G"),
    "CSM1cC_134": battle_effect("FairyCharm", "P"),
    "CSM1cC_135": battle_effect("FairyCharm", "N"),
    "CSM1cC_151": battle_effect("MemoryEnergy", "$processor"),
}

ABILITY_EFFECTS = {
    ("CSM1aC_078", "对星许愿"): shared("BJirachi"),
    ("CSM1bC_058", "伏特启动"): passive("VoltageStart"),
    ("CSM1bC_073", "生命容器"): ability(shared("BShedinja")),
    ("CSM1DC_076", "和声"): passive("Harmonics"),
    ("CSM1cC_085", "生命之路"): ability(shared("BEnergyMove", "field", "self"), trigger="promote"),
    ("CSM1cC_094", "魅力坠饰"): ability(battle_effect("ActiveStatus", "confused"), once=False, trigger="charm"),
    ("CSM1cC_062", "坠星"): shared("BHandAbility", "minior"),
    ("CSM1cC_110", "翻山"): shared("BHandAbility", "trumbeak"),
    ("CSM1bC_009", "早熟香草"): ability(shared("BEvolution", "meganium")),
    ("CSM1bC_011", "天空花道"): ability(shared("BEvolution", "skiploom")),
    ("CSM1bC_025", "绿叶之息"): ability(shared("AHeal", 50, False, False, 0, False, {"any_energy":True}), trigger="active"),
    ("CSM1bC_050", "能量轰炸"): ability(shared("BEnergyBomb")),
    ("CSM1cC_088", "神奇羽音"): passive("MysteriousBuzz"),
    ("CSM1aC_041", "暗影移行"): ability(shared("BFieldEffects", "shady"), trigger="active"),
    ("CSM1bC_113", "始源法则"): shared("BPrism", "origin"),
    ("CSM1cC_033", "蒸汽喷射"): ability({"discard_cost":1,"discard_filter":{"card_type":["Basic Energy","Special Energy"],"type":"W"},"effect":shared("AGust", "opponent", True)}),
    ("CSM1aC_040", "赤色之瞳"): ability(zone("discard", "bench", 1, {"card_type":["Pokemon"], "basic":True, "opponent_side":True}), trigger="evolve"),
    ("CSM1aC_043", "混沌之星"): ability(zone("hand", "attach", 2, {"card_type":["Basic Energy","Special Energy"], "type":"P"}, "self"), trigger="bench"),
    ("CSM1bC_087", "梦魇之星"): ability(zone("hand", "attach", 2, {"card_type":["Basic Energy","Special Energy"], "type":"D"}, "self"), trigger="bench"),
    ("CSM1cC_055", "公主声援"): shared("BPrism", "princess"),
    ("CSM1aC_009", "燃烧能量"): ability(passive("BurningEnergy")),
    ("CSM1aC_085", "金属象征"): passive("MetalSymbol"),
    ("CSM1bC_054", "不可视闪光"): ability({"discard_cost": 2, "cost_destination": "lost", "discard_filter": {"card_type": ["Basic Energy", "Special Energy"], "type": "L"}, "effect": battle_effect("ActiveStatus", "paralyzed")}),
    ("CSM1cC_026", "冻结之瞳"): passive("FreezingGaze"),
    ("CSM1aC_003", "燃烧斗志"): ability(shared("BMillAttach", 5, "fire_self"), trigger="evolve"),
    ("CSM1aC_012", "粉碎充能"): ability(shared("BMillAttach", 1, "top_basic")),
    ("CSM1bC_104", "疾风怒涛"): ability(shared("BMillAttach", 3, "discard_basic"), trigger="bench"),
    ("CSM1cC_018", "冲刷"): ability(shared("BEnergyMove", "bench", "active", "W", 1), once=False),
    ("CSM1cC_016", "传说中的飞翔"): ability(shared("BEnergyMove", "field", "self", "W", 60, False, True), trigger="bench"),
    ("CSM1aC_077", "许愿星"): ability(look(5, 1, {"card_type": ["Item", "Tool", "Supporter", "Stadium"]}, "hand", "shuffle", "field", False, True), trigger="active"),
    ("CSM1bC_080", "胡吃海喝"): ability(look(6, 6, {"card_type": ["Item"], "opponent_deck": True}, "discard"), trigger="evolve"),
    ("CSM1bC_084", "深挖"): ability(look(1, 1, {}, "discard", "stay")),
    ("CSM1DC_141", "大地气场"): passive("EarthAura"),
    ("CSM1aC_011", "重踏"): ability(zone("deck", "deck_top", 1, {"private": True})),
    ("CSM1aC_020", "炽热斗志"): passive("BurningSpirit"),
    ("CSM1aC_035", "伤害"): passive("UnownVictory", "damage"),
    ("CSM1aC_036", "手牌"): passive("UnownVictory", "hand"),
    ("CSM1aC_037", "放逐"): passive("UnownVictory", "lost"),
    ("CSM1aC_075", "延展"): passive("MetagrossExtend"),
    ("CSM1aC_086", "双重卡带"): passive("DoubleTools"),
    ("CSM1aC_108", "幸福补给品"): ability(shared("AHeal", 0, False, True, 1)),
    ("CSM1bC_017", "自然力量"): passive("UltraBeastShield"),
    ("CSM1bC_020", "金蝉脱壳"): ability(zone("discard", "bench", 1, {"name": "脱壳忍者"}), trigger="evolve"),
    ("CSM1bC_024", "天气防守"): passive("WeatherGuard"),
    ("CSM1cC_021", "幻影之风"): effect("AbilityBenchShuffleIntoDeck"),
    ("CSM1cC_034", "现场集合"): passive("Schooling"),
    ("CSM1cC_039", "结实"): passive("Sturdy"),
    ("CSM1cC_052", "暴龙之心"): passive("TyrantHeart"),
    ("CSM1DC_030", "觉悟之火"): battle_effect("GXCountBonus"),
    ("CSM1aC_028", "野性冲刺"): battle_effect("FreeRetreatAgainstGX"),
    ("CSM1aC_095", "究极壁垒"): battle_effect("UltraBeastDefense"),
    ("CSM1aC_099", "巨龙飞驰"): battle_effect("FreeRetreatNonGX"),
    ("CSM1bC_013", "生榨"): ability(zone("deck", "discard", 3, {"card_type": ["Basic Energy"]}), trigger="bench"),
    ("CSM1bC_014", "守护之壶"): battle_effect("LowEnergyDamageShield"),
    ("CSM1cC_049", "波导预知"): ability(zone("deck", "hand", 1, {"own_field_name": "烈咬陆鲨", "private": True})),
    ("CSM1cC_081", "奇迹礼物"): ability(shared("ATimerBall", "discard", 1, {"card_type": ["Item"]}, "deck_top")),
    ("CSM1DC_011", "针刺毒液"): battle_effect("DamageStatus", "poisoned"),
    ("CSM1DC_015", "树冰之恩"): ability(zone("discard", "attach", 1, {"card_type": ["Basic Energy", "Special Energy"], "type": "G"}), trigger="evolve"),
    ("CSM1DC_057", "飞鱼冲浪"): battle_effect("FreeRetreatWithEnergy"),
    ("CSM1DC_058", "冻结水流"): ability(shared("AGust", "opponent", True), trigger="active"),
    ("CSM1DC_071", "呱呱慕斯"): battle_effect("FreeRetreatWithEnergy", "W"),
    ("CSM1DC_072", "疾风手里剑"): ability(shared("ACounterEffect", 2), trigger="evolve"),
    ("CSM1DC_073", "风魔手里剑"): ability(shared("ACounterEffect", 3), trigger="evolve"),
    ("CSM1DC_090", "威吓之牙"): local("IntimidatingPattern"),
    ("CSM1DC_166", "警戒色"): battle_effect("LowHPBonus", 80, 100),
    ("CSM1DC_183", "神奇指引"): ability(zone("deck", "hand", 2, {"card_type": ["Item", "Tool"]}), trigger="evolve"),
    ("CSM1DC_197", "孢子"): battle_effect("DamageStatus", "asleep"),
    ("CSM1aC_100", "柔软粘膜"): battle_effect("OpponentAttackTax"),
    ("CSM1aC_049", "精神充能"): ability(zone("discard", "attach", 1, {"card_type": ["Basic Energy"], "type": "P"}, "one_bench")),
    ("CSM1aC_027", "魔法火炬"): ability(battle_effect("ActiveStatus", "burned")),
    ("CSM1aC_062", "充能"): ability(zone("discard", "attach", 1, {"card_type": ["Basic Energy"]}, "self")),
    ("CSM1aC_069", "磁力回路"): ability(zone("hand", "attach", 1, {"card_type": ["Basic Energy", "Special Energy"], "type": "M"}), once=False),
    ("CSM1aC_080", "耐热"): battle_effect("TypeDamageShield", "R"),
    ("CSM1aC_089", "皇家防守"): battle_effect("DamageReduction", 40),
    ("CSM1aC_097", "能量防守"): battle_effect("DamageReduction", 20, True),
    ("CSM1aC_098", "龙之风"): ability(shared("AGust", "opponent"), trigger="active"),
    ("CSM1bC_016", "太阳之恩"): ability(zone("deck", "hand", 1, {"card_type": ["Pokemon"], "type": "G"})),
    ("CSM1bC_052", "松软枕头"): ability(battle_effect("ActiveStatus", "asleep"), trigger="active"),
    ("CSM1bC_062", "全力疾走"): ability(battle_effect("DiscardHandDraw", 4)),
    ("CSM1bC_111", "朋友搜索"): ability(zone("discard", "hand", 2, {"card_type": ["Supporter"]}), trigger="evolve"),
    ("CSM1cC_014", "游泳"): ability(shared("ADeckArrange", 2)),
    ("CSM1cC_020", "冻结水流"): ability(shared("AGust", "opponent", True), trigger="active"),
    ("CSM1cC_024", "强力抽取"): effect("AbilityDiscardDrawAny", 3),
    ("CSM1cC_032", "风魔手里剑"): ability(shared("ACounterEffect", 3), trigger="evolve"),
    ("CSM1cC_194", "风魔手里剑"): ability(shared("ACounterEffect", 3), trigger="evolve"),
    ("CSM1cC_095", "战歌"): battle_effect("ActiveTypeAttackBonus", "N", 20),
    ("CSM1cC_098", "粗糙皮肤"): battle_effect("ReactiveCounters", 3),
}

SHARED_B_ABILITIES = {
    ("抢先进化", "这只宝可梦，如果是后攻玩家的最初回合的话，哪怕刚刚出场也可进行进化。"):
        battle_effect("FirstTurnEvolution"),
    ("电气浮游", "如果这只宝可梦身上附着有能量的话，则这只宝可梦【撤退】所需能量，全部消除。"):
        battle_effect("FreeRetreatWithEnergy"),
    ("洛托引擎", "如果自己的弃牌区中有9张以上（包含9张）「宝可梦道具」的话，则这只宝可梦使用招式所需能量，全部消除。"):
        battle_effect("ToolDiscardAttackCost"),
    ("紧张感", "这只宝可梦，当对手从手牌使出物品或者支援者时，不受其效果影响。"):
        battle_effect("TrainerImmunity"),
}


def card_record(meta, details, identity, effect_id):
    attacks = [{
        "name": row["abilityName"], "text": normalize_texts(row.get("abilityText")),
        "damage": normalize_texts(row.get("abilityDamage")),
        "cost": "".join(ENERGY[s] for s in (row.get("abilityCost") or "").split(",") if s),
        "is_gx_attack": row["abilityName"].endswith("GX"),
    } for row in details.get("abilityItemList") or []]
    abilities = [{
        "name": row["featureName"], "text": normalize_texts(row["featureDesc"]),
    } for row in details.get("cardFeatureItemList") or []]
    kind = KINDS[meta["kind"] if meta["kind"] == "宝可梦" else meta["subtype"]]
    rules = normalize_texts(details.get("ruleText")).split("|")
    return {
        "set_code": meta["product"], "card_index": meta["number"].split("/")[0], "name": meta["name"],
        "card_type": kind, "hp": details.get("hp", 0), "stage": meta["stage"], "evolves_from": meta["parent"],
        "mechanic": "GX" if meta["gx"] else "", "effect_id": effect_id, "rule_identity": identity,
        "attacks": attacks, "abilities": abilities, "energy_type": meta["energy_type"],
        "energy_provides": meta["energy_type"] if kind == "Basic Energy" else "",
        "retreat_cost": details.get("retreatCost", 0), "weakness_energy": ENERGY.get(details.get("weaknessType"), ""),
        "weakness_value": normalize_texts(details.get("weaknessFormula")), "resistance_energy": ENERGY.get(details.get("resistanceType"), ""),
        "resistance_value": normalize_texts(details.get("resistanceFormula")), "regulation_mark": meta["mark"],
        "description": rules[1].strip() if kind == "Tool" else rules[0], "tag": meta["subtype"],
        "source_language": "zh-Hans", "source_provider": "PTCG-CHS-Datasets",
    }


def candidate_recipe(card, effect_override, ability_overrides, known_abilities, attack_overrides=None):
    result = {"attacks": [], "ability": None, "card_effect": None, "pending": []}
    if card["card_type"] != "Pokemon":
        result["card_effect"] = effect_override
        if not effect_override:
            result["pending"].append(card["description"])
        return result
    for move in card["attacks"]:
        recipe = (attack_overrides or {}).get(move["name"]) or attack_recipe(move)
        result["attacks"].append(recipe)
        if recipe is None:
            result["pending"].append(move["name"] + " " + move["text"])
    for feature in card["abilities"]:
        result["ability"] = ability_overrides.get(feature["name"]) or known_abilities.get((feature["name"], feature["text"]))
        if result["ability"] is None:
            result["pending"].append(feature["name"] + " " + feature["text"])
    if len(card["abilities"]) > 1:
        result["pending"].append("多特性")
    return result


def gallery_record(printing, card, meta, playable):
    rules = {k: card[k] for k in (
        "hp", "attacks", "abilities", "energy_type", "retreat_cost", "weakness_energy",
        "weakness_value", "resistance_energy", "resistance_value")}
    rules.update(stage=meta["subtype"], rule=card["description"], parent=card["evolves_from"])
    return {
        "id": printing["id"], "uid": printing["uid"], "group": card["rule_identity"], "name": card["name"],
        "kind": meta["kind"], "element": ELEMENTS[card["energy_type"]], "sub": meta["subtype"],
        "rarity": printing["rarity"], "full_art": False, "reverse": printing["rarity"].endswith("★"),
        "playable": playable, "regulation_mark": "B", "prism_star": meta["prism_star"],
        "rules": rules, "cn_url": DATASET_BASE + printing["image"],
    }


def prepare(source):
    raw = source.read_bytes()
    if sha256(raw).hexdigest() != DATASET_SHA:
        raise ValueError("Unexpected print data digest")
    catalog = json.loads((ROOT / "data/catalog/launch-pool.json").read_text())
    current = json.loads((ROOT / "game/data.json").read_text())
    products = {p["code"] for p in catalog["products"]}
    details = {str(p["id"]): p["details"] for c in json.loads(raw)["collections"]
               if c["commodityCode"] in products for p in c["cards"]}
    metadata = {c["uid"]: c for c in catalog["cards"] if c["mark"] == "B"}
    printings_by_uid = {uid: [] for uid in metadata}
    all_printings = {p["id"]: p for p in catalog["printings"]}
    key_by_uid = {}
    for printing in all_printings.values():
        canonical = all_printings[PRINT_TEXT_CORRECTIONS.get(printing["id"], printing["id"])]
        uid, rules_key = printing["uid"], canonical["source_rules_key"]
        if uid in key_by_uid and key_by_uid[uid] != rules_key:
            raise ValueError(f"Conflicting rules for {uid}")
        key_by_uid[uid] = rules_key
        if uid in metadata:
            printings_by_uid[uid].append(printing)
    existing = {key_by_uid[c["set_code"] + "_" + c["card_index"]]: c for c in current["cards"]}
    known_abilities = {}
    for card in current["cards"]:
        recipe = current["a_effects"].get(card["effect_id"], {})
        for feature in card["abilities"]:
            if recipe.get("ability"):
                known_abilities[feature["name"], feature["text"]] = recipe["ability"]
    known_abilities.update(SHARED_B_ABILITIES)
    trainer_by_key = {key_by_uid[uid]: recipe for uid, recipe in CARD_EFFECTS.items()}
    abilities_by_key = {}
    for (uid, name), recipe in ABILITY_EFFECTS.items():
        abilities_by_key.setdefault(key_by_uid[uid], {})[name] = recipe
    attacks_by_key = {}
    for (uid, name), recipe in ATTACK_EFFECTS.items():
        attacks_by_key.setdefault(key_by_uid[uid], {})[name] = recipe

    cards, recipes, pending, gallery = [], {}, {}, []
    for uid, meta in metadata.items():
        key = key_by_uid[uid]
        old = existing.get(key)
        identity = old["rule_identity"] if old else "launch:" + key
        eid = old["effect_id"] if old else "b:" + key
        printings = printings_by_uid[uid]
        card = card_record(meta, details[printings[0]["id"]], identity, eid)
        recipe = recipes.get(eid)
        if meta["prism_star"] and uid not in PRISM_READY:
            pending[eid] = ["棱镜之星"]
        elif old is None and recipe is None and eid not in pending:
            recipe = candidate_recipe(card, trainer_by_key.get(key), abilities_by_key.get(key, {}), known_abilities, attacks_by_key.get(key, {}))
            if recipe["pending"]:
                pending[eid] = recipe["pending"]
            else:
                recipes[eid] = recipe
        playable = eid not in pending
        if uid=="CSM1cC_125": card["field_pokemon_hp"] = 60
        card["playable"] = playable
        card["prism_star"] = meta["prism_star"]
        cards.append(card)
        gallery.extend(gallery_record(p, card, meta, playable) for p in printings)
    return {"cards": cards, "effects": recipes, "pending": pending, "gallery": gallery}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, required=True)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    content = prepare(args.source)
    path = ROOT / "game/launch-b.json"
    # One record per line keeps card-by-card recipe changes reviewable.
    items = []
    for key, values in content.items():
        if isinstance(values, list):
            rows = [json.dumps(value, ensure_ascii=False) for value in values]
            start, end = "[", "]"
        else:
            rows = [json.dumps(name) + ": " + json.dumps(value, ensure_ascii=False) for name, value in values.items()]
            start, end = "{", "}"
        items.append(f'  "{key}": {start}\n    ' + ",\n    ".join(rows) + f"\n  {end}" if rows else f'  "{key}": {start}{end}')
    output = "{\n" + ",\n".join(items) + "\n}\n"
    if args.check:
        if path.read_text() != output:
            raise SystemExit("B-mark runtime catalog is stale")
    else:
        path.write_text(output)
    print(f'LAUNCH_B cards={len(content["cards"])} printings={len(content["gallery"])} '
          f'playable={sum(c["playable"] for c in content["cards"])} pending={len(content["pending"])}')


if __name__ == "__main__":
    main()
