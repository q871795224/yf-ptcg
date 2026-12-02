extends RefCounted
## Present the current upstream selection step on the mobile board.
var board: Control
var token:=-1
var session_id:=-1
var selected: Array=[]
var source_index:=-1
var scroll_offset:=0
var transfer_source: PokemonSlot
var evolution_source: CardInstance
var evolution_target: PokemonSlot

func evolution_pairs() -> Array:
	var items: Array=step().get("items",[])
	if items.is_empty(): return []
	for item: Variant in items:
		if not item is Dictionary or item.get("kind")!="evolve" or not item.get("card") is CardInstance or not item.get("target_slot") is PokemonSlot: return []
	return items

func evolution_cards() -> Array:
	var result: Array=[]
	for pair: Dictionary in evolution_pairs():
		if evolution_target!=null and pair.target_slot!=evolution_target: continue
		if pair.card not in result: result.append(pair.card)
	return result

func choose_evolution_card(card: CardInstance) -> void:
	if card not in evolution_cards(): return
	evolution_source=card
	if evolution_target!=null: pick_slot(evolution_target)
	else: board.refresh()

func _init(owner: Control) -> void:
	board=owner

func step() -> Dictionary:
	return board.game.interaction.current_step() if board.game.interaction!=null else {}

func field_targets() -> Array:
	var current:=step()
	if board.game.interaction==null or board.game.interaction.chooser()!=0: return []
	if is_energy_transfer():
		if transfer_source==null:
			return current.source_groups.map(func(group: Dictionary): return group.slot)
		if source_index>=0:
			return current.target_items.filter(func(slot: PokemonSlot): return slot!=transfer_source)
		return []
	var pairs:=evolution_pairs()
	if not pairs.is_empty():
		var targets: Array=[]
		for pair: Dictionary in pairs:
			if evolution_source!=null and pair.card!=evolution_source: continue
			if pair.target_slot not in targets: targets.append(pair.target_slot)
		return targets
	if current.get("ui_mode","") in ["card_assignment","counter_distribution"]:
		return current.get("target_items",[])
	var items: Array=current.get("items",[])
	for item: Variant in items:
		if not item is PokemonSlot: return []
	return items

func sync() -> void:
	var session: RefCounted=board.game.interaction
	if session==null or session.chooser()!=0: return
	if token!=session.token or session_id!=session.get_instance_id():
		token=session.token
		session_id=session.get_instance_id()
		selected.clear()
		source_index=-1
		scroll_offset=0
		transfer_source=null
		evolution_source=null
		evolution_target=null

func on_hand() -> bool:
	var session: RefCounted=board.game.interaction
	if session==null or session.chooser()!=0: return false
	var current:=step()
	if current.get("id","")!="discard_cards" or current.get("items",[]).is_empty(): return false
	var hand: Array=board.game.gsm.game_state.players[0].hand
	for card: Variant in current.items:
		if not card in hand: return false
	return true

func is_energy_transfer() -> bool:
	if board.game.interaction==null or board.game.interaction.kind!="trainer": return false
	var current:=step()
	return current.get("id","")=="energy_assignment" and current.has("source_groups")

func transfer_candidates() -> Array:
	for group: Dictionary in step().get("source_groups",[]):
		if group.slot==transfer_source: return group.energy_indices
	return []

func reserved_energy(slot: PokemonSlot) -> CardInstance:
	if slot==transfer_source and source_index>=0 and is_energy_transfer():
		return step().source_items[source_index]
	return null

func choose_transfer_source(slot: PokemonSlot) -> void:
	transfer_source=slot
	var current:=step()
	var candidates:=transfer_candidates()
	if board.game.equivalent_basic_energy(candidates.map(func(index: int): return current.source_items[index])):
		choose_transfer_energy(candidates[0])
	else:
		board.refresh()

func choose_transfer_energy(index: int) -> void:
	if index not in transfer_candidates(): return
	source_index=index
	board.lift_transfer_energy(transfer_source,reserved_energy(transfer_source))

func show_energy_transfer() -> void:
	var energy:=reserved_energy(transfer_source)
	if transfer_source!=null and energy==null:
		var sheet: Control=board.card_sheet("从%s移出哪张能量？"%transfer_source.get_pokemon_name(),true)
		var current:=step()
		var shown: Dictionary={}
		for index: int in transfer_candidates():
			var card: CardInstance=current.source_items[index]
			var uid:=card.card_data.get_uid()
			if shown.has(uid): continue
			shown[uid]=true
			sheet.add_card(card.card_data,card.get_name(),0,true,choose_transfer_energy.bind(index))
		board.button(sheet,"返回选来源",Rect2(36,711,178,48),reset_energy_transfer)
		board.button(sheet,"取消",Rect2(332,711,171,48),cancel)
		return
	var title: String="点选拥有基本能量的宝可梦" if energy==null else "点选接收%s的宝可梦"%energy.get_name()
	board.caption(board.hud,title,Rect2(15,175,510,54),21,true)
	board.button(board.hud,"取消",Rect2(394,608,125,48),cancel)
	if energy!=null:
		board.button(board.hud,"重选来源",Rect2(23,608,125,48),reset_energy_transfer)

func reset_energy_transfer() -> void:
	source_index=-1
	transfer_source=null
	board.refresh()

func show() -> void:
	var session: RefCounted=board.game.interaction
	if session==null or session.chooser()!=0: return
	if is_energy_transfer():
		show_energy_transfer()
		return
	var current:=step()
	var targets:=field_targets()
	var on_field:=not targets.is_empty()
	var parent: Control=board.hud
	var mode: String=current.get("ui_mode","")
	var hand_cost:=on_hand()
	if not evolution_pairs().is_empty():
		var prompt: Label=board.caption(parent,"点选发光的 2 阶进化手牌与场上基础宝可梦",Rect2(15,177,510,58),20,true)
		prompt.name="EvolutionPrompt"
		board.button(parent,"取消进化",Rect2(369,609,151,48),cancel)
		return
	var readonly: bool=current.get("readonly",false) or current.get("id","")=="empty_search_view_deck"
	var visual:=false
	if hand_cost:
		var prompt: Label=board.caption(parent,"%s   %d / %d" % [current.title,selected.size(),current.max_select],Rect2(23,857,494,46),23)
		prompt.add_theme_stylebox_override("normal",board.box(Color("#243f51ee"),18))
	elif on_field:
		board.caption(parent,str(current.get("title","选择目标")),Rect2(15,184,510,52),21,true)
		if mode=="card_assignment":
			show_items(parent,current.get("source_items",[]),current.get("source_labels",[]),Rect2(12,968,516,160),true)
		elif mode=="counter_distribution":
			board.caption(parent,"点击目标"+str(current.get("counter_verb","放置"))+" 1 个伤害指示物",Rect2(20,1020,500,45),21,true)
	else:
		var items: Array=current.get("card_items",current.get("items",[]))
		visual=current.has("card_items") or current.get("presentation","")=="cards" or not items.is_empty()
		for item: Variant in items:
			if not item is CardInstance and not item is CardData: visual=false; break
		if visual:
			parent=board.card_sheet(str(current.get("title","选择卡牌")))
			show_cards(parent,items,current,readonly)
		else:
			parent=board.board_ribbon(str(current.get("title","选择卡牌")),580,true)
			show_items(parent,current.get("items",[]),current.get("labels",[]),Rect2(25,642,490,355),false)
	var amount:=selected.size()
	if mode=="counter_distribution":
		amount=0
		for pair: Array in selected: amount+=pair[1]
	var minimum:=int(current.get("min_select",current.get("total_counters",1)))
	var maximum:=int(current.get("max_select",current.get("total_counters",1)))
	var y:=918 if hand_cost else (1140 if on_field else 1075)
	var counter:="已选 %d" % amount
	if maximum>=0: counter+=" / %d" % maximum
	if not hand_cost and not readonly: board.caption(parent,counter,Rect2(20,y-52,500,40),20,on_field or visual)
	var confirm_button: Button=board.button(parent,"继续" if readonly else ("确认" if amount>0 or minimum>0 else "不选并继续"),Rect2(278,y,230,48),confirm)
	confirm_button.disabled=amount<minimum or (maximum>=0 and amount>maximum)
	if not readonly: board.button(parent,"重选",Rect2(146,y,116,48),func(): selected.clear(); source_index=-1; board.refresh())
	if session.can_cancel(): board.button(parent,"取消",Rect2(20,y,110,48),cancel)

func show_cards(sheet: Control,items: Array,current: Dictionary,readonly: bool) -> void:
	var labels: Array=current.get("choice_labels",current.get("labels",[]))
	var indices: Array=current.get("card_indices",[])
	var order:=range(items.size())
	if current.get("visible_scope","")==BaseEffect.VISIBLE_SCOPE_OWN_FULL_DECK:
		order.sort_custom(func(a: int,b: int):
			if indices.size()==items.size() and (indices[a]<0)!=(indices[b]<0): return indices[a]>=0
			return label_for(items[a],labels,a)<label_for(items[b],labels,b)
		)
	for raw: int in order:
		var item: Variant=items[raw]
		var index: int=indices[raw] if raw<indices.size() else raw
		var ordinal:=selected.find(index)+1
		var legal:=index>=0
		if ordinal==0 and current_name_count(item)>=int(current.get("max_per_name",999)): legal=false
		var card: CardData=item.card_data if item is CardInstance else item
		sheet.add_card(card,label_for(item,labels,raw),ordinal,legal or readonly,sheet.inspect.bind(card) if readonly else pick.bind(index))
	if items.is_empty(): board.caption(sheet,"没有可选卡牌",Rect2(30,510,480,60),21,true)
	sheet.scroll.set_deferred("scroll_vertical",scroll_offset)
	sheet.scroll.get_v_scroll_bar().value_changed.connect(func(value: float): scroll_offset=int(value))

func show_items(parent: Control,items: Array,labels: Array,rect: Rect2,assignment: bool) -> void:
	var mapping: Array=[]
	if not assignment and step().has("card_items"):
		items=step().card_items
		labels=step().get("choice_labels",[])
		mapping=step().get("card_indices",[])
	var scroll:=ScrollContainer.new()
	parent.add_child(scroll)
	scroll.position=rect.position
	scroll.size=rect.size
	scroll.set_deferred("scroll_vertical",scroll_offset)
	scroll.get_v_scroll_bar().value_changed.connect(func(value: float): scroll_offset=int(value))
	var list:=VBoxContainer.new()
	scroll.add_child(list)
	list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var order: Array=range(items.size())
	if str(step().get("visible_scope",""))==BaseEffect.VISIBLE_SCOPE_OWN_FULL_DECK:
		order.sort_custom(func(a: int,b: int): return label_for(items[a],labels,a)<label_for(items[b],labels,b))
	for raw_index: int in order:
		var item: Variant=items[raw_index]
		var choice:=Button.new()
		var option_index: int=mapping[raw_index] if raw_index<mapping.size() else raw_index
		choice.disabled=option_index<0
		var selected_position:=selected.find(option_index)
		var mark:="%d · " % (selected_position+1) if selected_position>=0 else ""
		if assignment and source_index==raw_index: mark="✓ "
		if not assignment and current_name_count(item)>=int(step().get("max_per_name",999)) and selected_position<0: choice.disabled=true
		choice.text=mark+label_for(item,labels,raw_index)
		choice.custom_minimum_size=Vector2(rect.size.x-20,62)
		choice.add_theme_font_size_override("font_size",19)
		list.add_child(choice)
		choice.pressed.connect(func():
			if assignment:
				source_index=raw_index
				board.refresh()
			else: pick(option_index)
		)
	if items.is_empty() and not step().get("readonly",false): board.caption(parent,"没有可选卡牌",Rect2(rect.position+Vector2(10,15),Vector2(rect.size.x-20,60)),21, false)

func current_name_count(item: Variant) -> int:
	if not item is CardInstance: return 0
	var count:=0
	var items: Array=step().get("items",[])
	for index: Variant in selected:
		if index is int and index>=0 and index<items.size() and items[index] is CardInstance and items[index].card_data.name==item.card_data.name: count+=1
	return count

func label_for(item: Variant,labels: Array,index: int) -> String:
	if index<labels.size() and not str(labels[index]).is_empty(): return str(labels[index])
	if item is CardInstance: return item.get_name()
	if item is CardData: return item.name
	if item is PokemonSlot: return item.get_pokemon_name()
	if item is bool: return "继续" if item else "返回"
	return str(item)

func pick(index: int) -> void:
	var current:=step()
	var maximum:=int(current.get("max_select",1))
	if index in selected: selected.erase(index)
	elif maximum<0 or selected.size()<maximum: selected.append(index)
	if maximum==1 and int(current.get("min_select",1))==1 and not current.get("force_confirm",false):
		confirm()
	else: board.refresh()

func pick_slot(slot: PokemonSlot) -> void:
	if is_energy_transfer():
		if slot not in field_targets(): return
		if transfer_source==null: choose_transfer_source(slot)
		else: board.finish_effect_choice(token,[[source_index,step().target_items.find(slot)]])
		return
	var pairs:=evolution_pairs()
	if not pairs.is_empty():
		if slot not in field_targets(): return
		evolution_target=slot
		if evolution_source==null: board.refresh(); return
		for i in pairs.size():
			if pairs[i].card==evolution_source and pairs[i].target_slot==slot: pick(i); return
	var current:=step()
	var targets:=field_targets()
	var index:=targets.find(slot)
	if index<0: return
	match str(current.get("ui_mode","")):
		"counter_distribution":
			var assigned:=0
			for pair: Array in selected: assigned+=pair[1]
			var to_target:=0
			for pair: Array in selected:
				if pair[0]==index: to_target+=pair[1]
			var limit:=int(current.get("max_counters_by_target",{}).get(index,9999))
			if assigned<int(current.get("total_counters",0)) and to_target<limit: selected.append([index,1])
			board.refresh()
		"card_assignment":
			if source_index<0: return
			for pair: Array in selected:
				if pair[0]==source_index: return
			selected.append([source_index,index])
			source_index=-1
			board.refresh()
		_:
			pick(index)

func confirm() -> void:
	if board.game.interaction==null or token!=board.game.interaction.token: return
	board.finish_effect_choice(token,selected.duplicate(true))

func cancel() -> void:
	board.game.act("cancel_effect",0,token)
	board.pending_attack_visual.clear()
	board.refresh()

func assignment_label(slot: PokemonSlot) -> String:
	var current:=step()
	if board.game.interaction==null or token!=board.game.interaction.token or session_id!=board.game.interaction.get_instance_id(): return ""
	var index:=field_targets().find(slot)
	if index<0: return ""
	var mode: String=current.get("ui_mode","")
	var count:=0
	for pair: Variant in selected:
		if not pair is Array or pair.size()!=2: continue
		if mode=="counter_distribution" and pair[0]==index: count+=int(pair[1])
		elif mode=="card_assignment" and pair[1]==index: count+=1
	if count==0: return ""
	return str(current.get("counter_verb","放置"))+" %d 个"%count if mode=="counter_distribution" else "附着 %d 张"%count
