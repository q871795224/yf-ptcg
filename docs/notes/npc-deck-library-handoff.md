# NPC 赛事牌组库交接

## 已归档与改编

| 记录 | 内容 | 溯源 |
| --- | --- | --- |
| [原始牌表](../../data/decks/original/worlds-2018-robin-schulz.json) | 2018 世界锦标赛大师组 Robin Schulz 冠军索罗亚克／灰尘山，原表 24 个印刷行、60 张 | 名次以[官网选手资料](https://www.pokemon.com/us/play-pokemon/pokemon-players-cup-25th-anniversary-invitational/competitors/tcg/)核对；具体牌表及英文印刷编号为赛事二手公开资料，见 [Limitless 牌表](https://limitlesstcg.com/decks/list/1222)与[赛事信息](https://limitlesstcg.com/tournaments/94)。原表保存来源页面所列印刷编号，实物原印刷未核实 |
| [首发池改编](../../data/decks/npc/zoroark-garbodor-launch.json) | 第五章暗巷训练家。保留索罗亚克 GX 的交易和灰尘山按弃牌区打伤害，保留双重无色能量。移除首发池没有的封锁特性版本与训练家，补合法检索、回收及供能 | 逐项替换及原因见 JSON。神秘宝藏与组合能量原印刷映射到后续包，当前改编分别用高级球与彩虹能量 |
| [波特兰冠军原表](../../data/decks/original/portland-2018-xander-pero.json) | 2018-03-24 至 25 日大师组冠军 Xander Pero，太阳伊布 GX／灰尘山。官网牌表 21 条印刷行、60 张，保留 XY—BREAKthrough 至 Sun & Moon—Ultra Prism 的赛制范围 | [官方完整牌表与赛制](https://www.pokemon.com/us/play-pokemon/regionals/2018/portland/tcg-masters) · [赛事日期](https://www.ptcgstats.com/p/2018-portland-regionals.html) |
| [太阳伊布首发改编](../../data/decks/npc/espeon-garbodor-launch.json) | 第六章金黄道馆研究员。保留太阳伊布 GX、灰尘山物品惩罚、超能量与双重无色，使用首发卡替换封锁型灰尘山及部分训练家 | 逐项替换及原因见 JSON。独立镜像对局到 27 回合结束，174 动作、3 次中段重放，`A_PRESETS_MATCH_PASS decks=1 resumes=3 checks=559` |
| [波特兰四强原表](../../data/decks/original/portland-2018-alexander-hill.json) | 2018-03-24 至 25 日，Alexander Hill 大师组四强，卡璞・哞哞 GX／锹农炮虫，官网原表 21 个印刷行、60 张 | 名次 3 取自赛事排名资料。[官方完整牌表与赛制](https://www.pokemon.com/us/play-pokemon/regionals/2018/portland/tcg-masters)、[赛事排名](https://limitlesstcg.com/tournaments/63) |
| [卡璞・哞哞首发改编](../../data/decks/npc/tapu-bulu-vikavolt-launch.json) | 第四章玉虹温室培育家。保留草雷供能的锹农炮虫核心，并加入两张虫电宝补正常进化路线 | 逐项卡牌替换记录在 JSON 中 |
| [哈罗盖特原表](../../data/decks/original/harrogate-2019-ryan-moorhouse.json) | 2019 赛季 2018-12-15 至 16 日，Ryan Moorhouse 大师组第 8 名。官方乌贼王／究极奈克洛兹玛 21 项印刷、60 张。四项映射对战精英，保留首发待实现效果与未匹配记录 | [官方完整牌表与赛制](https://www.pokemon.com/uk/play-pokemon/regionals/2019/harrogate/tcg-masters) · [赛事名次](https://limitlesstcg.com/tournaments/122) |

`python3 tools/pocket/check_npc_deck_library.py` 通过，检查张数、重复印刷、同名限制、基础宝可梦、进化前置、首发身份和替换守恒。原始表保存官网公布的赛事卡池范围，并记录 Evosoda 由 GEN 62 提供的同规则合法印刷。对赛制特殊禁限或其他赛事仍需逐份校对。[世界赛标准赛制](https://www.pokemon.com/uk/features/take-a-dragon-break-with-rayquaza-gx) · [官方牌表中的 GEN 62](https://www.pokemon.com/us/play-pokemon/internationals/2018/north-america/tcg-juniors)

在隔离工程用 `a_presets_match_check.gd -- --npc-deck <改编 JSON 的绝对路径>` 跑完 22 回合、149 个动作，验证双方卡牌守恒、三次重放恢复，合计 488 项通过。

[广州大师赛官方报道](https://www.pokemon.cn/tcg/event/16286.html)确认 2023-03-25 至 26 日公开组冠军 SF_Nii。该公告没有完整牌表，本轮仅作为继续查询的赛事线索。

## 尚未完成

三副首发改编均已有路线关位。哈罗盖特牌表仍为独立档案，后续包相关印刷维持隔离。继续收集完整牌表并核对映射。执行 `python3 tools/pocket/check_npc_deck_library.py --write-game` 可导出已验证分配。普通校验同时检查原赛制允许的编号特典，结果为 `NPC_DECK_LIBRARY_PASS originals=4 adaptations=3 assigned=3`。Android 真机未测。
