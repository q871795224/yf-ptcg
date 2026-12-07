# B 标高清插画与全图待核对清单

0.20.6 已为下列 72 张 GX 和 24 张非 GX 全图卡接入 FLUX.3 插画，保留原卡参考。以下清单记录入库前的核对范围。[生成插画清单](../../game/generated-art.json)。

已核对并接入 412 个普通模板卡号、627 条印刷，复用 381 组英文整卡和插画。按简中印刷的构图比对英文参考，从独立插画窗内取材，规则文字使用游戏里的简中模板。平卡和反闪沿用各自的渲染方式。

英文参考图来自 PkmnCards 或 TCGdex，按卡号记录来源、尺寸、裁切区域、原文件和随包文件的 SHA-256。简中整卡资源继续用于尚未核实插画的卡牌。

素材可通过同版本资源包恢复，也可用 cwebp 1.6.0 运行 `python3 tools/pocket/prepare_b_rendered_prints.py` 重建。

## GX 全图待核对

共 72 个卡号。英文整卡的文字与插画重叠，逐印刷保留完整构图，后续单独核对可用于模板的无字素材。

| 卡号 | 名称 | 罕贵度 |
| --- | --- | --- |
| CSM1DC_017 | 毕力吉翁GX | 无标记 |
| CSM1DC_073 | 甲贺忍蛙GX | 无标记 |
| CSM1DC_085 | 雷公GX | 无标记 |
| CSM1DC_162 | 伊裴尔塔尔GX | 无标记 |
| CSM1DC_166 | 巨钳螳螂GX | 无标记 |
| CSM1DC_183 | 阿罗拉 九尾GX | 无标记 |
| CSM1DC_195 | 哲尔尼亚斯GX | 无标记 |
| CSM1DC_326 | 阿罗拉 九尾GX | 无标记 |
| CSM1DC_332 | 阿罗拉 九尾GX | 无标记 |
| CSM1aC_012 | 熔岩蜗牛GX | RR |
| CSM1aC_017 | 火焰鸡GX | RR |
| CSM1aC_024 | 莱希拉姆GX | RR |
| CSM1aC_041 | 诅咒娃娃GX | RR |
| CSM1aC_063 | 四颚针龙GX | RR |
| CSM1aC_070 | 巨钳螳螂GX | RR |
| CSM1aC_081 | 帝牙卢卡GX | RR |
| CSM1aC_085 | 勾帕路翁GX | RR |
| CSM1aC_086 | 盖诺赛克特GX | RR |
| CSM1aC_095 | 垒磊石GX | RR |
| CSM1aC_099 | 暴飞龙GX | RR |
| CSM1aC_106 | 究极奈克洛兹玛GX | RR |
| CSM1aC_170 | 莱希拉姆GX | SR |
| CSM1aC_173 | 诅咒娃娃GX | SR |
| CSM1aC_176 | 四颚针龙GX | SR |
| CSM1aC_180 | 垒磊石GX | SR |
| CSM1aC_181 | 究极奈克洛兹玛GX | SR |
| CSM1aC_192 | 莱希拉姆GX | SSR |
| CSM1aC_196 | 诅咒娃娃GX | SSR |
| CSM1aC_197 | 四颚针龙GX | SSR |
| CSM1aC_198 | 巨钳螳螂GX | SSR |
| CSM1aC_201 | 垒磊石GX | SSR |
| CSM1aC_205 | 究极奈克洛兹玛GX | UR |
| CSM1bC_014 | 壶壶GX | RR |
| CSM1bC_018 | 蜥蜴王GX | RR |
| CSM1bC_025 | 叶伊布GX | RR |
| CSM1bC_050 | 顽皮雷弹GX | RR |
| CSM1bC_055 | 电龙GX | RR |
| CSM1bC_063 | 捷克罗姆GX | RR |
| CSM1bC_076 | 阿罗拉 拉达GX | RR |
| CSM1bC_098 | 胡帕GX | RR |
| CSM1bC_103 | 快龙GX | RR |
| CSM1bC_104 | 烈空坐GX | RR |
| CSM1bC_161 | 叶伊布GX | SR |
| CSM1bC_165 | 顽皮雷弹GX | SR |
| CSM1bC_172 | 烈空坐GX | SR |
| CSM1bC_183 | 叶伊布GX | SSR |
| CSM1bC_186 | 顽皮雷弹GX | SSR |
| CSM1bC_192 | 烈空坐GX | SSR |
| CSM1cC_016 | 急冻鸟GX | RR |
| CSM1cC_021 | 水君GX | RR |
| CSM1cC_026 | 冰伊布GX | RR |
| CSM1cC_029 | 帕路奇亚GX | RR |
| CSM1cC_032 | 甲贺忍蛙GX | RR |
| CSM1cC_050 | 路卡利欧GX | RR |
| CSM1cC_054 | 基格尔德GX | RR |
| CSM1cC_068 | 阿罗拉 九尾GX | RR |
| CSM1cC_084 | 哲尔尼亚斯GX | RR |
| CSM1cC_093 | 谜拟丘GX | RR |
| CSM1cC_096 | 七夕青鸟GX | RR |
| CSM1cC_099 | 焰白酋雷姆GX | RR |
| CSM1cC_170 | 急冻鸟GX | SR |
| CSM1cC_171 | 冰伊布GX | SR |
| CSM1cC_172 | 甲贺忍蛙GX | SR |
| CSM1cC_174 | 路卡利欧GX | SR |
| CSM1cC_175 | 基格尔德GX | SR |
| CSM1cC_180 | 七夕青鸟GX | SR |
| CSM1cC_192 | 急冻鸟GX | SSR |
| CSM1cC_193 | 冰伊布GX | SSR |
| CSM1cC_194 | 甲贺忍蛙GX | SSR |
| CSM1cC_195 | 路卡利欧GX | SSR |
| CSM1cC_196 | 基格尔德GX | SSR |
| CSM1cC_201 | 七夕青鸟GX | SSR |

## 其他全图待核对

另有 24 个非 GX 卡号的印刷文字叠在构图上，本批继续使用其简中整卡。

| 卡号 | 名称 | 罕贵度 |
| --- | --- | --- |
| CSM1DC_327 | 卡露妮 | 无标记 |
| CSM1DC_328 | 地底探险队 | 无标记 |
| CSM1DC_330 | 松叶 | 无标记 |
| CSM1DC_333 | 交替泳圈 | 无标记 |
| CSM1aC_182 | 千金小姐 | SR |
| CSM1aC_185 | 大吾的决断 | SR |
| CSM1aC_186 | 北尚与南厦 | SR |
| CSM1aC_187 | 小枫与小南 | SR |
| CSM1aC_189 | 阿蜜 | SR |
| CSM1aC_208 | 异兽之环 | UR |
| CSM1aC_209 | 逃脱滑板 | UR |
| CSM1aC_210 | 钢铁平底锅 | UR |
| CSM1bC_175 | 小茜 | SR |
| CSM1bC_176 | 菜种 | SR |
| CSM1bC_179 | 伙星 | SR |
| CSM1bC_180 | 模仿少女 | SR |
| CSM1bC_197 | 捕网球 | UR |
| CSM1bC_199 | 冒险包包 | UR |
| CSM1cC_183 | 游客 | SR |
| CSM1cC_186 | 竹兰 | SR |
| CSM1cC_188 | 宝可梦发烧友俱乐部 | SR |
| CSM1cC_189 | 茉莉 | SR |
| CSM1cC_190 | 柚丽嘉 | SR |
| CSM1cC_208 | 越野自行车 | UR |
