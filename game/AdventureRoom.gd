extends Control

const Starters=preload("res://AdventureStarters.gd")
const Store=preload("res://LocalStore.gd")
const Rewards=preload("res://AdventureRewards.gd")
const Economy=preload("res://CardEconomy.gd")
const BATTLE:="user://a-adventure-match-v1.save"
const Route=preload("res://AdventureRoute.gd")
const GOODS:=["1334","1356","1340"]
const SUMMIT_GOODS:=["1344","1351","1367"]
const PRIZES:={2:"1334",3:"1356",5:"1336",6:"1344",7:"1367"}
const BADGE:="灰色徽章"
const TRAINERS=Route.CHAPTERS[0].portraits
const MatchGame=preload("res://Match.gd")
const Packs=preload("res://PackCollection.gd")
const ROUTE_LEFT:=23
const ROUTE_WIDTH:=494
const SHOP_PAGE_SIZE:=9
const SHOP_PACK_PRICE:=5
const SHOP_GRAY:=preload("res://ShopCardGray.gdshader")
const GIVEN_NAMES:=[
	# https://www.pokemon.co.jp/ex/sv/sc/character/
	"奥琳","弗图","妮莫","派帕","牡丹","也慈","克拉韦尔","吉尼亚","古鲁夏","寇沙","奇树","阿枫","海岱","青木","莉普","莱姆","皮拿","枇琶","秋明","奥尔迪加","梅洛可",
	# https://www.pokemon.co.jp/ex/sv_dlc/sc/character/
	"丹瑜","乌栗","沙俪","席蓝","白蕾雅","紫竽","赤松","纳莉","杜若",
	# https://www.pokemon.co.jp/ex/legends_arceus/sc/character/
	"明耀","小照","拉苯","马加木","星月","刚石","珠贝","银仁","望罗","吾思","阿米","菊伊","阿芒","火夏","夕蒲","瓜娜","北尚","木春","滨廉","山葵",
	# https://www.pokemon.co.jp/ex/legends_z-a/sc/characters/
	"盖伊","塔霓","玳萝","琵鲁","捷朵","马斯卡托","茉蜜姬","玛琪艾儿","卡娜莉","塔拉刚","皙白","沐净","乌羽","吉普索","由紫","春紫","古历","古丽兹"
]
# Character references: https://wiki.52poke.com/zh-hans/青绿 and https://wiki.52poke.com/wiki/训练家类型
const DIALOGUE:={
	"blue":["这么快就追上来了？让我看看你的起始牌组。","从研究所到这里，你练了些什么？牌桌上见。"],
	"rematch":["上次交手之后，我给牌组换了几张卡。猜猜是哪几张？","这回你应该已经摸清我的打法了吧？来试试。"],
	"champion":["八枚徽章，看来你一路都没闲着。","走到这里，谁是联盟冠军，就由这场对战决定。"],
	"bugcatcher":["我在林子里练了一上午，终于有人来对战了。","别小看进化。等我把牌凑齐，你就明白了。"],
	"acetrainer":["我会留一张牌应付最坏的情况。你呢？","出招前先看看备战区。主动权常常在那里。"],
	"hiker":["这段山路不好走。要对战的话，就在这块平地吧。","背包再沉也得一步步走，打牌也一样。"],
	"ruinmaniac":["我刚记下一处有意思的发现。来对战，帮我验证一个想法。","大家都盯着战斗位，我倒想看看你怎么用弃牌区。"],
	"小刚":["石头经得起打磨。我的牌组也一样。","拿出你的本事，让我看看你能不能拿走灰色徽章。"],
	"小霞":["水面越平静，越要留意底下的变化。","想过华蓝道馆这一关，就跟上我的节奏。"],
	"马志士":["我会把能量准备好，你最好也一样。","听到那声响了吗？下一回合就轮到你领教。"],
	"莉佳":["温室里的每一株花都有自己的花期。我的牌组也是。","别着急，先看看哪一只宝可梦最适合上场。"],
	"阿桔":["别只盯着伤害。回合交接的时候也会有变化。","你看到的只是一部分。对战开始后，多留心。"],
	"娜姿":["我已经想过你接下来的两步。你准备了几步？","把注意力放在牌桌上。现在，开始吧。"],
	"夏伯":["先来个谜题：能量满了就该立刻出招吗？","火山很安静。我的牌组可不一定。"],
	"坂木":["来到常青道馆，想必你已经很会挑对手了。","一张牌值多少，要看你何时打出它。让我看看。"],
	"瓢太":["这里的岩石都经过我的亲手挑选。牌组也一样。","挑战我的道馆？那就从战斗位开始。"],
}

var host: Control
var run: Dictionary

const PREMIUM=Economy.PREMIUM
var shelf:="精选"
var shop_page:=0
var shop_unowned_only:=false
var restarting:=false
var page_back: Callable
var modal_back: Callable
var page_title: Label
var previous_quit_on_back:=true
const PLAYER_PORTRAITS:=["red","leaf","ethan","lyra"]
const PORTRAIT_NAMES:=["赤红","叶子","阿响","琴音"]
var chosen_portrait:="red"
var name_bag: Array=[]
var pack_target: Control
var pack_balance: Label
var coin_balance: Label
var coin_target: TextureRect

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
		if modal_back.is_valid(): modal_back.call()
		else: host.leave_deck()
	elif host.overlay.get_child_count()>0:
		if modal_back.is_valid(): modal_back.call()
		else: host.reset(host.overlay)
	elif page_back.is_valid(): page_back.call()

func frame(back: Callable) -> void:
	host.reset(self)
	host.reset(host.overlay)
	modal_back=Callable()
	page_back=back
	page_title=host.collection_background(self,"训练家冒险",back)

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
	return {"offers":offers,"step":0,"coins":0,"sold":[],"lives":3,"first_blue_won":false}

func menu() -> void:
	restarting=false
	run=host.packs.state.adventure
	frame(host.home)
	var step:=int(run.step)
	var progress: String="第 %d 章　·　已通关"%Route.number(run)
	if step<=Route.LAST_STEP:
		progress="第 %d 关　·　%s"%[Route.global_step(run),"岩峰道馆" if legacy_gym(run) else Route.chapter(run).stops[step-1]]
	elif Route.at_champion(run): progress="最终挑战　·　冠军青绿"
	elif Route.is_complete(run): progress="冒险通关　·　联盟冠军"
	if run.get("lives",3)==0: progress="冒险已结束"
	var lead:=signature(run.deck)
	var panel: Panel=host.collection_panel(self,24,156,492,426)
	display_card(panel,lead,Rect2(16,37,203,315))
	host.label(panel,str(run.get("player_name","训练家")),239,49,233,56,27,host.NAVY,true)
	host.label(panel,progress,239,123,243,52,20,host.TEAL)
	host.label(panel,lead.name,239,207,238,55,23,host.NAVY,true)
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
	if has_current_battle(saved) and saved.has("winner"):
		if not saved.has("prizes") and saved.get("actions") is Array:
			var match_game:=MatchGame.new(preload("res://LaunchCatalog.gd").battle_spec(),false,{},saved)
			if match_game.restored and match_game.gsm.game_state.is_game_over():
				saved.merge(MatchGame.result(match_game.gsm.game_state),true)
			match_game.dispose()
		resolve(int(saved.winner),saved)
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
	return Route.number(data)==1 and (data.get("gym_leader","")=="roark" or "岩峰徽章" in data.get("badges",[]) or (data.step==9 and data.has("battle_seed") and not data.has("gym_leader")))

static func trainer_name(data: Dictionary) -> String:
	if Route.at_champion(data): return Route.CHAMPION_NAME
	if data.has("makeup"): return "瓢太" if int(data.makeup)==1 and data.get("gym_leader","")=="roark" else Route.CHAPTERS[int(data.makeup)-1].leader
	if legacy_gym(data) and data.step==9: return "瓢太"
	return Route.chapter(data).trainers[int(data.step)-1]

static func trainer_portrait(data: Dictionary) -> String:
	if Route.at_champion(data): return "blue"
	if data.has("makeup"): return "roark" if int(data.makeup)==1 and data.get("gym_leader","")=="roark" else ""
	return "roark" if legacy_gym(data) and data.step==9 else Route.chapter(data).portraits[int(data.step)-1]

func gym_deck() -> Dictionary:
	if Route.number(run)>1: return Route.chapter(run).gym_deck
	return Starters.ROARK_DECK if legacy_gym(run) else Starters.GYM_DECK

func gym_name() -> String:
	return "岩峰道馆" if legacy_gym(run) else Route.chapter(run).gym

func opponent_deck(step: int) -> Dictionary:
	if step==int(run.step) and run.has("battle_seed") and run.has("battle_opponent"):
		return run.battle_opponent
	if run.has("makeup"): return run.missed_gyms[str(run.makeup)]
	if step==Route.CHAMPION_STEP and Route.at_champion(run): return Route.CHAMPION_DECK
	var chapter_number:=Route.number(run)
	if Route.is_road_trainer(chapter_number,step):
		var enemies: Array=run.get("enemies",[])
		var seed_value:=int(run.get("opponent_seed",hash([run.get("starter",0),enemies.slice(0,3)])))
		if Route.uses_gx_opponent(chapter_number,step,seed_value):
			return Route.gx_opponent(chapter_number,step,seed_value)
		var front:=int(enemy_pair(step)[0] if chapter_number==1 else Route.chapter(run).pairs[step][0])
		return Route.starter_opponent(front)
	if chapter_number>1: return Route.chapter_opponent(chapter_number,step)
	if step==Route.LAST_STEP: return gym_deck()
	var pair:=enemy_pair(step)
	return Starters.rival_rematch(pair[0],pair[1]) if step==7 else Starters.deck(pair[0],pair[1])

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
	if rewards_pending():
		reward_choices()
		return
	resources()
	if run.has("prize"):
		var prize: Dictionary=host.by_id[run.prize]
		host.label(self,"选择战后奖励",35,142,470,60,30,host.NAVY,true)
		display_card(self,prize,Rect2(122,249,296,415))
		host.button(self,"查看奖励卡牌",35,702,470,58,reward_inspect.bind(prize,show_route))
		host.button(self,"领取 "+str(prize.name),35,806,470,66,claim.bind(true),true)
		host.button(self,"领取 3 枚金币",35,911,470,66,claim.bind(false))
		open_pack_button(1057)
		return
	if run.get("lives",3)==0:
		host.label(self,"冒险结束",36,167,468,64,37,host.NAVY,true)
		host.label(self,"本趟冒险获得 %d 枚徽章"%run.get("badges",[]).size(),36,262,468,48,23,host.TEAL)
		host.button(self,"重新开始冒险",32,905,476,66,begin_restart,true)
		open_pack_button(1057)
		return
	if run.has("makeup"):
		versus(opponent_deck(step))
		return
	if Route.is_complete(run):
		champion_complete()
		return
	if Route.at_champion(run):
		versus(Route.CHAMPION_DECK)
		return
	if step>Route.LAST_STEP:
		chapter_complete()
		return
	if step in Route.SHOP_STEPS and not run.has("prize"):
		shop()
		return
	versus(opponent_deck(step))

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
	var upper: Panel=host.collection_panel(self,ROUTE_LEFT,126,ROUTE_WIDTH,316)
	upper.name="OpponentRegion"
	signature_preview(upper,"OpponentSignature",enemy,Rect2(20,23,190,270))
	var trainer: Label=host.label(upper,trainer_name(run),233,19,245,50,29,host.NAVY,true)
	var progress: String="第 %d 关"%int(run.step)
	if Route.number(run)>1:
		progress="第 %d 章 · 第 %d 关"%[Route.number(run),Route.global_step(run)]
	if Route.at_champion(run): progress="最终挑战 · 第 57 场"
	if run.has("makeup"): progress="补打 · "+str(Route.CHAPTERS[int(run.makeup)-1].gym)
	host.label(upper,progress,233,69,245,32,19,host.TEAL)
	var sprite:=trainer_portrait(run)
	var portrait_rect:=Rect2(246,105,210,188)
	var talk_rect:=Rect2(trainer.position,trainer.size)
	if not sprite.is_empty():
		portrait(upper,sprite,portrait_rect)
		talk_rect=portrait_rect
	npc_dialogue(upper,sprite,talk_rect)
	var vs: Label=host.label(self,"VS",180,453,180,76,52,host.TEAL,true)
	vs.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var lower: Panel=host.collection_panel(self,ROUTE_LEFT,542,ROUTE_WIDTH,316)
	lower.name="PlayerRegion"
	host.label(lower,str(run.player_name),18,19,242,50,29,host.NAVY,true)
	portrait(lower,str(run.get("player_portrait","red")),Rect2(32,75,210,218))
	signature_preview(lower,"PlayerSignature",own,Rect2(284,23,190,270))
	var caption:="继续挑战" if run.has("battle_seed") else "开始战斗"
	host.button(self,caption,ROUTE_LEFT,890,ROUTE_WIDTH,69,battle,true)
	if not run.has("battle_seed"): deck_buttons(977)
	open_pack_button(1057)

func signature_preview(parent: Control,node_name: String,card: Dictionary,rect: Rect2) -> void:
	display_card(parent,card,rect)
	var target:=picture_button(parent,node_name,rect,reward_inspect.bind(card))
	target.tooltip_text=card.name

func picture_button(parent: Control,node_name: String,rect: Rect2,action: Callable) -> Button:
	var target:=Button.new()
	target.name=node_name
	target.flat=true
	target.focus_mode=Control.FOCUS_NONE
	target.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	host.place(parent,target,rect.position.x,rect.position.y,rect.size.x,rect.size.y)
	target.pressed.connect(action)
	return target

func npc_dialogue(panel: Panel,sprite: String,talk_rect: Rect2) -> void:
	var key:=trainer_name(run) if sprite in ["","brock","roark"] else sprite
	if Route.at_champion(run): key="champion"
	elif sprite=="blue" and int(run.step)==7: key="rematch"
	var lines: Array=DIALOGUE.get(key,DIALOGUE.acetrainer)
	var bubble:=Panel.new()
	bubble.name="OpponentSpeech"
	bubble.mouse_filter=MOUSE_FILTER_IGNORE
	bubble.add_theme_stylebox_override("panel",host.skin(Color("#ffffffef")))
	host.place(panel,bubble,242,194,238,106)
	var speech: Label=host.label(bubble,"",12,7,214,92,17,host.NAVY)
	speech.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	speech.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	speech.mouse_filter=MOUSE_FILTER_IGNORE
	bubble.hide()
	var dialogue:={"index":0,"tween":null}
	picture_button(panel,"OpponentTalk",talk_rect,func():
		if dialogue.tween!=null and dialogue.tween.is_running():
			dialogue.tween.kill()
			speech.visible_characters=-1
			return
		bubble.show()
		speech.text=lines[dialogue.index]
		speech.visible_characters=0
		dialogue.index=(dialogue.index+1)%lines.size()
		dialogue.tween=speech.create_tween()
		dialogue.tween.tween_property(speech,"visible_characters",speech.text.length(),speech.text.length()*.043)
	)

func rewards_pending() -> bool:
	return run.has("reward_offers") or not run.get("loss_offers",[]).is_empty() or int(run.get("coin_due",0))>0

func open_pack_button(y: int) -> void:
	var open_pack: Button=host.button(self,"开包",ROUTE_LEFT,y,ROUTE_WIDTH,52,host.pack_room.bind(true))
	open_pack.disabled=rewards_pending() or (int(run.get("packs",0))==0 and host.packs.pending(true).is_empty())

func resources() -> void:
	var bar: Panel=host.collection_panel(self,ROUTE_LEFT,1125,ROUTE_WIDTH,55)
	var heart: Label=host.label(bar,"♥",34,0,28,55,23,Color("bb4259"))
	var lives: Label=host.label(bar,str(int(run.get("lives",3))),65,0,66,55,21,host.NAVY,true)
	lives.name="LivesBalance"
	coin_target=coin_icon(bar,186,14,27)
	coin_balance=host.label(bar,"金币 %d"%int(run.coins),222,0,129,55,20,host.NAVY)
	pack_target=host.picture(bar,preload("res://assets/packs/CSM1aC.png"),365,8,26,39)
	pack_balance=host.label(bar,"%d 包"%int(run.get("packs",0)),398,0,78,55,21,host.NAVY,true)
	for item: Label in [heart,lives,coin_balance,pack_balance]: item.vertical_alignment=VERTICAL_ALIGNMENT_CENTER

func credit(pack_count: int, coins: int) -> void:
	if not is_instance_valid(pack_balance): return
	if pack_count>0:
		pack_balance.text="%d 包"%(int(run.packs)-pack_count)
		fly_credit(preload("res://assets/packs/CSM1aC.png"),pack_target,pack_balance,"%d 包"%int(run.packs))
	if coins>0:
		coin_balance.text="金币 %d"%(int(run.coins)-coins)
		fly_credit(preload("res://assets/coin-heads.png"),coin_target,coin_balance,"金币 %d"%int(run.coins),true)

func fly_credit(image: Texture2D,target: Control,balance: Label=null,value: String="",round_icon:=false) -> void:
	var icon: TextureRect=host.picture(self,image,221,476,98,133)
	if round_icon: icon.material=round_icon_material()
	var end: Vector2=target.get_global_rect().get_center()-global_position
	var tween:=icon.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(icon,"size",Vector2(25,32),.92)
	tween.tween_property(icon,"position",end-Vector2(12,16),.92)
	tween.chain().tween_callback(func():
		if is_instance_valid(balance): balance.text=value
		icon.queue_free())

func coin_icon(parent: Control,x: int,y: int,diameter: int) -> TextureRect:
	var icon: TextureRect=host.picture(parent,preload("res://assets/coin-heads.png"),x,y,diameter,diameter)
	icon.material=round_icon_material()
	icon.name="CoinIcon"
	return icon

static func round_icon_material() -> ShaderMaterial:
	var material:=ShaderMaterial.new()
	material.shader=preload("res://RoundIcon.gdshader")
	return material

func portrait(parent: Control,key: String,rect: Rect2) -> TextureRect:
	var sprite: TextureRect=host.picture(parent,load("res://assets/trainers/"+key+".png"),rect.position.x,rect.position.y,rect.size.x,rect.size.y)
	sprite.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	return sprite

func welcome() -> void:
	frame(menu if restarting or run.has("deck") else host.home)
	portrait(self,"oak",Rect2(197,112,146,170))
	var panel: Panel=host.collection_panel(self,27,285,486,200)
	host.label(panel,"大木博士",25,18,430,52,27,host.TEAL,true)
	var speech: Label=host.label(panel,"青绿正等着和你交手呢！选一个训练家形象，再告诉我你的名字吧。",25,70,436,117,24)
	if run.has("deck"): speech.text="欢迎回来！我在整理这次道馆挑战的对战记录。你的训练家名该怎么写？"
	speech.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	chosen_portrait=str(run.get("player_portrait","red"))
	var portraits: Array[TextureRect]=[]
	var gray:=ShaderMaterial.new()
	gray.shader=preload("res://ShopCardGray.gdshader")
	var field:=LineEdit.new()
	for i in PLAYER_PORTRAITS.size():
		var key: String=PLAYER_PORTRAITS[i]
		var rect:=Rect2(24+i*130,501,122,152)
		var sprite:=portrait(self,key,rect)
		sprite.material=null if key==chosen_portrait else gray
		portraits.append(sprite)
		picture_button(self,"Portrait_"+key,rect,func():
			chosen_portrait=key
			for candidate in portraits:
				candidate.material=null if candidate==sprite else gray)
		host.button(self,PORTRAIT_NAMES[i],24+i*130,666,122,54,set_player_name.bind(field,PORTRAIT_NAMES[i]))
	host.place(self,field,32,786,315,67)
	host.style_input(field)
	field.max_length=12
	field.placeholder_text="训练家名"
	field.text=run.get("player_name","")
	if field.text.is_empty(): fill_random_name(field)
	host.button(self,"随机取名",357,786,151,67,fill_random_name.bind(field))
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

func fill_random_name(field: LineEdit) -> void:
	set_player_name(field,random_name(field.text))

func set_player_name(field: LineEdit,value: String) -> void:
	field.text=value
	field.text_changed.emit(field.text)

func random_name(previous: String) -> String:
	if name_bag.is_empty():
		name_bag.assign(GIVEN_NAMES)
		name_bag.shuffle()
	if name_bag.back()==previous and name_bag.size()>1:
		name_bag.push_front(name_bag.pop_back())
	return name_bag.pop_back()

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
	var current:=Route.number(run)
	var number:=int(run.get("makeup_gift",current))
	var stage: Dictionary=Route.CHAPTERS[number-1]
	var roark: bool=number==1 and (run.get("gym_leader","")=="roark" or "岩峰徽章" in run.get("badges",[]))
	var badge: String="岩峰徽章" if roark else stage.badge
	var earned:=Route.has_badge(run,number)
	var gym: String="岩峰道馆" if roark else stage.gym
	var default_lead: String=Starters.ROARK_LEAD if roark else Starters.GYM_LEAD
	var lead: Dictionary=host.by_id[stage.get("lead",default_lead)]
	if run.has("makeup_gift") and not run.get("gift_opponent",{}).has(lead.id):
		lead=signature(run.gift_opponent)
	route_header(lead,"第 %d 章"%number,gym,"馆主已击败" if earned else "冠军赛前可以补打")
	var panel: Panel=host.collection_panel(self,26,550,488,280)
	if earned:
		badge_shape(panel,[Vector2(95,36),Vector2(149,66),Vector2(144,142),Vector2(95,178),Vector2(46,142),Vector2(41,66)],Color("#bc934e"))
		badge_shape(panel,[Vector2(95,44),Vector2(140,71),Vector2(135,138),Vector2(95,167),Vector2(55,138),Vector2(50,71)],Color("#2b5358"))
		badge_shape(panel,[Vector2(53,131),Vector2(97,69),Vector2(137,131)],Color("#eadbb5"))
		badge_shape(panel,[Vector2(97,69),Vector2(137,131),Vector2(88,109)],Color("#b59566"))
		host.label(panel,badge,170,53,302,65,36,host.NAVY,true)
		host.label(panel,"第 %d 枚道馆徽章"%number,170,121,299,54,22,host.TEAL)
		var gift: String=gift_claimed()
		if not gift.is_empty():
			var caption: String="已领取　"+str(host.by_id[gift].name)
			if run.get("gym_gift_coins",0)>0: caption+=" · 折合 %d 金币"%int(run.gym_gift_coins)
			host.label(panel,caption,24,211,447,55,22)
		else:
			host.button(panel,"选择馆主赠卡",24,203,440,58,gift_list,true)
	else:
		host.label(panel,"缺少"+badge,25,49,438,59,30,host.NAVY,true)
		host.label(panel,"已获得 %d / 8 枚徽章"%run.get("badges",[]).size(),25,134,438,54,23,host.TEAL)
	deck_buttons(877)
	open_pack_button(949)
	if current<Route.CHAPTERS.size():
		host.button(self,"继续第 %d 章"%(current+1),32,1026,476,64,advance_chapter,true)
	elif Route.has_all_badges(run):
		host.button(self,"挑战联盟冠军",32,1026,476,64,begin_champion,true)
	else:
		var missed: Dictionary=run.get("missed_gyms",{})
		for index in range(1,Route.CHAPTERS.size()+1):
			if Route.has_badge(run,index): continue
			var next_gym: String="岩峰道馆" if index==1 and run.get("gym_leader","")=="roark" else Route.CHAPTERS[index-1].gym
			var button: Button=host.button(self,"补打"+next_gym,32,1026,476,64,begin_makeup.bind(index),true)
			button.disabled=not missed.has(str(index))
			break
	host.button(self,"返回首页",32,1071,227,48,host.home)

func begin_makeup(number: int) -> void:
	if Route.number(run)!=Route.CHAPTERS.size() or run.step!=Route.LAST_STEP+1 or run.has("makeup") or run.get("lives",3)==0: return
	if not run.get("missed_gyms",{}).has(str(number)) or Route.has_badge(run,number): return
	var next: Dictionary=host.packs.state.duplicate(true)
	next.adventure.makeup=number
	next.adventure.erase("makeup_gift")
	next.adventure.erase("gym_gift_coins")
	if save(next): show_route()

func advance_chapter() -> void:
	if run.step!=Route.LAST_STEP+1 or run.has("reward_offers") or run.has("prize"): return
	var number:=Route.number(run)
	if number>=Route.CHAPTERS.size() or run.get("lives",3)==0: return
	var next: Dictionary=host.packs.state.duplicate(true)
	if run.has("gym_gift"):
		var gifts: Dictionary=next.adventure.get("gym_gifts",{})
		gifts[str(number)]=run.gym_gift
		next.adventure.gym_gifts=gifts
		next.adventure.erase("gym_gift")
		next.adventure.erase("gym_gift_coins")
	next.adventure.erase("gift_opponent")
	next.adventure.chapter=number+1
	next.adventure.step=1
	next.adventure.sold=[]
	if save(next): show_route()

func begin_champion() -> void:
	if Route.number(run)!=Route.CHAPTERS.size() or run.step!=Route.LAST_STEP+1: return
	if not Route.has_all_badges(run) or run.get("lives",3)==0 or run.has("battle_seed") or run.has("reward_offers") or run.has("prize") or not run.get("loss_offers",[]).is_empty(): return
	var next: Dictionary=host.packs.state.duplicate(true)
	next.adventure.erase("makeup_gift")
	next.adventure.step=Route.CHAMPION_STEP
	if save(next): show_route()

func champion_complete() -> void:
	route_header(host.by_id["1245"],"训练家冒险 · 通关","联盟冠军",str(run.player_name))
	var panel: Panel=host.collection_panel(self,26,550,488,280)
	host.label(panel,"八枚道馆徽章",30,27,428,46,28,host.NAVY,true)
	var badges: Array=[]
	for index in Route.CHAPTERS.size():
		badges.append("岩峰徽章" if index==0 and "岩峰徽章" in run.badges else Route.CHAPTERS[index].badge)
	host.label(panel,"　".join(badges.slice(0,4)),30,93,428,55,19,host.TEAL)
	host.label(panel,"　".join(badges.slice(4)),30,148,428,55,19,host.TEAL)
	host.label(panel,"已击败联盟冠军",30,215,428,40,22,host.NAVY)
	deck_buttons(877)
	open_pack_button(949)
	host.button(self,"返回首页",32,1026,476,64,host.home,true)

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
	if run.step!=10 or not gift_claimed().is_empty(): return
	var eligible: Dictionary={}
	var deck: Dictionary=run.get("gift_opponent",gym_deck())
	for id: String in deck:
		if host.by_id[id].sub!="基本能量": eligible[id]=deck[id]
	deck_panel("从馆主牌组中选一张",eligible,gift_detail)

func gift_claimed() -> String:
	if run.has("makeup_gift"):
		return str(run.get("gym_gifts",{}).get(str(run.makeup_gift),""))
	return str(run.get("gym_gift",""))

func gift_detail(card: Dictionary) -> void:
	var view: Control=host.inspect_card(card)
	modal_back=view.dismiss
	view.dismissed.connect(func(): modal_back=host.reset.bind(host.overlay))
	var owned:=Economy.is_duplicate_print(card,int(run.counts.get(card.id,0)))
	var action: String="兑换 %d 金币"%Economy.melt_value(card) if owned else "领取这张"
	host.button(view,action,250,1010,260,62,take_gift.bind(str(card.id)),true)
	host.button(view,"返回选择",28,1010,185,62,view.dismiss)

func take_gift(id: String) -> void:
	if run.step!=10 or not gift_claimed().is_empty() or id not in run.get("gift_opponent",gym_deck()) or host.by_id[id].sub=="基本能量": return
	var next: Dictionary=host.packs.state.duplicate(true)
	if run.has("makeup_gift"):
		if not next.adventure.has("gym_gifts"): next.adventure.gym_gifts={}
		next.adventure.gym_gifts[str(run.makeup_gift)]=id
	else: next.adventure.gym_gift=id
	var pull: Dictionary=host.packs.grant_print(next.adventure,host.by_id[id])
	if pull.has("converted_coins"): next.adventure.gym_gift_coins=pull.converted_coins
	if save(next):
		show_route()
		credit(0,int(pull.get("converted_coins",0)))

func deck_buttons(y: int) -> void:
	host.button(self,"调整冒险牌组",ROUTE_LEFT,y,ROUTE_WIDTH,62,host.edit_route_deck)

func deck_slots() -> void:
	run=host.packs.state.adventure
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
	modal_back=host.edit_deck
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
	if save(next):
		if host.route_edit: host.edit_route_deck()
		else: show_route()

func current_deck() -> void:
	deck_panel("当前出战牌组",run.deck)

func preview(index: int) -> void:
	var panel:=deck_panel(host.by_id[Starters.LEADS[index]].name,Starters.deck(index,Starters.PARTNERS[index]))
	host.button(panel,"选择这副",148,849,368,65,choose.bind(index),true)

func choose(index: int) -> void:
	if run.has("deck") or index not in run.offers: return
	var next: Dictionary=host.packs.state.duplicate(true)
	var deck:=Starters.deck(index,Starters.PARTNERS[index])
	var enemies: Array=[]
	for i in 3:
		var candidates:=range(Starters.FRONTS.size())
		if i==0: candidates=candidates.filter(func(n: int): return Starters.LEADS[n]!=Starters.LEADS[index])
		var front: int=candidates.pick_random()
		enemies.append(new_enemy_pair(front,Starters.PARTNERS[front] if i==0 else -1))
	next.adventure=run.duplicate(true)
	next.adventure.merge({"starter":index,"step":1,"deck":deck,"counts":deck.duplicate(),"enemies":enemies},true)
	next.adventure.opponent_seed=randi()
	if save(next):
		if restarting and FileAccess.file_exists(BATTLE): DirAccess.remove_absolute(BATTLE)
		restarting=false
		host.reset(host.overlay)
		show_route()

func new_enemy_pair(front: int,preferred_back: int=-1) -> Array:
	if preferred_back>=0 and has_evolved_pokemon(Starters.deck(front,preferred_back)):
		return [front,preferred_back]
	var backs:=range(Starters.BACKS.size()).filter(func(back: int): return has_evolved_pokemon(Starters.deck(front,back)))
	return [front,backs.pick_random()]

func has_evolved_pokemon(deck: Dictionary) -> bool:
	for id: String in deck:
		if host.by_id[id].sub in ["1阶进化","2阶进化"]: return true
	return false

func battle() -> void:
	if rewards_pending(): return
	var battle_stop:=run.has("makeup") or Route.is_battle(run.step) or (Route.at_champion(run) and Route.has_all_badges(run))
	if not battle_stop or run.get("lives",3)==0 or run.has("prize") or run.has("reward_offers") or not run.get("loss_offers",[]).is_empty(): return
	if not host.deck_ready(run.deck) or not host.owns_route_deck(run.deck):
		host.deck_notice("冒险牌组需满 60 张")
		return
	if not run.has("battle_seed"):
		var next: Dictionary=host.packs.state.duplicate(true)
		next.adventure.battle_seed=randi()
		next.adventure.battle_opponent=opponent_deck(run.step).duplicate()
		if Route.number(run)==1 and run.step==9: next.adventure.gym_leader="roark" if legacy_gym(run) else "brock"
		if not save(next): return
	var snapshot:=Store.read(BATTLE)
	if not has_current_battle(snapshot):
		var opponent: Dictionary=run.get("battle_opponent",opponent_deck(run.step))
		snapshot={"seed":run.battle_seed,"deck":host.counts_by_uid(run.deck),"opponent":host.counts_by_uid(opponent)}
	host.launch(snapshot,true,BATTLE)

func resolve(winner: int,result: Dictionary={}) -> void:
	if not run.has("battle_seed"): return
	var next: Dictionary=host.packs.state.duplicate(true)
	var updated: Dictionary=next.adventure
	if updated.get("battle_seed",-1)!=run.battle_seed or result.get("seed",run.battle_seed)!=run.battle_seed: return
	var step:=int(run.step)
	var makeup:=int(run.get("makeup",0))
	var gym:=makeup>0 or step==Route.LAST_STEP
	var champion:=Route.at_champion(run)
	if step==9 and legacy_gym(run): updated.gym_leader="roark"
	updated.erase("battle_seed")
	updated.erase("battle_opponent")
	var pack_count:=0
	var coins:=0
	if winner==0:
		if makeup>0:
			updated.erase("makeup")
			updated.makeup_gift=makeup
		else: updated.step=step+1
		coins=20 if champion else (12 if gym else (8 if step in [1,7] else 6))
		updated.coins+=coins
		updated.reward_offers=Rewards.offers(host.catalog,run)
		updated.coin_due=int(run.get("coin_due",0))+1
		var rival:=champion or (not gym and step in [1,7])
		var won_blue: bool=run.get("first_blue_won",Route.number(run)>1 or step>1)
		pack_count=5 if rival and not won_blue else victory_packs(result,5 if rival else (3 if gym else 1))
		if rival: updated.first_blue_won=true
		if gym:
			var number:=makeup if makeup>0 else Route.number(run)
			var badges: Array=updated.get("badges",[])
			var badge: String="岩峰徽章" if number==1 and updated.get("gym_leader","")=="roark" else Route.CHAPTERS[number-1].badge
			if badge not in badges: badges.append(badge)
			updated.badges=badges
			updated.gift_opponent=played_opponent(result)
			if makeup>0: updated.missed_gyms.erase(str(makeup))
	else:
		updated.lives=maxi(0,int(run.get("lives",3))-1)
		coins=-floori(int(run.coins)*.2)
		updated.coins+=coins
		if updated.lives>0:
			if not champion and makeup==0: updated.step=step+1
			if gym and makeup==0:
				if not updated.has("missed_gyms"): updated.missed_gyms={}
				updated.missed_gyms[str(Route.number(run))]=played_opponent(result)
			updated.loss_offers=[]
			for round_index in 2: updated.loss_offers.append(Rewards.offers(host.catalog,run))
			pack_count=5
	updated.packs=int(run.get("packs",0))+pack_count
	if save(next):
		if FileAccess.file_exists(BATTLE): DirAccess.remove_absolute(BATTLE)
		show_route()
		credit(pack_count,coins)

static func victory_packs(result: Dictionary,multiplier: int) -> int:
	var prizes: Array=result.get("prizes",[0,1])
	var own:=0 if result.get("reason","") in ["deck_out","对手无宝可梦","对手无宝可梦可派出"] else int(prizes[0])
	return maxi(1,(int(prizes[1])-own)*multiplier)

func played_opponent(result: Dictionary) -> Dictionary:
	var played: Dictionary=result.get("opponent",{}).duplicate()
	var assigned: Dictionary=run.get("battle_opponent",opponent_deck(run.step))
	if played.is_empty() or host.counts_by_uid(assigned)==played: return assigned
	var deck: Dictionary={}
	for id: String in host.by_id:
		var uid: String=host.by_id[id].uid
		if played.has(uid) and int(played[uid])>0:
			deck[id]=played[uid]
			played.erase(uid)
	return assigned if not played.is_empty() else deck

func reward_choices() -> void:
	resources()
	open_pack_button(1057)
	var loss: Array=run.get("loss_offers",[])
	var offers: Array=run.get("reward_offers",[]) if loss.is_empty() else loss[0]
	var coin_count:=int(run.get("coin_due",0))*10
	var heading:="选择你的奖励" if loss.is_empty() else "败北补偿 · 第 %d / 2 轮"%(3-loss.size())
	var title: Label=host.label(self,heading,28,123,484,65,32,host.NAVY,true)
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	if offers.is_empty() and (run.has("reward_offers") or not loss.is_empty()):
		reward_button("继续" if loss.size()>1 or coin_count>0 else "返回路线",Rect2(87,310,366,64),take_bundle.bind(-1))
	for i in offers.size():
		var offer: Dictionary=offers[i]
		var panel: Panel=host.collection_panel(self,23,207+i*224,494,207)
		host.label(panel,{"主力进化补强":"进化链组合","同属性新战力":"同属性组合","检索与运转支援":"战术组合"}.get(str(offer.title),offer.title),18,10,460,44,25,host.NAVY,true)
		var ids: Array=offer.cards.keys().filter(func(id: String): return host.by_id[id].sub!="基本能量")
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
			if not offer.has("category"):
				host.label(panel,"×%d"%int(offer.cards[id]),16+j*gap,169,width,28,17)
			elif offer.get("tiers",{}).has(id):
				var role: String={"core":"核心","related":"关联","general":"补位"}[offer.tiers[id]]
				host.label(panel,role,16+j*gap,169,width,28,16)
		if offer.has("links"):
			var edges: Array=[]
			for link: Array in offer.links: edges.append(" → ".join(link))
			var chain: Label=host.label(panel,"　".join(edges),16,169,460,35,15,host.TEAL)
			chain.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		reward_button("解锁",Rect2(321,83,154,66),take_bundle.bind(i),panel)
	if coin_count>0:
		var coin_y:=207+offers.size()*224+19 if not offers.is_empty() else (410 if run.has("reward_offers") else 310)
		var claim:=reward_button("领取金币 × %d"%coin_count,Rect2(87,coin_y,366,70),take_reward_coins)
		coin_icon(claim,75,19,32)

func reward_button(text: String,rect: Rect2,action: Callable,parent: Control=null) -> Button:
	var button: Button=host.button(parent if parent else self,text,rect.position.x,rect.position.y,rect.size.x,rect.size.y,action,true)
	preload("res://SelectionGlow.gd").new().attach(button,.72,12)
	return button

func reward_inspect(card: Dictionary,_back: Callable=Callable()) -> void:
	var view: Control=host.inspect_card(card)
	modal_back=view.dismiss
	view.dismissed.connect(func(): modal_back=Callable())

func take_reward_coins() -> void:
	var amount:=int(run.get("coin_due",0))*10
	if amount<1: return
	var next: Dictionary=host.packs.state.duplicate(true)
	next.adventure.coins+=amount
	next.adventure.coin_due=0
	if save(next):
		show_route()
		credit(0,amount)

func take_bundle(index: int) -> void:
	var loss: Array=run.get("loss_offers",[])
	if loss.is_empty() and not run.has("reward_offers"): return
	var offers: Array=run.get("reward_offers",[]) if loss.is_empty() else loss[0]
	if (index<0 or index>=offers.size()) and not (index==-1 and offers.is_empty()): return
	var next: Dictionary=host.packs.state.duplicate(true)
	var cards: Dictionary=offers[index].cards if index>=0 else {}
	for id: String in cards:
		var card: Dictionary=host.by_id[id]
		if card.sub=="基本能量": continue
		if offers[index].has("category"):
			host.packs.grant_print(next.adventure,card)
		else: next.adventure.counts[id]=int(run.counts.get(id,0))+int(cards[id])
	if loss.is_empty(): next.adventure.erase("reward_offers")
	else: next.adventure.loss_offers.pop_front()
	var coins_before:=int(run.coins)
	if save(next):
		show_route()
		credit(0,int(run.coins)-coins_before)

func claim(card: bool) -> void:
	if not run.has("prize"): return
	var prize: String=run.prize
	var previous_coins:=int(run.coins)
	var next: Dictionary=host.packs.state.duplicate(true)
	if card: next.adventure.counts[run.prize]=int(run.counts.get(run.prize,0))+1
	else: next.adventure.coins+=3
	next.adventure.erase("prize")
	if save(next):
		show_route()
		credit(0,int(run.coins)-previous_coins)

func shop() -> void:
	var summit: bool=run.step==8
	page_title.text=Route.chapter(run).stops[int(run.step)-1]
	var tabs:=["精选","能量","道具","高稀","卡包"]
	for i in tabs.size():
		var tab: String=tabs[i]
		host.button(self,tab,23+100*i,112,94,50,select_shelf.bind(tab),tab==shelf)
	if shelf=="卡包": shop_packs()
	else: shop_cards()
	host.button(self,"调整冒险牌组",ROUTE_LEFT,934,ROUTE_WIDTH,50,host.edit_route_deck)
	open_pack_button(992)
	host.button(self,"前往"+gym_name() if summit else "前往第 %d 关"%(Route.global_step(run)+1),ROUTE_LEFT,1052,ROUTE_WIDTH,57,leave_shop.bind(int(run.step)),true)

func shop_goods() -> Array:
	var goods: Array=[]
	if shelf=="精选":
		for id: String in featured(): goods.append(host.by_id[id])
	else:
		for card: Dictionary in host.catalog:
			if on_shelf(card): goods.append(card)
	if shelf in ["高稀","能量"]: goods.sort_custom(func(a,b): return price(a)<price(b) or (price(a)==price(b) and int(a.id)<int(b.id)))
	var available: Array=[]
	var unavailable: Array=[]
	for card: Dictionary in goods:
		if shop_owned(card) or shop_sold(card): unavailable.append(card)
		else: available.append(card)
	return available if shop_unowned_only else available+unavailable

func shop_cards() -> void:
	var filter: Button=host.button(self,"仅看未拥有",23,179,145,47,toggle_shop_filter,shop_unowned_only)
	filter.toggle_mode=true
	filter.set_pressed_no_signal(shop_unowned_only)
	var goods:=shop_goods()
	var pages:=maxi(1,ceili(goods.size()/float(SHOP_PAGE_SIZE)))
	shop_page=clampi(shop_page,0,pages-1)
	var first:=shop_page*SHOP_PAGE_SIZE
	var visible_goods:=goods.slice(first,first+SHOP_PAGE_SIZE)
	var gray:=ShaderMaterial.new()
	gray.shader=SHOP_GRAY
	for i in visible_goods.size():
		var card: Dictionary=visible_goods[i]
		var unavailable:=shop_owned(card) or shop_sold(card)
		var tile: Button=host.button(self,"",23+(i%3)*167,245+floori(i/3.0)*205,160,199,trade_detail.bind(card))
		tile.set_meta("card_id",str(card.id))
		tile.tooltip_text=card.name
		var image: TextureRect=host.thumbnail(tile,card,Rect2(7,2,146,195))
		if unavailable: image.material=gray
		var badge: Label=host.label(tile,shop_caption(card),70,162,82,29,16,Color.WHITE,true)
		badge.add_theme_stylebox_override("normal",host.skin(Color("#505862") if unavailable else Color("#3e638f"),8))
		badge.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	if goods.is_empty():
		var empty: Label=host.label(self,"暂无未拥有的卡牌" if shop_unowned_only else "暂无商品",23,472,494,54,22,host.TEAL)
		empty.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	if pages<=1: return
	host.button(self,"‹ 上页",23,875,125,45,turn_shop_page.bind(-1)).disabled=shop_page==0
	var page_label: Label=host.label(self,"%d / %d"%[shop_page+1,pages],160,875,220,45,20,host.NAVY,true)
	page_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	host.button(self,"下页 ›",392,875,125,45,turn_shop_page.bind(1)).disabled=shop_page==pages-1

func shop_packs() -> void:
	var panel: Panel=host.collection_panel(self,63,362,414,236)
	var title: Label=host.label(panel,"冒险卡包",20,28,374,52,31,host.NAVY,true)
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var cost: Label=host.label(panel,"%d 金币 / 包"%SHOP_PACK_PRICE,20,88,374,40,22,host.TEAL)
	cost.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var affordable:=int(run.coins)>=SHOP_PACK_PRICE
	host.button(panel,"购买 1 包" if affordable else "金币不足",65,151,284,56,buy_pack,true).disabled=not affordable

func turn_shop_page(delta: int) -> void:
	shop_page+=delta
	show_route()

func toggle_shop_filter() -> void:
	shop_unowned_only=not shop_unowned_only
	shop_page=0
	show_route()

func shop_caption(card: Dictionary) -> String:
	if shop_sold(card): return "售罄"
	if shop_owned(card): return "已收藏"
	return "%d 金币"%price(card)

func shop_owned(card: Dictionary) -> bool:
	return Economy.is_duplicate_print(card,int(run.counts.get(card.id,0)))

func shop_sold(card: Dictionary) -> bool:
	return shelf=="精选" and card.id in run.get("sold",[])

func featured() -> Array:
	var inventory: Dictionary=Route.chapter(run).get("shop_goods",{})
	return inventory.get(int(run.step),SUMMIT_GOODS if run.step==8 else GOODS)

func select_shelf(value: String) -> void:
	shelf=value
	shop_page=0
	show_route()

func on_shelf(card: Dictionary) -> bool:
	if not card.playable: return false
	match shelf:
		"精选": return card.id in featured()
		"能量": return card.sub=="特殊能量" and (not PREMIUM.has(card.rarity) or run.step==8)
		"道具": return card.id not in featured() and card.sub in ["物品","宝可梦道具"] and not card.reverse and not PREMIUM.has(card.rarity) and card.uid.begins_with("CSM1DC")
		"高稀": return card.rarity=="RR" or (run.step==8 and PREMIUM.has(card.rarity))
	return false

func price(card: Dictionary) -> int:
	return Economy.price(card)

func trade_detail(card: Dictionary) -> void:
	var cost:=price(card)
	var view: ColorRect=host.inspect_card(card)
	view.color=Color("#292929f5")
	var balance:=Panel.new()
	balance.mouse_filter=MOUSE_FILTER_IGNORE
	balance.add_theme_stylebox_override("panel",host.skin(Color("#edf6f8"),22))
	host.place(view,balance,195,1125,150,55)
	coin_icon(balance,14,14,27)
	var amount: Label=host.label(balance,coin_balance.text,50,0,95,55,20,host.NAVY)
	amount.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	var cost_label: Label=host.label(view,"价格　%d 金币"%cost,28,932,484,43,24,Color.WHITE,true)
	cost_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var sold:=shop_sold(card)
	var owned:=shop_owned(card)
	var caption:="已售罄" if sold else ("金币不足" if run.coins<cost else "购买 1 张")
	if owned and not sold: caption="已收藏此印刷"
	var action: Button=host.button(view,caption,250,1019,260,65,trade.bind(card),true)
	action.disabled=sold or owned or run.coins<cost
	modal_back=view.dismiss
	view.dismissed.connect(func(): modal_back=Callable())
	host.button(view,"返回",28,1019,185,65,view.dismiss)

func trade(card: Dictionary) -> void:
	if run.step not in Route.SHOP_STEPS or run.has("prize") or card.sub=="基本能量" or not on_shelf(card): return
	var cost:=price(card)
	if run.coins<cost or shop_owned(card) or shop_sold(card): return
	var next: Dictionary=host.packs.state.duplicate(true)
	var id: String=card.id
	if shelf=="精选":
		var sold: Array=next.adventure.get("sold",[])
		sold.append(id)
		next.adventure.sold=sold
	next.adventure.coins-=cost
	next.adventure.counts[id]=int(run.counts.get(id,0))+1
	if save(next): show_route()

func buy_pack() -> void:
	if shelf!="卡包" or run.step not in Route.SHOP_STEPS or run.has("prize") or run.coins<SHOP_PACK_PRICE: return
	var next: Dictionary=host.packs.state.duplicate(true)
	next.adventure.coins-=SHOP_PACK_PRICE
	next.adventure.packs=int(run.get("packs",0))+1
	if save(next): show_route()

func leave_shop(step: int) -> void:
	if run.step!=step or step not in [4,8] or run.has("prize"): return
	var next: Dictionary=host.packs.state.duplicate(true)
	if step==4 and Route.number(run)==1:
		# 0.19.5 saves already contain the original rival and the first two trainers.
		for i in 2:
			next.adventure.enemies.append(new_enemy_pair(randi_range(0,Starters.FRONTS.size()-1)))
	next.adventure.step=step+1
	if save(next): show_route()
