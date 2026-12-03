---
name: yf-ptcg-release
description: 在 yf-ptcg 项目构建、校验和发布 Android APK，或查询、恢复后台发布任务时使用。
---

# yf-ptcg 发布

从项目根目录调用 `python3 tools/release/release.py`。先执行 `doctor`，只修复它报告的本次依赖配置，不重装工具。

```sh
python3 tools/release/release.py doctor
python3 tools/release/release.py start --version 0.17.3 --code 20 \
  --title '修复 Android 更新安装与缓存管理' --notes-file docs/releases/0.17.3.md --publish
python3 tools/release/release.py status --job <start 返回的 job 路径>
python3 tools/release/release.py resume --job <job 路径>
```

- 版本号、版本码和说明取自本次需求与当前源码，不照抄示例。版本码必须递增。交付试玩包时使用 `--publish`，核对公开下载与游戏内更新。相对最新公开版本默认只递增第三位，调整第一位或第二位须得到用户明确同意。
- `start` 默认在 macOS 使用 launchctl 后台运行，输出任务路径后即可结束当前轮；无需保持模型轮次轮询。用户询问状态或任务结束后读取一次 `status`。`--foreground` 用于调试或其他平台的进程管理器。
- 不加 `--publish` 只生成可审核的构建和源码；加上后才提交、推送、发布到配置的仓库。用户已明确授权当前版本发布时直接执行，普通构建请求不自动扩大成公开发布。
- 工作机配置保存在 `.local/release-config.json`，以 `doctor` 提示为准；密钥、密码、存档和任务日志不进入 Git。当前本地签名别名为 `androiddebugkey`，证书 SHA-256 固定校验；其他签名用 `YF_PTCG_KEYSTORE_PASSWORD`，后台进程须有对应凭据环境，不能把秘密放进启动命令参数。
- 常规回归默认使用 Godot 无窗口模式，触控脚本可直接注入操作。仅在需要核对渲染或采集新画面时启用图形窗口；优先复用已有截图。后台任务失败即停，可用 `resume` 恢复。
- 开始前将本次运行时代码准备到 `doctor` 显示的工程中。根研究工作区使用生成工程和独立 GitHub 源码镜像；公开仓库使用 `game/`。CLI 冻结工程、工具、文档、测试与说明，再执行导入、导出、签名检查、最终 APK 的元数据/更新流程测试、规则/旧存档回归、打包、草稿上传、远端摘要核对、正式发布与完整下载校验。
- 差分能力首次随完整 APK 发布。之后 CLI 从上一正式版兼容清单取得并验证基准 APK，向本次最终签名 APK 生成差分。试还原校验通过且差分文件至多占全包 80% 时，CLI 登记附件、清单和 SHA256SUMS，校验远端草稿摘要并在发布后回读。无兼容基准时仅发布全量。
- 失败只读 `status` 和对应步骤日志；修复外部原因后 `resume` 从检查点继续。源码输入需要修改时创建新任务，避免让已冻结任务混入后续工作。已正式发布的同名版本不得覆盖；发布后线上校验失败时保留已发布事实，修复问题再恢复校验。
- 已确认的美工视觉沿用 0.16，程序火焰为未启用储备。发布适配不得重画或替换资源，来源见 `docs/ASSET-PROVENANCE.md`。
- 各任务必须使用各自的测试存档/下载目录；桌面和模拟安装器通过后仍须说明 Android 实际系统安装是否验证。安装器读取 APK 二进制清单，不能用当前 Godot 的 JavaObject.get() 读取 PackageInfo 实例字段。

配置项、工作目录和日志见 [发布说明](../../../docs/RELEASING.md)。`cancel --job <job>` 停止本任务；取消不会撤销已上传或已正式发布的内容。
