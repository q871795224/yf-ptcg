# yf-ptcg

基于 [PtcgDeckAgent](https://github.com/beralee/PtcgDeckAgent) 的宝可梦卡牌单机项目，面向本地个人游玩，逐步建设收集、构筑与冒险体验。

当前版本：**0.17.1**。

- 固定简中首发 A 池 461 个卡号，图鉴 604 条印刷记录。
- 22 套预组、自定义牌组、离线 AI 对战和本地存档恢复。
- 首页检查更新、下载校验和 Android 安装确认。
- [产品路线图](docs/ROADMAP.md)涵盖构筑工作台、开包收藏、训练家冒险与可装备特效。

## 下载和升级

从 [GitHub Releases](https://github.com/q871795224/yf-ptcg/releases/latest) 下载 `PTCG-A-0.17.1.apk`，在 Android 手机上安装。支持 Android 7.0 及以上、arm64 设备。

0.16 及更早版本没有更新按钮，首次需手动下载覆盖安装；0.17 起可在首页点击“检查更新”。0.17.1 已改用静态清单，避免 GitHub 匿名 API 限流；若 0.17 检查失败，可直接覆盖安装最新版。系统可能要求允许本游戏安装应用，授权后返回游戏点击“继续安装”。安装仍需 Android 系统确认。

覆盖升级保留牌组和对战存档。请勿先卸载游戏，卸载会清除应用数据。网络不可用时仍可离线游玩。

## 从源码运行

需要 Python 3.11+ 和 Godot 4.7.1。将仓库克隆到本地后执行：

```sh
python3 tools/release/fetch_assets.py
godot --editor --path game
```

首次启动前需从同版本 Release 下载资源包。下载工具会核对发行校验值与源码中的资源摘要，再安装卡图、字体及程序生成的资源；这些文件不进入 Git 历史。

Godot 中打开 `game/project.godot` 即可运行。Android 导出与发版步骤见 [RELEASING.md](docs/RELEASING.md)。

## 素材与许可

代码使用 [Apache-2.0](LICENSE)，上游归属及改动范围见 [NOTICE](NOTICE)。字体使用 SIL OFL-1.1。卡名、卡图、属性符号和卡背等第三方宝可梦内容的权利归原权利人，代码许可不覆盖这些图像。

公开资源包不含从 Pokémon TCG Pocket 提取的资源：对应插画改用已有印刷卡图来源，硬币、纹样和特效由项目代码生成。具体来源记录见 `game/asset-provenance.json`。

这是非官方、非商业的爱好者项目，与宝可梦官方无隶属关系。

## 当前验证范围

Mac Godot 已验证全池招式入口、预组整局、存档恢复和手机比例操作；更新器包含下载、校验、取消、失败重试和授权返回路径测试。Android 真机安装、覆盖升级与性能仍需实机验证。后续发现的规则问题按可复现用例修复。
