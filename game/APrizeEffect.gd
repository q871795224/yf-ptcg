extends BaseEffect
var rule: String
func _init(kind: String) -> void: rule=kind

func candidates(card: CardInstance,state: GameState) -> Array:
	var result: Array=[]
	var side:=1-card.owner_index if rule=="peek" else card.owner_index
	for chosen: CardInstance in state.players[side].prizes:
		if rule in ["peek","gladion"] and chosen.face_up: continue
		result.append(chosen)
	return result

func can_execute(card: CardInstance,state: GameState) -> bool:
	# Gladion exchanges the physical Supporter with a prize; a copied effect has no such card.
	if rule=="gladion" and card.has_meta("b_supporter_copy_proxy"): return false
	return not candidates(card,state).is_empty()

func steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	if rule not in ["peek","gladion","take"]: return []
	var items:=candidates(card,state)
	if items.is_empty(): return []
	var labels: Array[String]=[]
	for i in items.size(): labels.append(items[i].get_name() if rule=="gladion" or items[i].face_up else "奖赏卡 %d" % (i+1))
	return [{"id":"a_prize_card","title":"选择奖赏卡","items":items,"labels":labels,"min_select":1,"max_select":1,"force_confirm":true,"allow_cancel":false,"visible_scope":"own_prizes_revealed" if rule=="gladion" else "prizes_hidden"}]

func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]: return steps(card,state)
func build_ucis_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]: return steps(card,state)
func build_ucis_followup_attack_interaction_steps_spec_steps(_card: CardInstance,_attack: Dictionary,_state: GameState,ctx: Dictionary) -> Array[Dictionary]:
	if rule!="peek" or not ctx.has("a_prize_card"): return []
	return [{"id":"a_prize_reveal","title":"查看选中的奖赏卡","items":ctx.a_prize_card,"min_select":0,"max_select":0,"allow_cancel":false,"force_confirm":true}]

func resolve(card: CardInstance,state: GameState,ctx: Dictionary) -> void:
	var player:=state.players[card.owner_index]
	match rule:
		"reveal":
			state.shared_turn_flags["a_public_prizes_"+str(card.owner_index)]=true
			for prize: CardInstance in player.prizes: prize.face_up=true
		"reset":
			var count:=player.prizes.size()
			player.deck.append_array(player.prizes)
			player.prizes.clear()
			player.shuffle_deck()
			var fresh: Array[CardInstance]=[]
			for n in mini(count,player.deck.size()):
				var prize: CardInstance=player.deck.pop_front()
				prize.face_up=bool(state.shared_turn_flags.get("a_public_prizes_"+str(card.owner_index),false))
				fresh.append(prize)
			player.set_prizes(fresh)
		"add_opponent":
			var enemy:=state.players[1-card.owner_index]
			var layout:=enemy.get_prize_layout()
			for n in mini(2,enemy.deck.size()):
				var prize: CardInstance=enemy.deck.pop_front()
				prize.face_up=bool(state.shared_turn_flags.get("a_public_prizes_"+str(1-card.owner_index),false))
				enemy.prizes.append(prize); layout.append(prize)
		"take":
			for chosen: CardInstance in ctx.get("a_prize_card",[]):
				if chosen in player.prizes:
					player.take_prize_card(chosen)
					var machine=state.shared_turn_flags.get("_draw_effect_processor")._get_bound_game_state_machine()
					machine._log_action(GameAction.ActionType.TAKE_PRIZE,card.owner_index,machine._build_prize_action_data(card.owner_index,[chosen]),"拿取 1 张奖赏卡")
					break
		"gladion":
			var selected: Array=ctx.get("a_prize_card",[])
			if selected.is_empty() or selected[0] not in candidates(card,state): return
			var chosen: CardInstance=selected[0]
			var layout:=player.get_prize_layout()
			var index:=layout.find(chosen)
			player.prizes.erase(chosen); chosen.face_up=true; player.hand.append(chosen)
			card.face_up=false; player.prizes.append(card); layout[index]=card
			var hidden: Array=[]
			var positions: Array=[]
			for i in layout.size():
				if layout[i] is CardInstance and not layout[i].face_up: hidden.append(layout[i]); positions.append(i)
			player.shuffle_cards(hidden,"a_gladion_prizes")
			for i in positions.size(): layout[positions[i]]=hidden[i]

func execute(card: CardInstance,targets: Array,state: GameState) -> void: resolve(card,state,get_interaction_context(targets))
func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
	if applies_to_attack_index(index): resolve(attacker.get_top_card(),state,get_attack_interaction_context())
