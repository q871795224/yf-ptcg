---
name: yf-ptcg-night-run
description: 在 yf-ptcg 项目安排 macOS 定时启动 Codex Personal 会话、按额度和空闲状态续跑，或查询、停止续跑任务及准备熄屏防休眠。
---

# yf-ptcg 凌晨续跑

先定开始时间、停止追加的时间、任务顺序和完成条件。用 Personal 后台回读五小时窗口的重置时间，计划在重置后的第一个整分钟启动。提示词放在项目的 `.local/` 内，写明接手的文件、已有改动和验收边界。安装调度会新建一个空会话，开始前不发模型请求。

新开的无人值守会话用 YOLO 模式。用户于 2026-12-03 明确要求后续这样安排，以免卡在本机权限申请。只对本次明确要新开的 Personal 会话启用，使用 `approvalPolicy=never` 和 `sandbox=danger-full-access`。创建及恢复后回读实际模式，未生效就停止发送。继续已有会话时保留它的权限，用户另有指示时按用户要求。YOLO 是本机工具的执行设置，具体工作仍按用户给的范围。

使用 [schedule.py](scripts/schedule.py) 创建新会话和 macOS LaunchAgent。脚本需要带 `aiohttp` 的 Python 和运行中的 Personal App Server。下面用 `python3` 表示该解释器。本机有 `../yf-asset/.runtime/venv/bin/python` 可用时也可以使用它。

```sh
python3 .agents/skills/yf-ptcg-night-run/scripts/schedule.py --check \
  --run-id night-YYYYMMDD --title 'PTCG 凌晨续跑' --prompt .local/next-night-prompt.txt \
  --start 'YYYY-MM-DDT04:16:00+08:00' --end 'YYYY-MM-DDT10:00:00+08:00'
```

`--check` 只校验输入并回读额度。按实际日期替换示例。用户同意执行后改为 `--install`，若同时授权临时防休眠则加 `--keep-awake`。脚本会固定会话 ID 和任务范围，随后每 10 分钟检查。会话忙、已有输入排队或额度不足时等下一轮。已完成、全部剩余项需人工处理或到截止时间就停止追加。截止时正在执行的轮次可继续，Mac 是否休眠取决于当时电源状态。

安装后核对会话 ID、权限回包和 LaunchAgent。失败时先查同一 run ID 的状态和输出，发送结果不明时先核对原会话历史，别重复发。需要继续已有会话时，使用项目的 [续跑检查器](../../../tools/automation/README.md) 和已有配置结构。

## 电源与查看进度

- 用 `pmset -g batt` 看是否接电及续航。如果离启动还很久，提示用户接电，保持开盖、登录和联网。临时 `caffeinate -i` 只防空闲休眠，遇到合盖、关机或耗尽电量仍会停止运行。
- 用户要求省电时，正常退出确认闲置的应用，保留 Personal daemon。低电量模式由用户在系统设置开启，用 `pmset -g custom` 回读当前电源对应的 `powermode`。按用户要求运行 `pmset displaysleepnow`，用 `pmset -g assertions` 核对防休眠仍生效。
- 进度在 `.local/automation/<run-id>/` 的 `checks.jsonl`、`state.json` 和 `completion.json`。用 `launchctl print gui/$(id -u)/io.yifei.ptcg.<run-id>` 核对定时器，防休眠任务的标签另加 `.awake`。创建同目录的 `STOP` 文件可停止后续追加，并在 30 秒内释放临时防休眠。已启动轮次在原会话里停止。永久卸载用 `launchctl bootout`，然后移除本次配置的 plist，保留日志和源码成果。
