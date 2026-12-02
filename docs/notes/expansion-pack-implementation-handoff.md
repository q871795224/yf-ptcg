# 横空出世之后的扩展包交接

## 发行顺序

按商品发售日排序。同日商品组成一批。正式游戏开放范围为横空出世原首发四商品。扩展资料保存在 `data/catalog/expansions/`，正式游戏的加载入口仍只读取 `game/data.json`、`game/gallery.json` 与 `game/launch-b.json`。

| 发行日 | 扩展商品 | 当前进度 |
| --- | --- | --- |
| 2022-12-16 | 对战精英 `CSM1.5C` | 首包卡表与部分效果已准备，独立测试通过 |
| 2023-01-18 | 交相辉映 沐、魁、唤 `CSM2aC`、`CSM2bC`、`CSM2cC` | 仅登记发行。同期 GX 起始卡组 `CSM2DC` 单列为相关商品 |
| 2023-03-17 | 炫奇争胜 `CSM2.5C` | 仅登记发行 |
| 2023-05-19 | 极巨争锋 雷、焰 `CS1aC`、`CS1bC` | 仅登记发行。同期起始卡组和构筑礼盒单列 |
| 2023-06-28 | 极巨攻防 `CS1.5C` | 仅登记发行。[官方公告](https://www.pokemon.cn/tcg/product/16208.html) |
| 2023-08-18 | 浓墨重彩 黎、靛 `CS2aC`、`CS2bC` | 仅登记发行。[官方公告](https://www.pokemon.cn/tcg/product/16174.html) |
| 2023-09-29 | 璀璨反击 `CS2.5C` | 仅登记发行。[官方公告](https://www.pokemon.cn/tcg/product/16117.html) |
| 2023-11-17 | 洪荒演武 茂、激 `CS3aC`、`CS3bC` | 仅登记发行。起始卡组和两套构筑礼盒单列，喵喵小妙招为同期现开活动专题包。[官方公告](https://www.pokemon.cn/tcg/product/16063.html)、[专题包公告](https://www.pokemon.cn/tcg/event/16053.html) |
| 2024-01-05 | 怒炎灼天 `CS3.5C` | 仅登记发行。[官方公告](https://www.pokemon.cn/tcg/product/15992.html) |
| 2024-03-01 | 九彩汇聚 朋、源 `CS4aC`、`CS4bC` | 仅登记发行。[官方公告](https://www.pokemon.cn/tcg/product/15955.html) |

日期依据为[对战精英正式发售](https://www.pokemon.cn/tcg/product/16350.html)、[交相辉映发行公告](https://www.pokemon.cn/tcg/product/16344.html)、[炫奇争胜发行公告](https://www.pokemon.cn/tcg/product/16318.html)和[极巨争锋发行公告](https://www.pokemon.cn/tcg/product/16268.html)。莉莉艾的声援、伊布 GX 套装、对战派对组合等列为相关商品。[官网商品目录](https://www.pokemon.cn/category/tcg/product/p/11)

莉莉艾礼盒初次发售日为 2022-11-11。伊布 GX 套装记录的是 2023-01-06 首批，其他款式分批发售。对战派对组合 2023-04-15 发售，八属性对战牌组和奖赏包同属一个活动商品。[莉莉艾礼盒](https://www.pokemon.cn/tcg/product/16363.html)、[伊布 GX 套装](https://www.pokemon.cn/tcg/product/16348.html)、[对战派对组合](https://www.pokemon.cn/tcg/product/16282.html)

[机器可读发行表](../../data/catalog/expansions/releases.json)覆盖固定数据版本内横空出世之后的 78 个商品发行日，最晚至 2026-11-06。带 `official` 的条目已关联逐商品官方来源，其余为待逐项核实的快照。快照之后的发售仍待补证，专题包、收藏包的覆盖范围也要在逐批核实中确认。

## 对战精英

- [完整快照与逐卡状态](../../data/catalog/expansions/CSM1.5C.json)保留 88 个卡号、131 条印刷、61 个来源规则指纹，按指纹引用相同重印。2 个指纹复用已有首发配方，27 个有独立编译配方，32 个仍待实现。配方记数表示已编写的规则表达，逐卡行为验证仍需完成。
- 本机只读参考引擎为迁移保留的 PtcgDeckAgent 源码。邻近的 Git 元数据属于当前仓库，因此以文件摘要锁定参考快照。参考目录清单版本为 `2026.08.02.1`，SHA-256 为 `1bf7ceda7147d688ec1b57459ecd5dec2a745ac408a2682a329fe3b350f12d72`，引擎 `EffectRegistry.gd` 为 `f1fbdfc3edafc33f05ad48596b2dcc90a843672f10b5eb02176569bd13b0fee9`。本地参考卡库清单和源码扫描未发现 CSM1.5C 专包注册。先复用已有的牌库筛选、弃手成本和明确同规则的横空出世卡。参考代码许可为 Apache-2.0。
- [对战精英专用配方](../../tools/pocket/expansion_csm15_effects.py)包含训练家、竞技场和三种组合能量。本机参考引擎的双属性能量已有 `get_energy_types_for` 接口和通用费用验证，组合能量复用该接口，额外按是否附着切换属性，一张只提供一个能量单位。仍需逐卡核验所有需要读取附着多属性的卡牌互动。待接入机制包括棱镜之星与多张物品合并使用。
- 新增电飞鼠的蹭脸集会，以及昼珠、夕丝、夜妮三个随对手战斗宝可梦进化阶级开放的支援者效果。本机参考源码未找到这四张的直接配方，复用既有每回合一次特性、检索、抽牌、附着卡选择，并补按招式名筛选与牌库顶去向。
- 新增拂晓之翼 GX、黄昏之鬃 GX。本机参考源码未找到入侵与暗月 GX 的直接配方，复用既有换位、抗性处理、下一回合保护、能量弃置和 GX 限制。两形态的 GX 要求己方剩余奖赏卡更多；隔离验证了相等时不可发动、暗月的抗性和保护及流星风暴弃三能量。两种形态仍在首包的独立目录。
- 新增狃拉、胡帕和妖精坠饰【斗】。复用参考引擎的首回合判定和原有附着能量选择，狃拉可选对手备战能量。胡帕沿用既有 GX／EX 伤害和效果免疫。斗属性坠饰复用首发坠饰，只阻止对应属性 GX／EX 的伤害。
- 新增惩戒祠堂与被破坏殆尽的原野。参考引擎有竞技场攻防修正与宝可梦检查入口，未找到两张的直接配方。祠堂在双方回合间给场上所有 GX／EX 各放一个伤害指示物；原野在计算弱点前给恶、龙宝可梦对对手战斗位的招式伤害加 10。隔离测试覆盖场地替换、备战位、普通宝可梦和实际招式结算。
- 固定原始资料提交和 SHA-256 记录在 JSON 源字段。海刺龙、刺龙王 GX、玛狃拉的前置由首包链补入，其余沿用首发映射。复算已通过。

```sh
python3 tools/pocket/prepare_expansion_catalog.py --source <已校验的 ptcg_chs_infos.json> --check
godot --headless --path <隔离的游戏工程> --script tools/pocket/tests/csm15_expansion_check.gd -- "$PWD/data/catalog/expansions/CSM1.5C.json"
```

最新隔离 Godot 测试 `CSM15_EXPANSION_PASS checks=258`，包含上述实际动作、组合能量与首包卡号隔离。先补完对战精英的剩余规则和逐卡回归，再推进交相辉映。Android 真机未测，本轮无发布。
