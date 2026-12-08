# 素材来源与视觉基线

原版游戏的硬币、能量动效、火焰、属性底纹和独立插画由项目美工提供。此来源由项目维护者于 2026-11-30 明确确认；此前 Agent 将它们记录为 Pocket 提取素材的判断已撤回。视觉相似、历史文件名和缓存位置均不作为来源证明。

| 资源 | 0.17.2 使用方式 |
| --- | --- |
| 硬币网格和正反面 | 恢复 0.16 的美工资源 |
| 火焰图集 | 恢复 0.16 图集及已校准播放参数 |
| 另八种基本能量动效 | 恢复 0.16 纹样 |
| 选招和 HP 属性底纹 | 恢复 0.16 的十张纹样 |
| 独立插画及派生卡面 | 恢复原 105 条印刷记录的映射，影响图鉴、手牌、牌桌、放大卡面及主页 |
| 程序生成火焰 | 保留为储备素材，默认不启用 |

`asset-provenance.json` 记录实际发行资源的 SHA-256、独立插画映射、字体及印刷参考来源。素材来源说明不扩展 Apache 代码许可覆盖范围，宝可梦相关第三方内容继续保留原有权利说明。

历史 `tools/pocket/` 目录、资源文件名和插画索引中的 `pocket` 键为兼容命名，保留这些名称不表示素材来自 Pocket。独立的 APK／资源容器研究不用于推断美工交付物来源。后续公开发布与自动更新须沿用确认的视觉基线，新增储备特效默认不替换现有效果。

## 横空出世包装

0.19.2 的三张袋面取自宝可梦中国简中首发专题的 5 张装商品图。项目裁掉商品图外缘，用于三维包装正面；背面为银箔材质示意。来源地址和裁切后 SHA-256 记录于 `asset-provenance.json` 的 `booster_fronts`。[官方商品页](https://www.pokemon.cn/special-tcg-sun_moon)

## 开包稀有度图标

0.16 美工交付目录内有属性纹样、能量、硬币、火焰等素材；历史研究索引还记录了 RareMark 钻、星、冠模型及稀有度预制件。发行版的钻石与星章使用 Microsoft Fluent Emoji 的三维 PNG，按卡牌稀有度和反闪加工组合，原始像素和 MIT 许可随资源包提供。APK 内的许可位于 assets/pack-effects-license.txt。[Gem stone](https://github.com/microsoft/fluentui-emoji/tree/1ffb34c752ecf5d402f04cfb4b392c77f57c54bc/assets/Gem%20stone/3D) · [Star](https://github.com/microsoft/fluentui-emoji/tree/1ffb34c752ecf5d402f04cfb4b392c77f57c54bc/assets/Star/3D)

0.19.5 在原商品专题核对了三款 25 张装正面，分别采用 red、green、blue 的 card2 商品图，来源及文件摘要见 booster_fronts。揭卡标记改用本项目绘制的切面徽章、实际档位字母和反闪标识。历史索引中有 RareMark 模型名称，现有美工交付目录内未找到可直接使用的成品章。[包装来源](https://www.pokemon.cn/special-tcg-sun_moon)

## 0.19.7 训练家与卡牌对照

冒险采用 Pokémon Showdown 训练家图库中的大木博士、阿驯、瓢太、捕虫少年、登山男、遗迹调查员和精英训练家立绘。发行清单的 trainer_sprites 逐张记录地址和文件校验值。[训练家图库](https://play.pokemonshowdown.com/sprites/trainers/)

111 张随包简中 GX 原图此前为 300 × 417 或 300 × 419。0.19.7 使用宝可梦中国首发专题的喷火龙 GX 004/151 RR、仙子伊布 GX 083/151 RR，裁去商品页外发光后分别为 407 × 569、406 × 567。对战中的其他卡可应玩家请求按卡号从 Cryst's Cards Database 取简中原图，在设备上缓存。沙奈朵 GX 076 的公开图片实测为 300 × 419。英文高清参考继续随包保留。[官方专题](https://www.pokemon.cn/special-tcg-sun_moon) · [简中公开卡图样本](https://tcg.mik.moe/static/img/CSM1cC/076.png)

对战 GX 的底图使用对应的高清英文版，保留印刷构图，按每张卡登记的文字位置修补，再由游戏绘制中文规则、能量、卡框和闪面。修补区域为派生图像。对应英文源图地址和摘要见 print_art.json。[图片映射](../tools/card_pool/print_art.json)

战斗火焰和八种属性纹样复用原有美工资源。揭卡的钻、星、冠标记由游戏绘制。

## 0.19.8 简中整卡与模板

本版移除 0.19.7 的去字修补底板。143 条全图印刷使用完整简中卡，补齐了 29 张训练家和 3 张特殊能量的原版。28 张较大简中图经宝可梦中国商品页逐张核对，其他随包简中整卡来自 Cryst’s Cards Database。普通卡模板沿用独立插画或真实插画窗。印刷计数、尺寸和来源见[首发 A 池图源盘点](research/a-pool-artwork.md)。

## 0.19.10 关都训练家

小刚与青绿使用《火红／叶绿》的训练家正面像素图，取自 pret/pokefirered 的固定版本。发行资源清单记录两张图片的地址和文件摘要。[小刚](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/graphics/trainers/front_pics/leader_brock_front_pic.png) · [青绿](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/graphics/trainers/front_pics/rival_early_front_pic.png)

## 0.19.11 普通 GX 模板与玩家形象

56 条普通 GX 印刷使用已登记高清参考图的上方无字区域，边界取各图已保存的 art_bottom，再由中文模板绘制规则和数值。没有生成去字底板，也没有换用不同构图的原画。SR、SSR、UR 全图和原卡对照保留。

新增赤红、叶子、阿响、琴音的全身像素图，来源为 Pokémon Showdown 训练家图库中的 red、leaf-gen3、ethan、lyra。发行资源清单逐张记录下载地址和 SHA-256；沿用原有小刚、青绿及其他训练家素材。

## 2026-12-02 无字卡图入库

本地新增 134 幅经 Codex Personal 原生生图或本机 FLUX 生成的派生图像，对应 137 条 A 标印刷。43 张修复图采用维护者在本地网页中保存的最终选择，其余沿用此前候选。模型记录、构图及印刷映射、原候选摘要和无损 WebP 摘要保存在 [generated-art.json](../game/generated-art.json)；完整说明见[卡图交接](notes/art-generation-handoff-20261202.md)。原始简中卡及英文参考保留，角色构图不裁切，中文规则和闪面由既有模板绘制。

这批图像独立登记为生成的派生素材，不归入 0.16 美工交付物。原有硬币、火焰、能量和属性底纹的来源与摘要保持不变。新增图像沿用第三方宝可梦图像的权利说明，Apache 代码许可不覆盖这些图像。此次仅完成本地入库与验证，尚未发布。

## B 标收藏卡图

723 条缺少本地插画的 B 标印刷使用卡表中已登记的简中整卡图。图片保持原图尺寸和印刷构图，转换为 WebP 后随资源包发放，供收藏缩略图和详情离线显示。每条印刷的固定来源及 WebP 的 SHA-256 见 `asset-provenance.json` 中的 `b_collection_prints`。素材可通过同版本资源包恢复，也可运行 `python3 tools/pocket/prepare_b_collection_prints.py` 从登记来源重建。相关图片权利沿用第三方宝可梦图像的说明。

已核对的普通 B 标卡使用同构图的高清英文卡图。收藏和对战复用从英文整卡取出的插画窗，中文名称、规则及反闪由游戏绘制。收藏详情可切换到随包英文参考。来源、裁切区域及输出摘要记在 `b_rendered_prints`。原始核对清单见 [B 标图源盘点](research/b-pool-artwork.md)。

0.20.6 为最后 102 条使用整卡图的印刷新增 101 幅本地 FLUX.3 派生插画。72 张 B 标 GX 使用整卡参考，垒磊石 GX 两种印刷使用各自的局部清理稿。原卡图继续随包提供给详情对照。印刷映射、参考来源及候选与入库摘要见 [生成插画清单](../game/generated-art.json)。

## 收藏招式试放

超电磁炮由本项目在 Anormal VFX Studio 中组合节点制作。试放使用 SDK 渲染的双层图像合成的透明帧图集，使用 `game/vfx/vikavolt-railgun.vfx.json` 可继续编辑。图集与 SHA-256 列在发行素材清单的 `generated_assets` 中。
