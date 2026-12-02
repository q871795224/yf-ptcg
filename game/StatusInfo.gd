extends RefCounted
const NAMES={"confused":"混乱","poisoned":"中毒","burned":"灼伤","asleep":"睡眠","paralyzed":"麻痹"}
const BADGES={"poisoned":"毒","burned":"灼","asleep":"睡","paralyzed":"麻"}
const RULES={
	"confused":"使用招式前投币。正面正常攻击；反面攻击失败，自己受到 30 点伤害。",
	"poisoned":"每次双方回合之间的宝可梦检查，受到 10 点伤害，无需投币。卡牌效果可能增加此伤害。",
	"burned":"每次回合之间先受到 20 点伤害，再投币；正面解除灼伤，反面保留。卡牌效果可能增加此伤害。",
	"asleep":"不能攻击或撤退。每次回合之间投币，正面醒来，反面继续睡眠。",
	"paralyzed":"不能攻击或撤退，在自己的下一个回合结束时解除，无需投币。"
}

static func active(slot: PokemonSlot) -> Array:
	var result: Array=[]
	for key: String in NAMES:
		if slot.status_conditions.get(key,false): result.append(key)
	return result

static func names(slot: PokemonSlot) -> String:
	var result: PackedStringArray=[]
	for key: String in active(slot): result.append(NAMES[key])
	return " / ".join(result)
