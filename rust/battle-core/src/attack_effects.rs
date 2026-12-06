//! Shared target damage and temporary attack effects.

#[derive(Clone, Copy, Debug, serde::Deserialize)]
#[serde(rename_all = "snake_case")]
pub(super) enum KnockoutCondition { FourCounters, Basic, UltraBeast }

use super::*;

#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(rename_all = "snake_case")]
pub(super) enum SpreadScope {
    OwnBench,
    OpponentAny,
    OpponentBench,
    OpponentFieldAll,
    OpponentBenchAll,
    OwnBenchAll,
    BothFieldAll,
}

#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(deny_unknown_fields)]
pub(super) struct Spread {
    #[serde(default = "one_target")]
    pub(super) count: usize,
    #[serde(default)]
    pub(super) after_payment: bool,
    pub(super) scope: SpreadScope,
    amount: u16,
    #[serde(default)]
    ignore_affinity: bool,
    #[serde(default)]
    ignore_effects: bool,
    #[serde(default)]
    pub(super) target_with_energy: bool,
    #[serde(default)]
    pub(super) target_gx: bool,
    #[serde(default)]
    pub(super) allow_repeat: bool,
    #[serde(default)]
    pub(super) target_damaged: bool,
    #[serde(default)]
    energy_formula: Option<EnergyFormula>,
}

#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(deny_unknown_fields)]
struct EnergyFormula { base: u16, per_unit: u16, element: Option<Element>, maximum: Option<u16> }

#[derive(Clone, Copy, Debug)]
pub(super) struct Hit {
    pub(super) side: usize,
    pub(super) target: Slot,
    pub(super) damage: u16,
}

#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(deny_unknown_fields)]
pub(super) struct Guard {
    pub(super) turn: u64,
    pub(super) reduction: u16,
    pub(super) prevent_damage: bool,
    pub(super) prevent_effects: bool,
    pub(super) basic_only: bool,
    #[serde(default)]
    pub(super) attacker_filter: Option<AttackerFilter>,
}

#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(rename_all = "snake_case")]
pub(super) enum AttackerFilter { Gx, Dragon, Ability }

#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(rename_all = "snake_case")]
pub(super) enum DamageCondition { DefenderDamaged, Stadium, Asleep, NotEvolvedThisTurn, FiveGrassBench }

impl Battle {
    pub(super) fn attack_damage_condition(&self, condition: Option<DamageCondition>, attacker: &Pokemon, target: Slot) -> bool {
        match condition {
            None => true,
            Some(DamageCondition::DefenderDamaged) => self.players[1 - self.acting].slot(target).is_some_and(|pokemon| pokemon.damage > 0),
            Some(DamageCondition::Stadium) => self.stadium.is_some(),
            Some(DamageCondition::Asleep) => attacker.conditions.has(Condition::Asleep),
            Some(DamageCondition::NotEvolvedThisTurn) => attacker.evolved_turn != self.turn,
            Some(DamageCondition::FiveGrassBench) => self.players[self.acting].bench.iter().filter(|pokemon| self.rules.element(pokemon) == Element::G).count() >= 5,
        }
    }
}

fn one_target() -> usize { 1 }

impl Spread {
    pub(super) fn needs_selection(self) -> bool { self.count > 1 || self.after_payment || matches!(self.scope, SpreadScope::OwnBench) }
    pub(super) fn chosen(self) -> bool {
        matches!(
            self.scope,
            SpreadScope::OpponentAny | SpreadScope::OpponentBench | SpreadScope::OwnBench
        )
    }
}

impl Battle {
    pub(super) fn plan_cost_damage(&self, attacker: &Pokemon, target: Slot, amount: u16) -> Vec<Hit> {
        self.plan_spread(attacker, Spread { count: 1, after_payment: false, scope: SpreadScope::OpponentAny,
            amount, ignore_affinity: true, ignore_effects: false, target_with_energy: false,
            target_gx: false, allow_repeat: false, target_damaged: false, energy_formula: None }, target)
    }

    pub(super) fn plan_gust_damage(&self, attacker: &Pokemon, amount: u16) -> Vec<Hit> {
        if amount == 0 { return Vec::new(); }
        self.plan_spread(attacker, Spread { count: 1, after_payment: false, scope: SpreadScope::OpponentAny,
            amount, ignore_affinity: false, ignore_effects: false, target_with_energy: false,
            target_gx: false, allow_repeat: false, target_damaged: false, energy_formula: None }, Slot::Active)
    }

    pub(super) fn attack_targets(&self, attack: &Attack) -> Vec<Slot> {
        if attack.spread.is_some_and(|spread| spread.needs_selection()) { return vec![Slot::Active]; }
        let enemy = &self.players[1 - self.acting];
        let bench = || (0..enemy.bench.len()).map(|index| Slot::Bench { index });
        match attack.spread.as_ref().map(|spread| spread.scope) {
            Some(SpreadScope::OpponentAny) => {
                std::iter::once(Slot::Active).chain(bench()).collect()
            }
            Some(SpreadScope::OpponentBench) if !enemy.bench.is_empty() => bench().collect(),
            Some(_) => vec![Slot::Active],
            None => match attack.target {
                TargetScope::Active => vec![Slot::Active],
                TargetScope::OpponentAny => std::iter::once(Slot::Active).chain(bench()).collect(),
            },
        }
    }

    pub(super) fn plan_spread(&self, attacker: &Pokemon, spread: Spread, chosen: Slot) -> Vec<Hit> {
        let own = self.acting;
        let enemy = 1 - own;
        let mut targets = Vec::new();
        let bench = |side: usize| {
            (0..self.players[side].bench.len()).map(move |index| (side, Slot::Bench { index }))
        };
        if spread.needs_selection() {
            let side = if matches!(spread.scope, SpreadScope::OwnBench) { own } else { enemy };
            if let Some(selected) = self.selected_damage_targets() {
                for &target in selected {
                    if !spread.allow_repeat || !targets.contains(&(side, target)) { targets.push((side, target)); }
                }
            }
        } else if spread.chosen() {
            if !matches!(spread.scope, SpreadScope::OpponentBench) || chosen != Slot::Active {
                targets.push((enemy, chosen));
            }
        } else {
            match spread.scope {
                SpreadScope::OpponentFieldAll | SpreadScope::BothFieldAll => {
                    if matches!(spread.scope, SpreadScope::BothFieldAll) {
                        for side in 0..2 {
                            targets.push((side, Slot::Active));
                            targets.extend(bench(side));
                        }
                    } else {
                        targets.push((enemy, Slot::Active));
                        targets.extend(bench(enemy));
                    }
                }
                SpreadScope::OpponentBenchAll => targets.extend(bench(enemy)),
                SpreadScope::OwnBenchAll => targets.extend(bench(own)),
                _ => unreachable!("choosing spreads were handled"),
            }
        }
        targets
            .into_iter()
            .filter_map(|(side, target)| {
                let defender = self.players[side].slot(target)?;
                if spread.target_gx && !matches!(self.rules.pokemon[&defender.uid].mechanic, Mechanic::GX | Mechanic::EX) {
                    return None;
                }
                if spread.target_damaged && defender.damage == 0 { return None; }
                if spread.target_with_energy && defender.energy.is_empty() {
                    return None;
                }
                let guard = self.attack_guard(defender, attacker);
                if !spread.ignore_effects
                    && (guard.prevent_damage
                        || self.passive_blocks_damage(attacker, defender, target, side)
                        || side != own && self.rules.tool_blocks_damage(attacker, defender))
                {
                    return None;
                }
                let modifiers =
                    self.attack_modifiers(attacker, defender, target, spread.ignore_effects, side);
                let mut raw = if let Some(formula) = spread.energy_formula {
                    let units = attacker.energy.iter().filter_map(|uid| self.energy_supply(uid, Some(attacker), own).ok())
                        .filter(|(element, _)| formula.element.is_none_or(|required| *element == required || *element == Element::Any))
                        .fold(0u16, |total, (_, units)| total.saturating_add(u16::from(units)));
                    formula.base.saturating_add(formula.per_unit.saturating_mul(units)).min(formula.maximum.unwrap_or(u16::MAX))
                } else if spread.allow_repeat {
                    let count = self.selected_damage_targets().map_or(0, |selected| selected.iter().filter(|&&slot| slot == target).count());
                    spread.amount.saturating_mul(count.min(u16::MAX as usize) as u16)
                } else { spread.amount };
                if target == Slot::Active && side != own {
                    raw = raw.saturating_add(modifiers.outgoing).saturating_sub(attacker.outgoing_reduction(self.turn));
                }
                if side != own { raw = raw.saturating_sub(modifiers.outgoing_reduction); }
                if target == Slot::Active && !spread.ignore_affinity
                    && !matches!(self.rules.passive(attacker), Some(passive::Passive::IgnoreAffinity)) {
                    let attack_type = self.rules.element(attacker);
                    let defense = &self.rules.pokemon[&defender.uid];
                    if !modifiers.remove_weakness && defense.weakness == Some(attack_type) {
                        raw = raw.saturating_mul(2);
                    }
                    if defense.resistance == Some(attack_type) {
                        raw = raw.saturating_sub(20);
                    }
                }
                let damage = raw.saturating_sub(modifiers.incoming).saturating_sub(
                    if spread.ignore_effects {
                        0
                    } else {
                        guard.reduction
                    },
                );
                (damage > 0).then_some(Hit {
                    side,
                    target,
                    damage,
                })
            })
            .collect()
    }

    pub(super) fn settle_hit(&mut self, hit: Hit, events: &mut Vec<Event>) {
        let defender = self.players[hit.side]
            .slot_mut(hit.target)
            .expect("spread target remains until knockout check");
        let previous_damage = defender.damage;
        defender.damage = defender.damage.saturating_add(hit.damage);
        self.rules.apply_attack_survival(defender, previous_damage, hit.damage, self.turn);
        defender.knocked_out_by_damage = hit.damage > 0 && defender.damage >= self.rules.hp(defender);
        events.push(Event::Damage {
            side: self.acting,
            pokemon: defender.uid.clone(),
            amount: hit.damage,
        });
        let defender = defender.clone();
        if hit.side != self.acting {
            let status_protected = self.status_protected(self.acting, Slot::Active);
            self.rules.react_to_attack_damage(&defender,
                self.players[self.acting].active.as_mut().expect("attacker in play"),
                hit.target == Slot::Active, hit.damage, self.acting, status_protected, self.turn, events);
        }
        if hit.target == Slot::Active && hit.side != self.acting
            && !self.status_protected(self.acting, Slot::Active)
            && self.rules.active_tools(&defender).any(|tool| matches!(tool, equipment::Tool::PoisonBarb))
        {
            self.players[self.acting]
                .active
                .as_mut()
                .expect("attacker in play")
                .conditions
                .apply(Condition::Poisoned);
        }
    }

    pub(super) fn attack_guard(&self, defender: &Pokemon, attacker: &Pokemon) -> Guard {
        let mut total = Guard {
            turn: self.turn,
            reduction: 0,
            prevent_damage: false,
            prevent_effects: false,
            basic_only: false,
            attacker_filter: None,
        };
        for effect in &defender.guards {
            if effect.turn != self.turn || effect.basic_only && !self.rules.is_field_basic(&attacker.uid)
            {
                continue;
            }
            let attacker_rule = &self.rules.pokemon[&attacker.uid];
            let matches_filter = match effect.attacker_filter {
                None => true,
                Some(AttackerFilter::Gx) => attacker_rule.mechanic == Mechanic::GX,
                Some(AttackerFilter::Dragon) => self.rules.element(attacker) == Element::N,
                Some(AttackerFilter::Ability) => attacker_rule.ability.is_some() || attacker_rule.passive.is_some(),
            };
            if !matches_filter { continue; }
            total.reduction = total.reduction.saturating_add(effect.reduction);
            total.prevent_damage |= effect.prevent_damage;
            total.prevent_effects |= effect.prevent_effects;
        }
        total
    }
}

#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(rename_all = "snake_case")]
pub(super) enum EnergyClass {
    Any,
    Basic,
    Special,
}

#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(deny_unknown_fields)]
pub(super) struct DiscardEnergy {
    pub(super) units: i8,
    pub(super) opponent: bool,
    pub(super) element: Option<Element>,
    pub(super) class: EnergyClass,
}

#[derive(Clone)]
pub(super) struct AttackPayment {
    index: usize,
    target: Slot,
    payments: Vec<Vec<usize>>,
    can_cancel: bool,
}

#[derive(Clone)]
pub(super) struct AttackHeal {
    index: usize,
    target: Slot,
    count: usize,
}

#[derive(Clone)]
pub(super) struct AttackSwitch {
    index: usize,
    target: Slot,
    optional: bool,
    pub(super) chosen: Option<usize>,
}

#[derive(Clone)]
pub(super) struct DefenderAttackLock {
    index: usize,
    target: Slot,
    selected: Option<usize>,
}

impl Battle {
    pub(super) fn declare_attack_target(&mut self, index: usize) -> Result<(), String> {
        let granted = self.current_granted_attack.as_ref().is_some_and(|selected| selected.internal_index == index)
            || self.current_copied_attack.as_ref().is_some_and(|selected| selected.index == index);
        if self.phase != Phase::Main || !granted && !self.legal_actions()?.iter().any(|action| matches!(action, Action::Attack { index: offered, .. } if *offered == index)) {
            return Err("declared attack is unavailable".into());
        }
        let mut events = Vec::new();
        if !self.resolve_confusion(index, &mut events) { return Ok(()); }
        self.pending_attack_target = Some(index);
        self.phase = Phase::AttackTarget;
        Ok(())
    }

    pub(super) fn attack_target_actions(&self, actions: &mut Vec<Action>) {
        let Some(index) = self.pending_attack_target else { return; };
        let Some(attacker) = self.players[self.acting].active.as_ref() else { return; };
        let Ok(attack) = self.resolved_attack(&self.rules, index) else { return; };
        actions.extend(self.attack_targets(attack).into_iter().map(|target| Action::ChooseAttackTarget { target }));
        if !attacker.attack_committed(index, self.turn) { actions.push(Action::CancelAttack); }
    }

    pub(super) fn advance_attack_target(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        let mut legal = Vec::new(); self.attack_target_actions(&mut legal);
        if !legal.contains(&action) { return Err("unavailable attack target".into()); }
        let index = self.pending_attack_target.take().ok_or("attack target is absent")?;
        self.phase = Phase::Main;
        if let Action::ChooseAttackTarget { target } = action { self.begin_attack(index, target, events)?; }
        Ok(())
    }

    pub(super) fn begin_attack(
        &mut self,
        index: usize,
        target: Slot,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let attacker = self.players[self.acting]
            .active
            .as_ref()
            .ok_or("no attacking Pokémon")?;
        let rules = Arc::clone(&self.rules);
        let attack = self.resolved_attack(&rules, index)?;
        let declared = self.declared_attack(&rules, index)?;
        if !self.attack_allowed(declared)
            || attacker.attack_locked(index, self.turn, &declared.name)
            || !self.attack_targets(attack).contains(&target)
        {
            return Err("attack is unavailable or target is illegal".into());
        }
        if !self.can_pay_attack(attacker, declared)? {
            return Err("attack energy cost is unpaid".into());
        }
        let motion = attack.effects.iter().find_map(|effect| match effect { AttackEffect::Motion { rule } => Some(*rule), _ => None });
        if motion.is_some() && (!self.ongoing || attack.effects.len() != 1 || attack.zone.is_some() || attack.spread.is_some() || attack.payment_bonus.is_some()) {
            return Err("combined attack field movement choices are unsupported".into());
        }
        let attachments = attack.effects.iter().find_map(|effect| match effect { AttackEffect::Attachments { rule } => Some(*rule), _ => None });
        if attachments.is_some() && (!self.ongoing || attack.effects.len() != 1 || attack.zone.is_some() || attack.spread.is_some() || attack.payment_bonus.is_some()) {
            return Err("combined attack attachment choices are unsupported".into());
        }
        let arrange = attack.effects.iter().find_map(|effect| match effect { AttackEffect::Arrange { rule } => Some(*rule), _ => None });
        if arrange.is_some() && (!self.ongoing || attack.effects.len() != 1 || attack.zone.is_some() || attack.spread.is_some() || attack.payment_bonus.is_some()) {
            return Err("combined attack deck arrangements are unsupported".into());
        }
        let transfer = attack.effects.iter().find_map(|effect| match effect { AttackEffect::Transfer { rule } => Some(*rule), _ => None });
        if transfer.is_some() && (!self.ongoing || attack.effects.len() != 1 || attack.zone.is_some() || attack.spread.is_some() || attack.payment_bonus.is_some()) {
            return Err("combined attack Energy transfers are unsupported".into());
        }
        let gust = attack.effects.iter().find_map(|effect| match effect { AttackEffect::Gust { opponent_chooses, can_cancel, both, .. } => Some((*opponent_chooses, *can_cancel, *both)), _ => None });
        if gust.is_some() && (!self.ongoing || attack.effects.len() != 1 || attack.zone.is_some() || attack.spread.is_some() || attack.payment_bonus.is_some()) {
            return Err("combined attack gust choices are unsupported".into());
        }
        let hand = attack.effects.iter().find_map(|effect| match effect { AttackEffect::Hand { rule } => Some(*rule), _ => None });
        if hand.is_some() && (!self.ongoing || attack.effects.len() != 1 || attack.zone.is_some() || attack.spread.is_some() || attack.payment_bonus.is_some()) {
            return Err("combined attack hand choices are unsupported".into());
        }
        let payment_bonus = attack.payment_bonus.clone();
        if payment_bonus.is_some() && (!self.ongoing || !attack.effects.is_empty() || attack.zone.is_some() || attack.spread.is_some()) {
            return Err("combined variable attack costs are unsupported".into());
        }
        let healing = attack.effects.iter().find_map(|effect| match effect { AttackEffect::Healing { rule } => Some(*rule), _ => None });
        let coin_discard = attack.effects.iter().any(|effect| matches!(effect, AttackEffect::CoinDiscardEnergy));
        let swap_counters = attack.effects.iter().any(|effect| matches!(effect, AttackEffect::SwapActiveCounters));
        let dual_discard = attack.effects.iter().any(|effect| matches!(effect, AttackEffect::DiscardBothActiveEnergy));
        let optional_dual = attack.effects.iter().any(|effect| matches!(effect, AttackEffect::OptionalDualEnergy));
        let optional_stadium = attack.effects.iter().any(|effect| matches!(effect, AttackEffect::OptionalDiscardStadium));
        let prize_peek = attack.effects.iter().any(|effect| matches!(effect, AttackEffect::PeekOpponentPrize));
        let attack_prize = attack.effects.iter().any(|effect| matches!(effect, AttackEffect::TakeOwnPrize));
        let choose_defender_attack_lock = attack.effects.iter().any(|effect| matches!(effect, AttackEffect::ChooseDefenderAttackLock));
        let magic_counters = attack.effects.iter().any(|effect| matches!(effect, AttackEffect::MagicCounters));
        let draw_to_hand = attack.effects.iter().find_map(|effect| match effect { AttackEffect::DrawToHand { count } => Some(*count), _ => None });
        let coin_energy_count = self.players[1 - self.acting].active.as_ref().map_or(0, |pokemon| pokemon.energy.len());
        let payment = attack.effects.iter().find_map(|effect| match effect {
            AttackEffect::DiscardEnergy { rule } if rule.units > 0 => Some(*rule),
            AttackEffect::SwapActiveCounters => Some(DiscardEnergy { units: 1, opponent: false, element: None, class: EnergyClass::Any }),
            _ => None,
        });
        let counters = attack.effects.iter().find_map(|effect| match effect {
            AttackEffect::Counters { rule } => Some(*rule),
            _ => None,
        });
        if counters.is_some() && (!self.ongoing || attack.effects.len() != 1 || attack.zone.is_some() || attack.spread.is_some()) {
            return Err("combined attack counter choices are unsupported".into());
        }
        let damage_targets = attack.spread.filter(|spread| spread.needs_selection());
        let zone = attack.zone.clone();
        let heal = attack.effects.iter().find_map(|effect| match effect {
            AttackEffect::HealBench { count } => Some(*count),
            _ => None,
        });
        let switch = attack.effects.iter().find_map(|effect| match effect {
            AttackEffect::SwitchSelf { optional } => Some(*optional),
            _ => None,
        });
        if switch.is_some() && (heal.is_some() || payment.is_some() || zone.is_some()) {
            return Err("combined attack switching choices are unsupported".into());
        }
        if heal.is_some() && (!self.ongoing || payment.is_some() || zone.is_some()) {
            return Err("unsupported combination of attack healing effects".into());
        }
        if zone.is_some()
            && (!self.ongoing || !attack.effects.is_empty() || attack.spread.is_some())
        {
            return Err("unsupported combination of attack zone effects".into());
        }
        let mut options = if let Some(rule) = payment {
            let owner = if rule.opponent {
                1 - self.acting
            } else {
                self.acting
            };
            let slot = self.players[owner]
                .active
                .as_ref()
                .ok_or("no Pokémon for attack payment")?;
            let cards = self.eligible_energy(slot, rule)?;
            if cards.is_empty() { Vec::new() } else {
                let available = cards.iter().map(|(_, _, units)| units).sum::<usize>();
                payments(cards, (rule.units as usize).min(available))
            }
        } else {
            Vec::new()
        };
        if !self.resolve_confusion(index, events) {
            return Ok(());
        }
        if self.copied_supporter.is_none() {
            if let Some(discard_source) = attack.effects.iter().find_map(|effect| match effect {
                AttackEffect::CopySupporter { discard_source } => Some(*discard_source),
                _ => None,
            }) {
                self.start_supporter_copy(index, target, discard_source);
                return Ok(());
            }
        }
        if self.current_copied_attack.is_none() {
            if let Some(previous) = attack.effects.iter().find_map(|effect| match effect {
                AttackEffect::CopyOpponentAttacks => Some(false),
                AttackEffect::CopyPreviousAttack => Some(true),
                _ => None,
            }) {
                if self.start_copy_attack(index, target, previous) { return Ok(()); }
            }
        }
        if !self.victory_committed && self.start_victory(index, target, events)? {
            return Ok(());
        }
        if dual_discard || optional_dual {
            return self.start_dual_energy(index, target, optional_dual, events);
        }
        if optional_stadium && self.stadium.is_some() {
            return self.start_optional_stadium(index, target);
        }
        if prize_peek && self.has_hidden_prize(1 - self.acting) {
            return self.start_prize_peek(index, target);
        }
        if attack_prize && self.players[self.acting].prizes.iter().any(Option::is_some) {
            return self.start_attack_prize(index, target);
        }
        if choose_defender_attack_lock && self.players[1 - self.acting].active.as_ref()
            .is_some_and(|defender| !self.rules.pokemon[&defender.uid].attacks.is_empty())
        {
            self.pending_defender_attack_lock = Some(DefenderAttackLock { index, target, selected: None });
            self.phase = Phase::DefenderAttackLock;
            return Ok(());
        }
        if draw_to_hand.is_some_and(|count| self.players[self.acting].hand.len() < count && !self.players[self.acting].deck.is_empty()) {
            return self.start_attack_draw(index, target);
        }
        if magic_counters && !self.pending_magic_counters.as_ref().is_some_and(|pending| pending.ready) {
            return self.start_magic_counters(index, target, events);
        }
        if let Some(spread) = damage_targets {
            if spread.after_payment && !options.is_empty() {
                self.attack_payment = Some(AttackPayment { index, target, payments: options, can_cancel: true });
                self.phase = Phase::AttackPayment;
                return Ok(());
            }
            if !self.pending_damage_targets.as_ref().is_some_and(|pending| pending.ready) {
                return self.start_damage_targets(index, target, spread, events);
            }
        }
        if coin_discard && conditions::flip(&mut self.random, self.acting, events) {
            options = (0..coin_energy_count).map(|index| vec![index]).collect();
        }
        if let Some(rule) = healing {
            self.start_healing(healing::Origin::Attack { index, target }, rule, events)
        } else if let Some(rule) = motion {
            self.start_attack_motion(index, target, rule, events)
        } else if let Some(rule) = attachments {
            self.start_attack_attachments(index, target, rule, events)
        } else if let Some(rule) = arrange {
            self.start_arrange_attack(index, target, rule, events)
        } else if let Some(rule) = transfer {
            self.start_attack_transfer(index, target, rule, events)
        } else if let Some((opponent_chooses, can_cancel, both)) = gust.filter(|(_, _, both)| !self.players[1 - self.acting].bench.is_empty() || *both && !self.players[self.acting].bench.is_empty()) {
            self.start_attack_gust(index, target, opponent_chooses, can_cancel, both);
            Ok(())
        } else if let Some(rule) = hand {
            self.start_attack_hand(index, target, rule, events)
        } else if let Some(rule) = payment_bonus {
            self.start_attack_cost(index, target, rule, events)
        } else if let Some(rule) = counters {
            self.start_attack_counters(index, target, rule, events)
        } else if let Some(rule) = zone {
            self.start_attack_zone(index, target, rule, events)
        } else if let Some(optional) = switch.filter(|_| !self.players[self.acting].bench.is_empty()) {
            self.attack_switch = Some(AttackSwitch { index, target, optional, chosen: None });
            self.phase = Phase::AttackSwitch;
            Ok(())
        } else if let Some(count) = heal.filter(|_| !self.players[self.acting].bench.is_empty()) {
            self.attack_heal = Some(AttackHeal {
                index,
                target,
                count: count.min(self.players[self.acting].bench.len()),
            });
            self.phase = Phase::AttackHealBench;
            Ok(())
        } else if options.is_empty() {
            self.attack(index, target, &[], &[], None, None, events)
        } else {
            self.attack_payment = Some(AttackPayment {
                index,
                target,
                payments: options,
                can_cancel: !coin_discard && !swap_counters,
            });
            self.phase = Phase::AttackPayment;
            Ok(())
        }
    }

    pub(super) fn defender_attack_lock_actions(&self, actions: &mut Vec<Action>) {
        if self.pending_defender_attack_lock.is_none() { return; }
        if let Some(defender) = &self.players[1 - self.acting].active {
            actions.extend((0..self.rules.pokemon[&defender.uid].attacks.len()).map(|index| Action::ChooseDefenderAttackLock { index }));
        }
    }

    pub(super) fn advance_defender_attack_lock(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        let mut legal = Vec::new();
        self.defender_attack_lock_actions(&mut legal);
        if !legal.contains(&action) { return Err("unavailable defender attack choice".into()); }
        let Action::ChooseDefenderAttackLock { index: selected } = action else { unreachable!() };
        let pending = self.pending_defender_attack_lock.as_mut().expect("defender attack choice exists");
        pending.selected = Some(selected);
        let (index, target) = (pending.index, pending.target);
        self.phase = Phase::Main;
        self.attack(index, target, &[], &[], None, None, events)
    }

    pub(super) fn take_defender_attack_lock(&mut self) -> Option<Vec<usize>> {
        let selected = self.pending_defender_attack_lock.take()?.selected?;
        let defender = self.players[1 - self.acting].active.as_ref()?;
        let attacks = &self.rules.pokemon[&defender.uid].attacks;
        let name = &attacks.get(selected)?.name;
        Some(attacks.iter().enumerate().filter_map(|(index, attack)| (attack.name == *name).then_some(index)).collect())
    }

    pub(super) fn attack_switch_actions(&self, actions: &mut Vec<Action>) {
        let Some(pending) = &self.attack_switch else { return; };
        actions.extend((0..self.players[self.acting].bench.len()).map(|bench| Action::ChooseAttackSwitch { bench: Some(bench) }));
        if pending.optional { actions.push(Action::ChooseAttackSwitch { bench: None }); }
        if self.players[self.acting].active.as_ref().is_some_and(|attacker| !attacker.attack_committed(pending.index, self.turn)) {
            actions.push(Action::CancelAttack);
        }
    }

    pub(super) fn resolve_attack_switch(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        let mut legal = Vec::new();
        self.attack_switch_actions(&mut legal);
        if !legal.contains(&action) { return Err("unavailable attack switch choice".into()); }
        if action == Action::CancelAttack {
            self.attack_switch = None;
            self.phase = Phase::Main;
            return Ok(());
        }
        let Action::ChooseAttackSwitch { bench } = action else { unreachable!() };
        let pending = self.attack_switch.as_mut().expect("attack switch choice exists");
        pending.chosen = bench;
        let (index, target) = (pending.index, pending.target);
        self.phase = Phase::Main;
        self.attack(index, target, &[], &[], None, None, events)
    }

    fn resolve_confusion(&mut self, index: usize, events: &mut Vec<Event>) -> bool {
        let imposed = self.players[self.acting].active.as_ref().is_some_and(|pokemon| {
            pokemon.turn_markers.iter().any(|marker| marker.rule == turn_rules::Rule::Smokescreen && marker.turn == self.turn)
                && !pokemon.turn_markers.iter().any(|marker| marker.rule == turn_rules::Rule::SmokePassed && marker.turn == self.turn && marker.attack == index)
        });
        if self.ongoing && imposed {
            if !conditions::flip(&mut self.random, self.acting, events) { self.complete_turn(events); return false; }
            self.players[self.acting].active.as_mut().expect("attacker exists").turn_markers.push(turn_rules::Marker { rule: turn_rules::Rule::SmokePassed, amount: 0, turn: self.turn, attack: index });
        }
        let side = self.acting;
        let attacker = self.players[side]
            .active
            .as_mut()
            .expect("attack was validated");
        if !self.ongoing
            || !attacker.conditions.is_confused()
            || attacker.confusion_ready == Some((index, self.turn))
        {
            return true;
        }
        if conditions::flip(&mut self.random, side, events) {
            attacker.confusion_ready = Some((index, self.turn));
            return true;
        }
        attacker.confusion_ready = None;
        attacker.damage = attacker.damage.saturating_add(30);
        events.push(Event::StatusDamage { side, amount: 30 });
        self.complete_turn(events);
        false
    }

    pub(super) fn attack_payment_actions(&self, actions: &mut Vec<Action>) {
        if let Some(pending) = &self.attack_payment {
            actions.extend(
                pending
                    .payments
                    .iter()
                    .map(|indices| Action::PayAttackEnergy {
                        indices: indices.clone(),
                    }),
            );
            if pending.can_cancel && self.players[self.acting].active.as_ref().is_some_and(|pokemon| !pokemon.attack_committed(pending.index, self.turn)) { actions.push(Action::CancelAttack); }
        }
    }

    pub(super) fn attack_heal_actions(&self, actions: &mut Vec<Action>) {
        fn choices(
            start: usize,
            total: usize,
            left: usize,
            chosen: &mut Vec<usize>,
            actions: &mut Vec<Action>,
        ) {
            if left == 0 {
                actions.push(Action::HealAttackBench {
                    indices: chosen.clone(),
                });
                return;
            }
            for index in start..=total - left {
                chosen.push(index);
                choices(index + 1, total, left - 1, chosen, actions);
                chosen.pop();
            }
        }
        if let Some(pending) = &self.attack_heal {
            choices(
                0,
                self.players[self.acting].bench.len(),
                pending.count,
                &mut Vec::new(),
                actions,
            );
            if self.players[self.acting].active.as_ref().is_some_and(|pokemon| !pokemon.attack_committed(pending.index, self.turn)) { actions.push(Action::CancelAttack); }
        }
    }

    pub(super) fn resolve_attack_heal(
        &mut self,
        mut indices: Vec<usize>,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        indices.sort_unstable();
        let mut legal = Vec::new();
        self.attack_heal_actions(&mut legal);
        if !legal.contains(&Action::HealAttackBench {
            indices: indices.clone(),
        }) {
            return Err("invalid attack healing choice".into());
        }
        let pending = self.attack_heal.take().expect("healing choice validated");
        self.phase = Phase::Main;
        self.attack(pending.index, pending.target, &[], &indices, None, None, events)
    }

    pub(super) fn legacy_attack_payment(&self, choices: &[usize]) -> Result<Action, String> {
        let pending = self.attack_payment.as_ref().ok_or("attack payment is absent")?;
        let attack = self.resolved_attack(&self.rules, pending.index)?;
        if attack.effects.iter().any(|effect| matches!(effect, AttackEffect::CoinDiscardEnergy)) {
            return Ok(Action::PayAttackEnergy { indices: choices.to_vec() });
        }
        let rule = attack.effects.iter().find_map(|effect| match effect {
            AttackEffect::DiscardEnergy { rule } if rule.units > 0 => Some(*rule),
            AttackEffect::SwapActiveCounters => Some(DiscardEnergy { units: 1, opponent: false, element: None, class: EnergyClass::Any }),
            _ => None,
        }).ok_or("attack discard rule is absent")?;
        let slot = self.players[if rule.opponent { 1 - self.acting } else { self.acting }].active.as_ref().ok_or("Energy payment source is absent")?;
        let entries = self.eligible_energy(slot, rule)?;
        let indices = choices.iter().map(|&index| entries.get(index).map(|entry| entry.0).ok_or("invalid legacy attack Energy choice")).collect::<Result<Vec<_>, _>>()?;
        Ok(Action::PayAttackEnergy { indices })
    }

    pub(super) fn resolve_attack_payment(
        &mut self,
        indices: Vec<usize>,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let pending = self
            .attack_payment
            .as_ref()
            .ok_or("attack energy choice is absent")?;
        let mut ordered = indices.clone();
        ordered.sort_unstable();
        if !pending.payments.contains(&ordered) {
            return Err("invalid Energy selection for the attack".into());
        }
        let pending = self.attack_payment.take().expect("validated attack choice");
        self.phase = Phase::Main;
        let spread = self.players[self.acting].active.as_ref().and_then(|pokemon| self.rules.pokemon[&pokemon.uid].attacks[pending.index].spread);
        if let Some(spread) = spread.filter(|spread| spread.after_payment) {
            self.start_damage_targets(pending.index, pending.target, spread, events)?;
            self.set_damage_target_payment(indices);
            Ok(())
        } else { self.attack(pending.index, pending.target, &indices, &[], None, None, events) }
    }
}

impl Battle {
    pub(super) fn eligible_energy<'a>(
        &self,
        slot: &'a Pokemon,
        rule: DiscardEnergy,
    ) -> Result<Vec<(usize, &'a str, usize)>, String> {
        let mut selected = Vec::new();
        for (index, uid) in slot.energy.iter().enumerate() {
            let (element, units) = self.energy_supply(uid, Some(slot), if rule.opponent { 1 - self.acting } else { self.acting })?;
            let matches = match rule.class {
                EnergyClass::Any => true,
                EnergyClass::Basic => self.rules.basic_energy.contains_key(uid),
                EnergyClass::Special => !self.rules.basic_energy.contains_key(uid),
            };
            if matches && rule.element.is_none_or(|required| required == element || element == Element::Any) {
                selected.push((index, uid.as_str(), usize::from(units)));
            }
        }
        Ok(selected)
    }
}

fn payments(mut eligible: Vec<(usize, &str, usize)>, required: usize) -> Vec<Vec<usize>> {
    fn collect(
        eligible: &[(usize, &str, usize)],
        required: usize,
        remaining: usize,
        chosen: &mut Vec<(usize, usize)>,
        options: &mut Vec<Vec<usize>>,
    ) {
        if remaining == 0 {
            let units: usize = chosen.iter().map(|&(_, units)| units).sum();
            if chosen.iter().all(|&(_, cost)| units - cost < required) {
                let mut indices: Vec<_> = chosen.iter().map(|&(index, _)| index).collect();
                indices.sort_unstable();
                options.push(indices);
            }
            return;
        }
        if eligible.iter().map(|&(_, _, units)| units).sum::<usize>() < remaining {
            return;
        }
        let mut seen = None;
        for (offset, &(index, name, units)) in eligible.iter().enumerate() {
            if seen == Some(name) {
                continue;
            }
            seen = Some(name);
            chosen.push((index, units));
            collect(
                &eligible[offset + 1..],
                required,
                remaining.saturating_sub(units),
                chosen,
                options,
            );
            chosen.pop();
        }
    }
    let required = required.min(eligible.iter().map(|&(_, _, units)| units).sum());
    if required == 0 {
        return Vec::new();
    }
    eligible.sort_by_key(|&(index, name, _)| (name, index));
    let mut options = Vec::new();
    collect(&eligible, required, required, &mut Vec::new(), &mut options);
    options
}

pub(super) fn discard_attached_energy(slot: &mut Pokemon, indices: &[usize]) -> Vec<String> {
    let cards = indices
        .iter()
        .map(|&index| slot.energy[index].clone())
        .collect();
    let mut remove = indices.to_vec();
    remove.sort_unstable();
    for index in remove.into_iter().rev() {
        slot.energy.remove(index);
    }
    cards
}
