# 开包的手感与抽取

0.19.0 用所选系列的真实印刷版本做封面预览。按住约 0.6 秒后松手可以拆封，也可以横划袋面或使用「拆开这包」。封口先随输入发亮，再撕离袋体。流星的颜色取自已经抽出的末位卡档。最后一张侧转、短暂停顿、显示插画剪影，再揭开卡面并扫光。银蓝一星、紫色二星、金色三星分别对应反闪、RR、特别印刷。卡面保留实际稀有度。玩家掌控翻牌节奏，可直接速览整包。

## 0.19.1 接入的第三方代码

横划方向和蓄力进度直接驱动圆柱卷曲着色器。卷起的部分显示箔面背光，透出的区域由 Godot 绘制卡叠。沿用了 Hewlett-Packard 的曲面求交、背面着色和边缘抗锯齿，将全屏过渡限定在封条上。[InvertedPageCurl · BSD-3-Clause](https://github.com/gl-transitions/gl-transitions/blob/bc725266feaffbe6e8aab48954429583d12256f4/transitions/InvertedPageCurl.glsl)

末位卡使用 hjm1fb 的亮度溶解。剪影下方预先绘制实际卡面，再以当前印刷的亮度决定每个像素的显现时机。边缘采用对应卡档的色调。两个着色器随 APK 离线运行，许可全文在资源包和 APK 的 pack-effects-license.txt 中。[GlowDissolve · MIT](https://github.com/gl-transitions/gl-transitions/blob/bc725266feaffbe6e8aab48954429583d12256f4/transitions/GlowDissolve.glsl)

## 0.19.0 交互参考

- Holo 的网页将拖动、放手回弹与封口撕开连在同一个手势里，用叠在印刷图案上方的高光表现包装材质。Godot 版用袋封位移、蓄力与扫光回应相同的操作。[Card pack](https://holo.yashb.xyz/)
- TTS PTCG Pack Simulator 的 Lua 脚本将卡位与抽取权重分开。三个自制包分别从 CSM1aC、CSM1bC、CSM1cC 的印刷列表抽取。[APIPack.lua](https://github.com/Pepper0ni/TTS-PTCG-Pack-Simulator/blob/10eb3334a3c87014bf7ac1c769bc3a07ea3330e0/APIPack.lua)
- Pokémon Booster Pack Simulator 对同一组抽取结果提供逐张翻牌和列表、网格视图。本项目在拆封时一次提交结果和收藏，再用同一份记录驱动翻牌、速览、重启续看。[ui-logic.js](https://github.com/jwkeena/pokemon-booster-pack-simulator/blob/c9a10b3669e6b7a9044e31ac26b9d726e8fbced3/js/ui-logic.js)
- Pokémon Cards CSS 把指针位置映射到倾角和反光位置。揭开后拖动大卡会驱动项目原有的印刷材质。包装材质、粒子演出和撕封音色均在 Godot 中自行实现。[Card.svelte](https://github.com/simeydotme/pokemon-cards-css/blob/acb1197633e749a1fba4412231db2f6581586d00/src/lib/components/Card.svelte)

## 收藏规则

每包五张，前三张从 C、U 中抽取，第四张从 U、R 中抽取。末位先决定卡档，反闪 75%，RR 18%，S、SR、SSR、UR 合计 7%。同一档内各印刷等概率，允许重复。这是单机自定义配率，游戏内可以查看。每个印刷版本单独累计，包内第一次取得显示首次收藏。冒险牌组草稿受各版本持有量限制，基本能量自由添加，自由对战继续使用全卡池。
