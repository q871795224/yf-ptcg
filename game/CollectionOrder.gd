extends RefCounted

const ELEMENTS := ["草","火","水","雷","超","斗","恶","钢","妖","龙","无"]
const TRAINERS := ["支援者","宝可梦道具","竞技场","物品"]

static func species(name: String) -> String:
	return name.trim_suffix("GX").strip_edges()

static func groups(catalog: Array) -> Array:
	var set_order: Dictionary={}
	var parents: Dictionary={}
	for card: Dictionary in catalog:
		var set_code: String=card.uid.get_slice("_",0)
		if not set_order.has(set_code):
			set_order[set_code]=set_order.size()
		var parent: String=card.collection_parent
		if card.kind=="宝可梦" and not parent.is_empty():
			parents[species(card.name)]=species(parent)
	var prints:=catalog.duplicate()
	prints.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
		var first: int=set_order[a.uid.get_slice("_",0)]
		var second: int=set_order[b.uid.get_slice("_",0)]
		return first<second if first!=second else int(a.id)<int(b.id))

	var pokemon: Dictionary={}
	var trainers: Dictionary={}
	var energy: Array=[]
	var print_order: Dictionary={}
	var species_order: Dictionary={}
	var depths: Dictionary={}
	var species_elements: Dictionary={}
	var family_elements: Dictionary={}
	for card: Dictionary in prints:
		if card.kind=="宝可梦": species_elements.get_or_add(species(card.name),card.element)
	for card: Dictionary in prints:
		print_order[card.id]=print_order.size()
		match card.kind:
			"宝可梦":
				var name:=species(card.name)
				if not species_order.has(name): species_order[name]=species_order.size()
				var root:=name
				var lineage: Array=[name]
				while parents.has(root) and parents[root] not in lineage:
					root=parents[root]
					lineage.append(root)
				depths[name]=lineage.size()-1
				var anchor: String=family_elements.get_or_add(root,species_elements.get(root,card.element))
				if not pokemon.has(anchor): pokemon[anchor]={}
				if not pokemon[anchor].has(root): pokemon[anchor][root]=[]
				pokemon[anchor][root].append(card)
			"训练家":
				if not trainers.has(card.sub): trainers[card.sub]=[]
				trainers[card.sub].append([card])
			"能量":
				energy.append([card])

	var result: Array=[]
	var elements:=ELEMENTS+pokemon.keys().filter(func(value): return value not in ELEMENTS)
	for element: String in elements:
		for family: Array in pokemon.get(element,{}).values():
			family.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
				var first:=species(a.name)
				var second:=species(b.name)
				if depths[first]!=depths[second]: return depths[first]<depths[second]
				if first!=second: return species_order[first]<species_order[second]
				var first_gx: bool=a.name.ends_with("GX")
				var second_gx: bool=b.name.ends_with("GX")
				if first_gx!=second_gx: return not first_gx
				return print_order[a.id]<print_order[b.id])
			result.append(family)
	for subtype: String in TRAINERS+trainers.keys().filter(func(value): return value not in TRAINERS):
		result.append_array(trainers.get(subtype,[]))
	result.append_array(energy)
	return result
