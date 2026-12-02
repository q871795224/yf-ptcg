# A 规则卡图修复交接（2026-12-02）

## 本次入库结果

本批 **134 幅构图已进入本地游戏资源，对应 137 条 A 标印刷**。包括最初 21 张样图、后续 70 张候选和已选定的 43 张修复图。43 张修复图严格沿用网页最终选择；其余 70 张仍保留“缩略图初查”的验收级别。

| 入口 | 用途 |
| --- | --- |
| [generated-art.json](../../game/generated-art.json) | 已入库快照：构图、印刷 ID、原始候选相对路径、选择、模型记录、尺寸及源文件和入库文件 SHA-256 |
| `game/print_art/*-generated-art.bin` | 134 个无损 WebP 文件，保留原始尺寸和完整构图；随素材资源包分发，不提交二进制到源码 |
| [LaunchCatalog.gd](../../game/LaunchCatalog.gd) | 对战与图鉴共用映射，保留卡号、规则、收藏身份和原卡对照 |
| [导入工具](../../tools/pocket/import_generated_art.py) | 根据旧样图、113 张状态表和网页选择导入；独立校验入库文件与印刷映射 |
| [素材来源清单](../../game/asset-provenance.json) | 记录本批清单摘要及派生图像来源；原美工资源和原卡摘要保留 |

游戏现在用完整无字图配现有中文模板，覆盖图鉴、对战悬浮看牌和训练家演出，保留既有闪面。特殊能量的规则文字也由模板补画。原简中卡、英文参考和本地所有候选都保留；未改硬币、火焰、属性底纹和能量动效。未开放后续扩展包。

已验证 134 张入库文件、137 条印刷映射、公开素材目录与摘要，238 个原美工资源和简中原卡文件的摘要未变。实际渲染样张保存在本地 `.local/work/resume-20261202/generated-art-review.png`。图鉴与对战检查的最终结果记录在下方验收段；Android 真机未测，未构建或发布 APK。

复查命令：

```sh
python3 tools/pocket/import_generated_art.py --check
```

需要按现有选择重新导入时，使用已安装 Pillow 的本地 Python；以下命令只转无损格式和登记映射，不重新生图：

```sh
.local/tools/image-edit-venv/bin/python tools/pocket/import_generated_art.py --source .local/work/a-pool-art-preview
```

发布前继续由素材打包与 APK 校验检查 `generated-art.json` 和每张文件的 SHA-256。网页 `decisions.json` 是审阅输入，已入库版本以 `game/generated-art.json` 为准。

## 本次验收

| 检查 | 结果 |
| --- | --- |
| 素材文件、印刷映射与摘要 | `GENERATED_ART_PASS artworks=134 printings=137` |
| 游戏加载与规则文字 | `GENERATED_ART_RUNTIME_PASS printings=137 checks=961`；实际绘制样张为 962 项 |
| 图鉴、完整卡面与原卡切换 | `COLLECTION_CARD_PASS checks=115` |
| 对战触控、原卡切换与 SR 闪面 | `A_ADVANCED_TOUCH_PASS checks=71` |
| 悬浮看牌、训练家出牌及战斗反馈 | `BATTLE_FEEDBACK_PASS checks=49` |
| 发布工具单元测试 | 9 项通过，含生成清单及图片摘要不匹配时拒绝打包 |
| 公开素材目录 | 820 个文件与登记清单一致，包含新增的 134 个无损 WebP |

日志位于本地 `.local/work/resume-20261202/`。实际绘制使用 Godot 4.7.1 的 OpenGL Compatibility 渲染，已查看八张代表卡片，包括宝可梦、支援者和特殊能量。图鉴与对战输入检查在隔离用户目录运行；未使用玩家存档，未做 Android 真机验证。新图保留原像素尺寸，无损文件合计约 128.2 MiB，移动端性能与最终 APK 大小留待发版前验证。

## 11:16 后的最终选图状态

Codex Personal 原生会话 `01a23495-2101-7071-b533-13dc1d7f05cc` 已继续完成本地对比网页与补图，以下状态替代下文“接电后恢复”的旧安排。

- 后续 29 张 FLUX.3 已完成，`repair-43/flux3/*/result.png` 现为 43 张。新增批次以已有 FLUX.2 候选为输入做二次修复。
- 对比页后端位于 `.local/work/a-pool-art-preview/review-studio/server.py`，覆盖 113 张卡。最终选择的唯一依据是同目录 `decisions.json`，旧 `repair-43/selection.json` 仅作历史暂选。
- 用户手选 31 张，并要求未选的 12 张默认使用 FLUX.3。最终 43 个选择为 40 张 FLUX.3、2 张 FLUX.2、1 张旧候选。接手时已逐项校验候选 ID 与文件存在性，均有效。
- 134 个构图均已有候选；43 张有最终选择，其余 70 张沿用首轮候选，曾通过缩略图初查，大图细节仍需验收。此次用户已授权将本批美术整理入库，保留原始参考及所有候选，不重新生图。
- 入库需更新可追溯的构图、印刷映射与摘要，保留原卡对照及不同构图，不覆盖硬币、火焰、能量和属性底纹。游戏侧适配与素材清单必须一起校验。

本机暂时无法接电，今晚暂停生图，接电后再继续。00:36 左右，FLUX.3 最后一张 `sm3-21` 已保存，批处理和模型进程自然退出；随后核实 ComfyUI 的运行队列、等待队列均为空，关闭了本次任务的 ComfyUI 服务（原端口 8191）。保留全部图片、模型、日志和会话，不启动下一批。

## 00:36 旧交接（历史记录）

工作材料统一在仓库相对目录 `.local/work/a-pool-art-preview/`，不会随源码提交。以下为本次盘点时的文件数量，生成成功的候选仍需核图。

| 材料 | 位置（相对上述目录） | 状态 |
| --- | --- | --- |
| 原 113 张核图清单 | `remaining-113/status.csv` | 70 张缩略对照未见明显残留、细节待复核；43 张待修，其中 32 张卡面横条/底栏残留、11 张边缘色块/色带 |
| FLUX.2 全量修复 | `repair-43/flux2-full/*/20261204/result.png` | 43 张候选 |
| FLUX.2 试验 | `repair-43/flux2/**/result.png` | 6 张候选 |
| FLUX.2 涂色修复试验 | `repair-43/flux2-painted/**/result.png` | 3 张候选 |
| FLUX.3 对照 | `repair-43/flux3/*/result.png` | 14 张全部已落盘；逐张日志在同目录 `generation.log` |
| 当前选择清单 | `repair-43/selection.json` | 43 个条目指向的文件均存在，多数标注“待逐张终核”；尚未纳入 FLUX.3 的最终择优 |
| 缩略预览 | `repair-43/progress-1.jpg`、`progress-2.jpg` | 可先看缩略图，再查看原尺寸 |
| Qwen 对照 | `repair-43/qwen/` | 本次盘点未见生成结果，明天按需要决定是否运行 |

原 Personal 会话标题“调研并测试 A 规则卡图修复”，ID `01a230a1-da6b-70f2-bb74-66cec5817754`；另有“提交剩余卡图重绘任务”，ID `01a230eb-9e12-71d0-a90d-05db6c3d2c59`。账号数据目录为 `~/.codex-personal`，恢复时使用该账号，避免切到公司账号。

## 接电后的恢复步骤

1. 先读原会话，再核对 `remaining-113/status.csv`、`repair-43/selection.json` 和现存图片。先对 14 张 FLUX.3 与 FLUX.2 候选逐张比较，确认哪些确实还要重画。
2. 核图检查卡面文字、能量图标、横条、边框是否清除，角色轮廓、肢体、构图、背景纹理是否保留；更新选择清单时写明实际结果。
3. 需要补跑 FLUX.3 时，在仓库根目录执行下方命令。脚本跳过已有 `result.png`，所以已完成的 14 张不会重复生成；重画某张时先保留原候选，调整输出目录或种子再运行。

```sh
python3 .local/work/a-pool-art-preview/repair-43/other_models.py flux3 all
```

`other_models.py` 使用 `.local/tools/image-edit-venv/bin/mflux-generate-flux3-edit`，模型 `mflux-community/flux-3-image-klein-mflux-q4`，16 步、512×720、种子 `20261206`，设置 `HF_HUB_OFFLINE=1`。候选的提示词及命令已分别保存在 `prompt.txt`、`command.json`。

FLUX.2 脚本 `repair-43/full_batch.py` 依赖同级项目 `yf-asset/.runtime/ComfyUI`，API 为本机端口 8191。该服务今晚已关闭，只有继续 FLUX.2 时才需恢复；FLUX.3 直接调用 mflux，不依赖它。核图与生成脚本不会自动证明美术验收完成，确认后再按项目素材来源约定处理入库。

## 电源边界

排查时电池 59%，系统估算剩余 2 小时 14 分；电池与接电模式的 `sleep` 均为 1 分钟，屏幕分别为 30/60 分钟。未见计划自动关机。今晚未修改全局电源策略，也未安排自动恢复生图；按用户后续要求，为凌晨规则开发单独设置了临时防休眠，允许屏幕熄灭，见[规则续跑安排](rules-night-resume-20261202.md)。接电后再恢复模型任务。
