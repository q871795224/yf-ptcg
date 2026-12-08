# GitHub 发版与游戏内更新

面向项目维护者。本项目通过 GitHub Releases 分发 APK，首页更新器读取同一仓库的最新正式发行版。游戏源码和产品路线保存在仓库，卡图、字体等资源通过同版本资源包提供。

## 项目 CLI 与后台任务

项目级 skill 位于 `.agents/skills/yf-ptcg-release/SKILL.md`。日常发布优先使用 CLI，下面的底层命令用于排障。

```sh
python3 tools/release/release.py doctor
python3 tools/release/release.py start --version 0.17.3 --code 20 \
  --title '修复 Android 更新安装与缓存管理' --notes-file docs/releases/0.17.3.md --publish
python3 tools/release/release.py status --job <任务路径>
python3 tools/release/release.py resume --job <任务路径>
```

`start` 默认通过 macOS launchctl 启动独立任务；关闭对话不影响执行。任务状态、步骤日志、冻结输入和产物保存在 `.local/releases/`，一次只运行一个发布。无需持续轮询；需要时查看一次 `status`。`cancel --job <路径>` 停止本任务，保留已上传或已发布内容。失败停止，修复外部条件后 `resume` 跳过已完成步骤；输入代码有变更时新建任务。发布阶段会拒绝混入冻结后新增的源码改动。

不加 `--publish` 只生成可审核结果；加上才推送和发布。其他系统可加 `--foreground`，交给自己的进程管理器运行。`.local/release-config.json` 可覆盖 `project`、`source_repo`、`godot`、`sdk`、`jdk`、`template`、`keystore`、`key_alias`、`certificate`、`repository`、`gui`、`legacy_save`；未设置时 `doctor` 检查本项目现有工作机路径。密钥及配置不进入 Git。非当前调试签名通过 `YF_PTCG_KEYSTORE_PASSWORD` 传入密码；后台任务需自行具备该凭据环境。

CLI 校验最终 APK 的清单元数据、签名及全部下载更新路径，再验证规则整局与可用的旧存档；完整附件先上传 draft，逐份比对 GitHub 的长度和 SHA-256 后才设为 latest，并真实下载最终 APK。任务结果写入 JSON，模型只需读取摘要及失败步骤日志。Android 系统安装仍需设备验收。

### Rust 对战验证包

在发版工程准备好同版本资源后，使用 NDK r28b 生成规则目录和 macOS、Android 原生库，再启动本地签名任务。

```sh
python3 tools/rust-engine/stage_game.py --ndk /path/to/android-ndk-r28b
python3 tools/release/release.py doctor
```

Android 验证包在普通对战和冒险中先用 Rust 校验指令，现有牌桌完成表现所需的处理后，再核对并提交 Rust 的状态。macOS 可在 Godot 用户参数中添加 `--rust-battle` 启用同一对照。验收报告中的 `rust_battle` 表示 APK 含规则目录、扩展注册和 arm64 库。打包脚本会从 APK 提取资源并用 macOS 原生库跑整局、取消未提交动作和恢复后继续出牌。真机安装及操作单独验收。

批量验证实际对局入口时，使用同一牌表档，让现有 V1 AI 分别坐在两侧对战深圳牌组，并记录每场的对局命令数和失败日志。

```sh
godot --headless --path game --script tools/pocket/tests/native_live_roster_check.gd -- \
  data/decks/research/native-ladder-roster.json .local/native-live-roster-report.json
```

### 上传失败后的恢复

1. 用 `status --job <任务路径>` 查看失败步骤。第 0.19.10 版在 `publish` 步骤遇到 `lookup uploads.github.com: no such host`，详见任务的 `publish.log`。这时 GitHub 可能已收到部分附件，先确认该 tag 对应的发行仍是本次任务的 draft。
2. 域名解析恢复后，对原任务执行 `python3 tools/release/release.py resume --job <任务路径>`。工具复用已构建的 APK、源码提交和 draft，并核对所有附件的长度和 SHA-256，再正式发布。
3. 等任务到 `published / done`，确认 `online-verification.json` 的 `full_download_verified` 为 `true`。这一步才覆盖游戏内更新所用的 latest 清单和公开 APK 的完整下载。如已公开但下载校验失败，保留已发行的 tag，修复网络后恢复原任务的线上校验。

## 发行文件

| 文件 | 用途 |
|---|---|
| `PTCG-A-<版本>.apk` | Android 安装与覆盖升级 |
| `update.json` | 更新器读取的版本、包名、APK 文件名、长度与 SHA-256 |
| `game-assets-v<版本>.zip` | 从源码运行所需的公开资源 |
| `asset-provenance.json` | 素材来源及运行资源的摘要 |
| `SHA256SUMS` | 发行文件的校验值 |

更新器直接读取 `releases/latest/download/update.json`，不依赖 GitHub 匿名 API 配额，也不需要玩家登录。清单使用 `schema: 1`，包含版本、包名、tag、APK 文件名、长度、SHA-256 与更新说明。APK 地址由配置仓库、清单中的版本 tag 和文件名构造；下载完成后验证本地文件长度与 SHA-256。发布端另外回读 GitHub 附件的长度和 digest，确认上传完整。

## APK 差分更新

第一版支持差分的客户端通过完整 APK 安装。它的发行清单会声明 `delta_capable: true`。之后每次正式发版从上一正式版本生成到本版最终签名 APK 的补丁。以 0.19.16 作为过渡版本时，0.19.16 → 0.19.17 是首条可用差分路径。首次安装、跳版或基准 APK 校验失败走全量。

- **更新器。** 匹配基准版本码时优先尝试差分，并提供带大小的完整包入口。下载前核对已安装 APK 的版本、长度和 SHA-256；下载后核对补丁，再在应用私有目录按字节还原并检查完整 APK 长度和 SHA-256。下载、还原或校验失败后自动转为全量。两条路径沿用系统覆盖安装确认。
- **发布工具。** 本地审核构建可验证更新流程。正式发布任务读取上一正式版的 `update.json`。上一版声明差分能力时，下载并按清单核验基准 APK。生成补丁、试还原并校验最终签名 APK 的 SHA-256。补丁至多占全包 80% 才纳入发行附件，同时登记在 `SHA256SUMS` 和 `update.json` 的可选 `delta` 字段。草稿附件验签摘要，发布后回读补丁长度和 SHA-256。
- **补丁格式。** `yf-apkd-1` 直接复用相同 ZIP 条目的压缩字节，附带目标 APK 的其他字节。还原时保留签名块、ZIP 布局和同版完整 APK 的哈希。清单记录基准版本码、基准 APK 长度和 SHA-256、补丁名、长度和 SHA-256。完整 APK 的清单字段继续适用。
- **Android 真机待验。** 确认能读取已安装 APK，差分覆盖安装后能恢复牌组和对战存档，以及跳版、补丁损坏和手动全量下载。还原阶段需要同时容纳补丁与完整 APK 的临时空间。

## 发布一个新版本

1. 在 `game/app-release.json` 中递增 `version_code`，更新 `version_name`；同步 `game/export_presets.cfg` 中的版本。tag 采用 `v<version_name>`，不复用已发布版本号。
2. 从当前版本资源包准备资源，在 Godot 中导入并验证。沿用经确认的美工资源与插画映射，素材来源清单必须与打包文件一致；不得因旧目录名或外观相似而自动替换。视觉资源更动必须核对与上一版的差异。
3. 用原有签名密钥和包名 `org.yfptcg.amidgame` 导出 APK。密钥只保存在维护者机器或受控签名环境，不上传仓库、资源包或 Releases。
4. 导出后确认 `application.debuggable=false`，FileProvider 与 AndroidX Startup 的 authority 各不相同。使用带旧配置的自定义模板时，运行 `tools/release/finalize_apk.py` 修正清单、16 KB 对齐并重新签名；签名密码由 `YF_PTCG_KEYSTORE_PASSWORD` 提供，别名使用 `--key-alias` 指定。随后执行规则、存档和更新流程测试；检查最终 APK 的版本码、签名、网络与安装权限、arm64 架构和 16 KB 对齐。
5. 使用打包工具生成附件及源码快照：

```sh
python3 tools/release/prepare_bundle.py \
  --project game \
  --apk build/PTCG-A.apk \
  --aapt aapt \
  --notes-file build/release-notes.md \
  --out build/release \
  --source-repo .local/release-source
```

6. 提交并推送与 APK 对应的源码。先建立 draft Release，上传全部附件，再回读文件名、长度与摘要。确认完整后发布为正式版并设为 latest；这样更新器不会看到上传了一半的发行版。
7. 用首页检查更新验证线上元数据。模拟旧版本客户端时，在隔离测试工程中降低客户端版本码，检查实际下载及校验；不要更改已发布 APK 的版本信息。

## 验证命令

发布工具的检查不需要外部服务：

```sh
python3 -m unittest discover -s tools/release/tests -p 'test_*.py'
godot --headless --path game --script tools/release/tests/update_policy_check.gd
```

`run_update_tests.py` 会复制隔离测试工程、启动本地 HTTP 服务并运行这些测试；可用 `--project game --godot <Godot可执行文件>` 指定工程和运行器。默认无窗口运行，仍然模拟点击；单独运行时加 `--gui` 才开窗截图。底层 `update_fixture.py` 配合 `update_flow_check.gd` 与 `update_touch_check.gd` 验证下载、错误、取消和界面。测试通过子类替换传输地址；正式应用的更新地址固定为配置仓库的 HTTPS GitHub Releases。保存类测试必须使用名为 `yf-ptcg-update-test` 的隔离 Godot 用户目录。

规则回归脚本位于 `tools/pocket/tests`。当前应覆盖卡池入口、22 套预组、原主题整局、旧存档及手机比例界面。导出时必须检查 Godot 日志中的解析和脚本错误，不能仅凭进程返回码判断成功。

## Android 安装与存档

更新器先校验下载文件，再通过 Android 的包管理器确认实际包名和版本码。Android 8.0 及以上若尚未允许本游戏安装应用，会进入系统授权设置；返回游戏后可继续安装。APK 由 Godot FileProvider 通过只读 content URI 交给系统安装器，覆盖安装的签名校验由 Android 执行。

更新器只管理 `user://updates/` 中的下载文件，不清理牌组或对战存档。取消、下载失败或校验失败会清除未完成文件。已完成且校验匹配的 APK 可以重试安装。

0.16 没有更新入口，用户首次安装 0.17 必须手动下载。Android 真机安装授权、覆盖升级与不同厂商安装器的行为，需要在设备上单独验收。

## 更新包保存与清理

完整下载保存在应用私有目录 `user://updates/update.apk`（Android 的应用 `files/updates/`），临时下载为 `update.part`。它们不出现在系统下载列表。关闭更新窗口保留完整包，下载失败／取消清除临时文件。更新界面可查看已缓存大小并点击“清理安装包”；成功升级后，下次启动自动删除不高于当前已安装版本的缓存，牌组与对战存档保留。

安装前直接读取 APK 的二进制 `AndroidManifest.xml` 检查实际包名与版本码，再交 Android 读取与安装。当前 Godot 4.7.1 Android 桥接仅支持静态字段，用 `JavaObject.get()` 读取 `PackageInfo.packageName/versionCode` 会失败，旧版因此误报信息不符。已校验的包在临时安装失败时保留供重试；真正的包名／版本不符则清理。0.17.2 及以前遇到此错误时，需要手动下载修复版并覆盖安装；不要清除应用数据或先卸载。

### 游戏内内容补丁

发行版可以在 `docs/releases/<版本>-content.json` 提供独立的数据补丁。发布任务会记录对应客户端版本码、内容修订、长度和 SHA-256，并校验 GitHub 上的下载。与版本码匹配的客户端可从首页「检查更新」获取内容，校验后写入应用私有目录。0.20.9 的首个补丁只覆盖招式试放的光束参数。
