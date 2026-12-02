extends "res://AZoneEffect.gd"
## Limited private deck inspection, with explicit placement of the unchosen cards.
var look_count: int
var rest: String
var bottom: bool
var sleep_after: bool

func _init(look: int,maximum_cards: int,criteria: Dictionary={},dest:="hand",remaining:="shuffle",targets:="field",from_bottom:=false,sleep:=false) -> void:
	super("deck",dest,maximum_cards,criteria,targets)
	look_count=look; rest=remaining; bottom=from_bottom; sleep_after=sleep

func acting_side(card: CardInstance,state: GameState) -> int:
	return 1-card.owner_index if filters.get("opponent_deck",false) else super.acting_side(card,state)

func cards(card: CardInstance,state: GameState) -> Array:
	var deck:=state.players[acting_side(card,state)].deck
	return deck.slice(maxi(0,deck.size()-look_count)) if bottom else deck.slice(0,look_count)

func build_steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	var steps:=super.build_steps(card,state)
	for step: Dictionary in steps:
		step.visible_scope="own_deck_bottom" if bottom else ("opponent_deck_top" if filters.get("opponent_deck",false) else "own_deck_top")
		step.title="查看牌库下方的卡牌" if bottom else "查看牌库上方的卡牌"
	return steps

func followups(card: CardInstance,state: GameState,ctx: Dictionary) -> Array[Dictionary]:
	var steps:=super.followups(card,state,ctx)
	if rest in ["order_top","order_bottom"] and ctx.has("a_zone_cards"):
		var remaining:=cards(card,state)
		for chosen: CardInstance in ctx.a_zone_cards: remaining.erase(chosen)
		if not remaining.is_empty(): steps.append({"id":"b_look_rest","title":"依次选择剩余卡牌的放置顺序","items":remaining,"min_select":remaining.size(),"max_select":remaining.size(),"force_confirm":true,"allow_cancel":false})
	return steps

func resolve(card: CardInstance,state: GameState,ctx: Dictionary) -> void:
	var player:=state.players[acting_side(card,state)]
	var looked:=cards(card,state)
	var legal:=legal_cards(card,state)
	var selected: Array=[]
	for chosen: Variant in ctx.get("a_zone_cards",[]):
		if chosen in legal and chosen not in selected and selected.size()<maximum: selected.append(chosen)
	for chosen: CardInstance in selected:
		if destination=="hand":
			_move_public_cards_to_hand_with_log(state,acting_side(card,state),[chosen],card,"effect")
		elif destination=="discard":
			player.deck.erase(chosen)
			player.discard_card(chosen)
		elif destination=="attach":
			var target: PokemonSlot=null
			if target_scope=="self":
				for source: PokemonSlot in field_targets(card,state): target=source
			elif target_scope=="one_field":
				if not ctx.get("a_zone_target",[]).is_empty(): target=ctx.a_zone_target[0]
			else:
				for assignment: Dictionary in ctx.get("a_zone_assign",[]):
					if assignment.source==chosen: target=assignment.target
			if target in field_targets(card,state):
				player.deck.erase(chosen)
				chosen.face_up=true
				target.attached_energy.append(chosen)
	var remaining: Array=[]
	for chosen: CardInstance in looked:
		if chosen in player.deck and chosen not in selected: remaining.append(chosen)
	if rest=="discard":
		for chosen: CardInstance in remaining:
			player.deck.erase(chosen)
			player.discard_card(chosen)
	elif rest=="shuffle": player.shuffle_deck()
	elif rest in ["order_top","order_bottom"]:
		var ordered: Array=ctx.get("b_look_rest",[])
		if ordered.size()==remaining.size() and ordered.all(func(value: Variant): return value in remaining):
			for chosen: CardInstance in remaining: player.deck.erase(chosen)
			if rest=="order_top":
				for index in range(ordered.size()-1,-1,-1): player.deck.push_front(ordered[index])
			else: player.deck.append_array(ordered)
	if sleep_after:
		for source: PokemonSlot in state.players[card.owner_index].get_all_pokemon():
			if source.get_top_card()==card: _apply_special_status(source,"asleep",state)
