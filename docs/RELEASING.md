# GitHub 发版与游戏内更新

面向项目维护者。本项目通过 GitHub Releases 分发 APK，首页更新器读取同一仓库的最新正式发行版。游戏源码和产品路线保存在仓库，卡图、字体等资源通过同版本资源包提供。

## 发行文件

| 文件 | 用途 |
|---|---|
| `PTCG-A-<版本>.apk` | Android 安装与覆盖升级 |
| `update.json` | 更新器读取的版本、包名、APK 文件名、长度与 SHA-256 |
| `game-assets-v<版本>.zip` | 从源码运行所需的公开资源 |
| `asset-provenance.json` | 素材来源及运行资源的摘要 |
| `SHA256SUMS` | 发行文件的校验值 |

更新器直接读取 `releases/latest/download/update.json`，不依赖 GitHub 匿名 API 配额，也不需要玩家登录。清单使用 `schema: 1`，包含版本、包名、tag、APK 文件名、长度、SHA-256 与更新说明。APK 地址由配置仓库、清单中的版本 tag 和文件名构造；下载完成后验证本地文件长度与 SHA-256。发布端另外回读 GitHub 附件的长度和 digest，确认上传完整。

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

`run_update_tests.py` 会复制隔离测试工程、启动本地 HTTP 服务并运行这些测试；可用 `--project game --godot <Godot可执行文件>` 指定工程和运行器，使用 `--headless-only` 跳过图形点击。底层 `update_fixture.py` 配合 `update_flow_check.gd` 与 `update_touch_check.gd` 验证下载、错误、取消和界面。测试通过子类替换传输地址；正式应用的更新地址固定为配置仓库的 HTTPS GitHub Releases。保存类测试必须使用名为 `yf-ptcg-update-test` 的隔离 Godot 用户目录。

规则回归脚本位于 `tools/pocket/tests`。当前应覆盖卡池入口、22 套预组、原主题整局、旧存档及手机比例界面。导出时必须检查 Godot 日志中的解析和脚本错误，不能仅凭进程返回码判断成功。

## Android 安装与存档

更新器先校验下载文件，再通过 Android 的包管理器确认实际包名和版本码。Android 8.0 及以上若尚未允许本游戏安装应用，会进入系统授权设置；返回游戏后可继续安装。APK 由 Godot FileProvider 通过只读 content URI 交给系统安装器，覆盖安装的签名校验由 Android 执行。

更新器只管理 `user://updates/` 中的下载文件，不清理牌组或对战存档。取消、下载失败或校验失败会清除未完成文件。已完成且校验匹配的 APK 可以重试安装。

0.16 没有更新入口，用户首次安装 0.17 必须手动下载。Android 真机安装授权、覆盖升级与不同厂商安装器的行为，需要在设备上单独验收。
