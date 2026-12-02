extends SceneTree

const Catalog=preload("res://LaunchCatalog.gd")
const Rewards=preload("res://AdventureRewards.gd")
const Starters=preload("res://AdventureStarters.gd")
var checks:=0
var failed:=false

func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok:
		failed=true
		push_error("ADVENTURE_REWARDS_FAILED "+message)

func _initialize() -> void:
	run.call_deferred()

func starter_chapters(catalog: Array,by_id: Dictionary) -> void:
	for starter: int in range(Starters.FRONTS.size()):
		var deck:=Starters.deck(starter,Starters.PARTNERS[starter])
		var current: Dictionary={"deck":deck,"counts":deck.duplicate()}
		for battle in 7:
			var owned: Dictionary={}
			for id: String in current.counts: owned[by_id[id].rule_identity]=true
			var options:=Rewards.offers(catalog,current)
			check(options.size()==3,"each of the twenty starters gets three useful choices through chapter one")
			if options.size()!=3: return
			var types: Dictionary={}
			for option: Dictionary in options:
				types[option.category]=true
				var names: Dictionary={}
				for id: String in option.cards:
					var card: Dictionary=by_id[id]
					check(card.playable and not owned.has(card.rule_identity),"starter choices unlock only new playable rules")
					names[card.name]=true
				check(names.size()==4,"starter choices have four distinct names")
				for link: Array in option.get("links",[]):
					check(option.line.has(link[0]) and option.line.has(link[1]),"starter evolution rewards include their parents")
			check(types.size()==3,"starter choices use different categories")
			var chosen: Dictionary=options[battle%options.size()]
			for id: String in chosen.cards: current.counts[id]=chosen.cards[id]
			for id: String in chosen.bonus: current.counts[id]=chosen.bonus[id]

func run() -> void:
	seed(11202)
	var catalog:=Catalog.gallery()
	var by_id: Dictionary={}
	var by_rule: Dictionary={}
	for card: Dictionary in catalog:
		by_id[card.id]=card
		by_rule[card.rule_identity]=card.id
	var categories:=Rewards.categories(catalog,{"deck":{},"counts":{}})
	check(categories.size()==7,"all seven categories can be generated from current playables")
	for option: Dictionary in categories:
		var names: Dictionary={}
		for id: String in option.cards:
			var card: Dictionary=by_id[id]
			names[card.name]=true
			check(card.playable and card.sub!="基本能量" and option.cards[id]==1,"registered reward")
			match option.category:
				"gx": check(card.name.ends_with("GX"),"GX category only contains GX")
				"items": check(card.sub in ["物品","宝可梦道具"],"item and tool only")
				"stadiums": check(card.sub=="竞技场","stadium only")
				"energy": check(card.sub=="特殊能量","special energy only")
				"standalone": check(card.name in Rewards.rules.standalone,"full launch singleton only")
		check(names.size()==4,"distinct names")
		for id: String in option.bonus:
			check(by_id[id].sub=="基本能量" and option.bonus[id]==4,"four matching basic energy")
			check(option.cards.keys().any(func(key): return by_id[key].kind=="宝可梦" and by_id[key].element==by_id[id].element),"gift matches rewarded Pokémon")
		if option.category=="supporter":
			check(option.cards.keys().any(func(id): return by_id[id].sub=="支援者"),"at least one supporter")
			check("core" in option.tiers.values(),"at least one thematic core")
		if option.category=="evolution":
			for link: Array in option.links:
				check(option.line.has(link[0]) and option.line.has(link[1]),"all evolution edges connect")

	var counts: Dictionary={}
	for id: String in by_rule.values(): counts[id]=1
	check(Rewards.offers(catalog,{"deck":{},"counts":counts}).is_empty(),"completed collection receives no card options")
	var eligible: Array=catalog.filter(func(c: Dictionary): return c.id in ["1088","1089","1090","1334","1336","1340","1"])
	var mixed:=Rewards.categories(eligible,{"deck":{},"counts":{"1088":1}})
	check(mixed.size()==1 and mixed[0].category=="evolution","only the viable category remains at scarcity")
	if not mixed.is_empty():
		var evolution: Dictionary=mixed[0]
		check(evolution.line.has("妙蛙种子") and not evolution.cards.has("1088"),"owned ancestor remains in displayed chain only")
		check(evolution.cards.has("1089") and evolution.cards.has("1090") and evolution.cards.size()==4,"available descendants and helper cards fill four slots")
		check(evolution.bonus=={"1":4},"missing basic energy granted separately")
		var again:=Rewards.categories(eligible,{"deck":{},"counts":{"1088":1,"1":1}})
		check(not again.is_empty() and again[0].bonus.is_empty(),"existing basic energy suppresses the gift")

	var gx: Array=[
		{"name":"A GX","element":"火"},{"name":"B GX","element":"火"},
		{"name":"B GX","element":"水"},{"name":"C GX","element":"水"},
		{"name":"D GX","element":"水"},{"name":"E GX","element":"草"},
		{"name":"F GX","element":"雷"},
	]
	var sample:=Rewards.gx_bundle(gx,"草")
	var types: Dictionary={}
	for card: Dictionary in sample: types[card.element]=true
	check(sample.size()==4 and types.size()==2,"GX finds a minimum-type cover despite repeat names")
	check(Rewards.gx_bundle(gx.slice(0,4),"火").is_empty(),"less than four distinct GX names skips the category")
	starter_chapters(catalog,by_id)
	if not failed: print("ADVENTURE_REWARDS_PASS checks=",checks)
	quit(1 if failed else 0)
