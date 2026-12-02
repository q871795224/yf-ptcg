extends RefCounted
## Produce one candidate per category, then sample categories uniformly.
static var rules: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://adventure-reward-rules.json"))

static func offers(catalog: Array,run: Dictionary) -> Array:
	var candidates:=categories(catalog,run)
	candidates.shuffle()
	if candidates.size()<3:
		var represented: Dictionary={}
		var catalog_by_id: Dictionary={}
		for card: Dictionary in catalog:
			catalog_by_id[card.id]=card
			if int(run.counts.get(card.id,0))>0: represented[card.rule_identity]=true
		for option: Dictionary in candidates:
			for id: String in option.cards: represented[catalog_by_id[id].rule_identity]=true
		var missing:=catalog.filter(func(card: Dictionary):
			return card.playable and card.sub!="基本能量" and not represented.has(card.rule_identity))
		missing.shuffle()
		while candidates.size()<3 and not missing.is_empty():
			var card: Dictionary=missing.pop_back()
			if represented.has(card.rule_identity): continue
			represented[card.rule_identity]=true
			candidates.append(offer("single","卡牌解锁",[card]))
	return candidates.slice(0,3)

static func categories(catalog: Array,run: Dictionary) -> Array:
	var unlocked: Dictionary={}
	var main_types: Dictionary={}
	for card: Dictionary in catalog:
		if int(run.counts.get(card.id,0))>0: unlocked[card.rule_identity]=true
		if card.kind=="宝可梦" and card.element!="无":
			var amount:=int(run.deck.get(card.id,0))
			if amount>0: main_types[card.element]=int(main_types.get(card.element,0))+amount
	var main_type:=""
	for type: String in main_types:
		if main_type.is_empty() or main_types[type]>main_types[main_type]: main_type=type

	var owned: Dictionary={}
	var available: Dictionary={}
	var seen: Dictionary={}
	# Prefer ordinary printings when the same rules appear several times.
	for premium in [false,true]:
		for card: Dictionary in catalog:
			if not card.playable: continue
			if card.sub=="基本能量": continue
			if unlocked.has(card.rule_identity):
				if int(run.counts.get(card.id,0))>0 and not owned.has(card.name): owned[card.name]=card
				continue
			var special: bool=card.reverse or card.rarity in ["SR","SSR","UR","S"]
			if special!=premium or seen.has(card.rule_identity): continue
			seen[card.rule_identity]=true
			if not available.has(card.name): available[card.name]=[]
			available[card.name].append(card)

	var trainers:=named_pool(available,rules.trainers)
	var items:=trainers.filter(func(c: Dictionary): return c.sub in ["物品","宝可梦道具"])
	var stadiums:=trainers.filter(func(c: Dictionary): return c.sub=="竞技场")
	var special_energy:=all_matching(available,func(c: Dictionary): return c.sub=="特殊能量")
	var gx:=all_matching(available,func(c: Dictionary): return c.kind=="宝可梦" and c.name.ends_with("GX"))
	var singles:=named_pool(available,rules.standalone)
	var preferred:=singles.filter(func(c: Dictionary): return c.element in [main_type,"无"])
	var result: Array=[]
	var evolution:=evolution_bundle(available,owned,items+stadiums,main_type)
	if not evolution.is_empty():
		result.append(offer("evolution","进化组合",evolution.cards,{"line":evolution.line,"links":evolution.links}))
	add_category(result,"gx","GX 组合",gx_bundle(gx,main_type))
	add_category(result,"items","物品／道具组合",select_four(items))
	add_category(result,"stadiums","竞技场组合",select_four(stadiums))
	add_category(result,"energy","特殊能量组合",select_four(special_energy))
	add_category(result,"standalone","单体宝可梦组合",select_four(singles,preferred))
	var supporters:=supporter_bundle(trainers)
	if not supporters.is_empty():
		result.append(offer("supporter","支援者组合 · "+supporters.title,supporters.cards,{"tiers":supporters.tiers}))
	return result

static func named_pool(available: Dictionary,names: Array) -> Array:
	var pool: Array=[]
	for name: String in names:
		if available.has(name): pool.append_array(available[name])
	return pool

static func all_matching(available: Dictionary,matches: Callable) -> Array:
	var pool: Array=[]
	for variants: Array in available.values():
		pool.append_array(variants.filter(matches))
	return pool

static func fill(cards: Array,pool: Array) -> void:
	var choices:=pool.duplicate()
	choices.shuffle()
	for card: Dictionary in choices:
		if cards.size()==4: return
		if not cards.any(func(c: Dictionary): return c.name==card.name): cards.append(card)

static func select_four(pool: Array,preferred: Array=[]) -> Array:
	var result: Array=[]
	fill(result,preferred)
	fill(result,pool)
	return result if result.size()==4 else []

static func offer(category: String,title: String,cards: Array,extra: Dictionary={}) -> Dictionary:
	var result: Dictionary={"category":category,"title":title,"cards":{}}
	result.merge(extra)
	for card: Dictionary in cards:
		result.cards[card.id]=1
	return result

static func add_category(result: Array,category: String,title: String,cards: Array) -> void:
	if not cards.is_empty(): result.append(offer(category,title,cards))

static func gx_bundle(pool: Array,main_type: String) -> Array:
	if select_four(pool).is_empty(): return []
	var elements: Array=[]
	for card: Dictionary in pool:
		if card.element not in elements: elements.append(card.element)
	elements.shuffle()
	if main_type in elements:
		elements.erase(main_type)
		elements.push_front(main_type)
	for size in range(1,mini(4,elements.size())+1):
		var bundle:=gx_with_types(pool,elements,0,size,[])
		if not bundle.is_empty(): return bundle
	return []

static func gx_with_types(pool: Array,elements: Array,start: int,remaining: int,chosen: Array) -> Array:
	if remaining==0:
		return select_four(pool.filter(func(card: Dictionary): return card.element in chosen))
	for i in range(start,elements.size()-remaining+1):
		var result:=gx_with_types(pool,elements,i+1,remaining-1,chosen+[elements[i]])
		if not result.is_empty(): return result
	return []

static func evolution_bundle(available: Dictionary,owned: Dictionary,helpers: Array,main_type: String) -> Dictionary:
	var viable_shorts: Array=[]
	for names: Array in rules.short_families:
		if names.all(func(name: String): return available.has(name) or owned.has(name)):
			viable_shorts.append(names)
	var recipes: Array=rules.families.duplicate()
	for i in viable_shorts.size():
		for j in range(i+1,viable_shorts.size()):
			recipes.append(viable_shorts[i]+viable_shorts[j])
	recipes.shuffle()
	var fallback: Dictionary={}
	for names: Array in recipes:
		var bundle:=evolution_recipe(names,available,owned,helpers)
		if bundle.is_empty(): continue
		if main_type.is_empty() or bundle.cards.any(func(card: Dictionary): return card.kind=="宝可梦" and card.element==main_type):
			return bundle
		if fallback.is_empty(): fallback=bundle
	return fallback

static func evolution_recipe(names: Array,available: Dictionary,owned: Dictionary,helpers: Array) -> Dictionary:
	var line: Dictionary={}
	var links: Array=[]
	var reward: Array=[]
	for name: String in names:
		var card: Dictionary=owned.get(name,{})
		if available.has(name):
			card=available[name].pick_random()
			reward.append(card)
		if card.is_empty(): return {}
		line[name]=card.id
		if rules.parents.has(name): links.append([rules.parents[name],name])
	if not reward.any(func(card: Dictionary): return card.kind=="宝可梦"): return {}
	fill(reward,helpers.filter(func(card: Dictionary): return card.name not in names))
	return {"cards":reward,"line":line,"links":links} if reward.size()==4 else {}

static func supporter_bundle(trainers: Array) -> Dictionary:
	var supporters:=trainers.filter(func(card: Dictionary): return card.sub=="支援者")
	if supporters.is_empty(): return {}
	var themes: Array=rules.themes.duplicate()
	themes.shuffle()
	for theme: Dictionary in themes:
		var core:=trainers.filter(func(card: Dictionary): return card.name in theme.core)
		if core.is_empty(): continue
		var related:=trainers.filter(func(card: Dictionary): return card.name in theme.related)
		var cards: Array=[]
		if not core.any(func(card: Dictionary): return card.sub=="支援者"):
			var related_supporters:=related.filter(func(card: Dictionary): return card.sub=="支援者")
			cards.append((supporters if related_supporters.is_empty() else related_supporters).pick_random())
		fill(cards,core)
		fill(cards,related)
		fill(cards,trainers)
		if cards.size()!=4: continue
		var tiers: Dictionary={}
		for card: Dictionary in cards:
			tiers[card.id]="core" if card.name in theme.core else ("related" if card.name in theme.related else "general")
		return {"title":theme.title,"cards":cards,"tiers":tiers}
	return {}
