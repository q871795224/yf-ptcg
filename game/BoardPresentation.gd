extends RefCounted
## Queue public consequences before rebuilding the board. The engine has
## already resolved them; this layer never moves game cards or consumes RNG.
var board: Control
var game: RefCounted
var cursor:=0
var coin_cursor:=0
var spots: Dictionary={}
var events: Array=[]
var knockouts: Array=[]
var switches: Array=[]
var coins: Array=[]
var checks: Array=[]
var evolutions: Array=[]
var energy_exits: Array=[]
var coin_label:=""

func _init(owner: Control) -> void: board=owner

func field() -> Dictionary:
	var result: Dictionary={}
	for side in 2:
		for slot: PokemonSlot in board.game.gsm.game_state.players[side].get_all_pokemon():
			var index: int=board.slot_index(slot,side)
			result[slot.get_instance_id()]={"slot":slot,"card":slot.get_top_card(),"depth":slot.pokemon_stack.size(),"plane":index,"side":side,"hp":board.remaining_hp(slot),"energy":slot.attached_energy.duplicate()}
	return result

func rendered() -> void:
	if game!=board.game:
		game=board.game
		coin_cursor=game.gsm.coin_flipper.consumed.size()
	spots=field()
	for saved: Dictionary in spots.values():
		saved.rect=board.table.bounds(board.planes[saved.plane])
		saved.energy_types=saved.energy.map(func(card: CardInstance): return game.gsm.effect_processor.get_energy_type(card,game.gsm.game_state))
	cursor=game.gsm.action_log.size()

func pending() -> bool:
	if game!=board.game: return false
	events.clear(); knockouts.clear(); switches.clear(); coins.clear(); checks.clear(); evolutions.clear(); energy_exits.clear()
	var log_: Array=game.gsm.action_log.slice(cursor)
	for entry: GameAction in log_:
		if entry.data.has("presentation_trainer"): events.append(entry)
		checks.append_array(entry.data.get("presentation_status",[]))
	var current:=field()
	for id: int in spots:
		var saved: Dictionary=spots[id]
		for i in saved.energy.size():
			var card: CardInstance=saved.energy[i]
			# Knockout moves the rest of the slot together with its card.
			if card in saved.slot.attached_energy: continue
			var destination:=energy_destination(card,current)
			if destination.is_equal_approx(Vector2.ZERO): continue
			var kind: String=saved.energy_types[i]
			var types: Array=[]
			for code: String in saved.energy_types:
				if code not in types: types.append(code)
			var spacing:=34 if saved.rect.size.x<100 else 46
			var from: Vector2=Vector2(saved.rect.position.x+10+types.find(kind)*spacing,saved.rect.end.y-5)
			energy_exits.append({"code":kind,"from":from,"to":destination})
		if current.has(id):
			if current[id].depth>saved.depth: evolutions.append({"before":saved,"after":current[id]})
			continue
		for entry: GameAction in log_:
			if entry.action_type==GameAction.ActionType.KNOCKOUT and entry.player_index==saved.side and entry.data.get("pokemon_name")==saved.card.get_name():
				knockouts.append(saved)
				break
	for side in 2:
		var active: PokemonSlot=game.gsm.game_state.players[side].active_pokemon
		if active==null: continue
		var id:=active.get_instance_id()
		if not spots.has(id) or int(spots[id].plane)==side*6: continue
		for saved: Dictionary in spots.values():
			if saved.side==side and (saved.plane==side*6 or saved.slot==active) and current.has(saved.slot.get_instance_id()):
				var moving: Dictionary=saved.duplicate()
				moving.target=current[saved.slot.get_instance_id()].plane
				switches.append(moving)
	if board.pending_attack_visual.is_empty() and (game.interaction==null or game.interaction.kind not in ["attack","granted_attack"]):
		coins=game.gsm.coin_flipper.consumed.slice(coin_cursor)
	coin_label=""
	var labels:=PackedStringArray()
	for detail: Dictionary in game.gsm.coin_flipper.details.slice(coin_cursor):
		var status: String=detail.get("status_condition","")
		if board.Status.NAMES.has(status) and str(board.Status.NAMES[status]) not in labels: labels.append(board.Status.NAMES[status])
	if not labels.is_empty(): coin_label=" / ".join(labels)+" · 恢复判定"
	return not events.is_empty() or not knockouts.is_empty() or not switches.is_empty() or not coins.is_empty() or not checks.is_empty() or not evolutions.is_empty() or not energy_exits.is_empty()

func play() -> void:
	board.busy=true
	board.ai_timer.stop()
	board.clear(board.modal)
	for child in board.hud.get_children():
		if child is Button or child is Label: child.hide()
	# Mark events before the first await so refresh cannot enqueue them twice.
	cursor=game.gsm.action_log.size()
	coin_cursor=game.gsm.coin_flipper.consumed.size()
	for entry: GameAction in events:
		var uid: String=entry.data.presentation_trainer
		if not board.records.has(uid): continue
		var intro:=preload("res://TrainerIntro.gd").new()
		board.add_child(intro)
		intro.name="TrainerIntro"
		await intro.play(board.records[uid],board.typeface,board.texture(CardData.from_dict(board.records[uid]))).finished
		intro.queue_free()
	if not coins.is_empty(): await board.show_attack_coins(coins,coin_label)
	for change: Dictionary in checks: await status_check(change)
	for evolution: Dictionary in evolutions: await evolve(evolution)
	if not energy_exits.is_empty(): await animate_energy_exits()
	for saved: Dictionary in knockouts: await knockout(saved)
	if not switches.is_empty(): await swap()
	board.render_board()
	board.busy=false
	board.refresh()

func energy_destination(card: CardInstance,current: Dictionary) -> Vector2:
	for target: Dictionary in current.values():
		if card in target.energy:
			var rect: Rect2=board.table.bounds(board.planes[target.plane])
			return rect.position+Vector2(10,rect.size.y-5)
	for player: PlayerState in game.gsm.game_state.players:
		var offset:=2 if player.player_index==0 else 0
		if card in player.discard_pile: return board.table.bounds(board.piles[offset+1]).get_center()
		if card in player.deck: return board.table.bounds(board.piles[offset]).get_center()
		if card in player.hand: return Vector2(270,1054 if player.player_index==0 else 155)
		if card in player.lost_zone: return Vector2(515 if player.player_index==0 else 25,840 if player.player_index==0 else 360)
	return Vector2.ZERO

func animate_energy_exits() -> void:
	var tween: Tween=board.create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE)
	var sprites: Array[TextureRect]=[]
	for event: Dictionary in energy_exits:
		var emblem: Texture2D=board.energy_icons.get(event.code,board.energy_icons.C)
		var icon: TextureRect=board.art(board.modal,emblem,Rect2(event.from-Vector2(17,17),Vector2(34,34)))
		icon.name="EnergyExit%d"%sprites.size()
		icon.pivot_offset=Vector2(17,17)
		icon.modulate.a=0.
		var delay:=minf(.36,.09*sprites.size())
		sprites.append(icon)
		tween.tween_property(icon,"modulate:a",1.,.12).set_delay(delay)
		tween.tween_property(icon,"position",event.to-Vector2(17,17),.60).set_delay(delay+.08)
		tween.tween_property(icon,"scale",Vector2.ONE*.48,.42).set_delay(delay+.26)
		tween.tween_property(icon,"modulate:a",0.,.22).set_delay(delay+.46)
	await tween.finished
	for icon: TextureRect in sprites: icon.queue_free()

func status_check(change: Dictionary) -> void:
	if not spots.has(int(change.slot_id)): return
	var saved: Dictionary=spots[int(change.slot_id)].duplicate()
	saved.hp=change.before_hp
	var words:=PackedStringArray()
	if change.damage>0:
		for key: String in ["poisoned","burned"]:
			if change.before.get(key,false): words.append(board.Status.NAMES[key])
	for key: String in board.Status.NAMES:
		if change.before.get(key,false) and not change.after.get(key,false): words.append(str(board.Status.NAMES[key])+"已解除")
	var title: Label=board.caption(board.modal,("我方 · " if change.side==0 else "对手 · ")+" / ".join(words),Rect2(24,176,492,58),23,true)
	title.name="StatusResolution"
	if change.damage>0: await board.play_impact({"plane":saved.plane,"amount":change.damage},saved,"")
	await board.get_tree().create_timer(.55).timeout
	title.queue_free()

func evolve(change: Dictionary) -> void:
	var saved: Dictionary=change.before
	var current: Dictionary=change.after
	var effect:=preload("res://CardArrival.gd").new()
	board.add_child(effect)
	var tween: Tween=effect.play(Rect2(220,969,102,142),saved.rect,board.texture(current.card.card_data),false,board.energy_icons.C,false,board.spec.effect)
	effect.landed.connect(func(): board.planes[saved.plane].texture=board.make_face(board.records[current.card.card_data.get_uid()],true))
	await tween.finished
	effect.queue_free()

func hide_spot(saved: Dictionary) -> void:
	board.planes[saved.plane].hide()
	for child in board.hud.get_children():
		if child.get_meta("slot_id",-1)==saved.slot.get_instance_id(): child.hide()

func knockout(saved: Dictionary) -> void:
	hide_spot(saved)
	var card: TextureRect=board.art(board.modal,board.texture(saved.card.card_data),saved.rect)
	card.name="KnockoutCard"
	card.pivot_offset=card.size*.5
	var side:=int(saved.side)
	var destination: Rect2=board.table.bounds(board.piles[3 if side==0 else 1])
	var tween: Tween=board.create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_property(card,"rotation",-.13,.055)
	tween.tween_property(card,"rotation",.13,.075)
	tween.tween_property(card,"rotation",-1.45 if side==0 else 1.45,.24)
	tween.parallel().tween_property(card,"position:y",card.position.y-24.,.24)
	tween.tween_interval(.10)
	tween.tween_property(card,"position",destination.get_center()-card.size*.5,.42).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(card,"scale",Vector2.ONE*.25,.42)
	tween.parallel().tween_property(card,"modulate:a",0.,.42).set_delay(.1)
	await tween.finished
	card.queue_free()

func swap() -> void:
	var tween: Tween=board.create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var sprites: Array=[]
	var live:=field()
	for saved: Dictionary in switches:
		hide_spot(saved)
		var target: Dictionary=live[saved.slot.get_instance_id()]
		var centre:=Vector2(270,719 if saved.side==0 else 427) if target.plane==saved.side*6 else Vector2(270+(target.plane-saved.side*6-1-(game.gsm.game_state.players[saved.side].bench.size()-1)*.5)*87,892 if saved.side==0 else 254)
		# Use the real projected board geometry for both ends.
		var plane: Sprite3D=board.planes[target.plane]
		var transform:=plane.transform
		board.table.pose(plane,centre,166 if target.plane==saved.side*6 else 80)
		var dest: Rect2=board.table.bounds(plane)
		plane.transform=transform
		var sprite: TextureRect=board.art(board.modal,board.texture(saved.card.card_data),saved.rect)
		sprite.name="SwitchCard%d"%sprites.size()
		sprites.append(sprite)
		tween.tween_property(sprite,"position",dest.position,.64)
		tween.tween_property(sprite,"size",dest.size,.64)
		tween.tween_property(sprite,"rotation",.07 if saved.plane==saved.side*6 else -.07,.28)
		tween.tween_property(sprite,"rotation",0.,.28).set_delay(.36)
	await tween.finished
	for sprite in sprites: sprite.queue_free()
