extends ColorRect
signal continued

func setup(board: Control) -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	color=Color("#122536f5")
	for side in 2:
		var top:=side==1
		var y:=155. if top else 695.
		var panel:=Panel.new()
		add_child(panel)
		panel.position=Vector2(22,y)
		panel.size=Vector2(496,350)
		panel.add_theme_stylebox_override("panel",board.box(Color("#25475a" if top else "#32646b"),20))
		var cover:=cover_card(board,side)
		board.art(panel,board.texture(cover),Rect2(24,48 if top else 72,158,221))
		var portrait: String=board.battle_portraits[side]
		board.art(panel,load("res://assets/trainers/"+portrait+".png"),Rect2(244,37 if top else 63,220,250))
		var label: Label=board.caption(panel,board.battle_names[side],Rect2(16,285 if top else 8,464,50),30)
		label.set_meta("intro_side",side)
		board.caption(panel,cover.name,Rect2(12,12 if top else 305,194,32),16)
	board.caption(self,"VS",Rect2(110,534,320,106),74)
	board.button(self,"开始对战",Rect2(132,1095,276,60),func(): continued.emit())

func cover_card(board: Control,side: int) -> CardData:
	var counts: Dictionary=board.game.chosen if side==0 else board.game.opponent_deck
	if counts.is_empty(): counts=board.spec.legacy_deck
	var best: CardData
	var score:=-1
	for uid: String in counts:
		if not board.records.has(uid): continue
		var card:=CardData.from_dict(board.records[uid])
		if card.card_type!="Pokemon": continue
		var rank:=card.hp+(500 if card.mechanic=="GX" else 0)
		if rank>score: best=card; score=rank
	return best
