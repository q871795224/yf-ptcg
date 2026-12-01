extends Control

const Starters=preload("res://AdventureStarters.gd")
const Store=preload("res://LocalStore.gd")
const Rewards=preload("res://AdventureRewards.gd")
const Economy=preload("res://CardEconomy.gd")
const BATTLE:="user://a-adventure-match-v1.save"
const STOPS:=["劲敌","捕虫少年","精英训练家","林间商店","登山客","遗迹调查员","劲敌再战","山麓补给站","尼比道馆"]
const GOODS:=["1334","1356","1340"]
const SUMMIT_GOODS:=["1344","1351","1367"]
const PRIZES:={2:"1334",3:"1356",5:"1336",6:"1344",7:"1367"}
const BADGE:="灰色徽章"
const TRAINERS:=["blue","bugcatcher","acetrainer","","hiker","ruinmaniac","blue","","brock"]
const NAMES:=["青绿","捕虫少年","精英训练家","","登山客","遗迹调查员","青绿","","小刚"]
const GIVEN_NAMES:=["晴川","小枫","千夏","小遥","阿澈","朝阳","小葵","星野"]
var host: Control
var run: Dictionary

const PREMIUM=Economy.PREMIUM
var shelf:="精选"
var restarting:=false
var page_back: Callable
var modal_back: Callable
var previous_quit_on_back:=true
const PLAYER_PORTRAITS:=["red","leaf","ethan","lyra"]
const PORTRAIT_NAMES:=["赤红","叶子","阿响","琴音"]
var chosen_portrait:="red"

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
	if step<=STOPS.size(): progress="第 %d 关　·　%s"%[step,"岩峰道馆" if legacy_gym(run) else STOPS[step-1]]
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
	host.button(self,"更换训练家形象",32,846,476,63,welcome)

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
	run=host.packs.state.adventure
	return true

func has_current_battle(saved: Dictionary) -> bool:
	return run.has("battle_seed") and saved.get("seed",-1)==run.battle_seed

static func legacy_gym(data: Dictionary) -> bool:
	return data.get("gym_leader","")=="roark" or "岩峰徽章" in data.get("badges",[]) or (data.step==9 and data.has("battle_seed") and not data.has("gym_leader"))

static func trainer_name(data: Dictionary) -> String:
	if legacy_gym(data) and data.step==9: return "瓢太"
	return NAMES[int(data.step)-1]

func gym_deck() -> Dictionary:
	return Starters.ROARK_DECK if legacy_gym(run) else Starters.GYM_DECK

func gym_lead() -> Dictionary:
	return host.by_id[Starters.ROARK_LEAD if legacy_gym(run) else Starters.GYM_LEAD]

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
	var step:=int(run.step)
	if run.has("reward_offers"):
		reward_choices()
		return
	if run.has("prize"):
		var prize: Dictionary=host.by_id[run.prize]
		host.label(self,"选择战后奖励",35,142,470,60,30,host.NAVY,true)
		display_card(self,prize,Rect2(122,249,296,415))
		host.button(self,"查看奖励卡牌",35,702,470,58,reward_inspect.bind(prize,show_route))
		host.button(self,"领取 "+str(prize.name),35,806,470,66,claim.bind(true),true)
		host.button(self,"领取 3 枚金币",35,911,470,66,claim.bind(false))
		return
	if step>STOPS.size():
		chapter_complete()
		return
	if step in [4,8] and not run.has("prize"):
		shop()
		return
	var opponent: Dictionary=gym_deck()
	if step!=9:
		var pair:=enemy_pair(step)
		opponent=Starters.rival_rematch(pair[0],pair[1]) if step==7 else Starters.deck(pair[0],pair[1])
	versus(opponent)

func signature(deck: Dictionary) -> Dictionary:
	var best: Dictionary={}
	var rank:=-1
	for id: String in deck:
		var card: Dictionary=host.by_id[id]
		if card.kind!="宝可梦" or int(deck[id])<=0: continue
		var score:=int(card.rules.hp)+(500 if str(card.name).ends_with("GX") else 0)+int(deck[id])*5
		if score>rank: best=card; rank=score
	return best

func versus(opponent: Dictionary) -> void:
	var enemy:=signature(opponent)
	var own:=signature(run.deck)
	var upper: Panel=host.collection_panel(self,23,126,494,316)
	upper.name="OpponentRegion"
	display_card(upper,enemy,Rect2(20,23,190,270))
	host.label(upper,trainer_name(run),233,19,245,50,29,host.NAVY,true)
	portrait(upper,"roark" if legacy_gym(run) else TRAINERS[int(run.step)-1],Rect2(246,75,210,218))
	var vs: Label=host.label(self,"VS",180,453,180,76,52,host.TEAL,true)
	vs.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var lower: Panel=host.collection_panel(self,23,542,494,316)
	lower.name="PlayerRegion"
	host.label(lower,str(run.player_name),18,19,242,50,29,host.NAVY,true)
	portrait(lower,str(run.get("player_portrait","red")),Rect2(32,75,210,218))
	display_card(lower,own,Rect2(284,23,190,270))
	var caption:="继续挑战" if run.has("battle_seed") else "开始战斗"
	var action: Callable=battle
	if not host.packs.pending(true).is_empty(): caption="继续查看首胜卡包"; action=func(): host.pack_room(true)
	elif run.get("reward_due",false): caption="领取首胜补充包"; action=func(): host.pack_room(true)
	host.button(self,caption,36,889,468,69,action,true)
	if not run.has("battle_seed"): deck_buttons(983)
	var total:=0
	for count: int in run.counts.values(): total+=count
	var resources: Label=host.label(self,"持有 %d 张　　金币 %d"%[total,int(run.coins)],28,1080,484,48,22,host.NAVY,true)
	resources.name="AdventureResources"
	resources.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT


func portrait(parent: Control,key: String,rect: Rect2) -> void:
	var sprite: TextureRect=host.picture(parent,load("res://assets/trainers/"+key+".png"),rect.position.x,rect.position.y,rect.size.x,rect.size.y)
	sprite.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST

func welcome() -> void:
	frame(menu if restarting or run.has("deck") else host.home)
	portrait(self,"oak",Rect2(197,112,146,170))
	var panel: Panel=host.collection_panel(self,27,285,486,200)
	host.label(panel,"大木博士",25,18,430,52,27,host.TEAL,true)
	var speech: Label=host.label(panel,"青绿正等着和你交手呢！选一个训练家形象，再告诉我你的名字吧。",25,70,436,117,24)
	if run.has("deck"): speech.text="欢迎回来！我在整理这次道馆挑战的对战记录。你的训练家名该怎么写？"
	speech.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	chosen_portrait=str(run.get("player_portrait","red"))
	var choices: Array[Button]=[]
	for i in PLAYER_PORTRAITS.size():
		var key: String=PLAYER_PORTRAITS[i]
		var pick: Button=host.button(self,"✓ "+PORTRAIT_NAMES[i] if key==chosen_portrait else PORTRAIT_NAMES[i],24+i*130,666,122,54,func(): pass)
		pick.set_meta("portrait",key)
		choices.append(pick)
		portrait(self,key,Rect2(24+i*130,501,122,152))
		var image_pick:=Button.new()
		host.place(self,image_pick,24+i*130,501,122,152)
		image_pick.flat=true
		image_pick.pressed.connect(func(): pick.pressed.emit())
		pick.pressed.connect(func():
			chosen_portrait=key
			for j in choices.size(): choices[j].text=("✓ " if PLAYER_PORTRAITS[j]==key else "")+PORTRAIT_NAMES[j])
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
			run.player_portrait=chosen_portrait
			show_route()
		else:
			var next: Dictionary=host.packs.state.duplicate(true)
			next.adventure.player_name=chosen
			next.adventure.player_portrait=chosen_portrait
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
	route_header(gym_lead(),"第一章　·　通关","岩峰道馆" if legacy_gym(run) else "尼比道馆","馆主已击败")
	var panel: Panel=host.collection_panel(self,26,550,488,280)
	# An enamel mountain pin with a gold rim and two rock faces.
	badge_shape(panel,[Vector2(95,36),Vector2(149,66),Vector2(144,142),Vector2(95,178),Vector2(46,142),Vector2(41,66)],Color("#bc934e"))
	badge_shape(panel,[Vector2(95,44),Vector2(140,71),Vector2(135,138),Vector2(95,167),Vector2(55,138),Vector2(50,71)],Color("#2b5358"))
	badge_shape(panel,[Vector2(53,131),Vector2(97,69),Vector2(137,131)],Color("#eadbb5"))
	badge_shape(panel,[Vector2(97,69),Vector2(137,131),Vector2(103,131),Vector2(88,109)],Color("#b59566"))
	host.label(panel,run.badges[0],170,53,302,65,36,host.NAVY,true)
	host.label(panel,"第 1 枚道馆徽章",170,121,299,54,22,host.TEAL)
	if run.has("gym_gift"):
		host.label(panel,"已领取　"+str(host.by_id[run.gym_gift].name),24,211,447,55,22)
	else:
		host.button(panel,"选择馆主赠卡",24,203,440,58,gift_list,true)
	deck_buttons(877)
	host.button(self,"返回首页",32,988,476,64,host.home)

func badge_shape(panel: Panel,points: PackedVector2Array,tint: Color) -> void:
	var shape:=Polygon2D.new()
	shape.polygon=points
	shape.color=tint
	panel.add_child(shape)

func deck_panel(title: String,cards: Dictionary,pick:=Callable()) -> Panel:
	var panel: Panel=host.dialog(title,960,536)
	var values: Array=[]
	for id: String in cards: values.append(host.by_id[id])
	host.card_grid(panel,values,Rect2(12,91,512,709),pick if pick.is_valid() else reward_inspect,cards)
	modal_back=host.reset.bind(host.overlay)
	host.button(panel,"返回",18,849,108,65,modal_back)
	return panel

func gift_list() -> void:
	if run.step!=10 or run.has("gym_gift"): return
	deck_panel("从馆主牌组中选一张",gym_deck(),gift_detail)

func gift_detail(card: Dictionary) -> void:
	var view: Control=host.inspect_card(card)
	modal_back=view.dismiss
	view.dismissed.connect(func(): modal_back=host.reset.bind(host.overlay))
	host.button(view,"领取这张",250,1010,260,62,take_gift.bind(str(card.id)),true)
	host.button(view,"返回选择",28,1010,185,62,view.dismiss)

func take_gift(id: String) -> void:
	if run.step!=10 or run.has("gym_gift") or id not in gym_deck(): return
	var next: Dictionary=host.packs.state.duplicate(true)
	next.adventure.gym_gift=id
	next.adventure.counts[id]=int(run.counts.get(id,0))+1
	if save(next): show_route()

func deck_buttons(y: int) -> void:
	host.button(self,"调整冒险牌组",20,y,260,62,host.edit_route_deck)
	host.button(self,"切换牌组 · %d"%int(run.get("slot",1)),291,y,226,62,deck_slots)

func deck_slots() -> void:
	var panel: Panel=host.dialog("本次冒险的牌组",506,490)
	var active:=int(run.get("slot",1))
	var others: Dictionary=run.get("other_decks",{})
	for slot in range(1,4):
		var caption:="牌组 %d　·　"%slot
		if slot==active: caption+="当前出战"
		elif others.has(str(slot)): caption+="切换出战"
		else: caption+="复制当前牌组"
		var choice: Button=host.button(panel,caption,27,103+(slot-1)*91,436,69,switch_slot.bind(slot))
		choice.disabled=slot==active
	modal_back=host.reset.bind(host.overlay)
	host.button(panel,"返回",27,410,436,62,modal_back)

func switch_slot(slot: int) -> void:
	var active:=int(run.get("slot",1))
	if run.has("battle_seed") or slot==active or slot not in range(1,4): return
	var next: Dictionary=host.packs.state.duplicate(true)
	var others: Dictionary=next.adventure.get("other_decks",{})
	others[str(active)]=run.deck.duplicate()
	next.adventure.deck=others.get(str(slot),run.deck).duplicate()
	others.erase(str(slot))
	next.adventure.other_decks=others
	next.adventure.slot=slot
	if save(next): show_route()

func current_deck() -> void:
	deck_panel("当前出战牌组",run.deck)

func preview(index: int) -> void:
	var panel:=deck_panel(host.by_id[Starters.LEADS[index]].name,Starters.deck(index,Starters.PARTNERS[index]))
	host.button(panel,"选择这副",148,849,368,65,confirm_restart.bind(index) if restarting else choose.bind(index),true)

func confirm_restart(index: int) -> void:
	var panel: Panel=host.dialog("替换上次冒险？",348)
	var detail: Label=host.label(panel,"使用%s从第 1 关重新开始。上次冒险的持有卡牌、关卡、金币和徽章将一起重置。个人收藏会保留。"%host.by_id[Starters.LEADS[index]].name,26,91,400,153,21)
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
	if run.step not in [1,2,3,5,6,7,9] or run.get("reward_due",false) or run.has("prize") or run.has("reward_offers") or not host.packs.pending(true).is_empty(): return
	if not host.deck_ready(run.deck) or not host.owns_route_deck(run.deck):
		host.deck_notice("冒险牌组需满 60 张")
		return
	if not run.has("battle_seed"):
		var next: Dictionary=host.packs.state.duplicate(true)
		next.adventure.battle_seed=randi()
		if run.step==9: next.adventure.gym_leader="roark" if legacy_gym(run) else "brock"
		if not save(next): return
	var snapshot:=Store.read(BATTLE)
	if not has_current_battle(snapshot):
		var opponent: Dictionary=gym_deck()
		if run.step!=9:
			var pair:=enemy_pair(run.step)
			opponent=Starters.rival_rematch(pair[0],pair[1]) if run.step==7 else Starters.deck(pair[0],pair[1])
		snapshot={"seed":run.battle_seed,"deck":host.counts_by_uid(run.deck),"opponent":host.counts_by_uid(opponent)}
	host.launch(snapshot,true,BATTLE)

func resolve(winner: int) -> void:
	if not run.has("battle_seed"): return
	var next: Dictionary=host.packs.state.duplicate(true)
	if run.step==9 and legacy_gym(run): next.adventure.gym_leader="roark"
	next.adventure.erase("battle_seed")
	if winner==0:
		var step:=int(run.step)
		next.adventure.step=step+1
		next.adventure.coins+=12 if step==9 else (8 if step in [1,7] else 6)
		next.adventure.reward_offers=Rewards.offers(host.catalog,run)
		if step==1: next.adventure.reward_due=true
		elif step==9: next.adventure.badges=["岩峰徽章" if legacy_gym(run) else BADGE]
	if save(next):
		if FileAccess.file_exists(BATTLE): DirAccess.remove_absolute(BATTLE)
		show_route()

func reward_choices() -> void:
	host.label(self,"胜利 · 选择卡牌组合",28,130,490,65,32,host.NAVY,true)
	for i in run.reward_offers.size():
		var offer: Dictionary=run.reward_offers[i]
		var panel: Panel=host.collection_panel(self,23,242+i*231,494,207)
		host.label(panel,{"主力进化补强":"进化链组合","同属性新战力":"同属性组合","检索与运转支援":"战术组合"}.get(str(offer.title),offer.title),18,10,460,44,25,host.NAVY,true)
		var ids: Array=offer.cards.keys()
		var gap:=minf(93.,276./maxi(1,ids.size()))
		for j in ids.size():
			var id: String=ids[j]
			var width:=minf(79,gap-4)
			display_card(panel,host.by_id[id],Rect2(16+j*gap,60,width,108))
			var inspect:=Button.new()
			host.place(panel,inspect,16+j*gap,60,width,108)
			inspect.flat=true
			inspect.set_meta("card_id",id)
			inspect.pressed.connect(reward_inspect.bind(host.by_id[id],show_route))
			host.label(panel,"×%d"%int(offer.cards[id]),16+j*gap,169,width,28,17)
		host.button(panel,"领取",321,83,154,66,take_bundle.bind(i),true)
	host.button(self,"领取金币 × 10",36,1010,468,67,take_reward_coins,true)

func reward_inspect(card: Dictionary,_back: Callable=Callable()) -> void:
	var view: Control=host.inspect_card(card)
	modal_back=view.dismiss
	view.dismissed.connect(func(): modal_back=Callable())

func take_reward_coins() -> void:
	if not run.has("reward_offers"): return
	var next: Dictionary=host.packs.state.duplicate(true)
	next.adventure.coins+=10
	next.adventure.erase("reward_offers")
	if save(next): show_route()

func take_bundle(index: int) -> void:
	if not run.has("reward_offers") or index<0 or index>=run.reward_offers.size(): return
	var next: Dictionary=host.packs.state.duplicate(true)
	for id: String in run.reward_offers[index].cards:
		next.adventure.counts[id]=int(run.counts.get(id,0))+int(run.reward_offers[index].cards[id])
	next.adventure.erase("reward_offers")
	if save(next): show_route()

func claim(card: bool) -> void:
	if not run.has("prize"): return
	var next: Dictionary=host.packs.state.duplicate(true)
	if card: next.adventure.counts[run.prize]=int(run.counts.get(run.prize,0))+1
	else: next.adventure.coins+=3
	next.adventure.erase("prize")
	if save(next): show_route()

func shop() -> void:
	var summit: bool=run.step==8
	var panel: Panel=host.collection_panel(self,16,117,508,188)
	if summit:
		display_card(panel,gym_lead(),Rect2(14,10,108,165))
		host.label(panel,"山麓补给站",139,20,350,55,32,host.NAVY,true)
		host.label(panel,"小刚的主力 · 阿罗拉隆隆岩",139,118,357,40,19,host.TEAL)
	else:
		host.label(panel,"林间商店",20,20,464,55,32,host.NAVY,true)
		host.label(panel,"第 4 关",20,123,460,40,19,host.TEAL)
	host.label(panel,"金币　%d"%int(run.coins),139 if summit else 20,76,350,38,23,host.NAVY,true)
	var tabs:=["精选","能量","道具","高稀","熔卡"]
	for i in tabs.size():
		var tab: String=tabs[i]
		host.button(self,tab,16+103*i,330,96,55,select_shelf.bind(tab),tab==shelf)
	var goods: Array=[]
	var spare: Dictionary={}
	if shelf=="精选":
		for id: String in featured(): goods.append(host.by_id[id])
	else:
		for card: Dictionary in host.catalog:
			if shelf=="熔卡":
				var amount:=meltable(str(card.id))
				if amount>0:
					goods.append(card)
					spare[card.id]=amount
			elif on_shelf(card): goods.append(card)
	if shelf in ["高稀","能量"]: goods.sort_custom(func(a,b): return price(a)<price(b) or (price(a)==price(b) and int(a.id)<int(b.id)))
	var hint: String={"精选":"每种限购一张","能量":"基本能量 1 金币，特殊能量按印刷定价","道具":"物品与宝可梦道具，每张 2 金币","高稀":"RR 起售 · 6 金币起" if summit else "RR 专柜 · 每张 6 金币","熔卡":"可熔张数已扣除各牌组用量，并保留最后一张"}[shelf]
	host.label(self,hint,20,393,504,40,19,host.TEAL)
	if goods.is_empty(): host.label(self,"目前没有可熔的重复卡",105,585,365,60,23)
	else:
		var caption:=Callable() if shelf=="熔卡" else Callable(self,"shop_caption")
		var grid: ScrollContainer=host.card_grid(self,goods,Rect2(14,449,512,423),trade_detail,spare,caption)
		grid.set("blocked_by_overlay",host.overlay)
	deck_buttons(904)
	host.button(self,"前往尼比道馆" if summit else "前往第 5 关",20,1005,497,66,leave_shop.bind(int(run.step)),true)

func shop_caption(card: Dictionary) -> String:
	if shelf=="精选" and card.id in run.sold: return "售罄"
	return "%d 金币"%price(card)

func featured() -> Array:
	return SUMMIT_GOODS if run.step==8 else GOODS

func select_shelf(value: String) -> void:
	shelf=value
	show_route()

func on_shelf(card: Dictionary) -> bool:
	match shelf:
		"精选": return card.id in featured()
		"能量": return card.kind=="能量" and (not PREMIUM.has(card.rarity) or run.step==8)
		"道具": return card.id not in featured() and card.sub in ["物品","宝可梦道具"] and not card.reverse and not PREMIUM.has(card.rarity) and card.uid.begins_with("CSM1DC")
		"高稀": return card.rarity=="RR" or (run.step==8 and PREMIUM.has(card.rarity))
	return false

func price(card: Dictionary) -> int:
	return Economy.price(card)

func meltable(id: String) -> int:
	var reserved:=maxi(1,int(run.deck.get(id,0)))
	for deck: Dictionary in run.get("other_decks",{}).values(): reserved=maxi(reserved,int(deck.get(id,0)))
	return maxi(0,int(run.counts.get(id,0))-reserved)

func trade_detail(card: Dictionary) -> void:
	var melting:=shelf=="熔卡"
	var cost:=price(card)
	var value:=Economy.melt_value(card)
	var view: Control=host.inspect_card(card)
	host.label(view,"本次持有 %d 张　·　金币 %d"%[int(run.counts.get(card.id,0)),int(run.coins)],28,914,484,43,22)
	var action: Button
	if melting:
		host.label(view,"可熔 %d 张　·　每张得 %d 金币"%[meltable(card.id),value],28,965,484,43,21,host.TEAL)
		action=host.button(view,"熔掉 1 张",250,1040,260,65,trade.bind(card),true)
		action.disabled=meltable(card.id)<=0
	else:
		var sold: bool=shelf=="精选" and card.id in run.sold
		var full:=Economy.capped(card) and int(run.counts.get(card.id,0))>=Economy.COPY_LIMIT
		host.label(view,"价格　%d 金币"%cost,28,965,484,43,21,host.TEAL)
		var caption:="已售罄" if sold else ("金币不足" if run.coins<cost else "购买 1 张")
		if full and not sold: caption="已满 4 张"
		action=host.button(view,caption,250,1040,260,65,trade.bind(card),true)
		action.disabled=sold or full or run.coins<cost
	modal_back=view.dismiss
	view.dismissed.connect(func(): modal_back=Callable())
	host.button(view,"返回",28,1040,185,65,view.dismiss)

func trade(card: Dictionary) -> void:
	if run.step not in [4,8] or run.has("prize"): return
	var next: Dictionary=host.packs.state.duplicate(true)
	var id: String=card.id
	var cost:=price(card)
	if shelf=="熔卡":
		if meltable(id)<1: return
		next.adventure.counts[id]-=1
		next.adventure.coins+=Economy.melt_value(card)
	else:
		if not on_shelf(card) or run.coins<cost: return
		if Economy.capped(card) and int(run.counts.get(id,0))>=Economy.COPY_LIMIT: return
		if shelf=="精选":
			if id in run.sold: return
			next.adventure.sold.append(id)
		next.adventure.coins-=cost
		next.adventure.counts[id]=int(run.counts.get(id,0))+1
	if save(next): show_route()

func leave_shop(step: int) -> void:
	if run.step!=step or step not in [4,8] or run.has("prize"): return
	var next: Dictionary=host.packs.state.duplicate(true)
	if step==4:
		# 0.19.5 saves already contain the original rival and the first two trainers.
		for i in 2:
			next.adventure.enemies.append([randi_range(0,Starters.FRONTS.size()-1),randi_range(0,Starters.BACKS.size()-1)])
	next.adventure.step=step+1
	if save(next): show_route()
