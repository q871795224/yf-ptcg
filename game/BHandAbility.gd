extends BaseEffect
var rule: String
func _init(kind: String) -> void: rule=kind
func can_use_from_hand(card: CardInstance,state: GameState) -> bool:
	if state.phase!=GameState.GamePhase.MAIN or state.current_player_index!=card.owner_index or card not in state.players[card.owner_index].hand: return false
	if rule=="minior": return state.players[card.owner_index].active_pokemon!=null and not preload("res://scripts/engine/BenchLimitHelper.gd").is_bench_full(state,state.players[card.owner_index])
	return rule=="trumbeak"
func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	if rule!="trumbeak": return []
	var top:=state.players[1-card.owner_index].deck.slice(0,1)
	return [{"id":"b_trumbeak_top","title":"查看对手牌库顶；可选择将支援者放逐","items":top if not top.is_empty() and top[0].card_data.card_type=="Supporter" else [],"card_items":top,"min_select":0,"max_select":1 if not top.is_empty() and top[0].card_data.card_type=="Supporter" else 0,"force_confirm":true,"allow_cancel":false,"visible_scope":"opponent_deck_top"}]
func execute_from_hand(card: CardInstance,targets: Array,state: GameState) -> void:
	if not can_use_from_hand(card,state): return
	var player:=state.players[card.owner_index]
	player.hand.erase(card)
	card.face_up=true
	if rule=="minior":
		var incoming:=PokemonSlot.new()
		incoming.pokemon_stack.append(card)
		incoming.turn_played=state.turn_number
		player.bench.append(incoming)
		_switch_active_with_bench(state,card.owner_index,incoming,"minior_starfall")
	elif rule=="trumbeak":
		player.lost_zone.append(card)
		var selected: Array=get_interaction_context(targets).get("b_trumbeak_top",[])
		var opponent:=state.players[1-card.owner_index]
		if selected.size()==1 and not opponent.deck.is_empty() and selected[0]==opponent.deck[0] and selected[0].card_data.card_type=="Supporter":
			opponent.deck.erase(selected[0])
			selected[0].face_up=true
			opponent.lost_zone.append(selected[0])
