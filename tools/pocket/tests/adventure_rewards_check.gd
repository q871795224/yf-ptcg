extends "pack_open_check.gd"
const Rewards=preload("res://AdventureRewards.gd")
const Starters=preload("res://AdventureStarters.gd")

func run() -> void:
	output=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(output)
	lobby=Lobby.new(); root.add_child(lobby)
	lobby.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await settle()
	for starter in 20:
		var deck:=Starters.deck(starter,Starters.PARTNERS[starter])
		var run: Dictionary={"deck":deck,"counts":deck.duplicate()}
		for battle in 7:
			var offers:=Rewards.offers(lobby.catalog,run)
			check(offers.size()==3,"all twenty starters retain three reward choices throughout a chapter")
			for offer: Dictionary in offers:
				var total:=0
				var names: Dictionary={}
				for id: String in run.counts:
					var name: String=lobby.by_id[id].name
					names[name]=int(names.get(name,0))+int(run.counts[id])
				for id: String in offer.cards:
					var card: Dictionary=lobby.by_id[id]
					var amount:=int(offer.cards[id])
					check(amount>0 and card.playable,"only positive playable rewards")
					total+=amount
					if card.sub!="基本能量": check(int(names.get(card.name,0))+amount<=4,"non-energy rewards stop at four copies across printings")
					if card.kind=="宝可梦" and card.sub!="基础":
						var parts: PackedStringArray=str(card.uid).rsplit("_",true,1)
						var data: CardData=root.get_node("CardDatabase").get_card(parts[0],parts[1])
						var parent:=names.has(data.evolves_from)
						for other: String in offer.cards:
							if lobby.by_id[other].name==data.evolves_from: parent=true
						check(parent,"evolution reward has its preceding stage in inventory or the same bundle")
				check(total==6,"every offered reward contains six cards")
			for id: String in offers[battle%3].cards: run.counts[id]=int(run.counts.get(id,0))+int(offers[battle%3].cards[id])
	if not failed: print("ADVENTURE_REWARDS_PASS checks=",checks)
	lobby.queue_free(); await settle(); quit(1 if failed else 0)
