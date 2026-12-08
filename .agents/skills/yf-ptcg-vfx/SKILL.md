---
name: yf-ptcg-vfx
description: 在 yf-ptcg 中用相邻 yf-asset 的 Anormal VFX Studio 创建或编辑对战像素特效，并交付直接播放该特效的本地预览 URL。
---

# 编辑和预览对战特效

从 yf-ptcg 根目录使用 `../yf-asset/anormal-vfx-pix`。引擎和工作台位于上游的 `vfx-studio/`。参考其 [craft-pixel-vfx-composable](../../../../yf-asset/anormal-vfx-pix/.agents/skills/craft-pixel-vfx-composable/SKILL.md) 的 B 类工作流，用现有节点编写可编辑的 `vfx-file/1` 像素节点图。工作台的提示词生成、AI API 和 AI CLI 通道均不使用。用户对招式的描述直接转成节点、坐标和帧时序。

## 创建或编辑

1. 用 `node ../yf-asset/anormal-vfx-pix/vfx-studio/sdk/cli/vfx.mjs list` 查现有资源。参考上游 `sdk/templates/`、`sdk/schema/vfx-file.schema.json` 和 `sdk/core/vfx-file.js` 确认节点、连线、实际编译行为。优先组合现有色板、元素、形态和修饰。招式名有歧义时查项目卡牌数据。
2. 复用本机 Studio，或在上游仓库根目录运行 `npm start` 并保持服务运行。用日志中的实际地址访问 `GET /api/fs/tree`，默认 `http://127.0.0.1:4180`。只有需要工作台界面且 `/app/` 提示未构建时，才按上游 README 安装依赖和构建。
3. 新特效保存为 `yf-ptcg/<slug>.vfx.json`。修改已有特效前先用 `GET /api/fs/file?path=<编码后的路径>` 读取响应的 `data`，保留原文件的 ID 和任务无关的配置。用 SDK 的 `validate <本地节点图>` 检查后，以 JSON 请求体调用同路径的 `PUT`。工作台在 `vfx-studio/projects/` 自动创建目录并保存文件。保存后读回，确认工作台收到此次修改。

示例命令。将变量设为当次实际值。

```bash
studio=../yf-asset/anormal-vfx-pix
studio_url=http://127.0.0.1:4180
effect_path=yf-ptcg/example.vfx.json
draft=/path/to/draft.vfx.json

node "$studio/vfx-studio/sdk/cli/vfx.mjs" validate "$draft"
curl -fsS -X PUT --url-query "path=$effect_path" \
  -H 'Content-Type: application/json' --data-binary "@$draft" "$studio_url/api/fs/file"
curl -fsS --get --data-urlencode "path=$effect_path" "$studio_url/api/fs/file"
```

## 交付可直接播放的 URL

工作台的 `/app/` 用来编辑节点。快速预览用 [render_preview.py](scripts/render_preview.py) 读取刚保存的节点图，通过同一 SDK 渲染，并用 FFmpeg 将前后景合成为 4 倍像素缩放的循环 APNG。APNG 是无声预览，工作台可查看节点和播放音效。

```bash
export_path="_exports/${effect_path%.vfx.json}.png"
python3 .agents/skills/yf-ptcg-vfx/scripts/render_preview.py "$studio" \
  "$studio/vfx-studio/projects/$effect_path" "$studio/vfx-studio/projects/$export_path"
```

核对蓄力、主动作和消散关键帧，访问 `$studio_url/projects/$export_path` 确认返回对应的动画，再把这条本机 URL 给用户。路径包含空格或中文时进行 URL 编码。编辑后用同一输出路径重新渲染，原链接即可查看新版。可同时给出工作台的 `/app/` 地址和工程树路径。
