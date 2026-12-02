extends RefCounted

const Store=preload("res://LocalStore.gd")
const Starters=preload("res://AdventureStarters.gd")
const Economy=preload("res://CardEconomy.gd")
const PATH:="user://a-pack-collection-v1.save"
const SERIES:=[
	{"name":"赫","set":"CSM1aC","ink":"943d42","light":"f1c16b","featured":["104","114","190"]},
	{"name":"苍","set":"CSM1bC","ink":"276354","light":"97d3a2","featured":["461","514","522"]},
	{"name":"泽","set":"CSM1cC","ink":"405d91","light":"a1d7e9","featured":["760","838","831"]}
]
const SPECIAL:=["S","SR","SSR","UR"]
const NATURAL_HIGH_ONE_IN:=30
const GUARANTEE:={"RR":5,"S":10,"SR":15,"SSR":20,"UR":25}
var rng:=RandomNumberGenerator.new()
var pools: Array=[]
var state: Dictionary
var readable:=true
var by_id: Dictionary={}
var prints_by_rule: Dictionary={}

func _init(cards: Array) -> void:
	for card: Dictionary in cards:
		var id:=str(card.id)
		var identity:=str(card.rule_identity)
		by_id[id]=card
		if not prints_by_rule.has(identity): prints_by_rule[identity]=[]
		prints_by_rule[identity].append(id)
	state=Store.read(PATH)
	if not FileAccess.file_exists(PATH):
		state={"counts":{},"pending":{}}
	readable=state.get("counts") is Dictionary and state.get("pending") is Dictionary
	if readable: migrate_adventure()
	if readable: migrate_adventure_rewards()
	if readable:
		var next:=state.duplicate(true)
		if normalize_inventories(next): readable=commit(next)
	for series: Dictionary in SERIES:
		var pool: Array=[]
		for c: Dictionary in cards:
			if c.playable and str(c.uid).begins_with(series.set+"_"): pool.append(c)
		pools.append(pool)

func migrate_adventure() -> void:
	var old: Dictionary=state.get("adventure",{})
	if not old.has("deck") or old.has("counts"): return
	var next:=state.duplicate(true)
	var run: Dictionary=next.adventure
	var index:=int(run.starter)
	var owned:=Starters.deck(index,Starters.PARTNERS[index])
	for id: String in run.sold: owned[id]=int(owned.get(id,0))+1
	if next.pending.get("reward",false):
		run.pending=next.pending
		next.pending={}
		for pull: Dictionary in run.pending.pulls:
			owned[pull.id]=int(owned.get(pull.id,0))+1
			pull.copies=owned[pull.id]
	# Older saves recorded the active deck, but not the source of every unused card.
	for id: String in run.deck: owned[id]=maxi(owned.get(id,0),run.deck[id])
	run.counts=owned
	readable=commit(next)

func migrate_adventure_rewards() -> void:
	var run: Dictionary=state.get("adventure",{})
	if run.is_empty(): return
	if not run.has("reward_due") and (not run.has("reward_offers") or run.has("coin_due")): return
	var next:=state.duplicate(true)
	if run.get("reward_due",false):
		next.adventure.packs=int(run.get("packs",0))+1
	next.adventure.erase("reward_due")
	if run.has("reward_offers") and not run.has("coin_due"):
		next.adventure.coin_due=true
	readable=commit(next)

func adventure_packs() -> int:
	return int(state.get("adventure",{}).get("packs",0))

func is_foil(card: Dictionary) -> bool:
	return card.reverse or card.rarity=="RR" or card.rarity in SPECIAL

func counts(adventure:=false) -> Dictionary:
	return state.get("adventure",{}).get("counts",{}) if adventure else state.get("counts",{})

func is_unlocked(card: Dictionary,adventure:=false) -> bool:
	var owned:=counts(adventure)
	return has_rule(card,owned)

func has_rule(card: Dictionary,owned: Dictionary) -> bool:
	for id: String in prints_by_rule.get(card.rule_identity,[]):
		if int(owned.get(id,0))>0: return true
	return false

func grant_print(inventory: Dictionary,card: Dictionary) -> Dictionary:
	var id: String=card.id
	var owned: Dictionary=inventory.counts
	var before:=int(owned.get(id,0))
	var pull: Dictionary={"id":id,"copies":before}
	if Economy.is_duplicate_print(card,before):
		pull.converted_coins=Economy.melt_value(card)
		inventory.coins=int(inventory.get("coins",0))+int(pull.converted_coins)
		return pull
	if before==0 and has_rule(card,owned): pull.new_art=true
	pull.copies=before+1
	owned[id]=pull.copies
	return pull

func deck_copies(card: Dictionary,adventure:=false) -> int:
	if not card.playable: return 0
	var owned:=int(counts(adventure).get(card.id,0))
	if card.sub=="基本能量": return 60
	# An unowned illustration remains unavailable as a deck printing.
	if owned<=0: return 0
	return 1 if card.get("prism_star",false) else Economy.COPY_LIMIT

func pending(adventure:=false) -> Dictionary:
	return state.get("adventure",{}).get("pending",{}) if adventure else state.get("pending",{})

func commit(next: Dictionary) -> bool:
	if not readable: return false
	var checked:=next.duplicate(true)
	normalize_inventories(checked)
	if not Store.write(PATH,checked): return false
	state=checked
	return true

func normalize_inventories(data: Dictionary) -> bool:
	var changed:=normalize_inventory(data)
	if data.get("adventure",{}).get("counts") is Dictionary:
		changed=normalize_inventory(data.adventure) or changed
	return changed

func normalize_inventory(inventory: Dictionary) -> bool:
	var changed:=false
	var overflow: Dictionary={}
	for id: String in inventory.get("counts",{}):
		if not by_id.has(id) or not Economy.capped(by_id[id]): continue
		var excess:=int(inventory.counts[id])-Economy.COPY_LIMIT
		if excess<=0: continue
		inventory.counts[id]=Economy.COPY_LIMIT
		inventory.coins=int(inventory.get("coins",0))+excess*Economy.melt_value(by_id[id])
		overflow[id]=excess
		changed=true
	# Old unfinished packs already own their cards. Attribute converted copies
	# to their reveal records without crediting the same surplus twice.
	for pull: Dictionary in inventory.get("pending",{}).get("pulls",[]):
		var id:=str(pull.id)
		if not by_id.has(id) or not Economy.capped(by_id[id]) or int(pull.copies)<=Economy.COPY_LIMIT: continue
		pull.copies=Economy.COPY_LIMIT
		if int(overflow.get(id,0))>0:
			pull.converted_coins=Economy.melt_value(by_id[id])
			overflow[id]-=1
		changed=true
	return changed

func open(series: int, pack_size:=5, quantity:=1, reward:=false) -> bool:
	if not readable or not pending(reward).is_empty() or series<0 or series>=pools.size(): return false
	if pack_size not in [5,25] or quantity not in [1,5,10]: return false
	if reward and (adventure_packs()<quantity or pack_size!=5): return false
	var pool: Array=pools[series]
	var plain:=pool.filter(func(c: Dictionary): return not is_foil(c))
	var regular_foil:=pool.filter(func(c: Dictionary): return is_foil(c) and c.rarity not in SPECIAL)
	var high:=pool.filter(func(c: Dictionary): return c.rarity in SPECIAL)
	if plain.is_empty() or regular_foil.is_empty() or high.is_empty(): return false
	var next:=state.duplicate(true)
	var inventory: Dictionary=next.adventure if reward else next
	var pulls: Array=[]
	if reward:
		var final_pool:=pool.filter(func(c: Dictionary): return c.reverse or c.rarity=="RR" or c.rarity in SPECIAL)
		if final_pool.is_empty(): return false
		for pack in quantity:
			for i in 4: pulls.append(grant_print(inventory,pool[rng.randi_range(0,pool.size()-1)]))
			pulls.append(grant_print(inventory,final_pool[rng.randi_range(0,final_pool.size()-1)]))
	else:
		for i in quantity:
			if not draw_one(inventory,pulls,pool,plain,regular_foil,high,pack_size): return false
	inventory.pending={"series":series,"pulls":pulls,"seen":0,"pack_size":pack_size,"quantity":quantity}
	if reward:
		inventory.packs-=quantity
	return commit(next)

func draw_one(next: Dictionary,pulls: Array,pool: Array,plain: Array,regular_foil: Array,high: Array,pack_size: int) -> bool:
	var misses: Dictionary=next.get("misses",{})
	var sampled: Array[Dictionary]=[]
	var drawn_ranks: Dictionary={}
	for rank: String in GUARANTEE:
		if int(misses.get(rank,0))+1<GUARANTEE[rank]: continue
		var eligible:=pool.filter(func(c: Dictionary): return c.rarity==rank)
		if eligible.is_empty(): return false
		sampled.append(eligible[rng.randi_range(0,eligible.size()-1)])
		drawn_ranks[rank]=true

	# Keep the existing natural foil draw when there is room around the guarantees.
	if sampled.size()<pack_size:
		var candidates:=high if rng.randi_range(1,6 if pack_size==25 else NATURAL_HIGH_ONE_IN)==1 else regular_foil
		var foil: Dictionary=candidates[rng.randi_range(0,candidates.size()-1)]
		if not drawn_ranks.has(foil.rarity):
			sampled.append(foil)
			drawn_ranks[foil.rarity]=true
	if pack_size==25:
		while sampled.size()<5:
			var extra: Dictionary=regular_foil[rng.randi_range(0,regular_foil.size()-1)]
			sampled.append(extra)
			drawn_ranks[extra.rarity]=true
	while sampled.size()<pack_size:
		sampled.append(plain[rng.randi_range(0,plain.size()-1)])
	for i in range(sampled.size()-1,0,-1):
		var j:=rng.randi_range(0,i)
		var swap:=sampled[i]
		sampled[i]=sampled[j]
		sampled[j]=swap

	for rank: String in GUARANTEE:
		misses[rank]=0 if drawn_ranks.has(rank) else int(misses.get(rank,0))+1
	next.misses=misses
	for card in sampled:
		pulls.append(grant_print(next,card))
	return true

func view_card(index: int,adventure:=false) -> bool:
	if pending(adventure).is_empty() or index<0 or index>=pending(adventure).pulls.size(): return false
	if int(pending(adventure).get("cursor",-1))==index: return true
	var next:=state.duplicate(true)
	var inventory: Dictionary=next.adventure if adventure else next
	inventory.pending.seen=maxi(int(inventory.pending.seen),index+1)
	inventory.pending.cursor=index
	return commit(next)

func reveal(count: int,adventure:=false) -> bool:
	if pending(adventure).is_empty() or count<int(pending(adventure).seen) or count>pending(adventure).pulls.size(): return false
	var next:=state.duplicate(true)
	var inventory: Dictionary=next.adventure if adventure else next
	inventory.pending.seen=count
	inventory.pending.erase("cursor")
	return commit(next)

func finish(adventure:=false) -> bool:
	if pending(adventure).is_empty(): return true
	var next:=state.duplicate(true)
	var inventory: Dictionary=next.adventure if adventure else next
	inventory.pending={}
	return commit(next)
