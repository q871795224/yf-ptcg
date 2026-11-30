extends RefCounted

const Store=preload("res://LocalStore.gd")
const PATH:="user://a-pack-collection-v1.save"
const SERIES:=[
	{"name":"赫","set":"CSM1aC","ink":"943d42","light":"f1c16b","featured":["104","114","190"]},
	{"name":"苍","set":"CSM1bC","ink":"276354","light":"97d3a2","featured":["461","514","522"]},
	{"name":"泽","set":"CSM1cC","ink":"405d91","light":"a1d7e9","featured":["760","838","831"]}
]
const SPECIAL:=["S","SR","SSR","UR"]
const HIGH_ONE_IN:=30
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

func open(series: int) -> bool:
	if not readable or not pending().is_empty() or series<0 or series>=pools.size(): return false
	var pool: Array=pools[series]
	var plain:=pool.filter(func(c: Dictionary): return not is_foil(c))
	var regular_foil:=pool.filter(func(c: Dictionary): return is_foil(c) and c.rarity not in SPECIAL)
	var high:=pool.filter(func(c: Dictionary): return c.rarity in SPECIAL)
	if plain.is_empty() or regular_foil.is_empty() or high.is_empty(): return false
	# Four plain prints and one foil, with a random reveal position.
	var foil_pool:=high if rng.randi_range(1,HIGH_ONE_IN)==1 else regular_foil
	var foil_slot:=rng.randi_range(0,4)
	var sampled: Array[Dictionary]=[]
	for slot in 5:
		var candidates:=foil_pool if slot==foil_slot else plain
		sampled.append(candidates[rng.randi_range(0,candidates.size()-1)])
	var next:=state.duplicate(true)
	var pulls: Array=[]
	for card in sampled:
		var id: String=card.id
		var copies:=int(next.counts.get(id,0))+1
		next.counts[id]=copies
		pulls.append({"id":id,"copies":copies})
	next.pending={"series":series,"pulls":pulls,"seen":0}
	return commit(next)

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
