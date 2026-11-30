extends Control

const Starters=preload("res://AdventureStarters.gd")
const Store=preload("res://LocalStore.gd")
const BATTLE:="user://a-adventure-match-v1.save"
const STOPS:=["劲敌","捕虫少年","精英训练家","林间商店"]
const GOODS:=["1334","1356","1340"]
var host: Control
var run: Dictionary

func setup(lobby: Control) -> void:
	host=lobby
	run=host.packs.state.get("adventure",{})
	if run.is_empty():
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
		var next: Dictionary=host.packs.state.duplicate(true)
		next.adventure={"offers":offers,"step":0,"coins":0,"sold":[]}
		if not save(next): return
	var saved:=Store.read(BATTLE)
	if has_current_battle(saved) and saved.has("winner"):
		resolve(int(saved.winner))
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
	host.reset(self)
	host.collection_background(self,"训练家冒险",host.home)
	if not run.has("deck"):
		host.label(self,"选择起始牌组",31,120,470,62,36,host.NAVY,true)
		for i in 3:
			var index:=int(run.offers[i])
			var card: Dictionary=host.by_id[Starters.LEADS[index]]
			var panel: Panel=host.collection_panel(self,25,223+i*270,490,241)
			host.picture(panel,host.print_image(card.artwork+"-art",true),12,12,198,216,true)
			host.label(panel,card.name,223,21,252,66,23,host.NAVY,true)
			host.label(panel,card.element+"属性　·　60 张",224,99,248,45,19)
			host.button(panel,"查看牌组",224,166,242,52,preview.bind(index))
		return
	var step:=int(run.step)
	var lead: Dictionary=host.by_id[Starters.LEADS[run.starter]]
	host.picture(self,host.print_image(lead.artwork+"-art"),0,101,540,304,true)
	host.label(self,"第一章　·　第 %d 关"%mini(4,step),27,426,350,45,22,host.TEAL)
	host.label(self,STOPS[mini(4,step)-1],25,470,330,72,36,host.NAVY,true)
	host.label(self,"代币　%d"%int(run.coins),373,476,160,49,20)
	if step==4:
		shop()
		return
	if host.packs.pending().get("reward",false):
		host.button(self,"继续查看首胜卡包",35,645,470,74,func(): host.pack_room(true),true)
	elif run.get("reward_due",false):
		host.button(self,"领取首胜补充包",35,645,470,74,func(): host.pack_room(true),true)
	elif run.has("prize"):
		var prize: Dictionary=host.by_id[run.prize]
		host.label(self,"选择战后奖励",35,578,450,55,24,host.NAVY,true)
		host.button(self,"领取 "+str(prize.name),35,650,470,66,claim.bind(true),true)
		host.button(self,"领取 3 枚代币",35,740,470,66,claim.bind(false))
	else:
		var enemy: Dictionary=host.by_id[Starters.LEADS[run.enemies[step-1][0]]]
		host.label(self,"对手主力　"+str(enemy.name),33,587,474,51,22)
		host.button(self,"继续挑战" if run.has("battle_seed") else "开始挑战",36,681,468,74,battle,true)
	if not run.has("battle_seed"):
		host.button(self,"调整冒险牌组",36,927,468,65,host.edit_route_deck)

func preview(index: int) -> void:
	var cards:=Starters.deck(index,Starters.PARTNERS[index])
	var panel: Panel=host.dialog(host.by_id[Starters.LEADS[index]].name,960,536)
	var values: Array=[]
	for id: String in cards: values.append(host.by_id[id])
	host.card_grid(panel,values,Rect2(12,91,512,709),func(_card): pass,cards)
	host.button(panel,"返回",18,849,108,65,host.reset.bind(host.overlay))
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
		enemies.append([front,Starters.PARTNERS[front] if i==0 else randi_range(0,19)])
	next.adventure.merge({"starter":index,"step":1,"deck":deck,"enemies":enemies},true)
	for id: String in deck: next.counts[id]=int(next.counts.get(id,0))+int(deck[id])
	if save(next):
		host.reset(host.overlay)
		show_route()

func battle() -> void:
	if run.step not in [1,2,3] or run.get("reward_due",false) or run.has("prize"): return
	if not host.deck_ready(run.deck):
		host.deck_notice("冒险牌组需满 60 张")
		return
	if not run.has("battle_seed"):
		var next: Dictionary=host.packs.state.duplicate(true)
		next.adventure.battle_seed=randi()
		if not save(next): return
	var snapshot:=Store.read(BATTLE)
	if not has_current_battle(snapshot):
		var pair: Array=run.enemies[int(run.step)-1]
		snapshot={"seed":run.battle_seed,"deck":host.counts_by_uid(run.deck),"opponent":host.counts_by_uid(Starters.deck(pair[0],pair[1]))}
	host.launch(snapshot,true,BATTLE)

func resolve(winner: int) -> void:
	var next: Dictionary=host.packs.state.duplicate(true)
	next.adventure.erase("battle_seed")
	if winner==0:
		var step:=int(run.step)
		next.adventure.step=step+1
		next.adventure.coins+=2
		if step==1: next.adventure.reward_due=true
		else: next.adventure.prize=GOODS[step-2]
	if save(next):
		if FileAccess.file_exists(BATTLE): DirAccess.remove_absolute(BATTLE)
		show_route()

func claim(card: bool) -> void:
	if not run.has("prize"): return
	var next: Dictionary=host.packs.state.duplicate(true)
	if card: next.counts[run.prize]=int(next.counts.get(run.prize,0))+1
	else: next.adventure.coins+=3
	next.adventure.erase("prize")
	if save(next): show_route()

func shop() -> void:
	if run.has("prize"):
		host.label(self,"领取上一战奖励",30,574,460,50,24)
		host.button(self,"领取 "+str(host.by_id[run.prize].name),32,660,472,60,claim.bind(true),true)
		host.button(self,"领取 3 枚代币",32,745,472,60,claim.bind(false))
		return
	host.label(self,"首段终点　·　商品每种一张",30,560,480,48,20,host.TEAL)
	for i in GOODS.size():
		var id: String=GOODS[i]
		var sold: bool=id in run.sold
		var title: String=host.by_id[id].name+("　已购" if sold else "　·　2 代币")
		var button: Button=host.button(self,title,32,637+i*89,476,65,buy.bind(id))
		button.disabled=sold or run.coins<2
	host.button(self,"调整冒险牌组",32,965,476,65,host.edit_route_deck,true)

func buy(id: String) -> void:
	if run.step!=4 or run.has("prize") or id not in GOODS or id in run.sold or run.coins<2: return
	var next: Dictionary=host.packs.state.duplicate(true)
	next.adventure.sold.append(id)
	next.adventure.coins-=2
	next.counts[id]=int(next.counts.get(id,0))+1
	if save(next): show_route()
