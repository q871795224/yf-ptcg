extends "res://Board.gd"
## A repeatable, in-memory fixture for collection move previews.

const RAILGUN := preload("res://assets/vfx-preview/vikavolt-railgun.png")
const RAILGUN_START := Vector2(43,59)
const RAILGUN_END := Vector2(146,55)
const RAILGUN_HIT := 15.0
const RAILGUN_FRAMES := 36.0
const RAILGUN_FPS := 24.0

var selected_card: CardData
var selected_face: Dictionary
var active_target: PokemonSlot

func new_match(_staged:=false) -> void:
	# Build the fixture before rendering so the board has the normal A-era presentation ports.
	testing=true
	game=Practice.new(spec,true)
	game.gsm.register_a_effects(spec)
	records[selected_card.get_uid()]=selected_face
	var cards:=get_node("/root/CardDatabase")
	var players:=game.gsm.game_state.players
	if not PlainFace.TINT.has(selected_card.energy_type): selected_card.energy_type="C"
	players[0].active_pokemon=game.make_slot(selected_card,0)
	var energy: CardData=cards.get_card("CSM1DC","LIG")
	for i in 4:
		players[0].active_pokemon.attached_energy.append(CardInstance.create(energy,0))
	active_target=game.make_slot(cards.get_card("CSM1aC","090"),1)
	players[1].active_pokemon=active_target
	dealt=true
	refresh()

func player_input() -> bool:
	return false

func render_board() -> void:
	super.render_board()
	for child in hud.get_children():
		if child is Button and child.text=="记录": child.hide()
	caption(hud,"招式试放",Rect2(149,11,176,44),22,true)
	if busy: return
	button(hud,"返回",Rect2(12,14,72,36),func(): leave_board.emit())
	for index in selected_card.attacks.size():
		board_move_button(str(selected_card.attacks[index].name),index,preview_move.bind(index),true,"")
	if selected_card.attacks.is_empty():
		caption(hud,"这张卡没有可试放的招式",Rect2(35,555,470,38),21,true)

func preview_move(index: int) -> void:
	if busy: return
	active_target.damage_counters=0
	render_board()
	var visual:=attack_visual(0,index)
	var damage:=maxi(0,str(visual.move.get("damage","")).to_int())
	active_target.damage_counters=mini(damage,active_target.get_card_data().hp)
	visual.preview_damage=damage
	visual.railgun=selected_card.name=="锹农炮虫GX" and visual.move.name=="超电磁炮"
	await animate_attack(visual)

func attack_hits(visual: Dictionary,_outcomes: Array) -> Array[Dictionary]:
	if int(visual.preview_damage)<=0: return []
	return [{"plane":6,"amount":visual.preview_damage,"railgun":visual.railgun}]

func play_impact(hit: Dictionary,saved: Dictionary,element: String,_show_burst:=true) -> void:
	if not hit.railgun:
		await super.play_impact(hit,saved,element)
		return
	var origin:=table.bounds(planes[0]).get_center()
	var destination:=table.bounds(planes[6]).get_center()
	var travel:=destination-origin
	var axis:=RAILGUN_END-RAILGUN_START
	var effect:=Node2D.new()
	hud.add_child(effect)
	effect.position=origin
	effect.rotation=travel.angle()-axis.angle()
	effect.scale=Vector2.ONE*travel.length()/axis.length()
	var sprite:=Sprite2D.new()
	effect.add_child(sprite)
	sprite.texture=RAILGUN
	sprite.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	sprite.hframes=6
	sprite.vframes=6
	sprite.centered=false
	sprite.position=-RAILGUN_START
	var timeline:=create_tween()
	timeline.tween_method(set_railgun_frame.bind(sprite),0.0,RAILGUN_HIT,RAILGUN_HIT/RAILGUN_FPS)
	await timeline.finished
	timeline=create_tween()
	timeline.tween_method(set_railgun_frame.bind(sprite),RAILGUN_HIT,RAILGUN_FRAMES,(RAILGUN_FRAMES-RAILGUN_HIT)/RAILGUN_FPS)
	timeline.tween_callback(effect.queue_free)
	await super.play_impact(hit,saved,element,false)
	if timeline.is_running(): await timeline.finished

func set_railgun_frame(frame: float,sprite: Sprite2D) -> void:
	sprite.frame=mini(floori(frame),int(RAILGUN_FRAMES)-1)

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not busy:
		get_viewport().set_input_as_handled()
		leave_board.emit()
