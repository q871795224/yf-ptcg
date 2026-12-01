"""Validate the full Trainer effect catalog and preview four-card group selection."""
import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path
import random
ROOT = Path(__file__).resolve().parents[2]


def select_group(data, group_id, unavailable, rng):
    """Planning preview only; unavailable is a name-level fixture, not a save."""
    group = next(g for g in data['groups'] if g['id'] == group_id)
    if group['mode'] == 'auxiliary_tag_only':
        return None
    available = set(data['eligible_trainer_names']) - set(unavailable)
    core = set(group['core_candidates']) & available
    if not core or len(available) < 4:
        return None
    related = (set(group['related_candidates']) & available) - core
    general = available - core - related
    supporters = {n for n in available if data['cards'][n]['subtype'] == '支援者'}
    if not supporters:
        return None
    tiers = [('core', core), ('related_fill', related), ('general_fill', general)]
    anchor = next(rng.choice(sorted(pool & supporters)) for _, pool in tiers if pool & supporters)
    selected = [anchor]
    for _, pool in tiers:
        remaining = sorted(pool - set(selected))
        selected.extend(rng.sample(remaining, min(4 - len(selected), len(remaining))))
        if len(selected) == 4:
            break
    assert len(selected) == 4
    classify = lambda n: 'core' if n in core else ('related_fill' if n in related else 'general_fill')
    return {'group': group_id, 'cards': [{'name': n, 'tier': classify(n)} for n in selected],
            'core_count': sum(n in core for n in selected), 'related_count': sum(n in related for n in selected),
            'general_count': sum(n in general for n in selected)}


def validate(data, catalog):
    eligible = {c['name'] for c in catalog['cards'] if c['subtype'] in data['rules']['eligible_subtypes']} - set(data['rules']['excluded_names'])
    assert eligible == set(data['eligible_trainer_names']) == set(data['cards'])
    assert len(eligible) == data['rules']['fallback_pool_name_count'] == 142
    by_uid = {c['uid']: c for c in catalog['cards']}
    groups = {g['id']: g for g in data['groups']}
    assert len(groups) == len(data['groups'])
    supporters = {n for n, c in data['cards'].items() if c['subtype'] == '支援者'}
    assert len(supporters) == 50
    checks = 0
    for name, card in data['cards'].items():
        assert card['printed_effect'] and card['uids'] and card['effects'], name
        assert set(card['effects']) <= set(data['effect_labels']), name
        assert set(card['conditions']) <= set(data['condition_labels']), name
        assert set(card['attributes']) <= set(data['attribute_labels']), name
        assert set(card['opponent_attributes']) <= set(data['attribute_labels']), name
        assert all(by_uid[uid]['name'] == name and by_uid[uid]['subtype'] == card['subtype'] for uid in card['uids']), name
        assert card['deck_copy_limit'] == (1 if name.endswith('◇') else 4)
        assert card['core_groups'] == [g['id'] for g in data['groups'] if name in g['core_candidates']]
        if name in supporters:
            assert any(groups[id]['mode'] != 'auxiliary_tag_only' for id in card['core_groups']), name
        checks += 1
    rng = random.Random(1912)
    counts = Counter()
    for group in data['groups']:
        core = set(group['core_candidates'])
        recomputed = {name for name, card in data['cards'].items()
                      if name not in group['excluded_core_names'] and
                      (name in group['extra_core_names'] or any(set(card[s['axis']]) & set(s['any_tags']) for s in group['selectors']))}
        assert core == recomputed
        related = set().union(*(set(groups[id]['core_candidates']) for id in group['related_group_ids'])) - core
        assert related == set(group['related_candidates']) and not core & related
        assert set(group['core_supporters']) == core & supporters
        counts[group['mode']] += 1
        if group['mode'] == 'auxiliary_tag_only':
            assert not core & supporters and not group['example_cards']
            assert select_group(data, group['id'], set(), rng) is None
            checks += 1
            continue
        example = group['example_cards']
        assert len(example) == len(set(example)) == 4 and set(example) <= core | related
        assert set(example) & supporters
        assert group['example_tiers'] == {n: ('core' if n in core else 'related_fill') for n in example}
        for _ in range(8):
            result = select_group(data, group['id'], set(), rng)
            names = [c['name'] for c in result['cards']]
            assert len(names) == len(set(names)) == 4 and set(names) <= eligible
            assert set(names) & supporters
            assert result['core_count'] == min(4, len(core))
            assert result['general_count'] == 0
            checks += 1
        assert select_group(data, group['id'], core, rng) is None
        assert select_group(data, group['id'], supporters, rng) is None
        assert select_group(data, group['id'], eligible - set(example[:3]), rng) is None
        checks += 3
        # Scarcity is tested separately for related and last-resort fill.
        core_supporter = sorted(core & supporters)[0]
        if len(related) >= 3:
            only = {core_supporter} | set(sorted(related)[:3])
            result = select_group(data, group['id'], eligible - only, rng)
            assert result['core_count'] == 1 and result['related_count'] == 3 and result['general_count'] == 0
            assert {c['name'] for c in result['cards']} == only
            checks += 1
        outside = eligible - core - related
        if len(outside) >= 3:
            only = {core_supporter} | set(sorted(outside)[:3])
            result = select_group(data, group['id'], eligible - only, rng)
            assert result['core_count'] == 1 and result['general_count'] == 3
            assert {c['name'] for c in result['cards']} == only
            checks += 1
    assert 'first_own_turn_bonus' in data['cards']['莉莉艾']['conditions']
    assert 'first_turn_second_player' not in data['cards']['莉莉艾']['conditions']
    assert 'first_turn_second_player' in data['cards']['阿蜜']['conditions'] and 'M' in data['cards']['阿蜜']['attributes']
    assert not data['cards']['马玛内']['attributes']
    assert 'G' not in data['cards']['复活草']['attributes'] and 'R' not in data['cards']['维拉火山公园']['attributes']
    assert data['cards']['妖精坠饰【草】']['attributes'] == ['Y'] and data['cards']['妖精坠饰【草】']['opponent_attributes'] == ['G']
    assert data['summary']['groups'] == len(groups)
    assert data['summary']['direct_groups'] == counts['direct_pool']
    assert data['summary']['groups_needing_related_fill'] == counts['needs_related_fill']
    assert data['summary']['auxiliary_attribute_groups'] == counts['auxiliary_tag_only']
    assert data['rules']['multiple_supporters_allowed']
    return checks + 6


def names_text(names, tiers=None):
    return '、'.join(name + ('〔关联补位〕' if tiers and tiers.get(name) == 'related_fill' else '') for name in names)


def markdown(data):
    s = data['summary']
    active = [g for g in data['groups'] if g['mode'] != 'auxiliary_tag_only']
    modes = {'direct_pool': '核心可直接选四', 'needs_related_fill': '核心不足四种，需关联补位', 'auxiliary_tag_only': '仅辅卡标签'}
    lines = ['# 支援者效果组合目录', '',
             f"完整 A＋B 卡池中的 {s['supporters']} 位支援者及 {s['tagged_cards'] - s['supporters']} 张相关卡已完成分类，共 {len(active)} 个可生成主题：{s['direct_groups']} 个核心池可直接选四，{s['groups_needing_related_fill']} 个需关联补位。另有两个属性辅助标签不单独出支援者组合。分类数据已完成，运行时生成器和解锁存档迁移尚未接入。", '',
             '[完整组合配置](../../data/rewards/supporter-effect-groups.json) · [142 张卡的标签索引](../research/trainer-effect-tags.md) · [来源目录](../../data/catalog/launch-pool.json)', '',
             '## 使用规则', '',
             '- 一组四种不同卡，至少一张支援者，可以有多位人物。一张卡可以进入多个组，效果、触发条件和属性分别标注。',
             '- 已解锁卡排除。先尽可能保留同标签核心，再按明确列出的关联标签补位，最后才从剩余训练家卡兜底。没有任何可用核心、没有可用支援者，或总数不足四种时跳过该主题。',
             '- 关联与兜底补位不是同一效果，预览数据分别标记 core、related_fill、general_fill。样例表中的〔关联补位〕也明确标出。',
             '- 候选池为 50 位支援者、55 种物品、22 种道具、15 种竞技场，共 142 种；谜之化石留给化石进化组合，宝可梦、GX、能量不进入本池。',
             '- 本页主题是“支援者效果组合”这一奖励类型的内部分类，不改变七个一级奖励类型的等概率原则。',
             '- 不按人设归卡：马玛内是弃二抽四，不归雷属性；复活草不归草属性；维拉火山公园是灼伤相关，不归火属性。妖精坠饰【草】支持己方妖并防对手草，与支持己方草分开。', '',
             '## 效果与触发条件主题', '', '| 主题 | 核心卡数 | 其中支援者 | 四卡示例 |', '| --- | ---: | ---: | --- |']
    for g in active:
        if g['selectors'][0]['axis'] == 'attributes':
            continue
        lines.append(f"| {g['title']} | {len(g['core_candidates'])} | {len(g['core_supporters'])} | {names_text(g['example_cards'], g['example_tiers'])} |")
    lines += ['', '## 属性相关主题', '', '| 属性主题 | 核心卡数 | 其中支援者 | 状态／示例 |', '| --- | ---: | ---: | --- |']
    for g in data['groups']:
        if g['selectors'][0]['axis'] != 'attributes':
            continue
        example = names_text(g['example_cards'], g['example_tiers']) if g['example_cards'] else '没有直属支援者，只保留辅卡标签'
        lines.append(f"| {g['title']} | {len(g['core_candidates'])} | {len(g['core_supporters'])} | {example} |")
    lines += ['', '## 50 位支援者的归组索引', '', '下面每位都至少进入一个核心组。一个人物出现多个组是多效果或多条件的结果，不是重复统计成多张卡。', '', '| 支援者 | 核心所属组 | 关键条件／属性 |', '| --- | --- | --- |']
    group_by_id = {g['id']: g for g in data['groups']}
    for name, c in data['cards'].items():
        if c['subtype'] != '支援者':
            continue
        traits = [data['condition_labels'][tag] for tag in c['conditions']] + [data['attribute_labels'][a] + '相关' for a in c['attributes']]
        lines.append(f"| {name} | {'、'.join(group_by_id[id]['title'] for id in c['core_groups'])} | {'；'.join(traits) or '无额外属性／特殊触发标签'} |")
    lines += ['', '## 各组核心候选与补位依据', '']
    for g in data['groups']:
        lines += [f"### {g['title']}", '', f"状态：{modes[g['mode']]}。", '', '核心候选：' + names_text(g['core_candidates']) + '。', '', g['notes'], '']
        if g['mode'] != 'auxiliary_tag_only':
            lines += ['核心不足或部分已解锁时，关联池取自：' + '、'.join(group_by_id[id]['title'] for id in g['related_group_ids']) + '。', '']
    lines += ['## 校验', '', '```sh', 'python3 tools/pocket/preview_supporter_effect_groups.py --check', '```', '',
              '校验全部 142 张卡和 50 位支援者覆盖、卡号与类别、标签引用、核心／关联集合、四种卡唯一性、至少一张支援者、已解锁过滤，以及正常／关联补位／兜底补位／候选不足。原卡效果保留在配置与标签索引中；奖励标签不代替具体战斗规则。', '']
    return '\n'.join(lines)


def card_index_markdown(data):
    groups = {g['id']: g['title'] for g in data['groups']}
    lines = ['# 训练家卡效果标签索引', '', '覆盖完整横空出世 A＋B 范围的 142 种候选：50 支援者、55 物品、22 道具、15 竞技场。唯一排除的训练家卡是化石进化核心“谜之化石”。', '',
             '[分组目录](../notes/supporter-effect-groups.md) · [可读写配置](../../data/rewards/supporter-effect-groups.json)', '',
             '属性列只表示支持或要求我方该属性／属性能量；对手属性引用单独列出。属性没有标出时，不按人物设定或名称补标签。', '']
    for subtype in ['支援者', '物品', '宝可梦道具', '竞技场']:
        rows = [(n, c) for n, c in data['cards'].items() if c['subtype'] == subtype]
        lines += [f'## {subtype}（{len(rows)} 种）', '', '| 卡名 | 效果标签 | 条件标签 | 我方属性／对手属性 |', '| --- | --- | --- | --- |']
        for name, card in rows:
            effects = '、'.join(data['effect_labels'][tag] for tag in card['effects'])
            conditions = '；'.join(data['condition_labels'][tag] for tag in card['conditions']) or '—'
            own = '、'.join(data['attribute_labels'][a] for a in card['attributes']) or '—'
            enemy = '、'.join(data['attribute_labels'][a] for a in card['opponent_attributes']) or '—'
            lines.append(f'| {name} | {effects} | {conditions} | {own}／{enemy} |')
        lines += ['']
    lines += ['## 原卡效果与人工核对提醒', '']
    for name, card in data['cards'].items():
        lines += [f'### {name}', '', card['printed_effect'], '']
        if card['notes']:
            lines += ['核对提醒：' + card['notes'], '']
        if card['deck_copy_limit'] == 1:
            lines += ['同名◇卡每副牌组最多一张；库存解锁不改变此限制。', '']
        if card['core_groups']:
            lines += ['核心归组：' + '、'.join(groups[id] for id in card['core_groups']) + '。', '']
    return '\n'.join(lines)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true')
    args = parser.parse_args()
    data = json.loads((ROOT / 'data/rewards/supporter-effect-groups.json').read_text())
    catalog = json.loads((ROOT / 'data/catalog/launch-pool.json').read_text())
    checks = validate(data, catalog)
    outputs = {ROOT / 'docs/notes/supporter-effect-groups.md': markdown(data),
               ROOT / 'docs/research/trainer-effect-tags.md': card_index_markdown(data)}
    for path, text in outputs.items():
        if args.check:
            assert path.read_text() == text, f'Effect catalog is stale: {path}'
        else:
            path.write_text(text)
    print(f"SUPPORTER_EFFECT_CATALOG_PASS checks={checks} supporters={data['summary']['supporters']} cards={len(data['cards'])} active_groups={data['summary']['direct_groups'] + data['summary']['groups_needing_related_fill']}")


if __name__ == '__main__':
    main()
