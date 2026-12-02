"""Launch attack text patterns carried forward from the A-mark importer."""
import re
import unicodedata

ROOT = 'res://scripts/effects/'


def effect(name, *args, folder='pokemon_effects', inner=None):
    value = {'script': ROOT + folder + '/' + name + '.gd', 'args': list(args)}
    if inner:
        value['class'] = inner
    return value


def local(name, *args):
    return {'script': 'res://AEffects.gd', 'class': name, 'args': list(args)}

def b_effect(name, *args):
    return {'script': 'res://BEffects.gd', 'class': name, 'args': list(args)}


def zone(origin, destination, count, filters=None, targets='field'):
    return dict(script='res://AZoneEffect.gd',args=[origin,destination,count,filters or {},targets])


def shared(name,*args):
    return dict(script='res://'+name+'.gd',args=list(args))


def ability(delegate,once=True,trigger='normal'):
    return dict(ability_effect=delegate,once=once,trigger=trigger)


STATUS = {'中毒': 'poisoned', '灼伤': 'burned', '睡眠': 'asleep', '麻痹': 'paralyzed', '混乱': 'confused'}
SYMBOLS = dict(zip('草火水雷超斗恶钢妖龙无', 'GRWLPFDMYNC'))



def attack_text(move):
    text = move["text"].replace("\\n", "\n").translate(str.maketrans("［］", "[]"))
    text = re.sub(r"\[对战中，己方的GX招式只能使用1次。\]", "", text)
    return re.sub(r"\s+", "", text)

def _single_attack_recipe(move):
    text = attack_text(move)
    base_match = re.search(r'\d+', move['damage'])
    base = int(base_match[0]) if base_match else 0
    result = {'damage': {'kind': 'fixed', 'base': base}, 'effects': []}
    if not text:
        return result if not re.search(r'[+×-]', move['damage']) else None
    if text == '从对手的已经进化的战斗宝可梦身上，移除1张「进化卡」使其退化。将被移除的卡牌，放回对手的手牌。':
        result['effects'] = [b_effect('ActiveDevolve')]
        return result
    if text == '如果对手的战斗宝可梦是「究极异兽」的话，则使该宝可梦【昏厥】。':
        result['effects'] = [b_effect('ActiveKnockout', 'ultra_beast')]
        return result
    if text == '将自己牌库中最多与对手备战宝可梦数量相同数量的【基础】宝可梦，放于备战区。并重洗牌库。':
        result['effects'] = [zone('deck', 'bench', 5, {'card_type': ['Pokemon'], 'basic': True, 'limit_to_opponent_bench': True})]
        return result
    protection = re.fullmatch(r'在下一个对手的回合，这只宝可梦不会受到(「宝可梦GX・EX」|【龙】宝可梦)的招式的伤害。', text)
    if protection:
        result['effects'] = [local('Protection', False, False, False, 'gx' if protection[1].startswith('「') else 'dragon')]
        return result
    status = re.fullmatch(r'(?:使)?对手的战斗宝可梦陷入(【[^】]+】(?:和【[^】]+】)*)状态。', text)
    if status:
        result['effects'] = [effect('EffectApplyStatus', STATUS[x]) for x in re.findall(r'【([^】]+)】', status[1])]
        return result
    status = re.fullmatch(r'抛掷1次硬币如果为正面，则使对手的战斗宝可梦陷入【([^】]+)】状态。', text)
    if status:
        result['effects'] = [effect('EffectApplyStatus', STATUS[status[1]], True)]
        return result
    patterns = [
        (r'回复这只宝可梦「(\d+)」点HP。', lambda m: effect('CSV9CSimpleHealSelfAfterAttack', int(m[1]))),
        (r'给这只宝可梦也造成(\d+)点伤害。', lambda m: effect('EffectSelfDamage', int(m[1]))),
        (r'将对手牌库上方的(\d+)张卡牌放于弃牌区。', lambda m: effect('AttackMillOpponentDeck', int(m[1]))),
        (r'将自己牌库上方(\d+)张卡牌放于弃牌区。', lambda m: effect('AttackMillSelfDeck', int(m[1]))),
        (r'从自己的牌库上方抽取(\d+)张卡牌。', lambda m: effect('AttackDrawCards', int(m[1]))),
        (r'在下一个对手的回合，受到这个招式影响的宝可梦，无法撤退。', lambda m: effect('AttackDefenderRetreatLockNextTurn')),
        (r'在下一个自己的回合，这只宝可梦无法使用招式。', lambda m: effect('AttackSelfAllAttacksLockNextTurn')),
        (r'在下一个自己的回合，这只宝可梦无法使用「[^」]+」。', lambda m: effect('AttackSelfLockNextTurn')),
        (r'在下一个对手的回合，这只宝可梦所受到的招式的伤害「-(\d+)」。', lambda m: effect('AttackReduceDamageNextTurn', int(m[1]))),
        (r'这个招式的伤害不计算弱点、抗性。', lambda m: local('IgnoreDefense', True, True, False)),
        (r'这个招式的伤害，不计算弱点、抗性以及对手战斗宝可梦身上所附加的效果。', lambda m: local('IgnoreDefense', True, True, True)),
        (r'这个招式的伤害，不计算抗性以及对手战斗宝可梦身上所附加的效果。', lambda m: local('IgnoreDefense', False, True, True)),
        (r'将场上的竞技场放于弃牌区。', lambda m: effect('AttackStadiumDamageAndDiscard', 0, 0)),
        (r'这个招式的伤害不计算抗性。', lambda m: effect('AttackIgnoreResistance')),
        (r'这个招式的伤害不计算弱点。', lambda m: local('IgnoreDefense', True, False, False)),
        (r'给对手的战斗宝可梦身上，放置(\d+)个伤害指示物。', lambda m: {
            'script': 'res://BEffects.gd', 'class': 'ActiveCounters', 'args': [int(m[1])]}),
        (r'这个招式的伤害，不计算对手的战斗宝可梦身上所附加的效果。', lambda m: effect('AttackIgnoreDefenderEffects')),
    ]
    for pattern, builder in patterns:
        match = re.fullmatch(pattern, text)
        if match:
            result['effects'] = [builder(match)]
            return result
    match = re.fullmatch(r'抛掷(\d+)次硬币，造成正面次数×(\d+)点伤害。', text)
    if match:
        result['damage'] = {'kind': 'coin', 'count': int(match[1]), 'per_heads': int(match[2]), 'base': 0}
        return result
    match = re.fullmatch(r'抛掷(\d+)次硬币，追加造成正面次数×(\d+)点伤害。', text)
    if match:
        result['damage'] = {'kind': 'coin', 'count': int(match[1]), 'per_heads': int(match[2]), 'base': base}
        return result
    match = re.fullmatch(r'抛掷1次硬币如果为正面，则追加造成(\d+)点伤害。', text)
    if match:
        result['damage'] = {'kind': 'coin', 'count': 1, 'per_heads': int(match[1]), 'base': base}
        return result
    match = re.fullmatch(r'抛掷硬币直到出现反面，(?:追加)?造成正面次数×(\d+)点伤害。', text)
    if match:
        result['damage'] = {'kind': 'coin_until_tails', 'per_heads': int(match[1]), 'base': base if '追加' in text else 0}
        return result
    match = re.fullmatch(r'追加造成放置于这只宝可梦身上的伤害指示物数量×(\d+)点伤害。', text)
    if match:
        result['damage'] = {'kind': 'self_damage', 'per_counter': int(match[1]), 'base': base}
        return result
    match = re.fullmatch(r'造成放置于这只宝可梦身上的伤害指示物数量×(\d+)点伤害。', text)
    if match:
        result['damage'] = {'kind': 'self_damage', 'per_counter': int(match[1]), 'base': 0}
        return result
    match = re.fullmatch(r'造成对手战斗宝可梦身上附有的能量数量×(\d+)点伤害。', text)
    if match:
        result['damage'] = {'kind': 'defender_energy', 'per_energy': int(match[1]), 'base': 0}
        return result
    match = re.fullmatch(r'追加造成对手战斗宝可梦身上附有的能量数量×(\d+)点伤害。', text)
    if match:
        result['damage'] = {'kind': 'defender_energy', 'per_energy': int(match[1]), 'base': base}
        return result
    match = re.fullmatch(r'如果对手的战斗宝可梦身上放置有伤害指示物的话，则追加造成(\d+)点伤害。', text)
    if match:
        result['damage'] = {'kind': 'defender_damaged', 'bonus': int(match[1]), 'base': base}
        return result
    match = re.fullmatch(r'如果对手的战斗宝可梦为进化宝可梦的话，则追加造成(\d+)点伤害。', text)
    if match:
        result['damage'] = {'kind': 'defender_evolved', 'bonus': int(match[1]), 'base': base}
        return result
    match = re.fullmatch(r'将附着于这只宝可梦身上的(\d+)个【([^】]+)】能量，放于弃牌区。',text)
    if match and text!='将附着于这只宝可梦身上的3个【火】能量，放于弃牌区。':
        result['effects']=[local('DiscardEnergy',int(match[1]),SYMBOLS[match[2]])]
        return result
    match = re.fullmatch(r'将自己的手牌全部放回牌库并重洗牌库。然后，从牌库上方抽取(\d+)张卡牌。',text)
    if match:
        result['effects']=[local('ShuffleHand',int(match[1]),'self')]
        return result
    match = re.fullmatch(r'对手将其所有的手牌放回牌库并重洗牌库。然后，对手从牌库上方抽取(\d+)张卡牌。',text)
    if match:
        result['effects']=[local('ShuffleHand',int(match[1]),'opponent')]
        return result
    match = re.fullmatch(r'将自己牌库中(?:最多)?(\d+)张【基础】宝可梦，放于备战区。并重洗牌库。',text)
    if match:
        result['effects']=[effect('AttackSearchBasicPokemonToBench',int(match[1]))]
        return result
    if text=='将对手的战斗宝可梦与备战宝可梦互换。[放于战斗场的宝可梦由对手选择。]':
        result['effects']=[effect('AttackSwitchOpponentActive')]
        return result
    if text=='将这只宝可梦与备战宝可梦互换。':
        result['effects']=[effect('AttackSwitchSelfToBench')]
        return result
    if text=='若希望，可将这只宝可梦与备战宝可梦互换。':
        result['effects']=[local('OptionalSwitch')]
        return result
    match = re.fullmatch(r'回复自己1只宝可梦「(\d+)」点HP。',text)
    if match:
        result['effects']=[effect('CSV9CSimpleHealOwnPokemon',int(match[1]))]
        return result
    if text=='将这只宝可梦的HP，全部回复。':
        result['effects']=[local('AttackHeal','self',-1)]
        return result
    if text=='将自己所有宝可梦的HP，全部回复。':
        result['effects']=[local('AttackHeal','all',-1)]
        return result
    if text=='回复这只宝可梦与给对手战斗宝可梦造成的伤害相同数值的HP。':
        result['effects']=[local('AttackHeal','drain',0)]
        return result
    match = re.fullmatch(r'将自己弃牌区中任意(\d+)张卡牌，在给对手看过之后，加入手牌。',text)
    if match:
        result['effects']=[zone('discard','hand',int(match[1]))]
        return result
    match = re.fullmatch(r'从自己弃牌区选择任意(\d+)张卡牌，在给对手看过之后，放回牌库并重洗牌库。',text)
    if match:
        result['effects']=[zone('discard','deck',int(match[1]))]
        return result
    match = re.fullmatch(r'将自己弃牌区中的(\d+)张【([^】]+)】宝可梦，在给对手看过之后，加入手牌。',text)
    if match:
        result['effects']=[zone('discard','hand',int(match[1]),dict(card_type=['Pokemon'],type=SYMBOLS[match[2]]))]
        return result
    match = re.fullmatch(r'将自己牌库中(?:的)?(?:任意卡牌)?最多(\d+)张(?:卡牌|(竞技场|宝可梦))?(?:，在给对手看过之后，|，)加入手牌。并重洗牌库。',text)
    if match:
        filters=dict(card_type=[{'竞技场':'Stadium','宝可梦':'Pokemon'}[match[2]]]) if match[2] else {}
        result['effects']=[zone('deck','hand',int(match[1]),filters)]
        return result
    if text=='将自己牌库中的1张支援者，在给对手看过之后，加入手牌。并重洗牌库。':
        result['effects']=[zone('deck','hand',1,dict(card_type=['Supporter']))]
        return result
    if text.removeprefix('这个招式，即使是先攻玩家的最初回合也可以使用。')=='从自己牌库中抽出任意1张卡牌，加入手牌。并重洗牌库。':
        result['effects']=[zone('deck','hand',1,dict(private=True, required=True))]
        return result
    match=re.fullmatch(r'将自己牌库中(?:的)?(?:最多)?(\d+)张(?:【([^】]+)】)?(物品|宝可梦|基本能量|能量)，在给对手看过之后，加入手牌。并重洗牌库。',text)
    if match:
        kinds={'物品':['Item'],'宝可梦':['Pokemon'],'基本能量':['Basic Energy'],'能量':['Basic Energy','Special Energy']}
        filters=dict(card_type=kinds[match[3]])
        if match[2]: filters['type']=SYMBOLS[match[2]]
        result['effects']=[zone('deck','hand',int(match[1]),filters)]
        return result
    match=re.fullmatch(r'将自己牌库中(?:的)?(?:最多)?(\d+)张「([^」]+)」，放于备战区。并重洗牌库。',text)
    if match:
        result['effects']=[zone('deck','bench',int(match[1]),dict(card_type=['Pokemon'],name=match[2]))]
        return result
    match=re.fullmatch(r'将自己弃牌区中的(\d+)张(支援者|物品)，在给对手看过之后，加入手牌。',text)
    if match:
        result['effects']=[zone('discard','hand',int(match[1]),dict(card_type=[{'支援者':'Supporter','物品':'Item'}[match[2]]]))]
        return result
    if text=='在不看对手手牌正面的前提下，将其中1张放于弃牌区。':
        result['effects']=[shared('AHandEffect','discard',True,1)]
        return result
    if text=='查看对手的手牌。':
        result['effects']=[shared('AHandEffect','reveal')]
        return result
    if text=='查看对手的手牌，将其中的物品，全部放于弃牌区。':
        result['effects']=[shared('AHandEffect','discard_all',False,0,'Item')]
        return result
    match=re.fullmatch(r'若希望，可从牌库上方抽取卡牌，直到自己的手牌数量为(\d+)张为止。',text)
    if match:
        result['effects']=[effect('AttackDrawToHandSize',int(match[1]))]
        return result
    if text=='在造成伤害前，将放于对手战斗宝可梦身上的「宝可梦道具」放于弃牌区。':
        result['effects']=[effect('AttackDiscardDefenderTool')]
        return result
    if text=='这个招式，只有在后攻玩家的最初回合才可使用。':
        result['only_second_player_first_turn']=True
        return result
    match=re.fullmatch(r'从自己的牌库上方抽取与自己场上「([^」]+)」数量相同数量的卡牌。',text)
    if match:
        result['effects']=[b_effect('TeamCountDraw',match[1])]
        return result
    if text=='将自己的手牌全部放回牌库并重洗牌库。然后，从牌库上方抽取与双方备战宝可梦合计数量相同数量的卡牌。':
        result['effects']=[b_effect('TeamCountDraw')]
        return result
    match=re.fullmatch(r'如果自己的手牌数量为(\d+)张，则使对手的战斗宝可梦陷入【([^】]+)】状态。',text)
    if match:
        result['effects']=[b_effect('ActiveStatus',STATUS[match[2]],int(match[1]))]
        return result
    match=re.fullmatch(r'如果自己的剩余奖赏卡张数为(\d+)张的话，则使对手的战斗宝可梦陷入【([^】]+)】状态。',text)
    if match:
        result['effects']=[b_effect('ActiveStatus',STATUS[match[2]],-1,int(match[1]))]
        return result
    if text=='如果对手的战斗宝可梦身上放置有4个伤害指示物的话，则使该宝可梦【昏厥】。':
        result['effects']=[b_effect('ActiveKnockout','four_counters')]
        return result
    if text=='如果对手的战斗宝可梦为【基础】宝可梦的话，使其【昏厥】。':
        result['effects']=[b_effect('ActiveKnockout','basic')]
        return result
    if text=='如果在这个回合，这只宝可梦刚完成进化的话，则这个招式失败。':
        result['effects']=[local('AttackCondition','not_evolved_this_turn')]
        return result
    if text=='如果自己的备战区的【草】宝可梦不足5只的话，则这个招式失败。':
        result['effects']=[local('AttackCondition','five_grass_bench')]
        return result
    match=re.fullmatch(r'(?:若希望，可)?将自己手牌中(?:的)?(?:最多)?(\d+)张(基本)?(?:【([^】]+)】)?能量，(?:以任意方式)?附着于(自己的宝可梦|备战宝可梦|1只备战宝可梦)身上。',text)
    if match:
        filters=dict(card_type=['Basic Energy'] if match[2] else ['Basic Energy','Special Energy'],up_to=True)
        if match[3]: filters['type']=SYMBOLS[match[3]]
        scope={'自己的宝可梦':'field','备战宝可梦':'bench','1只备战宝可梦':'one_bench'}[match[4]]
        result['effects']=[zone('hand','attach',int(match[1]),filters,scope)]
        return result
    if text=='查看对手的手牌，将其中1张卡牌，放于放逐区。':
        result['effects']=[shared('AHandEffect','lost',False,1)]
        return result
    if text=='从牌库上方抽取卡牌，直到自己的手牌变为5张为止。若希望，在抽取卡牌前，可将任意数量的自己的手牌放于弃牌区。':
        result['effects']=[b_effect('DiscardToDrawUp',5)]
        return result
    if text=='在下一个对手的回合，当这只宝可梦受到招式的伤害时，将6个伤害指示物放置于使用了招式的宝可梦身上。':
        result['effects']=[shared('AUtility','shell',60)]
        return result
    if text=='将对手的1只备战宝可梦，以及放于其身上的所有卡牌，放回对手的牌库并重洗牌库。':
        result['effects']=[shared('AFieldMotion','opponent_bench','deck')]
        return result
    if text=='抛掷1次硬币如果为正面，则将对手的战斗宝可梦，与放于其身上的所有卡牌，放回对手的牌库并重洗牌库。':
        result['effects']=[shared('AFieldMotion','opponent_active','deck',1,False,True)]
        return result
    if text=='将附着于对手场上宝可梦身上的能量，全部放回牌库并重洗牌库。':
        result['effects']=[shared('AAttachedCards','opponent','Energy',-1,'deck')]
        return result
    if text=='将附着于双方战斗宝可梦身上的能量，全部放于弃牌区。':
        result['effects']=[shared('AAttachedCards','both_active','Energy',-1)]
        return result
    if text=='如果场上有竞技场的话，则追加造成50点伤害。然后，将该竞技场放于弃牌区。':
        result['damage']=dict(kind='condition',base=base,condition='stadium',bonus=50)
        result['effects']=[effect('AttackDiscardStadium')]
        return result
    match=re.fullmatch(r'追加造成自己弃牌区中基本能量的属性种类数量×(\d+)点伤害。伤害最多可增加相当于(\d+)种属性的数值。',text)
    if match:
        result['damage']=dict(kind='energy_types',scope='discard',base=base,per_unit=int(match[1]),max_types=int(match[2]))
        return result
    match = re.fullmatch(r'将自己(牌库|弃牌区)中(?:的)?(?:最多)?(\d+)张(基本)?(?:【([^】]+)】)?能量，(附着于这只宝可梦身上|附着于备战宝可梦身上|附着于自己的1只备战宝可梦身上|附着于自己的宝可梦身上|以任意方式附着于自己的宝可梦身上)。(?:并重洗牌库。)?',text)
    if match:
        filters=dict(card_type=['Basic Energy'] if match[3] else ['Basic Energy','Special Energy'])
        if match[4]: filters['type']=SYMBOLS[match[4]]
        targets='self' if match[5]=='附着于这只宝可梦身上' else ('bench' if '备战' in match[5] else 'field')
        # Single-Bench attachment requires all selected Energy to share one target.
        if match[5]=='附着于自己的1只备战宝可梦身上': targets='one_bench'
        result['effects']=[zone('deck' if match[1]=='牌库' else 'discard','attach',int(match[2]),filters,targets)]
        return result
    match = re.fullmatch(r'将(\d+)个伤害指示物，以任意方式放置于对手的宝可梦身上。',text)
    if match:
        result['effects']=[shared('ACounterEffect',int(match[1]),True)]
        return result
    if text in ['选择1只对手的备战宝可梦，将其与战斗宝可梦互换。','选择对手的1只备战宝可梦，将其与战斗宝可梦互换。']:
        result['effects']=[shared('AGust','opponent',False)]
        return result
    if text=='在下一个对手的回合，这只宝可梦不会受到招式的伤害和效果影响。':
        result['effects']=[local('Protection',False,True)]
        return result
    prize_condition='这个招式，只有在自己的剩余奖赏卡张数，比对手多的时候才可使用。'
    if text in [prize_condition, prize_condition+'在下一个对手的回合，这只宝可梦不会受到招式的伤害和效果影响。']:
        result['requires_more_prizes']=True
        if text!=prize_condition:
            result['effects']=[local('Protection',False,True)]
        return result
    match = re.fullmatch(r'抛掷1次硬币如果为正面，则在下一个对手的回合，这只宝可梦不受到招式的伤害(和效果影响)?。',text)
    if match:
        result['effects']=[local('Protection',True,bool(match[1]))]
        return result
    match = re.fullmatch(r'使对手的战斗宝可梦陷入【中毒】状态。因这个【中毒】而放置的伤害指示物数量变为(\d+)个。',text)
    if match:
        result['effects']=[local('ToxicPoison',int(match[1]))]
        return result
    match = re.fullmatch(r'给对手的所有宝可梦，各造成(\d+)点伤害。\[备战宝可梦不计算弱点、抗性。\]',text)
    if match:
        result['effects']=[local('TargetDamage','opponent_field_all',int(match[1]))]
        return result
    if text=='将附着于双方场上宝可梦身上的特殊能量，全部放于弃牌区。':
        result['effects']=[shared('AAttachedCards','both','Special Energy',-1)]
        return result
    if text=='这个招式，只有在后攻玩家的最初回合才可使用。将附着于对手场上宝可梦身上的1个能量，放于弃牌区。':
        result['only_second_player_first_turn']=True
        result['effects']=[shared('AAttachedCards','opponent','Energy',1)]
        return result
    match = re.fullmatch(r'将附着于对手场上宝可梦身上的(\d+)个能量，放于弃牌区。',text)
    if match:
        result['effects']=[shared('AAttachedCards','opponent','Energy',int(match[1]))]
        return result
    match = re.fullmatch(r'将自己牌库中最多(\d+)张【([^】]+)】属性的【基础】宝可梦，放于备战区。并重洗牌库。',text)
    if match:
        result['effects']=[zone('deck','bench',int(match[1]),dict(card_type=['Pokemon'],basic=True,type=SYMBOLS[match[2]]))]
        return result
    match = re.fullmatch(r'从自己的牌库中抽出最多(\d+)张「([^」]+)」，放于备战区。并重洗牌库。',text)
    if match:
        result['effects']=[zone('deck','bench',int(match[1]),dict(card_type=['Pokemon'],name=match[2]))]
        return result
    match = re.fullmatch(r'将自己弃牌区中(\d+)张【([^】]+)】属性的「宝可梦GX・EX」，放于备战区。',text)
    if match:
        result['effects']=[zone('discard','bench',int(match[1]),dict(card_type=['Pokemon'],type=SYMBOLS[match[2]],mechanic=['GX','EX']))]
        return result
    match = re.fullmatch(r'抛掷1次硬币如果为正面，则追加造成(\d+)点伤害。如果为反面，则使对手的战斗宝可梦陷入【([^】]+)】状态。',text)
    if match:
        result['effects']=[local('CoinOutcomes',int(match[1]),'',STATUS[match[2]])]
        return result
    match = re.fullmatch(r'抛掷1次硬币如果为正面，则使对手的战斗宝可梦陷入【([^】]+)】状态。如果为反面，则使对手的战斗宝可梦陷入【([^】]+)】状态。',text)
    if match:
        result['effects']=[local('CoinOutcomes',0,STATUS[match[1]],STATUS[match[2]])]
        return result
    match = re.fullmatch(r'抛掷1次硬币如果为反面，则给这只宝可梦也造成(\d+)点伤害。',text)
    if match:
        result['effects']=[local('CoinOutcomes',0,'','',int(match[1]))]
        return result
    if text=='抛掷1次硬币如果为正面，则将附着于对手战斗宝可梦身上的1个能量，放于弃牌区。':
        result['effects']=[effect('AttackCoinFlipDiscardOpponentActiveEnergy',-1,'$coin')]
        return result
    if text=='将自己的2只备战宝可梦的HP，全部回复。':
        result['effects']=[local('AttackHeal','bench_select',-1,2)]
        return result
    if text=='查看对手的手牌，造成其中训练家张数×30点伤害。':
        result['damage']=dict(kind='hand_trainers',base=0,per_unit=30)
        result['effects']=[shared('AHandEffect','reveal',False,0)]
        return result
    if text=='在不看正面的前提下选择对手1张手牌，在查看过该卡牌之后，放回对手牌库并重洗牌库。':
        result['effects']=[shared('AHandEffect','deck',True,1)]
        return result
    if text=='查看对手的手牌，将其中1张卡牌，反面朝上作为对手的奖赏卡放置。':
        result['effects']=[shared('AHandEffect','prize',False,1)]
        return result
    if text=='若希望，可将这只宝可梦，以及放于其身上的所有卡牌，放回自己的牌库并重洗牌库。':
        result['effects']=[shared('AFieldMotion','self','deck',1,True)]
        return result
    if text=='将对手2只备战宝可梦，以及放于其身上的所有卡牌，放回对手的手牌。':
        result['effects']=[shared('AFieldMotion','opponent_bench','hand',2)]
        return result
    if text=='将对手的战斗宝可梦，以及放于其身上的所有卡牌，放于弃牌区。':
        result['effects']=[shared('AFieldMotion','opponent_active','discard')]
        return result
    if text=='抛掷1次硬币如果为正面，则将对手的战斗宝可梦，与放于其身上的所有卡牌，放回对手的手牌。':
        result['effects']=[shared('AFieldMotion','opponent_active','hand',1,False,True)]
        return result
    if text=='将附着于对手战斗宝可梦身上的1个特殊能量，放于弃牌区。':
        result['effects']=[local('DiscardEnergy',1,'SPECIAL',True)]
        return result
    if text=='这个招式，即使是先攻玩家的最初回合也可以使用。': return result
    if text=='使这只宝可梦陷入【睡眠】状态。':
        result['effects']=[effect('AttackSelfSleep')]
        return result
    if text=='这个招式，如果这只宝可梦处于【睡眠】状态的话，则可以使用。如果这只宝可梦未处于【睡眠】状态，则这个招式失败。':
        result['effects']=[local('AttackCondition','asleep')]
        result['allow_sleep']=True
        return result
    match = re.fullmatch(r'回复这只宝可梦「(\d+)」点HP，并恢复其所有特殊状态。',text)
    if match:
        result['effects']=[effect('CSV9CSimpleHealSelfAfterAttack',int(match[1])),effect('AttackClearOwnStatus')]
        return result
    if text=='给这只宝可梦，也造成放置于这只宝可梦身上的伤害指示物数量×10点伤害。':
        result['effects']=[local('SelfRecoilByCounters')]
        return result
    if text=='在下一个自己的回合，受到这个招式影响的宝可梦【昏厥】时，多拿取2张奖赏卡。':
        result['effects']=[effect('AttackDelayedExtraPrizeNextOwnTurn',2)]
        return result
    if text=='选择附着于自己场上宝可梦身上的任意数量的能量，以任意方式转附于自己的宝可梦身上。':
        result['effects']=[shared('AEnergyMove','field','field',-1,'',True)]
        return result
    if text=='将附着于这只宝可梦身上的1个能量，转附于备战宝可梦身上。':
        result['effects']=[shared('AEnergyMove','self','bench',1)]
        return result
    if text=='将所有附着于这只宝可梦身上的能量，以任意方式转附于备战宝可梦身上。':
        result['effects']=[shared('AEnergyMove','self','bench',-1)]
        return result
    if text=='在下一个对手的回合，受到这个招式影响的宝可梦，无法回复HP。':
        result['effects']=[shared('ATurnEffect','heal_lock')]
        return result
    match = re.fullmatch(r'在下一个自己的回合，这只宝可梦(?:使用)?的「[^」]+」的伤害「\+(\d+)」。',text)
    if match:
        result['effects']=[shared('ATurnEffect','boost',int(match[1]))]
        return result
    match = re.fullmatch(r'在下一个对手的回合，受到这个招式影响的宝可梦所使用的招式的伤害「-(\d+)」。',text)
    if match:
        result['effects']=[shared('ATurnEffect','outgoing_reduction',int(match[1]))]
        return result
    if text=='在下一个自己的回合，自己可以从手牌将任意张能量附着于宝可梦身上。':
        result['effects']=[shared('ATurnEffect','unlimited_attach')]
        return result
    if text=='在下一个对手的回合，对手无法从手牌将特殊能量附着于宝可梦身上。':
        result['effects']=[shared('ATurnEffect','special_energy_lock')]
        return result
    if text=='在下一个对手的回合，对手无法从手牌使出物品。':
        result['effects']=[effect('AttackItemLockNextTurn',False,'$coin')]
        return result
    if text=='选择1个对手战斗宝可梦所拥有的招式。在下一个对手的回合，受到这个招式影响的宝可梦，将无法使用被选择的招式。':
        result['effects']=[effect('AttackChosenDefenderAttackLockNextTurn')]
        return result
    prize_rules={
        '将自己的奖赏卡全部正面朝上。（在对战结束前，一直保持正面朝上状态。）':'reveal',
        '将对手牌库上方2张卡牌，作为对手的奖赏卡放置。':'add_opponent',
        '拿取1张自己的奖赏卡。':'take',
        '选择1张反面朝上的对手的奖赏卡，查看过该卡牌正面后，放回原处。':'peek',
    }
    if text in prize_rules:
        result['effects']=[shared('APrizeEffect',prize_rules[text])]
        return result
    if text=='若希望，可将附着于这只宝可梦身上的能量，全部放于弃牌区。这种情况下，追加造成60点伤害。':
        result['effects']=[shared('ACostPower','all_energy',60)]
        return result
    if text=='将附着于这只宝可梦身上的【超】能量全部放于弃牌区，追加造成其张数×60点伤害。':
        result['effects']=[shared('ACostPower','typed_energy',60,'P')]
        return result
    if text=='在造成伤害前，将自己场上任意数量的「宝可梦道具」放于弃牌区，追加造成其张数×40点伤害。':
        result['effects']=[shared('ACostPower','tools',40)]
        return result
    if text=='选择对手场上宝可梦所拥有的1个招式，作为这个招式使用。':
        result['damage']=dict(kind='copy',base=0)
        result['effects']=[shared('ACopyAttack','$processor')]
        return result
    match = re.fullmatch(r'查看自己牌库上方(\d+)张卡牌，以任意顺序重新排列，放回牌库上方。',text)
    if match:
        result['effects']=[shared('ADeckArrange',int(match[1]))]
        return result
    utility_rules={
        '将放于双方战斗宝可梦身上的卡牌，全部放于弃牌区。':('discard_active_attachments',0),
        '若希望，可将场上的竞技场放于弃牌区。':('optional_stadium',0),
        '将附着于这只宝可梦身上的所有能量，放回手牌。':('return_self_energy',0),
        '将自己牌库上方5张卡牌放于弃牌区，将其中所有能量，附着于这只宝可梦身上。':('mill_accelerate',5),
        '对手从牌库上方抽取1张卡牌。':('draw_opponent',1),
        '抛掷1次硬币如果为正面，则从自己的牌库上方抽取1张卡牌。':('coin_draw',1),
        '将这只宝可梦身上放置的全部伤害指示物，转放于对手的战斗宝可梦身上。':('transfer_self_counters',0),
        '将自己所有的【妖】宝可梦的HP，各回复「30」点。':('heal_fairy',30),
        '在下一个对手的回合，当这只宝可梦受到招式的伤害时，将8个伤害指示物放置于使用了招式的宝可梦身上。':('shell',80),
    }
    if text in utility_rules:
        result['effects']=[shared('AUtility',*utility_rules[text])]
        return result
    if text=='如果因为这个招式的伤害，对手的宝可梦【昏厥】的话，则多拿取2张奖赏卡。':
        result['effects']=[effect('AttackExtraPrize',2)]
        return result
    if text=='如果对手的战斗宝可梦处于特殊状态的话，则追加造成80点伤害。然后，恢复对手的战斗宝可梦所有特殊状态。':
        result['damage']=dict(kind='condition',base=base,condition='defender_status',bonus=80)
        result['effects']=[shared('AUtility','clear_defender_status')]
        return result
    if text=='抛掷1次硬币如果为正面，则回复自己的1只宝可梦「30」点HP。':
        result['effects']=[shared('AHeal',30,False,False,0,True)]
        return result
    if text=='将与对手弃牌区中的宝可梦张数相同数量的伤害指示物，以任意方式放置于对手的宝可梦身上。':
        result['effects']=[shared('ACounterEffect',-1,True)]
        return result
    if text=='从自己的牌库中选择「迷你龙」「哈克龙」「快龙」各1张，在给对手看过之后，加入手牌。并重洗牌库。':
        result['effects']=[zone('deck','hand',3,dict(card_type=['Pokemon'],names=['迷你龙','哈克龙','快龙'],one_each=True))]
        return result
    if text=='将自己牌库中的「蚊香蝌蚪」「蚊香君」「蚊香泳士」各1张，放于备战区。并重洗牌库。':
        result['effects']=[zone('deck','bench',3,dict(card_type=['Pokemon'],names=['蚊香蝌蚪','蚊香君','蚊香泳士'],one_each=True))]
        return result
    if text=='如果对手的战斗宝可梦处于特殊状态的话，使其【昏厥】。':
        result['effects']=[shared('AFieldMotion','opponent_active_status','knockout')]
        return result
    if text=='使对手的1只【基础】宝可梦（除「宝可梦GX」外）【昏厥】。':
        result['effects']=[shared('AFieldMotion','opponent_basic','knockout')]
        return result
    if text=='将对手的战斗宝可梦，以及放于其身上的所有卡牌，放回对手的牌库并重洗牌库。如果对手备战区没有宝可梦的话，则这个招式失败。':
        result['effects']=[shared('AFieldMotion','opponent_active_with_bench','deck')]
        return result
    if text=='将附着于这只宝可梦身上的2个【水】能量放于弃牌区，给对手的1只宝可梦，造成120点伤害。[备战宝可梦不计算弱点、抗性。]':
        result['effects']=[local('DiscardEnergy',2,'W'),local('TargetDamage','opponent_any',120)]
        return result
    if text=='给对手场上所有「宝可梦GX・EX」，各造成100点伤害。这个招式的伤害不计算弱点、抗性。':
        result['effects']=[local('TargetDamage','opponent_field_all',100,1,dict(kind='fixed',base=100,target_mechanics=['GX','EX'],ignore_weakness_resistance=True))]
        return result
    if text=='将附着于这只宝可梦身上的基本【超】能量全部放于弃牌区，追加造成其张数×80点伤害。':
        result['damage']=dict(kind='own_basic_energy_cards',base=base,type='P',per_card=80)
        result['effects']=[local('DiscardEnergy',-1,'P',False,True)]
        return result
    if text=='这个招式，只有在双方的合计剩余奖赏卡，在6张以下（包含6张）时才可使用。给对手的所有宝可梦身上，各放置6个伤害指示物。':
        result['combined_prize_limit']=6
        result['effects']=[shared('ACounterEffect',6,False,True)]
        return result
    if text=='给对手的1只宝可梦，造成30点伤害。这个招式的伤害，不计算弱点、抗性，以及受到伤害的宝可梦身上所附加的效果影响。':
        result['effects']=[local('TargetDamage','opponent_any',30,1,dict(kind='fixed',base=30,ignore_weakness_resistance=True,ignore_defender_effects=True))]
        return result
    if text=='选择对手的1只备战宝可梦，将其与战斗宝可梦互换。然后，给新出场的宝可梦造成40点伤害。':
        result['effects']=[shared('AGust','opponent',False,40)]
        return result
    if text=='选择1只对手的备战宝可梦，将其与战斗宝可梦互换。然后，使新出场的宝可梦陷入【中毒】和【灼伤】和【麻痹】状态。':
        result['effects']=[shared('AGust','opponent',False,0,['poisoned','burned','paralyzed'])]
        return result
    if text=='在下一个对手的回合，这只宝可梦不会受到【基础】宝可梦的招式的伤害。在下一个自己的回合，这只宝可梦无法使用「快速防守」。':
        result['effects']=[local('Protection',False,False,True),effect('AttackSelfLockNextTurn')]
        return result
    match = re.fullmatch(r'抛掷与这只宝可梦身上附有的【([^】]+)】能量数量相同次数的硬币，造成正面次数×(\d+)点伤害。',text)
    if match:
        result['damage']=dict(kind='coin_energy',type=SYMBOLS[match[1]],per_heads=int(match[2]),base=0)
        return result
    match = re.fullmatch(r'这个招式的伤害，会被减少相当于对手战斗宝可梦【撤退】所需能量数量×(\d+)点伤害的数值。',text)
    if match:
        result['damage']=dict(kind='defender_retreat',per_unit=-int(match[1]),base=base)
        return result
    match = re.fullmatch(r'在上一个对手的回合，如果因为招式的伤害，而导致自己的宝可梦【昏厥】的话，则追加造成(\d+)点伤害。',text)
    if match:
        result['damage']=dict(kind='condition',condition='own_attack_damage_knockout',base=base,bonus=int(match[1]))
        return result
    match = re.fullmatch(r'追加造成在上一个对手的回合，对手拿取的奖赏卡张数×(\d+)点伤害。',text)
    if match:
        result['damage']=dict(kind='opponent_prizes_last_turn',base=base,per_unit=int(match[1]))
        return result
    if text=='选择对手场上宝可梦身上放置的任意数量的伤害指示物，以任意方式转放于对手的场上宝可梦身上。':
        result['effects']=[shared('ACounterMove')]
        return result
    if text=='若希望，可将附着于这只宝可梦身上的1个能量放于弃牌区。在这种情况下，将附着于对手战斗宝可梦身上的1个能量，放于弃牌区。':
        result['effects']=[shared('ADarkDestruction')]
        return result
    if text=='从自己的牌库中选择1张从这只宝可梦进化而来的卡牌，放于这只宝可梦身上进行进化。并重洗牌库。':
        result['effects']=[shared('AEvolveFromDeck','self')]
        return result
    if text=='从自己的牌库选择1张从自己场上的1只宝可梦进化而来的卡牌，放于该宝可梦身上进行进化。并重洗牌库。':
        result['effects']=[shared('AEvolveFromDeck','field')]
        return result
    # Separate target damage never borrows active-only bonuses for Bench targets.
    target_text = text.replace('\n', '').replace('[备战宝可梦不计算弱点、抗性。]', '')
    match = re.fullmatch(r'给对手的(\d+)只(备战)?宝可梦，(?:也)?(?:各)?造成(\d+)点伤害。', target_text)
    if match:
        result['effects']=[local('TargetDamage','opponent_bench' if match[2] else 'opponent_any',int(match[3]),int(match[1]))]
        return result
    match = re.fullmatch(r'给自己的(\d+)只备战宝可梦，(?:也)?造成(\d+)点伤害。',target_text)
    if match:
        result['effects']=[local('TargetDamage','own_bench',int(match[2]),int(match[1]))]
        return result
    match = re.fullmatch(r'给(自己|对手)的所有备战宝可梦，(?:也)?各造成(\d+)点伤害。',target_text)
    if match:
        result['effects']=[local('TargetDamage','own_all' if match[1]=='自己' else 'opponent_all',int(match[2]))]
        return result
    match=re.fullmatch(r'给所有身上附有能量的对手宝可梦，各造成(\d+)点伤害。',target_text)
    if match:
        result['effects']=[local('TargetDamage','opponent_field_all',int(match[1]),1,dict(target_with_energy=True))]
        return result
    match=re.fullmatch(r'给对手的身上放置有伤害指示物的所有备战宝可梦，也各造成(\d+)点伤害。',target_text)
    if match:
        result['effects']=[local('TargetDamage','opponent_all',int(match[1]),1,dict(target_damaged=True))]
        return result
    match=re.fullmatch(r'给双方场上所有「宝可梦GX・EX」，各造成(\d+)点伤害。',target_text)
    if match:
        result['effects']=[local('TargetDamage','both_field_all',int(match[1]),1,dict(target_mechanics=['GX','EX']))]
        return result
    match=re.fullmatch(r'将附着于这只宝可梦身上的【([^】]+)】能量，全部放于弃牌区，给对手的1只宝可梦，造成(\d+)点伤害。',target_text)
    if match:
        result['effects']=[local('DiscardEnergy',-1,SYMBOLS[match[1]]),local('TargetDamage','opponent_any',int(match[2]))]
        return result
    match=re.fullmatch(r'这个招式的伤害，会被减少相当于对手的战斗宝可梦身上附有的能量数量×(\d+)点伤害的数值。',target_text)
    if match:
        result['damage']=dict(kind='defender_energy',per_energy=-int(match[1]),base=base)
        return result
    match = re.fullmatch(r'(?:给)?对手的1只宝可梦，造成这只宝可梦身上附有的能量数量×(\d+)点伤害。',target_text)
    if match:
        result['effects']=[local('TargetDamage','opponent_any',0,1,dict(kind='energy_count',scope='self',base=0,per_unit=int(match[1])))]
        return result
    match = re.fullmatch(r'给对手的1只宝可梦，造成这只宝可梦身上附有的【([^】]+)】能量数量×(\d+)点伤害。',target_text)
    if match:
        result['effects']=[local('TargetDamage','opponent_any',0,1,dict(kind='energy_count',scope='self',type=SYMBOLS[match[1]],base=0,per_unit=int(match[2])))]
        return result
    match = re.fullmatch(r'将附着于(这只宝可梦|对手战斗宝可梦)身上的(\d+)个能量，放于弃牌区。',text)
    if match:
        result['effects']=[local('DiscardEnergy',int(match[2]),'',match[1]!='这只宝可梦')]
        return result
    match = re.fullmatch(r'将附着于(这只宝可梦|对手战斗宝可梦)身上的(?:【([^】]+)】)?能量，全部放于弃牌区。',text)
    if match:
        result['effects']=[local('DiscardEnergy',-1,SYMBOLS[match[2]] if match[2] else '',match[1]!='这只宝可梦')]
        return result
    if text == '将附着于这只宝可梦身上的3个【火】能量，放于弃牌区。':
        result['effects'] = [local('DiscardEnergy',3,'R')]
        return result
    # Counting rules share one evaluator; scopes and filters remain explicit in the recipe.
    for pattern, recipe in COUNT_RULES:
        match = re.fullmatch(pattern, text)
        if match:
            result['damage'] = dict(recipe, base=base if text.startswith('追加') else 0,
                                    per_unit=int(match[match.lastindex]))
            if 'type' in result['damage']:
                result['damage']['type'] = SYMBOLS[match[1]]
            if 'name' in result['damage']:
                result['damage']['name'] = match[1]
            if 'name_contains' in result['damage']:
                result['damage']['name_contains'] = match[1]
            return result
    for pattern, condition in CONDITIONS:
        match = re.fullmatch(pattern, text)
        if match:
            result['damage'] = dict(kind='condition', base=base, condition=condition,
                                    bonus=int(match[match.lastindex]))
            if condition in ('defender_type', 'opponent_field_has_type'):
                result['damage']['type'] = SYMBOLS[match[1]]
            elif condition == 'defender_status_named':
                result['damage']['status'] = STATUS[match[1]]
            elif condition in ('opponent_prizes_equal', 'own_prizes_equal'):
                result['damage']['count'] = int(match[1])
            elif condition == 'self_counter_threshold':
                result['damage']['threshold'] = int(match[1])
            elif condition in ('supporter_played', 'evolved_this_turn') and match.lastindex > 1 and match[1]:
                result['damage']['name'] = match[1]
            return result
    if text == '如果对手的战斗宝可梦身上没有放置伤害指示物的话，则这个招式失败。':
        result['effects'] = [local('AttackCondition', 'defender_damaged')]
        return result
    if text == '如果场上没有竞技场的话，则这个招式失败。':
        result['effects'] = [local('AttackCondition', 'stadium')]
        return result
    if text == '抛掷1次硬币如果为反面，则这个招式失败。':
        result['effects'] = [effect('AttackCoinFlipOrFail', base, 'no_damage', '$coin')]
        return result
    match = re.fullmatch(r'抛掷3次硬币。?如果出现1次正面，则追加造成(\d+)点伤害。如果出现2次，则追加造成(\d+)点伤害。如果全部都是正面，则追加造成(\d+)点伤害。',text)
    if match:
        result['damage'] = dict(kind='coin_table',base=base,bonuses=[0,*map(int,match.groups())])
        return result
    return None


COUNT_RULES = [
    (r'造成双方备战宝可梦数量×(\d+)点伤害。', dict(kind='pokemon_count', scope='both_bench')),
    (r'造成双方场上宝可梦身上放有的「宝可梦道具」数量×(\d+)点伤害。', dict(kind='attached_tools', scope='both_field')),
    (r'追加造成附着于这只宝可梦身上的基本能量的属性种类数量×(\d+)点伤害。', dict(kind='energy_types', scope='self')),
    (r'造成对手场上宝可梦身上放置的伤害指示物数量×(\d+)点伤害。', dict(kind='counters', scope='opponent_field')),
    (r'追加造成对手战斗宝可梦身上放置的伤害指示物数量×(\d+)点伤害。', dict(kind='counters', scope='defender')),
    (r'追加造成对手场上宝可梦身上放置的伤害指示物数量×(\d+)点伤害。', dict(kind='counters', scope='opponent_field')),
    (r'追加造成自己备战宝可梦身上放置的伤害指示物数量×(\d+)点伤害。', dict(kind='counters', scope='own_bench')),
    (r'追加造成自己备战区的【([^】]+)】宝可梦数量×(\d+)点伤害。', dict(kind='pokemon_count',scope='own_bench',type='')),
    (r'追加造成对手备战宝可梦数量×(\d+)点伤害。',dict(kind='pokemon_count',scope='opponent_bench')),
    (r'造成对手的备战宝可梦数量×(\d+)点伤害。',dict(kind='pokemon_count',scope='opponent_bench')),
    (r'造成自己场上宝可梦数量×(\d+)点伤害。',dict(kind='pokemon_count',scope='own_field')),
    (r'造成自己场上的，名字中带有「([^」]+)」的宝可梦数量×(\d+)点伤害。',dict(kind='pokemon_count',scope='own_field',name_contains='')),
    (r'造成自己场上宝可梦身上附有的能量数量×(\d+)点伤害。',dict(kind='energy_count',scope='own_field')),
    (r'追加造成对手场上宝可梦身上附有的能量数量×(\d+)点伤害。',dict(kind='energy_count',scope='opponent_field')),
    (r'造成放置于对手战斗宝可梦身上的伤害指示物数量×(\d+)点伤害。',dict(kind='counters',scope='defender')),
    (r'追加造成自己备战区中「([^」]+)」数量×(\d+)点伤害。',dict(kind='pokemon_count',scope='own_bench',name='')),
    (r'造成自己备战宝可梦的属性数量×(\d+)点伤害。',dict(kind='bench_types')),
    (r'追加造成自己场上宝可梦身上附有的【([^】]+)】能量数量×(\d+)点伤害。',dict(kind='energy_count',scope='own_field',type='')),
    (r'(?:追加)?造成这只宝可梦身上附有的【([^】]+)】能量数量×(\d+)点伤害。',dict(kind='energy_count',scope='self',type='')),
    (r'造成这只宝可梦身上附有的能量数量×(\d+)点伤害。',dict(kind='energy_count',scope='self')),
    (r'造成这只宝可梦身上附有的基本能量数量×(\d+)点伤害。',dict(kind='energy_count',scope='self',basic=True)),
    (r'造成双方战斗宝可梦身上附有的能量数量×(\d+)点伤害。',dict(kind='energy_count',scope='both_active')),
    (r'造成对手场上宝可梦身上附有的能量数量×(\d+)点伤害。',dict(kind='energy_count',scope='opponent_field')),
    (r'(?:追加)?造成自己已经获得的奖赏卡张数×(\d+)点伤害。',dict(kind='prizes',side='self',taken=True)),
    (r'造成对手已经获得的奖赏卡张数×(\d+)点伤害。',dict(kind='prizes',side='opponent',taken=True)),
    (r'造成自己奖赏卡张数×(\d+)点伤害。',dict(kind='prizes',side='self',taken=False)),
    (r'造成对手弃牌区中的物品张数×(\d+)点伤害。',dict(kind='discard',side='opponent',card_type='Item')),
    (r'造成自己弃牌区中「([^」]+)」(?:的)?张数×(\d+)点伤害。',dict(kind='discard',side='self',name='')),
    (r'追加造成对手战斗宝可梦的【撤退】所需能量数量×(\d+)点伤害。',dict(kind='defender_retreat')),
    (r'追加造成对手战斗宝可梦所处于的特殊状态数量×(\d+)点伤害。',dict(kind='defender_statuses')),
]
CONDITIONS = [
    (r'在这个回合，如果这只宝可梦从备战区被放于战斗场上的话，则追加造成(\d+)点伤害。','entered_active'),
    (r'如果对手已经使用了GX招式的话，则追加造成(\d+)点伤害。','opponent_gx'),

    (r'如果自己的备战宝可梦身上放置有伤害指示物的话，则追加造成(\d+)点伤害。','bench_damaged'),
    (r'如果这只宝可梦身上放置有伤害指示物的话，则追加造成(\d+)点伤害。','self_damaged'),
    (r'如果场上有竞技场的话，则追加造成(\d+)点伤害。','stadium'),
    (r'如果这只宝可梦身上放有「宝可梦道具」的话，则追加造成(\d+)点伤害。','tool'),
    (r'如果对手的战斗宝可梦是【基础】宝可梦的话，则追加造成(\d+)点伤害。','defender_basic'),
    (r'如果对手的战斗宝可梦是「宝可梦GX・EX」的话，则追加造成(\d+)点伤害。','defender_gx'),
    (r'如果对手的战斗宝可梦为【([^】]+)】宝可梦的话，(?:则)?追加造成(\d+)点伤害。','defender_type'),
    (r'如果对手的战斗宝可梦处于【([^】]+)】状态的话，则追加造成(\d+)点伤害。','defender_status_named'),
    (r'如果这只宝可梦身上没有放置伤害指示物的话，则追加造成(\d+)点伤害。','self_undamaged'),
    (r'如果这只宝可梦身上放置有(\d+)个以上（包含\d+个）伤害指示物的话，则追加造成(\d+)点伤害。','self_counter_threshold'),
    (r'如果对手战斗宝可梦的剩余HP，比这只宝可梦的剩余HP少的话，则追加造成(\d+)点伤害。','defender_lower_hp'),
    (r'如果对手的剩余奖赏卡张数为(\d+)张的话，则追加造成(\d+)点伤害。','opponent_prizes_equal'),
    (r'如果自己的剩余奖赏卡张数为(\d+)张的话，则追加造成(\d+)点伤害。','own_prizes_equal'),
    (r'如果自己没有手牌的话，追加造成(\d+)点伤害。','own_hand_empty'),
    (r'如果是后攻玩家的最初回合的话，则追加造成(\d+)点伤害。','second_player_first_turn'),
    (r'如果自己的手牌张数比对手多的话，追加造成(\d+)点伤害。','own_hand_larger'),
    (r'在这个回合，如果从手牌使出了(?:支援者|「([^」]+)」)的话，则追加造成(\d+)点伤害。','supporter_played'),
    (r'在这个回合，如果这只宝可梦从「([^」]+)」进化而来的话，则追加造成(\d+)点伤害。','evolved_this_turn'),
    (r'如果对手场上有【([^】]+)】宝可梦的话，则追加造成(\d+)点伤害。','opponent_field_has_type'),
]


def _compiled_attack_recipe(move):
    result = _single_attack_recipe(move)
    if result is not None:
        return result
    text = attack_text(move)
    parts = re.findall(r'[^。]+。', text)
    if len(parts)<2 or ''.join(parts)!=text:
        return None
    combined = None
    formula = False
    for clause in parts:
        one = _single_attack_recipe(dict(move, text=clause.removeprefix('然后，')))
        if one is None:
            return None
        if combined is None:
            combined = dict(damage=one['damage'], effects=[])
        combined.update({key:value for key,value in one.items() if key not in ('damage','effects')})
        if one['damage']['kind']!='fixed':
            if formula: return None
            combined['damage']=one['damage']
            formula=True
        combined['effects'].extend(one['effects'])
    return combined


def attack_recipe(move):
    recipe=_compiled_attack_recipe(move)
    if recipe is None:
        return None
    damage=recipe['damage']
    printed_damage = unicodedata.normalize("NFKC", move["damage"])
    if re.search(r"[+×−-]", printed_damage) and damage["kind"] == "fixed":
        # Some modifiers are applied during attack resolution rather than by the raw damage formula.
        modifiers = {"CoinOutcomes", "ACostPower", "AUtility"}
        if not any((r.get("class") or r["script"].rsplit("/", 1)[-1].removesuffix(".gd")) in modifiers
                   for r in recipe["effects"]):
            return None
    groups=[]
    if damage['kind'] in ('coin','coin_table'):
        groups.append(dict(kind='fixed',count=3 if damage['kind']=='coin_table' else damage['count']))
    elif damage['kind']=='coin_until_tails': groups.append(dict(kind='until_tails'))
    elif damage['kind']=='coin_energy': groups.append(dict(kind='energy',type=damage['type']))
    for effect_recipe in recipe['effects']:
        name=effect_recipe.get('class') or effect_recipe['script'].rsplit('/',1)[-1].removesuffix('.gd')
        args=effect_recipe.get('args',[])
        if (name in ('CoinOutcomes','AttackCoinFlipOrFail','AttackCoinFlipDiscardOpponentActiveEnergy')
            or name=='EffectApplyStatus' and len(args)>1 and args[1]
            or name=='Protection' and args and args[0]
            or name=='AUtility' and args and args[0]=='coin_draw'
            or name in ('AHeal','AFieldMotion') and len(args)>4 and args[4]):
            groups.append(dict(kind='fixed',count=1))
    recipe['coin_plan']=groups
    return recipe

