"""Review-only reward selection helpers; no runtime save or battle state is changed."""
import argparse
from collections import defaultdict
from itertools import combinations, product
import json
from pathlib import Path
import random

ROOT = Path(__file__).resolve().parents[2]


def supporter_reward(theme, draft, unavailable_names, rng):
    """Keep a new Supporter; replace only unavailable helper slots."""
    if theme["supporter"] in unavailable_names:
        return None
    pool = set(draft["helper_pool"]) - set(unavailable_names)
    if len(pool) < 3:
        return None
    tags = defaultdict(set)
    for tag, names in draft["role_sets"].items():
        for name in names:
            tags[name].add(tag)
    # Reserve available preferred helpers before filling missing slots, so a
    # replacement cannot accidentally consume another preferred helper.
    selected = [name if name in pool else None for name in theme["preferred_helpers"]]
    reserved = {name for name in selected if name is not None}
    replacements = []
    for i, preferred in enumerate(theme["preferred_helpers"]):
        if selected[i] is not None:
            continue
        available = pool - reserved
        scores = {name: len(tags[name] & tags[preferred]) for name in available}
        best = max(scores.values())
        candidates = sorted(name for name, score in scores.items() if score == best) if best else sorted(available)
        chosen = rng.choice(candidates)
        selected[i] = chosen
        reserved.add(chosen)
        replacements.append({"from": preferred, "to": chosen, "reason": "theme_or_function" if best else "remaining_helper_pool"})
    return {"cards": [theme["supporter"]] + selected, "replacements": replacements}


def gx_reward(catalog, unavailable_names, rng):
    """Use the fewest printed types possible across four distinct GX names.

    Unavailable names are review fixtures. Runtime ownership will be resolved
    against actual rules versions when the approved unlock migration is added.
    """
    by_type = defaultdict(set)
    by_name_type = defaultdict(list)
    for card in catalog["cards"]:
        if not card["gx"] or card["name"] in unavailable_names:
            continue
        code, name = card["energy_type"], card["name"]
        by_type[code].add(name)
        by_name_type[name, code].append(card["uid"])
    all_names = set().union(*by_type.values()) if by_type else set()
    if len(all_names) < 4:
        return None
    types = sorted(by_type)
    valid = []
    for count in range(1, 5):
        valid = [group for group in combinations(types, count) if len(set().union(*(by_type[code] for code in group))) >= 4]
        if valid:
            break
    selected_types = rng.choice(valid)
    candidates = sorted(set().union(*(by_type[code] for code in selected_types)))
    names = sorted(rng.sample(candidates, 4))
    possible_assignments = product(*[[code for code in selected_types if name in by_type[code]] for name in names])
    assignment = min(possible_assignments, key=lambda values: (len(set(values)), values))
    assert len(set(assignment)) == count
    return {"attribute_count": count, "cards": [{"name": name, "type": code, "example_uid": sorted(by_name_type[name, code])[0]} for name, code in zip(names, assignment)]}


def review(draft, catalog):
    supporters = {c["name"] for c in catalog["cards"] if c["subtype"] == "支援者"}
    allowed = {c["name"] for c in catalog["cards"] if c["subtype"] in ("物品", "宝可梦道具", "竞技场")} - {"谜之化石"}
    assert set(draft["helper_pool"]) == allowed
    assert len(draft["themes"]) == len(supporters) == 50
    assert {t["supporter"] for t in draft["themes"]} == supporters
    for names in draft["role_sets"].values():
        assert set(names) <= allowed
    checks = 0
    rng = random.Random(1912)
    for theme in draft["themes"]:
        preferred = theme["preferred_helpers"]
        assert len(preferred) == len(set(preferred)) == 3 and set(preferred) <= allowed
        reward = supporter_reward(theme, draft, set(), rng)
        assert reward["cards"] == [theme["supporter"]] + preferred
        assert supporter_reward(theme, draft, {theme["supporter"]}, rng) is None
        for excluded in ({preferred[0]}, set(preferred), allowed - set(sorted(allowed)[:2])):
            reward = supporter_reward(theme, draft, excluded, rng)
            if len(allowed - excluded) < 3:
                assert reward is None
            else:
                assert len(reward["cards"]) == len(set(reward["cards"])) == 4
                assert reward["cards"][0] == theme["supporter"]
                assert set(reward["cards"][1:]) <= allowed - excluded
                for name in set(preferred) - excluded:
                    assert name in reward["cards"]
            checks += 1
        checks += 2
    # Independently confirm the selected type count against all available
    # candidates in synthetic stock states; include an available mono-type
    # group alongside a nearly complete other type.
    cases = [
        ({"拉普拉斯GX", "弱丁鱼GX", "西狮海壬GX", "卡璞・鳍鳍GX"}, 1),
        ({"拉普拉斯GX", "弱丁鱼GX", "西狮海壬GX", "喷火龙GX"}, 2),
        ({"拉普拉斯GX", "弱丁鱼GX", "喷火龙GX", "凤王GX"}, 2),
        ({"拉普拉斯GX", "弱丁鱼GX", "喷火龙GX", "狙射树枭GX"}, 3),
        ({"拉普拉斯GX", "超梦GX", "喷火龙GX", "狙射树枭GX"}, 4),
        ({"拉普拉斯GX", "弱丁鱼GX", "西狮海壬GX", "喷火龙GX", "凤王GX", "炎帝GX", "焰后蜥GX"}, 1),
        ({"阿罗拉 九尾GX", "西狮海壬GX", "拉普拉斯GX", "卡璞・鳍鳍GX"}, 1),
    ]
    all_gx = {c["name"] for c in catalog["cards"] if c["gx"]}
    for available, expected_types in cases:
        assert available <= all_gx
        for _ in range(15):
            result = gx_reward(catalog, all_gx - available, rng)
            assert result["attribute_count"] == expected_types
            names = [c["name"] for c in result["cards"]]
            assert len(names) == len(set(names)) == 4 and set(names) <= available
            checks += 1
    assert gx_reward(catalog, all_gx - {"拉普拉斯GX", "弱丁鱼GX", "西狮海壬GX"}, rng) is None
    checks += 1
    return checks


def markdown(draft):
    lines = ["# 支援者人物主题组合历史稿", "",
             "本稿已停止采用，以下仅保留历史设计记录。当前按效果、条件和属性分组，见[支援者效果组](supporter-effect-groups.md)；不得据此实现当前生成器。", "",
             "五十位支援者各一套首版主题。人物定位决定主题，卡牌实际效果决定配套；本稿已核对来源卡的效果文本，仍供用户审阅，尚未替换运行时生成器。人物描述为设计概括，主题名为本项目命名。", "",
             "[主题数据](../../data/rewards/supporter-themes.json) · [可复算预览与替补检查](../../tools/pocket/preview_reward_themes.py)", "",
             "## 固定卡与替补", "",
             "- 一位未解锁支援者作为锚点，加三张不同的物品、宝可梦道具或竞技场。",
             "- 首选配套可用时保留；不可用时先从同主题／功能中替补，再从剩余辅卡池随机。优先保留其他仍可用的固定配套。",
             "- 辅卡池共九十二种：原九十三种物品／道具／竞技场中，排除化石进化核心“谜之化石”。不含任何宝可梦、GX、支援者或能量卡。",
             "- 支援者本身已解锁时跳过整套；不换一个人物却保留原主题。凑不够三张不同辅卡时跳过该套，不拿进化卡或 GX 补位。",
             "- 题材相近不代表所有卡都能同回合连续发动。表后标明属性、奖赏、昏厥或回合结束等关键适用条件。", "",
             "## 五十套固定搭配", "", "| 支援者 | 人物定位 | 主题 | 首选三张配套 | 搭配依据 |", "| --- | --- | --- | --- | --- |"]
    for t in draft["themes"]:
        lines.append(f"| {t['supporter']} | {t['persona']} | {t['theme']} | {'、'.join(t['preferred_helpers'])} | {t['rationale']} |")
    lines += ["", "## 适用条件与容易混淆的效果", "", "| 支援者 | 使用提醒 |", "| --- | --- |"]
    for t in draft["themes"]:
        lines.append(f"| {t['supporter']} | {t['usage_notes']} |")
    lines += ["", "## 当前 GX 规则", "",
              "GX 组改成四种 GX，不加辅卡。先找能凑满四种的同属性池；若所有同属性池都不足四种，再寻找能凑满四种的最少属性组合。四种名额中不重复同名 GX，实际属性版本从对应卡号中选择。",
              "完整初始卡池中，纯四同属性组合共有九百五十九种。混属性补齐数量由局内剩余卡池决定，不用全池静态组合数表示。",
              "若全池剩余不足四种 GX，则该类别本次不生成。阿罗拉九尾 GX 的水、妖版本分别归入对应属性，单组仍不重复名称。", "",
              "## 校验", "", "```sh", "python3 tools/pocket/preview_reward_themes.py --check", "```", "",
              "检查覆盖全部五十位支援者、首选四卡唯一性、辅卡池分类、缺一张／缺全部首选时的替补、人物已解锁、辅卡不足，以及 GX 一到四属性的最少属性补齐。按卡名模拟局内可用状态；实际库存将按后续解锁迁移选定的规则版本解析。", ""]
    return "\n".join(lines)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    draft = json.loads((ROOT / "data/rewards/supporter-themes.json").read_text())
    catalog = json.loads((ROOT / "data/catalog/launch-pool.json").read_text())
    checks = review(draft, catalog)
    text = markdown(draft)
    path = ROOT / "docs/notes/supporter-character-themes.md"
    if args.check:
        assert path.read_text() == text, "Theme document is stale"
    else:
        path.write_text(text)
    print(f"ARCHIVED_THEME_DRAFT_VALIDATED checks={checks} themes={len(draft['themes'])} helper_pool={len(draft['helper_pool'])}")


if __name__ == "__main__":
    main()
