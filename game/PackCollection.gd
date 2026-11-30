extends RefCounted

const Store=preload("res://LocalStore.gd")
const PATH:="user://a-pack-collection-v1.save"
const SERIES:=[
	{"name":"日耀","set":"CSM1aC","cover":"122","featured":["104","114","190"],"ink":"723a38","light":"f2bf79"},
	{"name":"林影","set":"CSM1bC","cover":"459","featured":["461","514","522"],"ink":"24564f","light":"a2d9a6"},
	{"name":"潮歌","set":"CSM1cC","cover":"758","featured":["760","770","831"],"ink":"344d70","light":"c4c7f0"}
]
const ORDINARY:=["C","U"]
const FOURTH:=["U","R"]
const REVERSE:=["C★","U★","R★"]
const SPECIAL:=["S","SR","SSR","UR"]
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
	var roll:=rng.randi_range(0,99)
	var last:=REVERSE if roll<75 else (["RR"] if roll<93 else SPECIAL)
	var next:=state.duplicate(true)
	var pulls: Array=[]
	for rarities: Array in [ORDINARY,ORDINARY,ORDINARY,FOURTH,last]:
		var eligible: Array=[]
		for c: Dictionary in pools[series]:
			if c.rarity in rarities: eligible.append(c.id)
		if eligible.is_empty(): return false
		var id: String=eligible[rng.randi_range(0,eligible.size()-1)]
		var copies:=int(next.counts.get(id,0))+1
		next.counts[id]=copies
		pulls.append({"id":id,"copies":copies})
	next.pending={"series":series,"pulls":pulls,"seen":0}
	return commit(next)

func reveal(count: int) -> bool:
	if pending().is_empty() or count<int(pending().seen) or count>pending().pulls.size(): return false
	var next:=state.duplicate(true)
	next.pending.seen=count
	return commit(next)

func finish() -> bool:
	if pending().is_empty(): return true
	var next:=state.duplicate(true)
	next.pending={}
	return commit(next)
