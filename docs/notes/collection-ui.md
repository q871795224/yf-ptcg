# 手机图鉴与牌组

2026-11-30 用户确认：更新实机验收后移，先重做图鉴与构筑。采用用户提供的 Pocket 收藏界面作视觉参考，自行实现浅蓝灰底、半透明面板、细线图标；不采用卡通 UI 包，不引入额外运行库，不替换美工运行资源。

“我的牌组”进入保存列表，牌组总览与编辑分开。总览显示名称、分类张数、缩略图与数量，底部提供出战操作；编辑页顶部保存，底部添加卡牌。复制、重命名归入牌组菜单。列表去掉商品卡号及草稿规则长提示，出战合法性继续使用原校验。

`tools/pocket/midgame/Lobby.gd` 实现导航、主题与保存。`CollectionGrid.gd` 仅为可见行创建卡面，`CollectionScroll.gd` 支持鼠标与手指从卡牌上开始拖动，滑动超过阈值取消点击。模板和原文数据分离，支援者隐藏通用次数提示、底部编号和合成标题。

全图卡使用 `export_gallery.full_art_plate` 保持原参考图中干净插画窗口的位置与大小，只在窗口外延展颜色。0.18 修复了旧版将窗口放大铺满整张模板的问题；八种局部闪面由 `full_art_registration` 与 `engraved_foil.register_relief` 对齐。105 个美工独立插画映射及原文件保持不变。

回归：`test_full_art_registration.py` 使用独立坐标标记检测插画位移；旧版会失败。`collection_touch_check.gd` 从普通界面验证列表、总览、编辑、鼠标/手指滑动、保存、出战、复制、重命名与重启恢复。`collection_card_check.gd` 保留模板和原参考图截图。发布工具在最终 APK 的编译资源上执行两项界面回归。

牌组管理与分类张数已交付。招式能量提示随场上卡牌展示。后续构筑工作随开包收藏接入冒险牌组的持有量筛选。

### 反闪实卡排布

简中首发 A 池的 11 种属性各取一张反闪印刷对照。皮皮、吉利蛋和走路草的招式区中央都有一枚大圆章，侧边按行重复小属性符号。中央用圆面衬出深色符号，侧边直接印浅色符号。开发版按这个结构排布，两侧镜像，依属性微调行距、错位和符号尺寸。参考图来自带反闪标记的简中印刷条目。[皮皮](https://raw.githubusercontent.com/duanxr/PTCG-CHS-Datasets/76c1f5214bcd766a6ae15ef2904fb0adeb4d5a94/img/3/115.png) · [吉利蛋](https://raw.githubusercontent.com/duanxr/PTCG-CHS-Datasets/76c1f5214bcd766a6ae15ef2904fb0adeb4d5a94/img/1/185.png) · [走路草](https://raw.githubusercontent.com/duanxr/PTCG-CHS-Datasets/76c1f5214bcd766a6ae15ef2904fb0adeb4d5a94/img/2/1.png)

0.19.6 的冒险选牌、对手预览与通关页调用图鉴的卡面渲染器，用相同比例缩放宽和高。全图 GX 有完整印刷资源时使用整张卡面。
