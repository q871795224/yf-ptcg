extends RefCounted
## Chapter-local steps preserve first-chapter saves and battle checkpoints.

const Starters=preload("res://AdventureStarters.gd")
static var npc_decks: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://adventure-npc-decks.json"))
static var gx_decks: Array=JSON.parse_string(FileAccess.get_file_as_string("res://adventure-gx-decks.json")).decks

const CHAPTERS := [
	{
		"gym": "尼比道馆", "leader": "小刚", "badge": "灰色徽章",
		"stops": ["劲敌", "捕虫少年", "精英训练家", "林间商店", "登山客", "遗迹调查员", "劲敌再战", "山麓补给站", "尼比道馆"],
		"trainers": ["青绿", "捕虫少年", "精英训练家", "", "登山客", "遗迹调查员", "青绿", "", "小刚"],
		"portraits": ["blue", "bugcatcher", "acetrainer", "", "hiker", "ruinmaniac", "blue", "", "brock"],
	},
	{
		"gym": "华蓝道馆", "leader": "小霞", "badge": "蓝色徽章", "lead": "768",
		"stops": ["劲敌", "桥头训练家", "河畔钓手", "桥畔商店", "沿河训练家", "道馆学徒", "劲敌再战", "华蓝补给站", "华蓝道馆"],
		"trainers": ["青绿", "桥头训练家", "河畔钓手", "", "沿河训练家", "道馆学徒", "青绿", "", "小霞"],
		"portraits": ["blue", "bugcatcher", "hiker", "", "acetrainer", "ruinmaniac", "blue", "", ""],
		"pairs": {1: [13, 13], 2: [0, 1], 3: [6, 6], 5: [7, 8], 6: [5, 5], 7: [13, 13]},
		"gym_deck": {
			"767": 4, "768": 3, "1161": 3, "1162": 2, "1164": 2, "1157": 2,
			"3": 16, "1310": 4, "1406": 2, "1334": 4, "1336": 3,
			"1344": 3, "1340": 2, "1400": 4, "1382": 4, "1367": 2,
		},
	},
	{
		"gym": "枯叶道馆", "leader": "马志士", "badge": "橙色徽章", "lead": "1166",
		"stops": ["劲敌", "码头机械师", "电气训练家", "码头商店", "货场守卫", "道馆电工", "劲敌再战", "枯叶补给站", "枯叶道馆"],
		"trainers": ["青绿", "码头机械师", "电气训练家", "", "货场守卫", "道馆电工", "青绿", "", "马志士"],
		"portraits": ["blue", "ruinmaniac", "acetrainer", "", "hiker", "acetrainer", "blue", "", ""],
		"pairs": {1: [7, 7], 2: [15, 15], 3: [8, 8], 5: [11, 12], 6: [8, 7], 7: [7, 7]},
		"shop_goods": {4: ["1334", "1320", "1355"], 8: ["1344", "1351", "1367"]},
		"gym_deck": {
			"1165": 4, "1166": 3, "1167": 3, "1168": 2, "1171": 3, "501": 2,
			"4": 17, "1411": 3, "1334": 4, "1336": 4, "1400": 4, "1382": 3,
			"1367": 2, "1355": 2, "1344": 2, "1351": 2,
		},
	},
	{
		"gym": "玉虹道馆", "leader": "莉佳", "badge": "彩虹徽章", "lead": "434",
		"stops": ["劲敌", "花房园丁", "林间巡护员", "玉虹百货", "温室培育家", "道馆学徒", "劲敌再战", "温室补给站", "玉虹道馆"],
		"trainers": ["青绿", "花房园丁", "林间巡护员", "", "温室培育家", "道馆学徒", "青绿", "", "莉佳"],
		"portraits": ["blue", "bugcatcher", "acetrainer", "", "ruinmaniac", "acetrainer", "blue", "", ""],
		"pairs": {1: [3, 2], 2: [1, 1], 3: [0, 2], 5: [2, 1], 6: [2, 0], 7: [3, 2]},
		"shop_goods": {4: ["553", "1340", "1351"], 8: ["1404", "1379", "1356"]},
		"gym_deck": {
			"432": 4, "433": 3, "434": 2, "463": 3, "465": 2, "472": 2, "1": 16, "1411": 2,
			"1334": 4, "1336": 3, "1340": 3, "1400": 3, "1372": 3, "1356": 2,
			"1344": 2, "1379": 2, "1404": 2, "553": 2,
		},
	},
	{
		"gym": "浅红道馆", "leader": "阿桔", "badge": "粉红徽章", "lead": "512",
		"stops": ["劲敌", "海滨钓手", "暗巷训练家", "浅红市集", "巡山忍者", "道馆药师", "劲敌再战", "忍者补给站", "浅红道馆"],
		"trainers": ["青绿", "海滨钓手", "暗巷训练家", "", "巡山忍者", "道馆药师", "青绿", "", "阿桔"],
		"portraits": ["blue", "hiker", "acetrainer", "", "ruinmaniac", "acetrainer", "blue", "", ""],
		"pairs": {1: [14, 15], 2: [6, 5], 5: [13, 14], 6: [10, 9], 7: [14, 15]},
		"shop_goods": {4: ["1344", "1405", "1351"], 8: ["1403", "1356", "1368"]},
		"gym_deck": {
			"1185": 4, "1186": 3, "510": 3, "512": 3, "1204": 2, "1205": 2,
			"5": 10, "7": 7, "1411": 3, "1334": 4, "1336": 4, "1400": 3, "1372": 3,
			"1344": 2, "1405": 2, "1403": 2, "1356": 2, "1351": 1,
		},
	},
	{
		"gym": "金黄道馆", "leader": "娜姿", "badge": "金色徽章", "lead": "131",
		"stops": ["劲敌", "车站训练家", "念力学徒", "金黄百货", "格斗道场训练家", "道馆研究员", "劲敌再战", "金黄补给站", "金黄道馆"],
		"trainers": ["青绿", "车站训练家", "念力学徒", "", "格斗道场训练家", "道馆研究员", "青绿", "", "娜姿"],
		"portraits": ["blue", "acetrainer", "ruinmaniac", "", "hiker", "acetrainer", "blue", "", ""],
		"pairs": {1: [15, 16], 2: [19, 10], 3: [9, 9], 5: [12, 13], 7: [15, 16]},
		"shop_goods": {4: ["1405", "229", "1330"], 8: ["1356", "1351", "1368"]},
		"gym_deck": {
			"148": 4, "149": 3, "206": 3, "131": 2, "1208": 2, "5": 11, "8": 5,
			"1336": 4, "1334": 4, "1372": 4, "1400": 3, "1344": 3, "1405": 3,
			"1356": 3, "1368": 2, "1351": 2, "1391": 2,
		},
	},
	{
		"gym": "红莲道馆", "leader": "夏伯", "badge": "深红徽章", "lead": "104",
		"stops": ["劲敌", "渡口训练家", "火山调查员", "港口商店", "熔岩洞训练家", "道馆学徒", "劲敌再战", "红莲补给站", "红莲道馆"],
		"trainers": ["青绿", "渡口训练家", "火山调查员", "", "熔岩洞训练家", "道馆学徒", "青绿", "", "夏伯"],
		"portraits": ["blue", "acetrainer", "ruinmaniac", "", "hiker", "acetrainer", "blue", "", ""],
		"pairs": {1: [4, 3], 2: [5, 6], 3: [16, 16], 5: [11, 11], 6: [3, 3], 7: [4, 3]},
		"shop_goods": {4: ["1340", "1320", "1355"], 8: ["1408", "1344", "1351"]},
		"gym_deck": {
			"1115": 4, "1116": 3, "104": 3, "1118": 3, "1119": 2, "1135": 2, "1136": 2,
			"2": 16, "1411": 3, "1334": 3, "1336": 4, "1340": 3, "1372": 3, "1400": 3,
			"1344": 2, "1368": 2, "1351": 2,
		},
	},
	{
		"gym": "常青道馆", "leader": "坂木", "badge": "绿色徽章", "lead": "802",
		"stops": ["劲敌", "林径守卫", "近郊精英", "常青商店", "山道训练家", "道馆守卫", "劲敌再战", "常青补给站", "常青道馆"],
		"trainers": ["青绿", "林径守卫", "近郊精英", "", "山道训练家", "道馆守卫", "青绿", "", "坂木"],
		"portraits": ["blue", "hiker", "acetrainer", "", "ruinmaniac", "acetrainer", "blue", "", ""],
		"pairs": {1: [18, 19], 2: [12, 12], 3: [16, 15], 5: [11, 12], 6: [14, 14], 7: [18, 19]},
		"shop_goods": {4: ["1336", "1406", "1355"], 8: ["1344", "1356", "1368"]},
		"gym_deck": {
			"800": 4, "801": 3, "802": 3, "1229": 3, "1230": 3, "6": 14, "1411": 3,
			"1334": 4, "1336": 4, "1340": 3, "1372": 4, "1400": 3, "1344": 3,
			"1356": 2, "1368": 2, "1351": 2,
		},
	},
]
const SHOP_STEPS := [4, 8]
const ROAD_STEPS := [2, 3, 5]
const LAST_STEP := 9
const CHAMPION_STEP := 11
const CHAMPION_CLEAR := 12
const CHAMPION_NAME := "冠军青绿"
const CHAMPION_DECK := {
	"521": 4, "1245": 4, "146": 2, "147": 2, "1208": 2, "1229": 2, "1230": 2,
	"1411": 4, "5": 4, "6": 4, "7": 4, "1334": 4, "1336": 4, "1372": 4, "1400": 3,
	"1368": 3, "1356": 3, "1351": 2, "1344": 2, "1405": 1,
}

static func number(run: Dictionary) -> int:
	return int(run.get("chapter", 1))

static func chapter(run: Dictionary) -> Dictionary:
	return CHAPTERS[number(run)-1]

static func is_battle(step: int) -> bool:
	return step>=1 and step<=LAST_STEP and step not in SHOP_STEPS

static func is_road_trainer(chapter_number: int,step: int) -> bool:
	return step in ROAD_STEPS or (chapter_number==1 and step==6)

static func uses_gx_opponent(chapter_number: int,step: int,seed_value: int) -> bool:
	if not is_road_trainer(chapter_number,step) or chapter_number==1: return false
	if chapter_number>=3: return true
	# Chapter two has three road trainers and a separate gym apprentice.
	var rng:=RandomNumberGenerator.new()
	rng.seed=hash([seed_value,chapter_number,0])
	var offset:=rng.randi_range(0,ROAD_STEPS.size()-1)
	var gx_count:=rng.randi_range(1,2)
	return posmod(ROAD_STEPS.find(step)-offset,ROAD_STEPS.size())<gx_count

static func gx_opponent(chapter_number: int,step: int,seed_value: int) -> Dictionary:
	var rng:=RandomNumberGenerator.new()
	rng.seed=hash([seed_value,chapter_number,step])
	return gx_decks[rng.randi_range(0,gx_decks.size()-1)].cards

static func starter_opponent(front: int) -> Dictionary:
	return Starters.deck(front,Starters.PARTNERS[front])

static func global_step(run: Dictionary) -> int:
	if at_champion(run): return CHAPTERS.size()*LAST_STEP+1
	return (number(run)-1)*LAST_STEP+int(run.step)

static func at_champion(run: Dictionary) -> bool:
	return number(run)==CHAPTERS.size() and int(run.step)==CHAMPION_STEP

static func is_complete(run: Dictionary) -> bool:
	return number(run)==CHAPTERS.size() and int(run.step)==CHAMPION_CLEAR

static func has_badge(run: Dictionary,chapter_number: int) -> bool:
	var badges: Array=run.get("badges",[])
	return CHAPTERS[chapter_number-1].badge in badges or (chapter_number==1 and "岩峰徽章" in badges)

static func has_all_badges(run: Dictionary) -> bool:
	for chapter_number in range(1,CHAPTERS.size()+1):
		if not has_badge(run,chapter_number): return false
	return true

static func chapter_opponent(chapter_number: int,step: int) -> Dictionary:
	var stage: Dictionary=CHAPTERS[chapter_number-1]
	if step==LAST_STEP: return stage.gym_deck
	var assigned: Dictionary=npc_decks.get(str(chapter_number),{}).get(str(step),{})
	if not assigned.is_empty(): return assigned
	var pair: Array=stage.pairs[step]
	return Starters.rival_rematch(pair[0],pair[1]) if step==7 else Starters.deck(pair[0],pair[1])
