# Codex 原会话定时续跑

新开 Personal 会话及安装定时任务使用项目级 [yf-ptcg-night-run skill](../../.agents/skills/yf-ptcg-night-run/SKILL.md)。

`codex_night_resume.py` 是单次检查器，由 macOS launchd 定时调用。需要 Python 3、`aiohttp` 和已经运行的 Personal Codex daemon；只通过本机 App Server 接口操作，不读取凭据或数据库。配置固定目标会话、目录和起止时间。

本次启用的规则开发安排、日志位置与停止方式见[2026-12-02 续跑记录](../../docs/notes/rules-night-resume-20261202.md)。运行数据留在 `.local/`，不提交源码。

```sh
# 从仓库根目录运行；换成安装了 aiohttp 的 Python。
python3 tools/automation/codex_night_resume.py --config .local/automation/rules-night-20261202/config.json --dry-run
python3 -m unittest discover -s tools/automation -p 'test_codex_night_resume.py' -v
```

`--dry-run` 只读目标、队列和额度，不恢复会话、不发送提示词。普通模式在时间范围内且会话空闲、额度可用时发送一轮；遇到发送结果不明会保留 `pending` 并核对历史，不盲目重发。`--keep-awake` 为同一配置临时防止系统空闲休眠，允许熄屏，并在结束或 `STOP` 后退出。
