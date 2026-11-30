extends RefCounted

const Store=preload("res://LocalStore.gd")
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

func _init(cards: Array) -> void:
	state=Store.read(PATH)
	if not FileAccess.file_exists(PATH):
		state={"counts":{},"pending":{}}
	readable=state.get("counts") is Dictionary and state.get("pending") is Dictionary
	for series: Dictionary in SERIES:
		var pool: Array=[]
		for c: Dictionary in cards:
			if str(c.uid).begins_with(series.set+"_"): pool.append(c)
		pools.append(pool)

func is_foil(card: Dictionary) -> bool:
	return card.reverse or card.rarity=="RR" or card.rarity in SPECIAL

func counts() -> Dictionary:
	return state.get("counts",{})

func pending() -> Dictionary:
	return state.get("pending",{})

func commit(next: Dictionary) -> bool:
	if not readable or not Store.write(PATH,next): return false
	state=next
	return true

func open(series: int, pack_size:=5, quantity:=1, reward:=false) -> bool:
	if not readable or not pending().is_empty() or series<0 or series>=pools.size(): return false
	if pack_size not in [5,25] or quantity not in [1,10]: return false
	var pool: Array=pools[series]
	var plain:=pool.filter(func(c: Dictionary): return not is_foil(c))
	var regular_foil:=pool.filter(func(c: Dictionary): return is_foil(c) and c.rarity not in SPECIAL)
	var high:=pool.filter(func(c: Dictionary): return c.rarity in SPECIAL)
	if plain.is_empty() or regular_foil.is_empty() or high.is_empty(): return false
	var next:=state.duplicate(true)
	var pulls: Array=[]
	for i in quantity:
		if not draw_one(next,pulls,pool,plain,regular_foil,high,pack_size): return false
	next.pending={"series":series,"pulls":pulls,"seen":0,"pack_size":pack_size,"quantity":quantity}
	if reward:
		if not next.get("adventure",{}).get("reward_due",false) or quantity!=1 or pack_size!=5: return false
		next.adventure.reward_due=false
		next.pending.reward=true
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
		var id: String=card.id
		var copies:=int(next.counts.get(id,0))+1
		next.counts[id]=copies
		pulls.append({"id":id,"copies":copies})
	return true

func view_card(index: int) -> bool:
	if pending().is_empty() or index<0 or index>=pending().pulls.size(): return false
	if int(pending().get("cursor",-1))==index: return true
	var next:=state.duplicate(true)
	next.pending.seen=maxi(int(next.pending.seen),index+1)
	next.pending.cursor=index
	return commit(next)

func reveal(count: int) -> bool:
	if pending().is_empty() or count<int(pending().seen) or count>pending().pulls.size(): return false
	var next:=state.duplicate(true)
	next.pending.seen=count
	next.pending.erase("cursor")
	return commit(next)

func finish() -> bool:
	if pending().is_empty(): return true
	var next:=state.duplicate(true)
	next.pending={}
	return commit(next)
