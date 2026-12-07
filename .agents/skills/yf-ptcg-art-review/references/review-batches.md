# 审阅批次

## 建立和打开页面

`tools/pocket/art_review/` 延续旧 `.local/work/a-pool-art-preview/review-studio/` 的对比页。旧批次的选择继续保存在原目录。新服务从各自批次读取数据，写入同目录的选择文件。

批次目录位于 `.local/work/`。已有候选登记时，可用 `prepare_batch.py` 从 `pending-artwork.json` 生成 `catalog.json`。该登记以构图键为索引，每条至少需要 `name`、`printing_ids`、相对 `.local/` 的 `source_file`、`model` 及 `reference_url`。工具按收藏 ID 查简中原卡，并在批次内复制供比较的原图。共用构图的每条原卡会出现在同一卡片的原卡下拉框。批次下的 `sources/<构图键>.png` 会作为可选模型输入参考。

多候选或手动批次可直接整理 `catalog.json`。顶层为 `title` 和 `cards`。每张卡有 `id`、`name`、`note`、`group`、`refs` 和 `variants`。两组图像各条都有独立的 `id`、`label` 及批次相对 `path`；使用 PNG、JPEG 或 WebP。卡的印刷编号写进 `note`，供搜索和核对。修改候选时使用新文件和新候选 ID 以保留旧稿。

生成中的卡可以先登记原卡并将 `variants` 留为空数组。完成图片后把新清单写到临时文件，再替换 `catalog.json`。本机服务会读入新版清单，页面会自动刷新候选，已有决定仍按候选文件摘要校验。

在项目根目录运行：

```sh
python3 tools/pocket/art_review/server.py --batch .local/work/my-review --port 8767
```

需要在会话结束后保持页面可用时，macOS 可用独立后台任务。替换批次名和端口；端口正在使用时，先确认已有实例的批次。

```sh
batch="$PWD/.local/work/my-review"
launchctl submit -l org.yfptcg.art-review.my-review \
  -o "$batch/review-server.log" -e "$batch/review-server-error.log" \
  -- "$(command -v python3)" "$PWD/tools/pocket/art_review/server.py" \
  --batch "$batch" --port 8767
```

打开 `http://127.0.0.1:8767/`。用 `/api/catalog` 核对标题、候选数量、决定数量与卡号。结束时可用同一标签调用 `launchctl remove`。

## 读回验收

页面自动保存 `decisions.json`。点击「导出选择」或读 `GET /api/export`，通过项包含构图键 `card`、候选 ID `choice`、仓库相对路径 `path` 和 `sha256`。标记重做的条目只有构图键与 `choice: "redo"`；未标记或候选文件摘要已变的条目不导出。

入库时比对导出摘要和实际候选字节。使用批次映射逐条复核印刷 ID，分别保留各印刷的稀有度、闪面和原图。写入后运行：

```sh
python3 tools/pocket/import_generated_art.py --check
```

用仓库现有的 `generated_art_check.gd`、`collection_card_check.gd` 和相关对战检查确认实际使用所选图片。
