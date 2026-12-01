"""Compare implemented A metadata with all four launch products and plan four-name rewards."""
import argparse
from collections import Counter, defaultdict
from itertools import combinations
import hashlib
import json
from math import comb
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ELEMENTS = {"G": "草", "R": "火", "W": "水", "L": "雷", "P": "超", "F": "斗", "D": "恶", "M": "钢", "Y": "妖", "N": "龙", "C": "无色"}
STAGES = {"Basic": 0, "Stage 1": 1, "Stage 2": 2}


def included_old(card):
    return card["mark"] == "A" or card["subtype"] == "基本能量"


def analyze(catalog, old=False):
    cards = [c for c in catalog["cards"] if not old or included_old(c)]
    by_uid = {c["uid"]: c for c in cards}
    prints = [p for p in catalog["printings"] if p["uid"] in by_uid]
    names_by_subtype = {}
    for subtype in ("物品", "宝可梦道具", "支援者", "竞技场", "基本能量", "特殊能量"):
        names_by_subtype[subtype] = sorted({c["name"] for c in cards if c["subtype"] == subtype})
    by_name = defaultdict(list)
    for card in cards:
        if card["kind"] == "宝可梦":
            by_name[card["name"]].append(card)
    nodes = {}
    for name in sorted(by_name):
        variants = by_name[name]
        structure = {(c["stage"], c["parent"], c["gx"]) for c in variants}
        assert len(structure) == 1, name
        stage, parent, gx = structure.pop()
        nodes[name] = {"stage": stage, "parent": parent, "gx": gx,
                       "types": sorted({c["energy_type"] for c in variants}), "uids": sorted(c["uid"] for c in variants), "kind": "宝可梦"}
    # The printed Item is a playable Basic Pokemon while in play; two fossils
    # explicitly evolve from it. Keep its real collection category as Item.
    if any(node["parent"] == "谜之化石" for node in nodes.values()):
        fossil = [c for c in cards if c["name"] == "谜之化石"]
        assert fossil, "Fossil Item is absent"
        nodes["谜之化石"] = {"stage": "Basic", "parent": "", "gx": False, "types": [], "uids": sorted(c["uid"] for c in fossil), "kind": "物品"}
    families, paths, blocked = defaultdict(set), [], []
    for name in sorted(by_name):
        path, cursor, seen = [], name, set()
        while cursor in nodes:
            assert cursor not in seen, cursor
            seen.add(cursor)
            path.insert(0, cursor)
            node = nodes[cursor]
            if node["stage"] == "Basic":
                families[cursor].update(path)
                paths.append(path)
                break
            parent = node["parent"]
            if parent in nodes:
                assert STAGES[nodes[parent]["stage"]] + 1 == STAGES[node["stage"]], (parent, cursor)
            cursor = parent
        else:
            blocked.append({"name": name, "missing_ancestor": cursor})
    groups = defaultdict(list)
    for base, names in sorted(families.items()):
        names = sorted(names, key=lambda n: (STAGES[nodes[n]["stage"]], n))
        groups[len(names)].append({"root": base, "names": names})
    helper_names = sorted(set(names_by_subtype["物品"]) | set(names_by_subtype["宝可梦道具"]) | set(names_by_subtype["竞技场"]))
    item_names = sorted(set(names_by_subtype["物品"]) | set(names_by_subtype["宝可梦道具"]))
    two_families = groups.get(2, [])
    two_pairs = [{"roots": [a["root"], b["root"]], "names": sorted(a["names"] + b["names"])} for a, b in combinations(two_families, 2)]
    three_templates = [{**family, "filler_names": [h for h in helper_names if h not in family["names"]]} for family in groups.get(3, [])]
    direct_four = groups.get(4, [])
    large_templates = []
    for size, entries in groups.items():
        if size <= 4:
            continue
        for entry in entries:
            if entry["root"] == "谜之化石":
                for path in paths:
                    if path[0] == "谜之化石" and len(path) == 3:
                        large_templates.append({"root": entry["root"], "names": path, "filler_names": [h for h in helper_names if h not in path]})
            else:
                for chosen in combinations(entry["names"], 4):
                    if entry["root"] not in chosen:
                        continue
                    if all(n == entry["root"] or nodes[n]["parent"] in chosen for n in chosen):
                        large_templates.append({"root": entry["root"], "names": sorted(chosen), "filler_names": []})
    assert len(two_pairs) == comb(len(two_families), 2)
    assert all(len(set(pair["names"])) == 4 for pair in two_pairs)
    gx_by_type, gx_cores, gx_quads = [], [], []
    for code, label in ELEMENTS.items():
        names = sorted(n for n, node in nodes.items() if node["gx"] and code in node["types"])
        trios = list(combinations(names, 3))
        quads = list(combinations(names, 4))
        assert len(quads) == (comb(len(names), 4) if len(names) >= 4 else 0)
        assert len(trios) == (comb(len(names), 3) if len(names) >= 3 else 0)
        gx_by_type.append({"type": label, "code": code, "name_count": len(names), "core_count": len(trios), "four_gx_count": len(quads), "names": names})
        for trio in trios:
            gx_cores.append({"type": label, "names": list(trio)})
        for quad in quads:
            gx_quads.append({"type": label, "names": list(quad)})
    assert len({(g["type"], tuple(g["names"])) for g in gx_cores}) == len(gx_cores)
    assert len({(g["type"], tuple(g["names"])) for g in gx_quads}) == len(gx_quads)
    covered_names = {n for fs in groups.values() for f in fs if len(f["names"]) > 1 for n in f["names"]}
    covered_names |= {n for n in by_name if nodes[n]["gx"]}
    four_evolution_count = len(two_pairs) + sum(len(t["filler_names"]) for t in three_templates) + len(direct_four)
    four_evolution_count += sum(len(t["filler_names"]) or 1 for t in large_templates)
    standalone = [f["root"] for f in groups.get(1, [])]
    standalone_non_gx = [name for name in standalone if not nodes[name]["gx"]]
    covered_names |= set(standalone_non_gx)
    assert set(by_name) <= covered_names | {b["name"] for b in blocked}
    summary = {
        "product_card_numbers": len(cards), "printing_records": len(prints), "all_card_names": len({c["name"] for c in cards}),
        "pokemon_names": len(by_name), "items": len(names_by_subtype["物品"]), "tools": len(names_by_subtype["宝可梦道具"]),
        "items_and_tools": len(item_names), "supporters": len(names_by_subtype["支援者"]), "stadiums": len(names_by_subtype["竞技场"]),
        "basic_energy": len(names_by_subtype["基本能量"]), "special_energy": len(names_by_subtype["特殊能量"]),
        "energy_total": len(names_by_subtype["基本能量"]) + len(names_by_subtype["特殊能量"]),
        "evolution_families": sum(len(fs) for size, fs in groups.items() if size > 1),
        "two_name_families": len(two_families), "three_name_families": len(three_templates), "four_name_families": len(direct_four),
        "large_families": sum(len(fs) for size, fs in groups.items() if size > 4), "standalone_basic_names": len(standalone), "standalone_non_gx_names": len(standalone_non_gx),
        "pokemon_three_stage_paths": sum(len(p) == 3 and p[0] != "谜之化石" for p in paths),
        "fossil_three_stage_paths": sum(len(p) == 3 and p[0] == "谜之化石" for p in paths),
        "blocked_evolution_names": len(blocked), "gx_names": sum(n["gx"] for n in nodes.values()), "gx_three_name_cores": len(gx_cores),
        "filler_pool": len(helper_names), "two_chain_mixed_bundles": len(two_pairs),
        "three_family_plus_filler_bundles": sum(len(t["filler_names"]) for t in three_templates),
        "large_family_bundles": sum(len(t["filler_names"]) or 1 for t in large_templates),
        "evolution_four_name_bundles": four_evolution_count, "gx_same_type_four_name_bundles": len(gx_quads),
        "item_tool_four_name_bundles": comb(len(item_names), 4), "stadium_four_name_bundles": comb(len(names_by_subtype["竞技场"]), 4),
        "special_energy_four_name_bundles": comb(len(names_by_subtype["特殊能量"]), 4),
    }
    return {"summary": summary, "names_by_subtype": names_by_subtype, "helper_names": helper_names,
            "families_by_size": {str(k): v for k, v in sorted(groups.items())}, "blocked": blocked, "evolution_paths": paths,
            "four_name_evolution_recipes": {"two_family_pairs": two_pairs, "three_plus_helper": three_templates, "direct_four": direct_four, "large_families": large_templates},
            "gx_by_type": gx_by_type, "gx_three_name_cores": gx_cores, "gx_same_type_four_name_bundles": gx_quads,
            "multi_type_gx_names": {n: node["types"] for n, node in nodes.items() if node["gx"] and len(node["types"]) > 1},
            "standalone_basic_names": standalone, "standalone_non_gx_names": standalone_non_gx}


def build():
    path = ROOT / "data/catalog/launch-pool.json"
    catalog = json.loads(path.read_text())
    old, full = analyze(catalog, True), analyze(catalog)
    current = json.loads((ROOT / "game/gallery.json").read_text())
    expected_ids = {p["id"] for p in catalog["printings"] if included_old(next(c for c in catalog["cards"] if c["uid"] == p["uid"]))}
    assert {c["id"] for c in current} == expected_ids, "Old scope no longer matches runtime gallery"
    previous = json.loads((ROOT / "docs/research/reward-combinations.json").read_text())
    assert old["summary"]["evolution_families"] == previous["summary"]["two_name_families"] + previous["summary"]["ready_evolution_templates"]
    assert old["summary"]["gx_three_name_cores"] == previous["summary"]["gx_combinations"]
    for family in old["families_by_size"].values():
        for entry in family:
            for name in entry["names"]:
                if name not in previous["pokemon"]:
                    continue
                versions = [c for c in catalog["cards"] if included_old(c) and c["name"] == name]
                assert all(c["parent"] == previous["pokemon"][name]["parent"] for c in versions)
    return {"schema": 1, "source_catalog_sha256": hashlib.sha256(path.read_bytes()).hexdigest(),
            "status": "Planning only. No B effects enabled and no runtime reward generator replaced.",
            "counting": {"identity": "Distinct card names; artwork and print variants are merged. Counts are before ownership filtering.",
                         "four_name_policy": "Two natural two-name families mix; three-name families add one distinct Item/Tool/Stadium; natural four-name families stay intact.",
                         "large_family_proposal": "Eevee chooses its Basic and three evolution names. Fossils use either complete fossil chain plus one distinct Item/Tool/Stadium.",
                         "gx": "Four distinct GX names. Prefer one printed type; when no mono-type pool has four names, use the fewest types necessary. No helper slot, no progression gate. Mixed-type counts depend on current unlock state.",
                         "inventory": "Unlock-based inventory, standalone Pokemon rewards and evolution-owned-slot replacement were accepted; runtime migration is deferred. Counts are before ownership filtering."},
            "old_a": old, "full_ab": full}


def markdown(data):
    a, b = data["old_a"]["summary"], data["full_ab"]["summary"]
    rows = [("商品卡号", "product_card_numbers"), ("印刷版本", "printing_records"), ("不同卡名", "all_card_names"), ("宝可梦名称", "pokemon_names"),
            ("物品", "items"), ("宝可梦道具", "tools"), ("物品与道具合计", "items_and_tools"), ("支援者", "supporters"), ("竞技场", "stadiums"),
            ("基本能量", "basic_energy"), ("特殊能量", "special_energy"), ("GX 名称", "gx_names"), ("四同属性 GX 组合", "gx_same_type_four_name_bundles"),
            ("进化家族（含化石）", "evolution_families"), ("二卡家族", "two_name_families"), ("三卡家族", "three_name_families"),
            ("四卡家族", "four_name_families"), ("超过四卡的家族", "large_families"), ("未连通的进化名称", "blocked_evolution_names"), ("无后续进化的非 GX 单体", "standalone_non_gx_names")]
    lines = ["# 横空出世 A 子池与完整 A＋B 卡池对比", "",
             "新版讨论范围为首发四款商品的全部 A、B 标及基本能量。B 卡的来源元数据已收入资料库，战斗效果、素材导入与运行时注册后续接入；当前对战仍使用旧 A 子池。", "",
             "[完整来源目录](../../data/catalog/launch-pool.json) · [全量对比与组合配方](launch-reward-scope-comparison.json) · [复算脚本](../../tools/pocket/compare_launch_reward_scopes.py)", "",
             "## 同口径范围对比", "", "按不同卡名统计；不同商品卡号、异画与反闪不重复增加卡名数。卡名相同而效果不同的版本在来源目录中保留 UID，后续解锁单位另行决定。", "",
             "| 范围 | 旧 A 子池 | 新 A＋B 完整范围 |", "| --- | ---: | ---: |"]
    for label, key in rows:
        lines.append(f"| {label} | {a[key]:,} | {b[key]:,} |")
    lines += ["", "两边均只含横空出世 GX 起始卡组与横空出世·赫／苍／泽。没有加入对战精英或交相辉映。旧七处断链在完整范围中全部连通。", "",
              "## 四 GX 组合按属性对比", "", "| 属性 | 旧 GX 名称数 | 新 GX 名称数 | 旧四同属性 GX | 新四同属性 GX |", "| --- | ---: | ---: | ---: | ---: |"]
    for x, y in zip(data["old_a"]["gx_by_type"], data["full_ab"]["gx_by_type"]):
        lines.append(f"| {x['type']} | {x['name_count']} | {y['name_count']} | {x['four_gx_count']} | {y['four_gx_count']} |")
    lines += ["", "阿罗拉九尾 GX 在完整范围里有水与妖两种卡面属性，因此可以分别进入两个属性池；全局按名称只算一种。现统一四张纯 GX；没有同属性四张可用时，按当前剩余卡池用尽可能少的属性补齐。表内只统计纯同属性四张，混属性补齐随局内解锁变化，不静态计入此列。", "",
              "## 按四种卡目标展开的理论组合数", "", "下表是统计与初版拆分提案，未执行玩家库存过滤，也未部署到游戏生成器。", "",
              "| 组合内容 | 旧范围按新四卡规则展开 | 新范围按新四卡规则展开 |", "| --- | ---: | ---: |"]
    bundle_rows = [("两条二卡进化家族混搭", "two_chain_mixed_bundles"), ("三卡进化家族＋一张辅卡", "three_family_plus_filler_bundles"),
                   ("直接保留四卡进化家族", "four_name_families"), ("大分支家族拆分", "large_family_bundles"), ("进化组合合计", "evolution_four_name_bundles"),
                   ("四同属性 GX", "gx_same_type_four_name_bundles"), ("四种物品／道具", "item_tool_four_name_bundles"),
                   ("四种竞技场", "stadium_four_name_bundles"), ("四种特殊能量", "special_energy_four_name_bundles")]
    for label, key in bundle_rows:
        lines.append(f"| {label} | {a[key]:,} | {b[key]:,} |")
    lines += ["", f"辅卡池为物品＋宝可梦道具＋竞技场：旧范围 {a['filler_pool']} 种，新范围 {b['filler_pool']} 种。支援者不进入随机辅卡池。支援者主题组合需要单独设计，未以全部随机四选来充数。", "",
              f"新版两卡家族混搭为 C({b['two_name_families']},2)＝{b['two_chain_mixed_bundles']:,}；三卡家族补卡为 {b['three_name_families']}×{b['filler_pool']}＝{b['three_family_plus_filler_bundles']:,}；四卡家族直接保留 {b['four_name_families']} 组。大分支拆分新增 {b['large_family_bundles']} 组，合计 {b['evolution_four_name_bundles']:,} 个四卡进化组合。", "",
              "## 大分支家族的初版拆法", "",
              "- 伊布家族有八个名称：保留伊布，再从七种进化形态中无序选三个，共 C(7,3)＝35 组。普通／GX 形态为并列进化。",
              "- 化石家族有五种卡：谜之化石、头盖龙、战槌龙、宝宝暴龙、怪颚龙。分别取两条完整链，再补一张不重复的辅卡；谜之化石已占一个位置，因此辅卡池为 92 种，共 2×92＝184 组。",
              "- 化石的特殊父卡已逐张查看中文原卡进化栏核对。它是物品卡，规则允许作为基础宝可梦登场；对战实现后续处理。", "",
              "## 特殊能量范围", "", "、".join(data["full_ab"]["names_by_subtype"]["特殊能量"]) + "。", "",
              "其中异兽能量◇、超提升能量◇有同名◇卡每副最多一张的限制，不能直接套用四种各三张。以四种卡作为奖励结构统计仍为 C(7,4)＝35；解锁制已获原则同意，具体库存迁移与◇卡规则后续实现。", "",
              "## 复算与边界", "", "```sh", "python3 tools/pocket/compare_launch_reward_scopes.py", "python3 tools/pocket/compare_launch_reward_scopes.py --check", "```", "",
              "脚本核对旧范围与当前图鉴 source ID 集合完全一致，核对旧进化映射与前轮盘点一致，并检查进化阶段、环路、父卡存在性、四卡唯一性及组合枚举与公式。所有规则版本、源印刷 ID 和图像链接保留在来源目录，尚未把缺失 B 卡标为已可对战。", ""]
    return "\n".join(lines)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    data = build()
    outputs = {ROOT / "docs/research/launch-reward-scope-comparison.json": json.dumps(data, ensure_ascii=False, indent=2) + "\n",
               ROOT / "docs/research/launch-reward-scope-comparison.md": markdown(data)}
    for path, content in outputs.items():
        if args.check:
            assert path.read_text() == content, f"Stale comparison: {path}"
        else:
            path.write_text(content)
    print(json.dumps({k: data[k]["summary"] for k in ("old_a", "full_ab")}, ensure_ascii=False))


if __name__ == "__main__":
    main()
