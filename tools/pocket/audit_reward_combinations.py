"""Enumerate name-level evolution families and same-type, three-name GX rewards."""
import argparse
from collections import Counter, defaultdict
import hashlib
from itertools import combinations
import json
from math import comb
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ELEMENTS = {"G": "草", "R": "火", "W": "水", "L": "雷", "P": "超", "F": "斗", "D": "恶", "M": "钢", "Y": "妖", "N": "龙", "C": "无色"}
STAGES = {"Basic": 0, "Stage 1": 1, "Stage 2": 2}


def uid(card):
    return card["set_code"] + "_" + card["card_index"]


def audit(root=ROOT):
    source = root / "game/data.json"
    gallery_source = root / "game/gallery.json"
    spec = json.loads(source.read_text())
    all_cards = [c for c in json.loads(gallery_source.read_text()) if c["playable"]]
    gallery = [c for c in all_cards if c["kind"] == "宝可梦"]
    categories = {}
    for subtype in ("物品", "宝可梦道具", "支援者", "竞技场", "基本能量", "特殊能量"):
        names = sorted({c["name"] for c in all_cards if c["sub"] == subtype})
        categories[subtype] = {"name_count": len(names), "names": names}
    item_names = sorted(set(categories["物品"]["names"]) | set(categories["宝可梦道具"]["names"]))
    categories["物品与道具合计"] = {"name_count": len(item_names), "names": item_names, "three_name_combinations": comb(len(item_names), 3)}
    categories["竞技场"]["three_name_combinations"] = comb(categories["竞技场"]["name_count"], 3)
    categories["特殊能量"]["four_name_combinations"] = comb(categories["特殊能量"]["name_count"], 4)
    prints = defaultdict(list)
    for card in gallery:
        prints[card["name"]].append(card)
    eligible = {c["uid"] for c in gallery}
    records = {uid(c): c for c in spec["full_catalog"] if uid(c) in eligible}
    assert set(records) == eligible, "Playable gallery and engine catalog differ"
    assert all(records[c["uid"]]["name"] == c["name"] for c in gallery), "Gallery and engine names differ"
    by_name = defaultdict(list)
    for card in records.values():
        by_name[card["name"]].append(card)
    nodes = {}
    for name in sorted(by_name):
        variants = by_name[name]
        structures = {(c["stage"], c.get("evolves_from", ""), c.get("mechanic", "")) for c in variants}
        assert len(structures) == 1, f"Name needs separate evolution structures: {name}"
        stage, parent, mechanic = structures.pop()
        assert stage in STAGES, (name, stage)
        assert (stage == "Basic") == (not parent), (name, stage, parent)
        nodes[name] = {
            "stage": stage, "parent": parent, "gx": mechanic == "GX",
            "energy_types": sorted({c["energy_type"] for c in variants}),
            "engine_uids": sorted(uid(c) for c in variants),
            "printing_ids": sorted({c["id"] for c in prints[name]}, key=int),
            "gallery_groups": sorted({c["group"] for c in prints[name]}),
        }

    def ancestry(name):
        path, seen = [], set()
        while name in nodes:
            assert name not in seen, f"Evolution cycle: {name}"
            seen.add(name)
            path.append(name)
            if nodes[name]["stage"] == "Basic":
                return list(reversed(path)), None
            parent = nodes[name]["parent"]
            if parent in nodes:
                assert STAGES[nodes[parent]["stage"]] + 1 == STAGES[nodes[name]["stage"]], (parent, name)
            name = parent
        return list(reversed(path)), name

    families = defaultdict(list)
    blocked, paths = [], []
    for name in nodes:
        path, missing = ancestry(name)
        if missing:
            blocked.append({"name": name, "direct_parent": nodes[name]["parent"], "missing_ancestor": missing, "known_path": path, "gx": nodes[name]["gx"]})
        else:
            families[path[0]].append(name)
            paths.append(path)
    order = lambda name: (STAGES[nodes[name]["stage"]], name)
    ready, short, singletons = [], [], []
    for base in sorted(families):
        names = sorted(families[base], key=order)
        if len(names) == 1:
            singletons.append(base)
        elif len(names) == 2:
            short.append({"root": base, "cards": {name: 4 for name in names}, "total": 8, "unassigned_slots": 4})
        elif len(names) in (3, 4):
            count = 12 // len(names)
            ready.append({"id": "evolution:" + base, "root": base, "cards": {name: count for name in names}, "total": 12,
                          "edges": [[nodes[name]["parent"], name] for name in names if name != base]})
        else:
            raise ValueError(f"Family needs a branch policy ({len(names)} names): {base}")

    gx_by_type = []
    gx_combinations = []
    broken_names = {c["name"] for c in blocked}
    for element, label in ELEMENTS.items():
        names = [n for n in nodes if nodes[n]["gx"] and element in nodes[n]["energy_types"]]
        assert all(len(nodes[n]["energy_types"]) == 1 for n in names), "Multi-type GX needs explicit handling"
        entries = list(combinations(names, 3))
        assert len(entries) == (comb(len(names), 3) if len(names) >= 3 else 0)
        gx_by_type.append({"element": label, "energy_type": element, "names": names, "name_count": len(names), "combination_count": len(entries),
                           "stages": dict(Counter(nodes[n]["stage"] for n in names))})
        for trio in entries:
            gx_combinations.append({"id": "gx:" + element + ":" + "|".join(trio), "element": label,
                                    "cards": {name: 4 for name in trio}, "total": 12,
                                    "blocked_names": sorted(set(trio) & broken_names)})
    assert len({entry["id"] for entry in gx_combinations}) == len(gx_combinations)
    assert sum(len(family) for family in families.values()) + len(blocked) == len(nodes)
    assert all(sum(t["cards"].values()) == 12 for t in ready + gx_combinations)
    assert not any(len(p) > 3 for p in paths)
    three_paths = [p for p in paths if len(p) == 3]
    return {
        "schema": 1,
        "counting_rules": {
            "unit": "Different Pokemon names; alternate art, reverse foil and duplicate printings do not create new combinations.",
            "evolution": "All descendants sharing a Basic root form one family. Parallel ordinary/GX and alternate evolution branches are included together; they are not sequential stages.",
            "ready": "Three names times four copies, or four names times three copies, exactly twelve cards.",
            "gx": "Three distinct GX names of one printed Pokemon type; order is ignored. No evolution-ownership, opponent, or stage eligibility gate.",
            "versions": "Printing IDs, engine UIDs and gallery groups are retained per name; choosing a particular rules version/printing remains separate from name-level counting.",
        },
        "sources": {str(p.relative_to(root)): hashlib.sha256(p.read_bytes()).hexdigest() for p in (source, gallery_source)},
        "summary": {
            "playable_pokemon_printings": len(gallery), "playable_pokemon_engine_records": len(records), "pokemon_names": len(nodes),
            "ready_evolution_templates": len(ready), "three_name_templates": sum(len(t["cards"]) == 3 for t in ready),
            "four_name_templates": sum(len(t["cards"]) == 4 for t in ready), "two_name_families": len(short),
            "standalone_basic_names": len(singletons), "blocked_evolution_names": len(blocked),
            "complete_three_stage_paths": len(three_paths), "ordinary_three_stage_paths": sum(not nodes[p[-1]]["gx"] for p in three_paths),
            "gx_three_stage_paths": sum(nodes[p[-1]]["gx"] for p in three_paths),
            "gx_names": sum(node["gx"] for node in nodes.values()), "gx_stages": dict(Counter(n["stage"] for n in nodes.values() if n["gx"])),
            "gx_combinations": len(gx_combinations), "gx_combinations_with_missing_ancestors": sum(bool(t["blocked_names"]) for t in gx_combinations),
        },
        "non_pokemon_categories": categories,
        "ready_evolution_templates": ready, "two_name_families": short, "standalone_basic_names": singletons,
        "blocked_evolutions": blocked, "complete_three_stage_paths": three_paths,
        "gx_by_type": gx_by_type, "gx_combinations": gx_combinations, "pokemon": nodes,
    }


def markdown(data):
    s = data["summary"]
    lines = ["# 进化链与 GX 奖励组合盘点", "",
             f"当前可玩卡池按名称合并后，有 **{s['ready_evolution_templates']} 组可直接组成 12 张的进化家族**，以及 **{s['gx_combinations']} 种同属性三 GX 组合**。另有 {s['two_name_families']} 个两种卡的家族需要补充搭配；{s['blocked_evolution_names']} 个进化名称因缺前置而无法组成完整进化链。", "",
             f"数据取自当前源码的 [对战卡池](../../game/data.json) 与 [图鉴](../../game/gallery.json)。[全量 JSON](reward-combinations.json) 保留模板、{s['gx_combinations']} 种 GX 组合、实际印刷 ID、引擎 UID 和图鉴分组；[复算脚本](../../tools/pocket/audit_reward_combinations.py) 生成本页。", "",
             "## 统计口径", "",
             "- 平卡、反闪、异画、跨商品重印按宝可梦名称合并；同名不同规则版本不重复增加名称组合数，具体版本保留在 JSON 中。",
             "- 一个基础宝可梦及卡池内所有可追溯的进化分支合为一个固定家族。普通形态与 GX 形态、不同最终进化都是平行分支。",
             "- 家族有三种卡则每种四张；四种卡则每种三张，均为十二张。两种卡不能靠重复超过四张来凑十二张。",
             "- GX 组合按卡面宝可梦属性分组，从不同名称中无序选择三个，每种四张。不要求已持有进化前置，也不按关卡设置额外门槛。",
             "- 不统计能量赠送为组合内容；能量赠送规则不改变下列数量。", "",
             f"范围：{s['playable_pokemon_printings']} 条可玩宝可梦印刷、{s['playable_pokemon_engine_records']} 个引擎卡号、{s['pokemon_names']} 个不同名称。", "",
             "## 非宝可梦卡的名称统计", "",
             "| 类别 | 不同名称数 |", "| --- | ---: |"]
    for subtype, entry in data["non_pokemon_categories"].items():
        lines.append(f"| {subtype} | {entry['name_count']} |")
    categories = data["non_pokemon_categories"]
    lines += ["", "这里的十九种“训练家”具体指支援者。物品、宝可梦道具、支援者和竞技场在规则分类中都属于训练家卡。能量合计十三种，其中基本能量九种，特殊能量四种。", "",
              f"按三种不同名称随机选取，物品与道具合池可形成 {categories['物品与道具合计']['three_name_combinations']} 种名称组合，竞技场可形成 {categories['竞技场']['three_name_combinations']} 种；四种特殊能量全部取入是 {categories['特殊能量']['four_name_combinations']} 组。此处未按玩家库存过滤，也未修改生成器。", "",
              "特殊能量：" + "、".join(categories["特殊能量"]["names"]) + "。", "",
             "## 可直接使用的进化家族", "",
             f"共 {s['three_name_templates']} 组三种卡各四张，{s['four_name_templates']} 组四种卡各三张。表内卡牌并列列出，不能把同级分支按顺序继续进化。", "",
             "| 序号 | 基础宝可梦 | 组合内容 | 每种张数 |", "| --- | --- | --- | ---: |"]
    for i, entry in enumerate(data["ready_evolution_templates"], 1):
        lines.append(f"| {i} | {entry['root']} | {'、'.join(entry['cards'])} | {next(iter(entry['cards'].values()))} |")
    lines += ["", f"只数“基础→一阶→二阶”的独立路径，共 {s['complete_three_stage_paths']} 条，其中普通二阶结尾 {s['ordinary_three_stage_paths']} 条、GX 结尾 {s['gx_three_stage_paths']} 条。路径会共享同一家族，不能再与上面的家族数相加。", "",
              "## 两种卡的家族", "", f"共 {s['two_name_families']} 组。每种四张只能给八张，还需选定第三种配套卡才成为固定十二张组合。以下保留候选，不擅自用基本能量填满组合。", "",
              "| 序号 | 家族内容 | 还缺张数 |", "| --- | --- | ---: |"]
    for i, entry in enumerate(data["two_name_families"], 1):
        lines.append(f"| {i} | {' → '.join(entry['cards'])} | 4 |")
    lines += ["", f"另有 {s['standalone_basic_names']} 种基础宝可梦在当前卡池中没有任何后续进化，不计作进化链组合。", "",
              "## 卡池中的断链", "", "以下是整个当前卡池缺少前置，与玩家当前库存是否拥有前置无关。五种前置均在首发商品中，但标为 B，被项目自定义的 A 标筛选排除；它们影响七张进化卡。梦歌仙人掌的前置名称另已从“沙漠奈亚”修正为来源卡名“刺球仙人掌”。详见[卡池筛选来源核对](launch-pool-scope.md)。本次没有扩充卡池。", "",
              "| 受影响的卡 | 直接前置 | 卡池中缺少的祖先 |", "| --- | --- | --- |"]
    for entry in data["blocked_evolutions"]:
        lines.append(f"| {entry['name']} | {entry['direct_parent']} | {entry['missing_ancestor']} |")
    lines += ["", "## GX 组合数量", "",
              f"共 {s['gx_names']} 种不同名称的 GX：基础 {s['gx_stages'].get('Basic', 0)}、一阶 {s['gx_stages'].get('Stage 1', 0)}、二阶 {s['gx_stages'].get('Stage 2', 0)}。每个属性按 C(n,3) 计算，顺序和印刷变化不重复计数。", "",
              "| 属性 | 不同 GX 名称数 | 三 GX 组合数 | 候选 GX |", "| --- | ---: | ---: | --- |"]
    for entry in data["gx_by_type"]:
        lines.append(f"| {entry['element']} | {entry['name_count']} | {entry['combination_count']} | {'、'.join(entry['names'])} |")
    lines += [f"| 合计 | {s['gx_names']} | {s['gx_combinations']} | |", "",
              f"上述 {s['gx_combinations_with_missing_ancestors']} 种 GX 组合包含卡池断链的 GX（{'、'.join(e['name'] for e in data['blocked_evolutions'] if e['gx'])}）。它们仍包含在总数中，JSON 对每组列出 blocked_names，供后续检查缺卡；没有加入玩家持有前置的生成门槛。", "",
              "## 复算", "", "```sh", "python3 tools/pocket/audit_reward_combinations.py", "python3 tools/pocket/audit_reward_combinations.py --check", "```", "",
              "脚本校验图鉴与引擎卡号覆盖、同名卡的进化结构一致性、进化阶级、环路、模板总张数、名称覆盖、GX 组合唯一性，以及枚举结果与组合数公式是否一致。卡池变化后重新生成两份产物即可。", ""]
    return "\n".join(lines)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Verify that committed audit files match current sources")
    args = parser.parse_args()
    data = audit()
    outputs = {ROOT / "docs/research/reward-combinations.json": json.dumps(data, ensure_ascii=False, indent=2) + "\n",
               ROOT / "docs/research/reward-combinations.md": markdown(data)}
    for path, content in outputs.items():
        if args.check:
            if not path.exists() or path.read_text() != content:
                raise SystemExit(f"Audit is stale: {path.relative_to(ROOT)}")
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(content)
    print(json.dumps(data["summary"], ensure_ascii=False))


if __name__ == "__main__":
    main()
