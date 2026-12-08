# yf-ptcg 工作约定

- 游戏内原版硬币、能量动效、火焰、属性底纹及独立插画由项目美工提供，维护者于 2026-11-30 确认。此前 Pocket 提取来源记录有误，详见 docs/ASSET-PROVENANCE.md。
- 0.17.2 的视觉基线为 0.16；0.17.1 程序火焰作为储备默认不启用。不得因历史路径、文件名或外观相似而替换视觉资源。
- 素材通过同版本 Release 资源包获取，来源与校验值保存在 game/asset-provenance.json。Apache 代码许可不覆盖第三方宝可梦图像。
- 准备卡图候选、打开本地选图页或将已审阅卡图入库时，使用 `.agents/skills/yf-ptcg-art-review/SKILL.md`。
- 使用相邻项目的特效编辑台制作、修改或预览对战特效时，使用 `.agents/skills/yf-ptcg-vfx/SKILL.md`。
- 保留既有规则、AI 和本地存档，修复与发布适配避免顺带改动样式。
- 发版递增版本码，沿用包名及签名，检查最终 APK、存档恢复和首页更新流程；真机未测须明确写出。
- 发布、查询和恢复任务优先使用 `.agents/skills/yf-ptcg-release/SKILL.md` 与 `python3 tools/release/release.py`；后台任务无需持续轮询。
- 安排或管理 Codex Personal 凌晨续跑时使用 `.agents/skills/yf-ptcg-night-run/SKILL.md`。新开的无人值守 Personal 会话使用 YOLO 模式，旧会话沿用原权限。
- 密钥、存档、Godot 缓存和临时产物不进入源码提交。
