extends RefCounted
## Raw attack damage is evaluated before weakness, resistance, tools and defensive effects.

static func evaluate(recipe: Dictionary, attacker: PokemonSlot, defender: PokemonSlot,
		state: GameState, flipper: CoinFlipper, processor: EffectProcessor, preview:=false) -> int:
	var base := int(recipe.get("base", 0))
	match str(recipe.get("kind", "fixed")):
		"coin":
			if preview:
				return base + int(recipe.count) * int(recipe.per_heads) / 2
			for i in int(recipe.count):
				if flipper.flip(): base += int(recipe.per_heads)
		"coin_until_tails":
			if preview: return base + int(recipe.per_heads)
			while flipper.flip(): base += int(recipe.per_heads)
		"coin_energy":
			var count:=0
			for energy: CardInstance in attacker.attached_energy:
				var types:=processor.get_energy_types(energy,state)
				if str(recipe.type)=="ANY" or str(recipe.type) in types or "ANY" in types: count+=processor.get_energy_colorless_count(energy,state)
			if preview: return base+count*int(recipe.per_heads)/2
			for n in count:
				if flipper.flip(): base+=int(recipe.per_heads)
		"self_damage":
			base += attacker.damage_counters / 10 * int(recipe.per_counter)
		"defender_energy":
			for card: CardInstance in defender.attached_energy:
				base += processor.get_energy_colorless_count(card, state) * int(recipe.per_energy)
		"own_basic_energy_cards":
			for energy: CardInstance in attacker.attached_energy:
				if energy.card_data.card_type=="Basic Energy" and energy.card_data.energy_provides==recipe.type:
					base+=int(recipe.per_card)
		"defender_damaged":
			if defender.damage_counters > 0: base += int(recipe.bonus)
		"defender_evolved":
			if defender.get_card_data().is_evolution_pokemon(): base += int(recipe.bonus)
		"coin_table":
			var bonuses: Array=recipe.bonuses
			if preview: return base+int((int(bonuses[0])+3*int(bonuses[1])+3*int(bonuses[2])+int(bonuses[3]))/8.0)
			var heads:=0
			for i in 3:
				if flipper.flip(): heads+=1
			base+=int(bonuses[heads])
		"condition":
			var valid:=false
			match str(recipe.condition):
				"self_damaged": valid=attacker.damage_counters>0
				"bench_damaged":
					for target: PokemonSlot in slots("own_bench",attacker,defender,state):
						if target.damage_counters>0: valid=true
				"stadium": valid=state.stadium_card!=null
				"defender_status": valid=defender.has_any_status()
				"tool": valid=not attacker.get_attached_tools().is_empty()
				"fairy_charm":
					for tool: CardInstance in attacker.get_attached_tools():
						if tool.card_data.name.contains("妖精坠饰"): valid=true
				"opponent_ultra_beast":
					for target: PokemonSlot in state.players[1-attacker.get_top_card().owner_index].get_all_pokemon():
						if target.get_card_data().is_ultra_beast(): valid=true
				"stadium_name": valid=state.stadium_card!=null and state.stadium_card.get_name()==recipe.name
				"lost_lightning":
					for energy: CardInstance in state.players[attacker.get_top_card().owner_index].lost_zone:
						if energy.is_energy() and (energy.card_data.energy_provides=="L" or energy.card_data.energy_type=="L"): valid=true
				"defender_basic": valid=defender.get_card_data().is_basic_pokemon()
				"defender_gx": valid=defender.get_card_data().mechanic in ["GX","EX"]
				"defender_type": valid=defender.get_energy_type()==str(recipe.type)
				"defender_status_named": valid=defender.status_conditions.get(str(recipe.status),false)
				"self_undamaged": valid=attacker.damage_counters==0
				"self_counter_threshold": valid=attacker.damage_counters>=int(recipe.threshold)*10
				"defender_lower_hp": valid=processor.get_effective_remaining_hp(defender,state)<processor.get_effective_remaining_hp(attacker,state)
				"opponent_prizes_equal": valid=state.players[defender.get_top_card().owner_index].prizes.size()==int(recipe.count)
				"own_prizes_equal": valid=state.players[attacker.get_top_card().owner_index].prizes.size()==int(recipe.count)
				"own_hand_empty": valid=state.players[attacker.get_top_card().owner_index].hand.is_empty()
				"second_player_first_turn":
					var owner:=attacker.get_top_card().owner_index
					valid=owner!=state.first_player_index and state.is_first_turn_for_player(owner)
				"own_hand_larger": valid=state.players[attacker.get_top_card().owner_index].hand.size()>state.players[defender.get_top_card().owner_index].hand.size()
				"supporter_played":
					var owner:=attacker.get_top_card().owner_index
					for action: GameAction in processor._get_bound_game_state_machine().action_log:
						if action.turn_number!=state.turn_number or action.player_index!=owner or action.action_type!=GameAction.ActionType.PLAY_TRAINER: continue
						if action.data.get("trainer_type")=="Supporter" and (not recipe.has("name") or action.data.get("card_name")==recipe.name):
							valid=true
				"evolved_this_turn":
					var stack:=attacker.pokemon_stack
					valid=attacker.turn_evolved==state.turn_number and stack.size()>1 and stack[-2].get_name()==recipe.name
				"opponent_field_has_type":
					for target: PokemonSlot in state.players[defender.get_top_card().owner_index].get_all_pokemon():
						if target.get_energy_type()==recipe.type: valid=true
				"entered_active": valid=attacker.entered_active_from_bench_this_turn(state.turn_number)
				"opponent_gx": valid=processor._get_bound_game_state_machine().gx_used[1-attacker.get_top_card().owner_index]
				"own_knocked_out": valid=state.was_knocked_out_during_opponents_previous_turn(attacker.get_top_card().owner_index)
				"own_attack_damage_knockout": valid=not state.shared_turn_flags.get("attack_damage_knockout_names:%d:%d" % [attacker.get_top_card().owner_index,state.turn_number-1],[]).is_empty()
			if valid: base+=int(recipe.bonus)
		"energy_count", "pokemon_count", "counters":
			var units:=0
			for target: PokemonSlot in slots(str(recipe.scope),attacker,defender,state):
				match str(recipe.kind):
					"energy_count":
						for energy: CardInstance in target.attached_energy:
							if recipe.get("basic",false) and energy.card_data.card_type!="Basic Energy": continue
							var types:=processor.get_energy_types(energy,state)
							if recipe.has("type") and str(recipe.type) not in types and "ANY" not in types: continue
							if recipe.has("types"):
								var matches:=false
								for type: String in types:
									if type in recipe.types or type=="ANY": matches=true
								if not matches: continue
							units+=processor.get_energy_colorless_count(energy,state)
					"pokemon_count":
						if recipe.get("evolved",false) and not target.get_card_data().is_evolution_pokemon(): continue
						if recipe.get("ultra_beast",false) and not target.get_card_data().is_ultra_beast(): continue
						if recipe.has("type") and target.get_energy_type()!=str(recipe.type): continue
						if recipe.has("name") and target.get_card_data().name!=str(recipe.name): continue
						if recipe.has("name_contains") and not target.get_card_data().name.contains(str(recipe.name_contains)): continue
						units+=1
					"counters": units+=target.damage_counters/10
			base+=units*int(recipe.per_unit)
		"prizes":
			var owner:=attacker.get_top_card().owner_index
			var side:=owner if recipe.side=="self" else 1-owner
			var count:=state.players[side].prizes.size()
			if recipe.taken:
				count=0
				for action: GameAction in processor._get_bound_game_state_machine().action_log:
					if action.action_type==GameAction.ActionType.TAKE_PRIZE and action.player_index==side: count+=int(action.data.get("count",0))
			base+=count*int(recipe.per_unit)
		"opponent_prizes_last_turn":
			for action: GameAction in processor._get_bound_game_state_machine().action_log:
				if action.action_type==GameAction.ActionType.TAKE_PRIZE and action.player_index!=attacker.get_top_card().owner_index and action.turn_number==state.turn_number-1: base+=int(action.data.get("count",0))*int(recipe.per_unit)
		"discard", "hand_trainers":
			var owner:=attacker.get_top_card().owner_index
			var player:=state.players[owner if recipe.get("side","")=="self" else 1-owner]
			for card: CardInstance in (player.hand if recipe.kind=="hand_trainers" else player.discard_pile):
				if recipe.kind=="hand_trainers" and card.card_data.card_type not in ["Item","Supporter","Tool","Stadium"]: continue
				if recipe.has("card_type") and card.card_data.card_type!=str(recipe.card_type): continue
				if recipe.has("name") and card.card_data.name!=str(recipe.name): continue
				base+=int(recipe.per_unit)
		"lost_pokemon":
			for card: CardInstance in state.players[attacker.get_top_card().owner_index].lost_zone:
				if card.card_data.is_pokemon() and not card.card_data.prism_star: base+=int(recipe.per_unit)
		"opponent_hand":
			for card: CardInstance in state.players[1-attacker.get_top_card().owner_index].hand:
				if (recipe.filter=="Energy" and card.is_energy()) or card.card_data.card_type==recipe.filter:
					base+=int(recipe.bonus)
					break
		"bench_types":
			var types: Dictionary={}
			for target: PokemonSlot in slots("own_bench",attacker,defender,state): types[target.get_energy_type()]=true
			base+=types.size()*int(recipe.per_unit)
		"attached_tools":
			for target: PokemonSlot in slots(str(recipe.scope),attacker,defender,state):
				base+=target.get_attached_tools().size()*int(recipe.per_unit)
		"energy_types":
			var types: Dictionary={}
			var source: Array=attacker.attached_energy if recipe.scope=="self" else state.players[attacker.get_top_card().owner_index].discard_pile
			for card: CardInstance in source:
				if card.card_data.card_type=="Basic Energy": types[card.card_data.energy_provides]=true
			base+=mini(types.size(),int(recipe.get("max_types",types.size())))*int(recipe.per_unit)
		"defender_retreat": base+=processor.get_effective_retreat_cost(defender,state)*int(recipe.per_unit)
		"defender_statuses":
			for value: bool in defender.status_conditions.values():
				if value: base+=int(recipe.per_unit)
	return maxi(0,mini(base,int(recipe.get("maximum",base))))

static func slots(scope: String,attacker: PokemonSlot,defender: PokemonSlot,state: GameState) -> Array:
	var owner:=attacker.get_top_card().owner_index
	match scope:
		"self": return [attacker]
		"defender": return [defender]
		"both_active": return [attacker,defender]
		"own_field": return state.players[owner].get_all_pokemon()
		"opponent_field": return state.players[1-owner].get_all_pokemon()
		"own_bench": return state.players[owner].bench
		"opponent_bench": return state.players[1-owner].bench
		"both_bench": return state.players[owner].bench+state.players[1-owner].bench
		"both_field": return state.players[owner].get_all_pokemon()+state.players[1-owner].get_all_pokemon()
	return []
