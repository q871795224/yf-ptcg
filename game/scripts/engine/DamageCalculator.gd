class_name DamageCalculator
extends RefCounted

static var damage_bridge: RefCounted = ClassDB.instantiate("PtcgDamageCalculator") \
	if ClassDB.class_exists("PtcgDamageCalculator") else null


func calculate_damage(
	attacker: PokemonSlot,
	defender: PokemonSlot,
	attack: Dictionary,
	_state: GameState,
	attack_modifier: int = 0,
	attacker_modifier: int = 0,
	defender_modifier: int = 0,
	ignore_weakness: bool = false,
	ignore_resistance: bool = false,
	weakness_value_override: String = "",
	weakness_energy_override: String = ""
) -> int:
	var damage_str := str(attack.get("damage", ""))
	var base_damage := parse_damage(damage_str)
	if base_damage == 0 and damage_str != "0" and attack_modifier == 0 and attacker_modifier == 0:
		return 0
	var attacker_type := attacker.get_energy_type()
	var defender_data := defender.get_card_data()
	var weakness := ""
	var resistance := ""
	if not ignore_weakness:
		var element := weakness_energy_override if not weakness_energy_override.is_empty() else defender_data.weakness_energy
		if not element.is_empty() and element == attacker_type:
			weakness = weakness_value_override if not weakness_value_override.is_empty() else defender_data.weakness_value
	if not ignore_resistance and not defender_data.resistance_energy.is_empty() and defender_data.resistance_energy == attacker_type:
		resistance = defender_data.resistance_value
	if damage_bridge != null:
		return damage_bridge.call("calculate", damage_str, attack_modifier, attacker_modifier,
			defender_modifier, weakness, resistance)

	base_damage += attack_modifier + attacker_modifier
	base_damage = apply_weakness(base_damage, weakness)
	base_damage = apply_resistance(base_damage, resistance)
	return maxi(0, base_damage + defender_modifier)


func parse_damage(damage_str: String) -> int:
	var cleaned: String = damage_str.strip_edges()
	if cleaned == "":
		return 0
	return _extract_first_int(cleaned)


func apply_weakness(damage: int, value: String) -> int:
	var cleaned: String = value.strip_edges()
	var amount: int = _extract_first_int(cleaned)
	if amount <= 0:
		return damage
	if "+" in cleaned:
		return damage + amount
	return damage * amount


func apply_resistance(damage: int, value: String) -> int:
	var reduction: int = _extract_first_int(value)
	if reduction > 0:
		return damage - reduction
	return damage


func apply_damage_to_slot(slot: PokemonSlot, damage: int) -> void:
	var counters: int = (damage / 10) * 10
	slot.damage_counters += counters


func check_knockout(slot: PokemonSlot) -> bool:
	return slot.is_knocked_out()


func _extract_first_int(text: String) -> int:
	var digits := ""
	var started := false
	for i: int in text.length():
		var ch: String = text.substr(i, 1)
		if ch >= "0" and ch <= "9":
			digits += ch
			started = true
		elif started:
			break
	return int(digits) if digits != "" else 0
