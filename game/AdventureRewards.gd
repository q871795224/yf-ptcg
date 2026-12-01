extends RefCounted
## Six-card choices that can change a 60-card deck. Persist the offers when
## winning, so browsing, editing, or reloading cannot reroll a pending reward.
static func offers(catalog: Array,run: Dictionary) -> Array:
	var by_id: Dictionary={}
	var by_name: Dictionary={}
	for card: Dictionary in catalog:
		by_id[card.id]=card
		if card.playable and not card.reverse and card.rarity not in ["SR","SSR","UR","S"]:
			if not by_name.has(card.name): by_name[card.name]=card
	var types: Dictionary={}
	var own_names: Dictionary={}
	var owned: Dictionary={}
	for id: String in run.counts:
		var name: String=by_id[id].name
		owned[name]=int(owned.get(name,0))+int(run.counts[id])
	for id: String in run.deck:
		var card: Dictionary=by_id[id]
		own_names[card.name]=true
		if card.kind=="宝可梦" and card.element!="无": types[card.element]=int(types.get(card.element,0))+int(run.deck[id])
	var main_type:=""
	for type: String in types:
		if main_type.is_empty() or int(types[type])>int(types[main_type]): main_type=type
	var pokemon: Array=[]
	for card: Dictionary in by_name.values():
		if card.kind=="宝可梦" and card.element==main_type: pokemon.append(card)
	pokemon.sort_custom(func(a,b):
		var a_owned:=own_names.has(a.name)
		var b_owned:=own_names.has(b.name)
		if a_owned!=b_owned: return a_owned
		var a_rank:=3 if a.name.ends_with("GX") else (2 if a.sub=="2阶进化" else (1 if a.sub=="1阶进化" else 0))
		var b_rank:=3 if b.name.ends_with("GX") else (2 if b.sub=="2阶进化" else (1 if b.sub=="1阶进化" else 0))
		return a_rank>b_rank if a_rank!=b_rank else int(a.id)<int(b.id))
	var result: Array=[]
	var used_names: Array=[]
	for card: Dictionary in pokemon:
		if card.name in used_names or int(owned.get(card.name,0))>=4: continue
		var chain:=evolution_line(card,by_name)
		if chain.is_empty(): continue
		if not result.is_empty() and result[0].cards.has(card.id): continue
		var cards: Dictionary={}
		for i in chain.size():
			var id: String=chain[i]
			var count:=mini(4-int(owned.get(by_id[id].name,0)),[3,2,1][i] if chain.size()==3 else (3 if chain.size()==2 else 4))
			if count>0: cards[id]=count
			used_names.append(by_id[id].name)
		# A single basic is paired with matching energy; two-stage lines are 3+3.
		if chain.size()==1:
			for energy: Dictionary in by_name.values():
				if energy.sub=="基本能量" and energy.element==main_type: cards[energy.id]=2; break
		fill_support(cards,by_name,owned,main_type)
		result.append({"title":"主力进化补强" if result.is_empty() else "同属性新战力","cards":cards})
		if result.size()==2: break
	# Search, draw, and switching make both new and existing evolution lines usable.
	var support: Dictionary={}
	fill_support(support,by_name,owned,main_type)
	result.append({"title":"检索与运转支援","cards":support})
	return result

static func fill_support(cards: Dictionary,by_name: Dictionary,owned: Dictionary,element: String) -> void:
	var candidates: Array=[]
	for name: String in ["巢穴球","库库伊博士","宝可梦交替","高级球","莉莉艾"]:
		if by_name.has(name): candidates.append(by_name[name])
	for card: Dictionary in by_name.values():
		if card.kind=="训练家" and card not in candidates: candidates.append(card)
	for card: Dictionary in candidates:
		var total:=0
		for count: int in cards.values(): total+=count
		var count:=mini(6-total,mini(2,4-int(owned.get(card.name,0))-int(cards.get(card.id,0))))
		if count>0: cards[card.id]=int(cards.get(card.id,0))+count
		if total+maxi(0,count)>=6: return
	for card: Dictionary in by_name.values():
		if card.sub=="基本能量" and card.element==element:
			var total:=0
			for count: int in cards.values(): total+=count
			cards[card.id]=int(cards.get(card.id,0))+6-total
			return

static func evolution_line(card: Dictionary,by_name: Dictionary) -> Array:
	var result: Array=[str(card.id)]
	var current:=card
	for depth in 2:
		if current.sub=="基础": return result
		var parts: PackedStringArray=str(current.uid).rsplit("_",true,1)
		var data: CardData=(Engine.get_main_loop() as SceneTree).root.get_node("CardDatabase").get_card(parts[0],parts[1])
		if data==null or not by_name.has(data.evolves_from): return []
		current=by_name[data.evolves_from]
		result.push_front(str(current.id))
	return result if current.sub=="基础" else []
