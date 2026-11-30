extends Control

const Starters=preload("res://AdventureStarters.gd")
const Store=preload("res://LocalStore.gd")
const BATTLE:="user://a-adventure-match-v1.save"
const STOPS:=["劲敌","捕虫少年","精英训练家","林间商店","登山客","遗迹调查员","劲敌再战","山麓补给站","岩峰道馆"]
const GOODS:=["1334","1356","1340"]
const SUMMIT_GOODS:=["1344","1351","1367"]
const PRIZES:={2:"1334",3:"1356",5:"1336",6:"1344",7:"1367"}
const BADGE:="岩峰徽章"
const TRAINERS:=["barry","bugcatcher","acetrainer","","hiker","ruinmaniac","barry","","roark"]
const NAMES:=["阿驯","捕虫少年","精英训练家","","登山客","遗迹调查员","阿驯","","瓢太"]
const GIVEN_NAMES:=["晴川","小枫","千夏","小遥","阿澈","朝阳","小葵","星野"]
var host: Control
var run: Dictionary

var restarting:=false
var page_back: Callable
var modal_back: Callable
var previous_quit_on_back:=true

func setup(lobby: Control,from_home:=false) -> void:
	host=lobby
	previous_quit_on_back=get_tree().quit_on_go_back
	get_tree().quit_on_go_back=false
	get_window().go_back_requested.connect(system_back,CONNECT_DEFERRED)
	if not host.packs.readable:
		var panel: Panel=host.dialog("冒险存档暂时无法读取或保存",245)
		host.button(panel,"返回",32,135,385,54,host.home)
		page_back=host.home
		modal_back=host.home
		return
	run=host.packs.state.get("adventure",{})
	if run.is_empty():
		var next: Dictionary=host.packs.state.duplicate(true)
		next.adventure=fresh_run()
		if not save(next): return
	if from_home and run.has("deck"): menu()
	else: continue_run()

func _exit_tree() -> void:
	get_tree().quit_on_go_back=previous_quit_on_back
	if get_window().go_back_requested.is_connected(system_back):
		get_window().go_back_requested.disconnect(system_back)

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		system_back()

func system_back() -> void:
	if not is_inside_tree(): return
	if host.route_edit:
		host.leave_deck()
	elif host.overlay.get_child_count()>0:
		if modal_back.is_valid(): modal_back.call()
		else: host.reset(host.overlay)
	elif page_back.is_valid(): page_back.call()

func frame(back: Callable) -> void:
	host.reset(self)
	host.reset(host.overlay)
	modal_back=Callable()
	page_back=back
	host.collection_background(self,"训练家冒险",back)

func fresh_run() -> Dictionary:
	var offers: Array=[]
	var leads: Array=[]
	var indices:=range(Starters.FRONTS.size())
	indices.shuffle()
	for index: int in indices:
		var lead: String=Starters.LEADS[index]
		if lead in leads: continue
		leads.append(lead)
		offers.append(index)
		if offers.size()==3: break
	return {"offers":offers,"step":0,"coins":0,"sold":[]}

func menu() -> void:
	restarting=false
	run=host.packs.state.adventure
	frame(host.home)
	var step:=int(run.step)
	var progress: String="第一章　·　已通关"
	if step<=STOPS.size(): progress="第 %d 关　·　%s"%[step,STOPS[step-1]]
	var lead: Dictionary=host.by_id[Starters.LEADS[run.starter]]
	var panel: Panel=host.collection_panel(self,24,156,492,426)
	display_card(panel,lead,Rect2(16,37,203,315))
	host.label(panel,str(run.get("player_name","训练家")),239,49,233,56,27,host.NAVY,true)
	host.label(panel,progress,239,123,243,52,20,host.TEAL)
	host.label(panel,"起始牌组",239,201,235,40,18,host.TEAL)
	host.label(panel,lead.name,239,239,238,55,23,host.NAVY,true)
	host.button(panel,"查看出战牌组",233,321,229,57,current_deck)
	host.button(self,"继续冒险",32,639,476,73,continue_run,true)
	host.button(self,"重新开始冒险",32,747,476,63,begin_restart)

func begin_restart() -> void:
	restarting=true
	run=fresh_run()
	welcome()

func continue_run() -> void:
	if not run.has("player_name"):
		welcome()
		return
	var saved:=Store.read(BATTLE)
	if has_current_battle(saved) and saved.has("winner"): resolve(int(saved.winner))
	else: show_route()

func save(next: Dictionary) -> bool:
	if not host.packs.commit(next):
		var panel: Panel=host.dialog("冒险进度保存失败",245)
		host.button(panel,"返回",32,135,385,54,host.home)
		return false
	run=next.adventure
	return true

func has_current_battle(saved: Dictionary) -> bool:
	return run.has("battle_seed") and saved.get("seed",-1)==run.battle_seed

func show_route() -> void:
	if not run.has("player_name"):
		welcome()
		return
	if not run.has("deck"):
		frame(welcome)
		host.label(self,"选择起始牌组",31,120,470,62,36,host.NAVY,true)
		for i in 3:
			var index:=int(run.offers[i])
			var card: Dictionary=host.by_id[Starters.LEADS[index]]
			var panel: Panel=host.collection_panel(self,25,223+i*270,490,241)
			display_card(panel,card,Rect2(12,12,198,216))
			host.label(panel,card.name,223,21,252,66,23,host.NAVY,true)
			host.label(panel,card.element+"属性　·　60 张",224,99,248,45,19)
			host.button(panel,"查看牌组",224,166,242,52,preview.bind(index))
		return
	frame(menu)
	host.label(self,"起始牌组　"+str(host.by_id[Starters.LEADS[run.starter]].name),35,1120,470,46,19,host.TEAL)
	var step:=int(run.step)
	if step>STOPS.size():
		chapter_complete()
		return
	var lead_id: String=Starters.GYM_LEAD if step>=8 else Starters.LEADS[run.starter]
	if step not in [4,8,9]:
		lead_id=Starters.LEADS[enemy_pair(step)[0]]
	var lead: Dictionary=host.by_id[lead_id]
	route_header(lead,"第一章　·　第 %d 关"%step,STOPS[step-1],"代币　%d"%int(run.coins))
	if not host.packs.pending(true).is_empty():
		host.button(self,"继续查看首胜卡包",35,645,470,74,func(): host.pack_room(true),true)
	elif run.get("reward_due",false):
		host.button(self,"领取首胜补充包",35,645,470,74,func(): host.pack_room(true),true)
	elif run.has("prize"):
		var prize: Dictionary=host.by_id[run.prize]
		host.label(self,"选择战后奖励",35,578,450,55,24,host.NAVY,true)
		host.button(self,"领取 "+str(prize.name),35,650,470,66,claim.bind(true),true)
		host.button(self,"领取 3 枚代币",35,740,470,66,claim.bind(false))
	elif step in [4,8]:
		shop()
		return
	else:
		portrait(self,TRAINERS[step-1],Rect2(30,520,108,125))
		var caption: String=NAMES[step-1]+"　·　"+str(lead.name)


		host.label(self,caption,143,564,379,62,21,host.NAVY,true)
		if step==9:
			host.label(self,"胜利奖励　"+BADGE,33,628,474,43,20,host.TEAL)
		var action: String="继续挑战" if run.has("battle_seed") else "开始挑战"
		host.button(self,action,36,681,468,74,battle,true)
	if not run.has("battle_seed"):
		host.button(self,"调整冒险牌组",36,927,468,65,host.edit_route_deck)

func portrait(parent: Control,key: String,rect: Rect2) -> void:
	var sprite: TextureRect=host.picture(parent,load("res://assets/trainers/"+key+".png"),rect.position.x,rect.position.y,rect.size.x,rect.size.y)
	sprite.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST

func welcome() -> void:
	frame(menu if restarting or run.has("deck") else host.home)
	portrait(self,"oak",Rect2(103,112,334,334))
	var panel: Panel=host.collection_panel(self,27,463,486,278)
	host.label(panel,"大木博士",25,18,430,52,27,host.TEAL,true)
	var speech: Label=host.label(panel,"山路尽头就是岩峰道馆。阿驯已经领到了牌组，正等着和你交手呢。出发前，先告诉我你的名字吧！",25,70,436,177,24)
	if run.has("deck"): speech.text="欢迎回来！我在整理这次道馆挑战的对战记录。你的训练家名该怎么写？"
	speech.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var field:=LineEdit.new()
	host.place(self,field,32,786,315,67)
	host.style_input(field)
	field.max_length=12
	field.placeholder_text="训练家名"
	field.text=run.get("player_name",GIVEN_NAMES.pick_random())
	host.button(self,"随机取名",357,786,151,67,func(): field.text=GIVEN_NAMES.filter(func(n): return n!=field.text).pick_random())
	var submit: Button=host.button(self,"继续冒险" if run.has("deck") else "领取起始牌组",32,895,476,70,func():
		var chosen:=field.text.strip_edges()
		if chosen.is_empty(): return
		if restarting:
			run.player_name=chosen
			show_route()
		else:
			var next: Dictionary=host.packs.state.duplicate(true)
			next.adventure.player_name=chosen
			if save(next): continue_run()
	,true)
	field.text_changed.connect(func(value: String): submit.disabled=value.strip_edges().is_empty())

func display_card(parent: Control,card: Dictionary,rect: Rect2) -> void:
	var face: Control=host.make_face(card)
	parent.add_child(face)
	face.size=face.FACE
	var factor:=minf(rect.size.x/face.size.x,rect.size.y/face.size.y)
	face.scale=Vector2.ONE*factor
	face.position=rect.position+(rect.size-face.size*factor)*.5
	face.mouse_filter=Control.MOUSE_FILTER_IGNORE
	face.bind(host.template_data(card),host.theme.default_font)

func route_header(card: Dictionary,chapter: String,title: String,detail: String) -> void:
	var panel: Panel=host.collection_panel(self,22,126,496,390)
	display_card(panel,card,Rect2(15,23,246,344))
	host.label(panel,chapter,278,74,208,50,19,host.TEAL)
	host.label(panel,title,277,137,210,66,29,host.NAVY,true)
	host.label(panel,detail,278,245,206,51,21,host.TEAL)

func enemy_pair(step: int) -> Array:
	if step==7: return run.enemies[0]
	return run.enemies[step-1 if step<=3 else step-2]

func chapter_complete() -> void:
	var lead: Dictionary=host.by_id[Starters.GYM_LEAD]
	route_header(lead,"第一章　·　通关","岩峰道馆","馆主已击败")
	var panel: Panel=host.collection_panel(self,26,550,488,280)
	# An enamel mountain pin with a gold rim and two rock faces.
	badge_shape(panel,[Vector2(95,36),Vector2(149,66),Vector2(144,142),Vector2(95,178),Vector2(46,142),Vector2(41,66)],Color("#bc934e"))
	badge_shape(panel,[Vector2(95,44),Vector2(140,71),Vector2(135,138),Vector2(95,167),Vector2(55,138),Vector2(50,71)],Color("#2b5358"))
	badge_shape(panel,[Vector2(53,131),Vector2(97,69),Vector2(137,131)],Color("#eadbb5"))
	badge_shape(panel,[Vector2(97,69),Vector2(137,131),Vector2(103,131),Vector2(88,109)],Color("#b59566"))
	host.label(panel,run.badges[0],170,53,302,65,36,host.NAVY,true)
	host.label(panel,"第 1 枚道馆徽章",170,121,299,54,22,host.TEAL)
	host.label(panel,"已战胜岩峰道馆馆主",35,211,418,55,24)
	host.button(self,"返回首页",32,871,476,70,host.home,true)

func badge_shape(panel: Panel,points: PackedVector2Array,tint: Color) -> void:
	var shape:=Polygon2D.new()
	shape.polygon=points
	shape.color=tint
	panel.add_child(shape)

func deck_panel(title: String,cards: Dictionary) -> Panel:
	var panel: Panel=host.dialog(title,960,536)
	var values: Array=[]
	for id: String in cards: values.append(host.by_id[id])
	host.card_grid(panel,values,Rect2(12,91,512,709),func(_card): pass,cards)
	modal_back=host.reset.bind(host.overlay)
	host.button(panel,"返回",18,849,108,65,modal_back)
	return panel

func current_deck() -> void:
	deck_panel("当前出战牌组",run.deck)

func preview(index: int) -> void:
	var panel:=deck_panel(host.by_id[Starters.LEADS[index]].name,Starters.deck(index,Starters.PARTNERS[index]))
	host.button(panel,"选择这副",148,849,368,65,confirm_restart.bind(index) if restarting else choose.bind(index),true)

func confirm_restart(index: int) -> void:
	var panel: Panel=host.dialog("替换上次冒险？",348)
	var detail: Label=host.label(panel,"使用%s从第 1 关重新开始。上次冒险的持有卡牌、关卡、代币和徽章将一起重置。个人收藏会保留。"%host.by_id[Starters.LEADS[index]].name,26,91,400,153,21)
	detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	modal_back=preview.bind(index)
	host.button(panel,"返回选牌",23,252,182,59,modal_back)
	host.button(panel,"确认重新开始",220,252,209,59,choose.bind(index),true)

func choose(index: int) -> void:
	if run.has("deck") or index not in run.offers: return
	var next: Dictionary=host.packs.state.duplicate(true)
	var deck:=Starters.deck(index,Starters.PARTNERS[index])
	var enemies: Array=[]
	for i in 3:
		var candidates:=range(Starters.FRONTS.size())
		if i==0: candidates=candidates.filter(func(n: int): return Starters.LEADS[n]!=Starters.LEADS[index])
		var front: int=candidates.pick_random()
		enemies.append([front,Starters.PARTNERS[front] if i==0 else randi_range(0,19)])
	next.adventure=run.duplicate(true)
	next.adventure.merge({"starter":index,"step":1,"deck":deck,"counts":deck.duplicate(),"enemies":enemies},true)
	if save(next):
		if restarting and FileAccess.file_exists(BATTLE): DirAccess.remove_absolute(BATTLE)
		restarting=false
		host.reset(host.overlay)
		show_route()

func battle() -> void:
	if run.step not in [1,2,3,5,6,7,9] or run.get("reward_due",false) or run.has("prize") or not host.packs.pending(true).is_empty(): return
	if not host.deck_ready(run.deck) or not host.owns_route_deck(run.deck):
		host.deck_notice("冒险牌组需满 60 张")
		return
	if not run.has("battle_seed"):
		var next: Dictionary=host.packs.state.duplicate(true)
		next.adventure.battle_seed=randi()
		if not save(next): return
	var snapshot:=Store.read(BATTLE)
	if not has_current_battle(snapshot):
		var opponent: Dictionary=Starters.GYM_DECK
		if run.step!=9:
			var pair:=enemy_pair(run.step)
			opponent=Starters.rival_rematch(pair[0],pair[1]) if run.step==7 else Starters.deck(pair[0],pair[1])
		snapshot={"seed":run.battle_seed,"deck":host.counts_by_uid(run.deck),"opponent":host.counts_by_uid(opponent)}
	host.launch(snapshot,true,BATTLE)

func resolve(winner: int) -> void:
	if not run.has("battle_seed"): return
	var next: Dictionary=host.packs.state.duplicate(true)
	next.adventure.erase("battle_seed")
	if winner==0:
		var step:=int(run.step)
		next.adventure.step=step+1
		next.adventure.coins+=2
		if step==1: next.adventure.reward_due=true
		elif step==9: next.adventure.badges=[BADGE]
		else: next.adventure.prize=PRIZES[step]
	if save(next):
		if FileAccess.file_exists(BATTLE): DirAccess.remove_absolute(BATTLE)
		show_route()

func claim(card: bool) -> void:
	if not run.has("prize"): return
	var next: Dictionary=host.packs.state.duplicate(true)
	if card: next.adventure.counts[run.prize]=int(run.counts.get(run.prize,0))+1
	else: next.adventure.coins+=3
	next.adventure.erase("prize")
	if save(next): show_route()

func shop() -> void:
	var summit: bool=run.step==8
	if summit:
		host.label(self,"馆主主力　"+str(host.by_id[Starters.GYM_LEAD].name),32,556,480,44,23,host.NAVY,true)
		host.label(self,"备战区的宝可梦越多，凶神恶煞GX 伤害越高。",32,603,480,46,19)
	else:
		host.label(self,"每种商品限购一张",32,577,476,48,21,host.TEAL)
	var catalog: Array=SUMMIT_GOODS if summit else GOODS
	for i in catalog.size():
		var id: String=catalog[i]
		var sold: bool=id in run.sold
		var title: String=host.by_id[id].name+("　已购" if sold else "　·　2 代币")
		var button: Button=host.button(self,title,32,665+i*72,476,60,buy.bind(id))
		button.disabled=sold or run.coins<2
	host.button(self,"调整冒险牌组",32,913,476,62,host.edit_route_deck)
	host.button(self,"前往岩峰道馆" if summit else "前往第 5 关",32,1000,476,68,leave_shop.bind(int(run.step)),true)

func leave_shop(step: int) -> void:
	if run.step!=step or step not in [4,8] or run.has("prize"): return
	var next: Dictionary=host.packs.state.duplicate(true)
	if step==4:
		# 0.19.5 saves already contain the original rival and the first two trainers.
		for i in 2:
			next.adventure.enemies.append([randi_range(0,Starters.FRONTS.size()-1),randi_range(0,Starters.BACKS.size()-1)])
	next.adventure.step=step+1
	if save(next): show_route()

func buy(id: String) -> void:
	if run.step not in [4,8] or run.has("prize") or id in run.sold or run.coins<2: return
	var catalog: Array=SUMMIT_GOODS if run.step==8 else GOODS
	if id not in catalog: return
	var next: Dictionary=host.packs.state.duplicate(true)
	next.adventure.sold.append(id)
	next.adventure.coins-=2
	next.adventure.counts[id]=int(run.counts.get(id,0))+1
	if save(next): show_route()
