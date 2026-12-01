"""Validate and render effect-based group examples before tagging the full pool."""
import argparse
import json
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]

def validate(data,catalog):
    eligible={c['name'] for c in catalog['cards'] if c['subtype'] in data['rules']['eligible_subtypes']}-{'谜之化石'}
    assert eligible==set(data['eligible_trainer_names'])
    assert len(eligible)==data['rules']['fallback_pool_name_count']
    assert len({g['id'] for g in data['groups']})==len(data['groups'])
    checks=0
    for group in data['groups']:
        names=group['example_cards']
        assert len(names)==len(set(names))==data['rules']['different_names']
        assert set(names)<=eligible
        assert any(data['cards'][name]['subtype']=='支援者' for name in names)
        for name in names:
            assert set(group['tags'])<=set(data['cards'][name]['tags'])
            assert data['cards'][name]['printed_effect']
            assert data['cards'][name]['uids']
            checks+=1
    assert {'draw','first_turn'}<=set(data['cards']['莉莉艾']['tags'])
    assert {'first_turn','steel'}<=set(data['cards']['阿蜜']['tags'])
    assert data['rules']['multiple_supporters_allowed']
    return checks

def markdown(data):
    lines=['# 支援者效果组合示例','',
        '当前方向以卡牌效果、触发条件与属性归类。此前五十套人物主题已停止采用。本页先列十组例子供确认方向，尚未完成全部五十位支援者的效果标签整理，也未替换运行时生成器。','',
        '[组合数据](../../data/rewards/supporter-effect-groups.json) · [来源卡池](../../data/catalog/launch-pool.json)','',
        '## 分组规则','',
        '- 一组四种不同卡，至少一张支援者，可以有多位支援者，不要求一位人物带三张物品。',
        '- 一张卡可以属于多个组：莉莉艾既有抽牌标签，也有首轮增强标签；阿蜜既有钢属性标签，也有后攻首轮增强标签。',
        '- 优先按功能和条件相近分组；效果明确提及某属性时，和该属性支援卡放在一起。',
        '- 配套不可用时，从相同标签的未解锁卡中补；再不足时从其余训练家卡池补，不以人物身份固定锚点。',
        f"- 候选池含支援者、物品、宝可梦道具、竞技场，共 {len(data['eligible_trainer_names'])} 种；排除进化／GX 宝可梦、所有能量及化石核心谜之化石。",'',
        '## 四卡示例','', '| 效果主题 | 四种卡 | 分类依据 |','| --- | --- | --- |']
    for g in data['groups']:lines.append(f"| {g['title']} | {'、'.join(g['example_cards'])} | {g['notes']} |")
    lines+=['','## 原卡效果核对','','下面保留示例所用卡的效果文本，方便判断标签是否合适。道具省略通用附着提示，保留实际效果。','']
    for name,c in data['cards'].items():
        lines += [f'### {name}', '', c['printed_effect'].replace('|','／'), '']
    lines+=['## 校验','','```sh','python3 tools/pocket/preview_supporter_effect_groups.py --check','```','']
    return '\n'.join(lines)

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--check',action='store_true');args=p.parse_args()
    data=json.loads((ROOT/'data/rewards/supporter-effect-groups.json').read_text());catalog=json.loads((ROOT/'data/catalog/launch-pool.json').read_text())
    checks=validate(data,catalog);text=markdown(data);path=ROOT/'docs/notes/supporter-effect-groups.md'
    if args.check:assert path.read_text()==text,'Effect group document is stale'
    else:path.write_text(text)
    print(f"SUPPORTER_EFFECT_EXAMPLES_PASS groups={len(data['groups'])} card_checks={checks} trainer_pool={len(data['eligible_trainer_names'])}")
if __name__=='__main__':main()
