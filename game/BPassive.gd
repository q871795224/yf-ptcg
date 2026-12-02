extends RefCounted
## B-era continuous effects and alternate wins share the engine's normal hooks.

class UnownVictory extends BaseEffect:
	var condition: String
	func _init(kind: String) -> void: condition=kind
	func can_use_ability(source: PokemonSlot,state: GameState) -> bool:
		var owner:=source.get_top_card().owner_index
		if state.current_player_index!=owner or state.players[owner].active_pokemon!=source: return false
		var player:=state.players[owner]
		match condition:
			"hand": return player.hand.size()>=35
			"damage":
				var total:=0
				for target: PokemonSlot in player.bench: total+=target.damage_counters
				return total>=660
			"lost":
				var count:=0
				for card: CardInstance in state.players[1-owner].lost_zone:
					if card.card_data.card_type=="Supporter": count+=1
				return count>=12
		return false
	func execute_ability(source: PokemonSlot,_index: int,_targets: Array,state: GameState) -> void:
		if not can_use_ability(source,state): return
		var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
		processor._get_bound_game_state_machine()._trigger_game_over(source.get_top_card().owner_index,"未知图腾的特性")

class BurningSpirit extends BaseEffect:
	func burn_damage_total_for(source: PokemonSlot,target: PokemonSlot,state: GameState) -> int:
		var owner:=source.get_top_card().owner_index
		return 60 if target==state.players[1-owner].active_pokemon else 20

class WeatherGuard extends BaseEffect:
	func removes_team_weakness(target: PokemonSlot) -> bool: return target.get_energy_type()=="G"

class UltraBeastShield extends BaseEffect:
	func prevents_team_damage(source: PokemonSlot,attacker: PokemonSlot,defender: PokemonSlot,state: GameState) -> bool:
		if attacker.get_top_card().owner_index==source.get_top_card().owner_index or not attacker.get_card_data().is_ultra_beast(): return false
		var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
		for energy: CardInstance in defender.attached_energy:
			var types:=processor.get_energy_types(energy,state)
			if "G" in types or "ANY" in types: return true
		return false

class Schooling extends BaseEffect:
	func get_team_hp_modifier(_source: PokemonSlot,target: PokemonSlot,_state: GameState) -> int:
		return 20 if target.get_card_data().name=="弱丁鱼GX" else 0
	func get_attack_modifier_for_attacker(_source: PokemonSlot,attacker: PokemonSlot,state: GameState,defender: PokemonSlot) -> int:
		var owner:=attacker.get_top_card().owner_index
		return 20 if attacker.get_card_data().name=="弱丁鱼GX" and defender==state.players[1-owner].active_pokemon else 0

class TyrantHeart extends BaseEffect:
	func enabled(source: PokemonSlot,state: GameState) -> bool:
		var owner:=source.get_top_card().owner_index
		return state.players[owner].get_all_pokemon().size()<=state.players[1-owner].get_all_pokemon().size()
	func get_attack_modifier_for_attacker(source: PokemonSlot,attacker: PokemonSlot,state: GameState,defender: PokemonSlot) -> int:
		return 60 if source==attacker and enabled(source,state) and defender==state.players[1-source.get_top_card().owner_index].active_pokemon else 0
	func get_defense_modifier_for_defender(source: PokemonSlot,defender: PokemonSlot,state: GameState) -> int:
		return -30 if source==defender and enabled(source,state) else 0

class DoubleTools extends BaseEffect:
	func get_tool_limit(_source: PokemonSlot,_state: GameState) -> int: return 2

class Sturdy extends BaseEffect:
	func try_prevent_attack_knockout(defender: PokemonSlot,_attacker: PokemonSlot,state: GameState,previous_damage: int,processor: EffectProcessor) -> bool:
		if previous_damage!=0 or not processor.is_effectively_knocked_out(defender,state): return false
		defender.damage_counters=processor.get_effective_max_hp(defender,state)-10
		return true

class EarthAura extends BaseEffect:
	func ignores_attack_weakness_resistance() -> bool: return true

class MetagrossExtend extends BaseEffect:
	func preserves_steven_turn(source: PokemonSlot,state: GameState) -> bool:
		return source==state.players[source.get_top_card().owner_index].active_pokemon

class MetalSymbol extends BaseEffect:
	func protects_status_target(target: PokemonSlot,state: GameState) -> bool:
		var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
		for energy: CardInstance in target.attached_energy:
			var types:=processor.get_energy_types(energy,state)
			if "M" in types or "ANY" in types: return true
		return false

class BurningEnergy extends BaseEffect:
	func can_execute(_card: CardInstance,_state: GameState) -> bool: return true
	func execute(card: CardInstance,_targets: Array,state: GameState) -> void:
		state.shared_turn_flags.b_burning_energy={"owner":card.owner_index,"turn":state.turn_number}

class FreezingGaze extends BaseEffect:
	func is_freezing_gaze() -> bool: return true

class MysteriousBuzz extends BaseEffect:
	func is_mysterious_buzz() -> bool: return true

class Harmonics extends BaseEffect:
	func is_harmonics() -> bool: return true

class VoltageStart extends BaseEffect:
	func allows_setup_when_second() -> bool: return true
