//! Replays existing Godot saves when every card and action has a native equivalent.

use super::lifecycle::{SeededOpening, Start};
use super::*;

#[derive(Deserialize)]
pub(super) struct LegacySave {
    seed: i64,
    deck: BTreeMap<String, usize>,
    opponent: BTreeMap<String, usize>,
    actions: Vec<LegacyAction>,
}

impl LegacySave {
    pub(super) fn action_count(&self) -> usize {
        self.actions.len()
    }
}

#[derive(Clone, Deserialize, Serialize)]
pub(super) struct LegacyAction(
    String,
    usize,
    usize,
    usize,
    #[serde(default)] Vec<serde_json::Value>,
);

impl Battle {
    pub(super) fn restore_legacy(rules: Rules, save: LegacySave) -> Result<Self, String> {
        let decks = [
            legacy_deck(&rules, &save.deck)?,
            legacy_deck(&rules, &save.opponent)?,
        ];
        let opening = SeededOpening {
            seed: save.seed,
            decks,
        };
        let mut battle = Self::start(Arc::new(rules), Start::Seeded(opening), 2)?;
        for (index, step) in save.actions.into_iter().enumerate() {
            battle
                .apply_legacy(index, step)
                .map_err(|error| format!("legacy action {index}: {error}"))?;
        }
        Ok(battle)
    }

    pub(super) fn apply_legacy(
        &mut self,
        ordinal: usize,
        LegacyAction(kind, side, index, slot, choices): LegacyAction,
    ) -> Result<(), String> {
        if side >= self.players.len() { return Err("invalid legacy player index".into()); }
        if matches!(kind.as_str(), "lead" | "reserve" | "bench" | "evolve" | "attach" | "trainer" | "declare_trainer" | "declare_tool" | "declare_play_stadium") {
            // The journal selects a physical hand position, even for identical UIDs.
            self.players[side].preferred_hand = Some(index);
        }
        if matches!(self.phase, Phase::TransferSelect | Phase::TransferTarget) && index == ordinal && kind == "effect_choice" {
            return self.legacy_transfer_choices(side, &choices);
        }
        if matches!(self.phase, Phase::MagicCounterRemove | Phase::MagicCounterPlace) && index == ordinal && kind == "effect_choice" {
            return self.legacy_magic_counters(side, &choices);
        }
        if matches!(self.phase, Phase::EnergyBombSelect | Phase::EnergyBombTarget) && index == ordinal && kind == "effect_choice" {
            return self.legacy_energy_bomb(side, &choices);
        }
        if self.phase == Phase::DamageTargets && index == ordinal && kind == "effect_choice"
            && choices.iter().any(serde_json::Value::is_array)
        {
            return self.legacy_distributed_damage(side, &choices);
        }
        if self.phase == Phase::CounterPlacement && index == ordinal && kind == "effect_choice" {
            return self.legacy_counter_choices(side, &choices);
        }
        if self.phase == Phase::ZoneTarget && index == ordinal && kind == "effect_choice" {
            return self.legacy_zone_targets(side, &choices);
        }
        if self.phase == Phase::LegacyTarget
            && index == ordinal
            && kind == "effect_choice"
            && choices.iter().any(serde_json::Value::is_array)
        {
            let [choice] = choices.as_slice() else {
                return Err("legacy Energy Switch needs one assignment".into());
            };
            let [source_index, target_index]: [usize; 2] =
                serde_json::from_value(choice.clone())
                    .map_err(|_| "invalid legacy Energy Switch assignment")?;
            let actions = self
                .legacy_target
                .as_ref()
                .ok_or("legacy target is absent")?;
            let mut sources = Vec::new();
            for action in actions {
                if let Action::MoveEnergy { source, index, .. } = action {
                    if !sources.contains(&(*source, *index)) {
                        sources.push((*source, *index));
                    }
                }
            }
            let &(source, index) = sources
                .get(source_index)
                .ok_or("invalid Energy Switch source")?;
            let target = if target_index == 0 {
                Slot::Active
            } else {
                Slot::Bench {
                    index: target_index - 1,
                }
            };
            let action = actions
                .iter()
                .find(|action| {
                    matches!(action,
                Action::MoveEnergy { source: from, index: energy, target: to, .. }
                    if (*from, *energy, *to) == (source, index, target))
                })
                .cloned()
                .ok_or("invalid Energy Switch target")?;
            return self.advance(side, action).map(|_| ());
        }
        if index == ordinal && kind == "effect_choice" && matches!(self.phase, Phase::KnockoutEnergy | Phase::KnockoutEnergyTarget) {
            let choices = choices.into_iter().map(|value| serde_json::from_value(value).map_err(|_| "invalid knockout Energy choice")).collect::<Result<Vec<usize>, _>>()?;
            return self.legacy_knockout_energy(side, &choices);
        }
        if index == ordinal && kind == "effect_choice" && self.phase == Phase::SpellCounters {
            let mut actions = Vec::new();
            self.spell_counter_actions(&mut actions);
            let mut allocated = Vec::new();
            for choice in choices {
                let [target, count]: [usize; 2] = serde_json::from_value(choice)
                    .map_err(|_| "invalid Spell Tag counter allocation")?;
                if !(1..=4).contains(&count) {
                    return Err("invalid Spell Tag counter count".into());
                }
                let action = actions.get(target).ok_or("invalid Spell Tag target")?;
                allocated.extend(std::iter::repeat_n(action.clone(), count));
            }
            if allocated.len() != 4 {
                return Err("Spell Tag requires four counters".into());
            }
            for action in allocated {
                self.advance(side, action)?;
            }
            return Ok(());
        }
        let choices = choices
            .into_iter()
            .map(|choice| {
                serde_json::from_value::<usize>(choice)
                    .map_err(|_| "legacy choice needs a nonnegative integer".to_owned())
            })
            .collect::<Result<Vec<_>, _>>()?;
        let player = self.players.get(side).ok_or("invalid legacy player")?;
        let target = slot
            .checked_sub(1)
            .map_or(Slot::Active, |index| Slot::Bench { index });
        let bench = || {
            slot.checked_sub(1)
                .ok_or("legacy command needs a bench target")
        };
        let card = || {
            player
                .hand
                .get(index)
                .cloned()
                .ok_or("legacy hand index is empty")
        };
        if self.phase == Phase::Setup {
            match kind.as_str() {
                "lead" if player.active.is_none() => {
                    return self.place_legacy(side, card()?, Slot::Active);
                }
                "reserve" if player.bench.len() < self.bench_limit(side) => {
                    return self.place_legacy(
                        side,
                        card()?,
                        Slot::Bench {
                            index: player.bench.len(),
                        },
                    );
                }
                "ready" if self.players.iter().all(|player| player.active.is_some()) => {
                    self.acting = 1;
                    return self.advance(1, Action::Ready).map(|_| ());
                }
                _ => {}
            }
        }

        if self.phase == Phase::SearchDeck && index == ordinal {
            match kind.as_str() {
                "effect_choice" if choices.len() <= 1 => {
                    let index = choices
                        .first()
                        .map(|choice| {
                            self.search_choices()
                                .get(*choice)
                                .map(|choice| choice.index)
                                .ok_or("invalid legacy search choice")
                        })
                        .transpose()?;
                    return self
                        .advance(side, Action::SearchBasic { index })
                        .map(|_| ());
                }
                _ => {}
            }
        }
        if self.phase == Phase::RecoverDiscard && index == ordinal {
            match kind.as_str() {
                "cancel_effect" => return self.advance(side, Action::CancelRecovery).map(|_| ()),
                "effect_choice" => {
                    let candidates = self.recovery_candidates()?;
                    let indices = choices
                        .iter()
                        .map(|&choice| {
                            candidates
                                .get(choice)
                                .copied()
                                .ok_or("invalid legacy recovery choice")
                        })
                        .collect::<Result<Vec<_>, _>>()?;
                    return self
                        .advance(side, Action::SelectDiscard { indices })
                        .map(|_| ());
                }
                _ => {}
            }
        }
        if self.phase == Phase::EnergyEvolutionChoice && index == ordinal && kind == "effect_choice"
        {
            let [choice] = choices.as_slice() else {
                return Err("legacy Energy Evolution needs one yes/no choice".into());
            };
            if *choice > 1 {
                return Err("invalid legacy Energy Evolution choice".into());
            }
            return self
                .advance(
                    side,
                    Action::ChooseEnergyEvolution {
                        use_ability: *choice == 0,
                    },
                )
                .map(|_| ());
        }
        if self.phase == Phase::BenchAbilityChoice && index == ordinal && kind == "effect_choice" {
            let [choice] = choices.as_slice() else {
                return Err("legacy bench ability needs one yes/no choice".into());
            };
            if *choice > 1 {
                return Err("invalid legacy bench ability choice".into());
            }
            return self
                .advance(
                    side,
                    Action::ChooseBenchAbility {
                        use_ability: *choice == 0,
                    },
                )
                .map(|_| ());
        }
        if index == ordinal && kind == "effect_choice" {
            if self.phase == Phase::CopySupporterChoice {
                let index = match choices.as_slice() { [] => None, [index] => Some(*index), _ => return Err("invalid copied Supporter choice".into()) };
                let index = index.map(|choice| self.copy_supporter_candidate(choice)).transpose()?;
                return self.advance(side, Action::ChooseCopiedSupporter { index }).map(|_| ());
            }
            if self.phase == Phase::CopySupporterHealTarget {
                let [choice] = choices.as_slice() else { return Err("copied Supporter needs one healing target".into()); };
                let target = *self.copy_supporter_heal_targets().get(*choice).ok_or("invalid copied healing target")?;
                return self.advance(side, Action::ChooseCopiedSupporterHeal { target }).map(|_| ());
            }
            if self.phase == Phase::CopyAttackChoice {
                let [index] = choices.as_slice() else { return Err("copied attack choice requires one option".into()); };
                return self.advance(side, Action::ChooseCopiedAttack { index: *index }).map(|_| ());
            }
            if self.phase == Phase::HarmonyChoice {
                let action = self.legacy_harmony(&choices)?;
                return self.advance(side, action).map(|_| ());
            }
            if self.phase == Phase::VictoryChoice {
                let reroll = match choices.as_slice() { [0] => false, [1] => true, _ => return Err("invalid Victory Star choice".into()) };
                return self.advance(side, Action::ChooseVictoryStar { reroll }).map(|_| ());
            }
            if self.phase == Phase::JirachiPrize {
                let use_ability = match choices.as_slice() { [0] => true, [1] => false, _ => return Err("invalid Jirachi prize choice".into()) };
                return self.advance(side, Action::ChooseJirachiPrize { use_ability }).map(|_| ());
            }
            if self.phase == Phase::ToolLimitCleanup {
                let [index] = choices.as_slice() else { return Err("tool limit requires one retained Tool".into()); };
                return self.advance(side, Action::KeepTool { index: *index }).map(|_| ());
            }
            if self.phase == Phase::LifeVesselTarget {
                let [index] = choices.as_slice() else { return Err("Life Vessel requires one target".into()); };
                let source = self.pending_life_vessel.ok_or("Life Vessel is absent")?;
                let target = *self.life_vessel_targets(source).get(*index).ok_or("invalid Life Vessel target")?;
                return self.advance(side, Action::ChooseLifeVessel { target }).map(|_| ());
            }
            if self.phase == Phase::VictoryResult {
                if !choices.is_empty() { return Err("Victory Star confirmation must be empty".into()); }
                return self.advance(side, Action::ConfirmVictoryStar).map(|_| ());
            }
            if self.phase == Phase::TrumbeakTop {
                let banish = match choices.as_slice() { [] => false, [0] => true, _ => return Err("invalid Trumbeak choice".into()) };
                return self.advance(side, Action::ChooseTrumbeakTop { banish }).map(|_| ());
            }
            if matches!(self.phase, Phase::MotionTargets | Phase::MotionReplacement) { return self.legacy_motion_choices(side, &choices); }
            if matches!(self.phase, Phase::ArrangeSide | Phase::ArrangePeek | Phase::ArrangeMode | Phase::ArrangeOrder | Phase::ArrangeTop) { return self.legacy_arrange(side, &choices); }
            if matches!(
                self.phase,
                Phase::TrainerAttachments | Phase::TrainerAttachmentCost
            ) {
                return self.legacy_attachment_choices(side, &choices);
            }
            if self.phase == Phase::LegacyTarget {
                let [choice] = choices.as_slice() else {
                    return Err("legacy target needs one choice".into());
                };
                let action = self
                    .legacy_target
                    .as_ref()
                    .and_then(|actions| actions.get(*choice))
                    .cloned()
                    .ok_or("invalid legacy target choice")?;
                return self.advance(side, action).map(|_| ());
            }
            if self.phase == Phase::DamageTargets { return self.legacy_damage_targets(side, &choices); }
            if matches!(self.phase, Phase::CounterMoveSource | Phase::CounterMoveTarget) {
                let action = self.legacy_counter_move(&choices)?;
                return self.advance(side, action).map(|_| ());
            }
            if matches!(self.phase, Phase::NanuTarget | Phase::NanuReplacement) {
                let action = self.legacy_nanu(&choices)?;
                return self.advance(side, action).map(|_| ());
            }
            if matches!(self.phase, Phase::DualEnergyOwn | Phase::DualEnergyOpponent) {
                if choices.is_empty() && self.phase == Phase::DualEnergyOwn {
                    return self.advance(side, Action::DeclineDualEnergy).map(|_| ());
                }
                let [index] = choices.as_slice() else { return Err("dual Energy discard needs one card".into()); };
                return self.advance(side, Action::ChooseDualEnergy { index: *index }).map(|_| ());
            }
            if self.phase == Phase::OptionalStadium {
                let discard = match choices.as_slice() { [] => false, [0] => true, _ => return Err("invalid optional Stadium choice".into()) };
                return self.advance(side, Action::ChooseOptionalStadium { discard }).map(|_| ());
            }
            if matches!(self.phase, Phase::PrizePeekChoice | Phase::PrizePeekConfirm) {
                let action = self.legacy_prize_peek(&choices)?;
                return self.advance(side, action).map(|_| ());
            }
            if self.phase == Phase::AttackPrize {
                let action = self.legacy_attack_prize(&choices)?;
                return self.advance(side, action).map(|_| ());
            }
            if self.phase == Phase::GladionPrize {
                let action = self.legacy_gladion(&choices)?;
                return self.advance(side, action).map(|_| ());
            }
            if self.phase == Phase::CyrusBench {
                return self.advance(side, Action::KeepCyrusBench { indices: choices }).map(|_| ());
            }
            if self.phase == Phase::CullingBench {
                return self.advance(side, Action::KeepCullingBench { indices: choices }).map(|_| ());
            }
            if matches!(self.phase, Phase::HealingTarget | Phase::HealingCondition) {
                let action = self.legacy_healing(&choices)?;
                return self.advance(side, action).map(|_| ());
            }
            if matches!(
                self.phase,
                Phase::ZoneCost | Phase::ZoneSelect | Phase::ZoneOrder
            ) {
                return self.legacy_zone_choice(side, &choices);
            }
            if matches!(self.phase, Phase::BrushEnergy | Phase::BrushReplacement) {
                let action = self.legacy_brush_choice(&choices)?;
                return self.advance(side, action).map(|_| ());
            }
            if matches!(self.phase, Phase::AttackHand | Phase::AttackHandReveal | Phase::AttackHandShuffle) {
                return self.legacy_attack_hand(side, &choices);
            }
            if self.phase == Phase::AttackCost {
                return self.legacy_attack_cost(side, &choices);
            }
            if self.phase == Phase::BeastPrize {
                let action = self.legacy_beast_prize(&choices)?;
                return self.advance(side, action).map(|_| ());
            }
            let single = || {
                let [choice] = choices.as_slice() else {
                    return Err("legacy interaction needs one choice");
                };
                Ok(*choice)
            };
            let action = match self.phase {
                Phase::BenchLimitCleanup => Action::DiscardBenchForLimit { bench: single()? },
                Phase::RevivalEnergy => {
                    let mut actions = Vec::new(); self.revival_actions(&mut actions);
                    actions.into_iter().filter(|action| matches!(action, Action::ChooseRevivalEnergy { .. }))
                        .nth(single()?).ok_or("invalid legacy Revival energy")?
                }
                Phase::ShadySource | Phase::ShadyTarget => {
                    let mut actions = Vec::new(); self.shady_actions(&mut actions);
                    actions.into_iter().filter(|action| matches!(action, Action::ChooseShadySource { .. } | Action::ChooseShadyTarget { .. }))
                        .nth(single()?).ok_or("invalid legacy Shady choice")?
                }
                Phase::DefenderAttackLock => Action::ChooseDefenderAttackLock { index: single()? },
                Phase::AttackDrawToHand => {
                    let choice = single()?;
                    if choice > 1 { return Err("invalid legacy draw choice".into()); }
                    Action::ChooseAttackDraw { draw: choice == 1 }
                }
                Phase::AttackCostTarget => {
                    let mut actions = Vec::new(); self.attack_cost_actions(&mut actions);
                    actions.get(single()?).cloned().ok_or("invalid legacy attack damage target")?
                }
                Phase::AttackPayment => self.legacy_attack_payment(&choices)?,
                Phase::AttackHealBench => Action::HealAttackBench { indices: choices.clone() },
                Phase::WarpEnergyChoice => Action::ChooseWarpBench { bench: single()? },
                Phase::AttackTarget => {
                    let mut actions = Vec::new(); self.attack_target_actions(&mut actions);
                    actions.into_iter().filter(|action| matches!(action, Action::ChooseAttackTarget { .. })).nth(single()?).ok_or("invalid legacy attack target")?
                }
                Phase::AttackSwitch if choices.len() <= 1 => Action::ChooseAttackSwitch { bench: choices.first().copied() },
                Phase::AbilityMillPeek if choices.is_empty() => Action::ConfirmAbilityMill,
                Phase::AbilityMillEnergy => Action::ChooseAbilityMillEnergy { index: single()? },
                Phase::AbilityMillTarget => {
                    let mut actions = Vec::new();
                    self.mill_ability_actions(&mut actions);
                    actions.get(single()?).cloned().ok_or("invalid mill ability target")?
                }
                Phase::PairMode | Phase::PairPartner | Phase::PairTarget | Phase::PairCondition => {
                    self.legacy_pair_choice(single()?)?
                }
                Phase::TrainerTv => {
                    let mut actions = Vec::new();
                    self.tv_actions(&mut actions)?;
                    actions
                        .get(single()?)
                        .cloned()
                        .ok_or("invalid TV Reporter discard")?
                }
                Phase::TrainerMode => Action::ChooseTrainerMode {
                    mode: u8::try_from(single()?).map_err(|_| "invalid trainer mode")?,
                },
                Phase::TrainerPeek if choices.len() <= 1 => Action::ConfirmTrainerPeek,
                Phase::TrainerSwitch => Action::ChooseTrainerBench { bench: single()? },
                Phase::TrainerFieldSwitch => Action::ChooseSwitchBench { bench: single()? },
                Phase::TrainerOpponentHand => Action::ChooseOpponentHand { index: single()? },
                _ => return Err(format!("unsupported legacy choice during {:?}", self.phase)),
            };
            return self.advance(side, action).map(|_| ());
        }
        if index == ordinal && kind == "cancel_effect" {
            let action = match self.phase {
                Phase::LifeVesselTarget => Action::CancelLifeVessel,
                Phase::MotionTargets | Phase::MotionReplacement => Action::CancelMotion,
                Phase::ArrangeSide => Action::CancelArrange,
                Phase::TransferSelect => Action::CancelTransfer,
                Phase::CounterMoveSource => Action::CancelCounterMove,
                Phase::CounterPlacement => Action::CancelCounters,
                Phase::CopySupporterChoice | Phase::CopySupporterHealTarget | Phase::CopyAttackChoice | Phase::DamageTargets | Phase::AttackTarget | Phase::AttackSwitch | Phase::AttackCost | Phase::AttackPayment | Phase::AttackHealBench | Phase::DualEnergyOwn | Phase::DualEnergyOpponent | Phase::OptionalStadium | Phase::AttackDrawToHand => Action::CancelAttack,
                Phase::ShadySource => Action::CancelShady,
                Phase::RevivalEnergy => Action::CancelRevival,
                Phase::EnergyBombSelect => Action::CancelBomb,
                Phase::CullingBench => Action::CancelCulling,
                Phase::HealingTarget => Action::CancelHealing,
                Phase::ZoneCost | Phase::ZoneSelect | Phase::ZoneTarget => Action::CancelZone,
                _ => Action::CancelTrainer,
            };
            return self.advance(side, action).map(|_| ());
        }
        let action = match kind.as_str() {
            "declare_hand_ability" => Action::UseHandAbility { index },
            "declare_discard_ability" => Action::UseDiscardAbility { index },
            "first" if index <= 1 => Action::ChooseFirst {
                wants_first: index == 1,
            },
            "declare_stadium" => Action::UseStadium,
            "bonus" => Action::MulliganDraw { count: index },
            "bench" => Action::Bench { uid: card()? },
            "attach" => Action::Attach {
                uid: card()?,
                target,
            },
            "evolve" => Action::Evolve {
                uid: card()?,
                target,
            },
            "declare_ability" => Action::ActivateAbility {
                source: target,
                index,
            },
            "declare_granted_attack" => {
                let available = self.legal_actions()?.into_iter().find_map(|action| match action {
                    Action::GrantedAttack { index: offered, target } if offered == index => Some(target),
                    _ => None,
                }).ok_or("legacy granted attack is unavailable")?;
                let internal = self.select_granted_attack(index, available)?;
                let attack = self.resolved_attack(&self.rules, internal)?;
                if attack.spread.is_some_and(|spread| spread.chosen() && !spread.needs_selection())
                    || matches!(attack.target, TargetScope::OpponentAny)
                {
                    return self.declare_attack_target(internal);
                }
                self.current_granted_attack = None;
                Action::GrantedAttack { index, target: Slot::Active }
            }
            "attack" | "declare_attack" => {
                let attack = player
                    .active
                    .as_ref()
                    .and_then(|pokemon| self.rules.pokemon.get(&pokemon.uid))
                    .and_then(|pokemon| pokemon.attacks.get(index))
                    .ok_or("legacy attack is absent")?;
                if attack.spread.is_some_and(|spread| spread.chosen() && !spread.needs_selection())
                    || matches!(attack.target, TargetScope::OpponentAny)
                {
                    if kind == "declare_attack" && (!matches!(attack.spread.as_ref().map(|spread| spread.scope), Some(attack_effects::SpreadScope::OpponentBench)) || !self.players[1 - side].bench.is_empty()) {
                        return self.declare_attack_target(index);
                    }
                    return self.advance(side, Action::Attack { index, target }).map(|_| ());
                }
                Action::Attack {
                    index,
                    target: Slot::Active,
                }
            }
            "prize" => Action::TakePrize { slot: index },
            "promote" => Action::Promote { bench: bench()? },
            "end" => Action::End,
            "retreat" => Action::Retreat {
                bench: bench()?,
                energy: choices,
            },
            "trainer" | "declare_trainer" => {
                let uid = card()?;
                if kind == "declare_trainer"
                    && (self.rules.switch_items.contains(&uid)
                        || self.rules.rare_candy_items.contains(&uid)
                        || matches!(
                            self.rules.trainers.get(&uid),
                            Some(
                                Trainer::Heal { .. } | Trainer::EnergySwitch | Trainer::MultiSwitch
                            )
                        ))
                {
                    return self.defer_legacy_target(side, &uid);
                }
                match self.rules.trainers.get(&uid) {
                    Some(Trainer::SearchBasicToBench)
                        if kind == "trainer" && choices.len() <= 1 =>
                    {
                        self.advance(side, Action::PlayTrainer { uid, target: None })?;
                        return self
                            .advance(
                                side,
                                Action::SearchBasic {
                                    index: choices.first().copied(),
                                },
                            )
                            .map(|_| ());
                    }
                    Some(Trainer::RecoverDiscard { .. }) if kind == "trainer" => {
                        return Err("legacy discard recovery needs an explicit choice".into());
                    }
                    Some(Trainer::Heal { .. }) if kind == "trainer" => Action::PlayTrainer {
                        uid,
                        target: Some(target),
                    },
                    Some(Trainer::Heal { .. }) => {
                        return Err("pending healing interaction requires migration".into());
                    }
                    Some(_) => Action::PlayTrainer { uid, target: None },
                    None if self.rules.draw_supporters.contains_key(&uid) => {
                        Action::DrawSupporter { uid }
                    }
                    None if self.rules.zone_trainers.contains_key(&uid) => {
                        Action::PlayTrainer { uid, target: None }
                    }
                    None if kind == "trainer" && self.rules.switch_items.contains(&uid) => {
                        Action::Switch {
                            item: uid,
                            bench: bench()?,
                        }
                    }
                    None => return Err(format!("unsupported legacy trainer {uid}")),
                }
            }
            "declare_play_stadium" => Action::PlayStadium { uid: card()? },
            "declare_tool" => return self.defer_legacy_target(side, &card()?),
            _ => return Err(format!("unsupported legacy command {kind}")),
        };
        self.advance(side, action).map(|_| ())
    }

    fn place_legacy(&mut self, side: usize, uid: String, target: Slot) -> Result<(), String> {
        let acting = std::mem::replace(&mut self.acting, side);
        let result = self.place_basic(uid, target, &mut Vec::new());
        self.acting = acting;
        result
    }

    fn defer_legacy_target(&mut self, side: usize, uid: &str) -> Result<(), String> {
        // Godot saves the declaration before the target; commit the native action only on selection.
        if self.actor() != Some(side) {
            return Err("legacy declaration belongs to a different player".into());
        }
        let mut actions: Vec<_> = self
            .legal_actions()?
            .into_iter()
            .filter(|action| match action {
                Action::AttachTool { uid: card, .. }
                | Action::PlayTrainer { uid: card, .. }
                | Action::Switch { item: card, .. }
                | Action::RareCandy { item: card, .. }
                | Action::MoveEnergy { item: card, .. } => card == uid,
                _ => false,
            })
            .collect();
        if self.rules.rare_candy_items.iter().any(|item| item == uid) {
            // The Godot choice list includes each physical evolution card, including duplicate UIDs.
            actions = self.players[self.acting].hand.iter().flat_map(|card| actions.iter()
                .filter(move |action| matches!(action, Action::RareCandy { evolution, .. } if evolution == card))
                .cloned()).collect();
        }
        if actions.is_empty() {
            return Err("legacy card has no legal targets".into());
        }
        self.legacy_target = Some(actions);
        self.phase = Phase::LegacyTarget;
        Ok(())
    }
}

pub(super) fn legacy_deck(
    rules: &Rules,
    counts: &BTreeMap<String, usize>,
) -> Result<VecDeque<String>, String> {
    for (uid, &count) in counts {
        if !rules.supports(uid) || !rules.catalog_order.contains(uid) || !(1..=60).contains(&count)
        {
            return Err(format!("unsupported legacy deck entry {uid}"));
        }
    }
    let mut deck = VecDeque::new();
    for uid in &rules.catalog_order {
        if let Some(&count) = counts.get(uid) {
            deck.extend(std::iter::repeat_n(uid.clone(), count));
        }
    }
    Ok(deck)
}
