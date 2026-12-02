extends RefCounted

const COPY_LIMIT:=4
const PREMIUM:={"RR":6,"S":8,"SR":10,"SSR":12,"UR":14}

static func price(card: Dictionary) -> int:
	if PREMIUM.has(card.rarity): return PREMIUM[card.rarity]
	if card.sub=="基本能量": return 1
	if card.sub=="特殊能量": return 3
	return 2

static func melt_value(card: Dictionary) -> int:
	return maxi(1,floori(price(card)/3.0))

static func capped(card: Dictionary) -> bool:
	return card.sub!="基本能量"

static func is_duplicate_print(card: Dictionary,copies: int) -> bool:
	return capped(card) and copies>0
