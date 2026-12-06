//! Shared target and condition choices for healing Items, abilities and attacks.
use super::*;

#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(deny_unknown_fields)]
pub(super) struct Rule {
    amount: u16,
    active_only: bool,
    cures: i8,
    coin: bool,
    discard_energy: bool,
    require_energy: bool,
    element: Option<Element>,
    #[serde(default)]
    target_element: Option<Element>,
    max_remaining: Option<u16>,
    respect_lock: bool,
}

#[derive(Clone)]
pub(super) enum Origin {
    Trainer { uid: String, supporter: bool },
    Ability { source: Slot },
    Attack { index: usize, target: Slot },
    Stadium { uid: String },
}

#[derive(Clone)]
pub(super) struct Pending {
    origin: Origin,
    rule: Rule,
    target: Option<Slot>,
    can_cancel: bool,
}

#[derive(Debug, Serialize)]
pub(super) struct View { targets: Vec<Slot>, conditions: Vec<Condition>, target: Option<Slot> }

impl Battle {
    fn healing_targets(&self, rule: Rule) -> Vec<Slot> {
        lifecycle::player_slots(&self.players[self.acting]).filter(|&target| {
            if rule.active_only && target != Slot::Active { return false; }
            let pokemon = self.players[self.acting].slot(target).expect("field slot exists");
            (!rule.require_energy || !pokemon.energy.is_empty())
                && rule.target_element.is_none_or(|element| self.rules.element(pokemon) == element)
                && rule.element.is_none_or(|element| pokemon.energy.iter().any(|uid| self.supplies_type(pokemon, self.acting, uid, element)))
                && rule.max_remaining.is_none_or(|max| self.rules.hp(pokemon).saturating_sub(pokemon.damage) <= max)
                && (rule.amount > 0 && pokemon.damage > 0 && (!rule.respect_lock || pokemon.can_heal(self.turn)) || rule.cures != 0 && !pokemon.conditions.is_empty())
        }).collect()
    }

    pub(super) fn can_healing_trainer(&self, rule: Rule, supporter: bool) -> bool {
        (!supporter || self.supporter_available()) && !self.healing_targets(rule).is_empty()
    }

    pub(super) fn forest_healing_rule() -> Rule {
        Rule { amount: 60, active_only: false, cures: -1, coin: false, discard_energy: false,
            require_energy: false, element: None, target_element: Some(Element::G),
            max_remaining: None, respect_lock: false }
    }

    pub(super) fn can_heal_with_forest(&self) -> bool {
        !self.healing_targets(Self::forest_healing_rule()).is_empty()
    }

    pub(super) fn can_healing_ability(&self, source: Slot, index: usize) -> bool {
        let Some(pokemon) = self.players[self.acting].slot(source) else { return false; };
        match self.rules.pokemon[&pokemon.uid].ability {
            Some(Ability::Healing { trigger, once, rule }) => index == 0
                && (trigger == AbilityTrigger::Normal || trigger == AbilityTrigger::Active && source == Slot::Active)
                && (!once || pokemon.ability_used_turn != Some(self.turn)) && !self.healing_targets(rule).is_empty(),
            _ => false,
        }
    }

    pub(super) fn start_healing_ability(&mut self, source: Slot, events: &mut Vec<Event>) -> Result<(), String> {
        let pokemon = self.players[self.acting].slot(source).ok_or("healing source is absent")?;
        let Some(Ability::Healing { rule, .. }) = self.rules.pokemon[&pokemon.uid].ability else { return Err("healing ability is absent".into()); };
        self.start_healing(Origin::Ability { source }, rule, events)
    }

    pub(super) fn start_healing_trainer(&mut self, uid: String, target: Option<Slot>, rule: Rule, supporter: bool, events: &mut Vec<Event>) -> Result<(), String> {
        if target.is_some() || !self.players[self.acting].has_trainer(&uid) || !self.can_healing_trainer(rule, supporter) {
            return Err("healing trainer is unavailable".into());
        }
        self.start_healing(Origin::Trainer { uid, supporter }, rule, events)
    }

    pub(super) fn start_healing(&mut self, origin: Origin, rule: Rule, events: &mut Vec<Event>) -> Result<(), String> {
        let can_cancel = !rule.coin && match origin {
            Origin::Attack { index, .. } => !self.players[self.acting].active.as_ref().expect("attacker exists").attack_committed(index, self.turn),
            _ => true,
        };
        let heads = !rule.coin || conditions::flip(&mut self.random, self.acting, events);
        self.pending_healing = Some(Pending { origin, rule, target: rule.active_only.then_some(Slot::Active), can_cancel });
        if !heads || self.healing_targets(rule).is_empty() { return self.finish_healing(None, heads, events); }
        if rule.active_only { self.healing_condition_or_finish(events) }
        else { self.phase = Phase::HealingTarget; Ok(()) }
    }

    fn healing_conditions(&self) -> Vec<Condition> {
        self.pending_healing.as_ref().and_then(|pending| pending.target).and_then(|target| self.players[self.acting].slot(target))
            .map(|pokemon| [Condition::Poisoned, Condition::Burned, Condition::Asleep, Condition::Paralyzed, Condition::Confused].into_iter().filter(|&status| pokemon.conditions.has(status)).collect())
            .unwrap_or_default()
    }

    fn healing_condition_or_finish(&mut self, events: &mut Vec<Event>) -> Result<(), String> {
        let pending = self.pending_healing.as_ref().expect("healing is pending");
        let statuses = self.healing_conditions();
        if pending.rule.cures == 1 && statuses.len() > 1 { self.phase = Phase::HealingCondition; Ok(()) }
        else { self.finish_healing(statuses.first().copied(), true, events) }
    }

    pub(super) fn healing_view(&self) -> Option<View> {
        let pending = self.pending_healing.as_ref()?;
        Some(View { targets: self.healing_targets(pending.rule), conditions: self.healing_conditions(), target: pending.target })
    }

    pub(super) fn healing_actions(&self, actions: &mut Vec<Action>) {
        let Some(pending) = &self.pending_healing else { return; };
        if self.phase == Phase::HealingTarget {
            actions.extend(self.healing_targets(pending.rule).into_iter().map(|target| Action::ChooseHealingTarget { target }));
            if pending.can_cancel { actions.push(Action::CancelHealing); }
        } else {
            actions.extend(self.healing_conditions().into_iter().map(|status| Action::ChooseHealingCondition { status }));
        }
    }

    pub(super) fn advance_healing(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        let mut legal = Vec::new(); self.healing_actions(&mut legal);
        if !legal.contains(&action) { return Err("invalid healing choice".into()); }
        match action {
            Action::CancelHealing => { self.pending_healing = None; self.phase = Phase::Main; Ok(()) },
            Action::ChooseHealingTarget { target } => {
                self.pending_healing.as_mut().expect("healing is pending").target = Some(target);
                self.healing_condition_or_finish(events)
            }
            Action::ChooseHealingCondition { status } => self.finish_healing(Some(status), true, events),
            _ => unreachable!("only healing choices are enumerated"),
        }
    }

    fn finish_healing(&mut self, status: Option<Condition>, apply: bool, events: &mut Vec<Event>) -> Result<(), String> {
        let pending = self.pending_healing.take().ok_or("healing is absent")?;
        let player = &mut self.players[self.acting];
        if apply {
            if let Some(target) = pending.target {
                let pokemon = player.slot_mut(target)?;
                let amount = pokemon.heal(pending.rule.amount, self.turn);
                if pending.rule.cures == -1 { pokemon.conditions.clear_all(); }
                else if pending.rule.cures == 1 { if let Some(status) = status { pokemon.conditions.clear(status); } }
                let discarded = if pending.rule.discard_energy { std::mem::take(&mut pokemon.energy) } else { Vec::new() };
                player.discard_cards(discarded);
                if amount > 0 { events.push(Event::Healed { side: self.acting, target, amount }); }
            }
        }
        self.phase = Phase::Main;
        match pending.origin {
            Origin::Trainer { uid, supporter } => {
                let card = self.players[self.acting].take_hand(&uid)?;
                self.players[self.acting].discard_card(card);
                self.supporter_used |= supporter;
                events.push(Event::TrainerPlayed { side: self.acting, uid });
                Ok(())
            }
            Origin::Ability { source } => {
                let pokemon = self.players[self.acting].slot_mut(source)?;
                pokemon.ability_used_turn = Some(self.turn);
                events.push(Event::AbilityUsed { side: self.acting, pokemon: pokemon.uid.clone(), index: 0 });
                Ok(())
            }
            Origin::Attack { index, target } => self.attack(index, target, &[], &[], None, None, events),
            Origin::Stadium { uid } => {
                self.stadium_effect_used = self.stadium_rule();
                events.push(Event::StadiumUsed { side: self.acting, uid });
                Ok(())
            }
        }
    }

    pub(super) fn legacy_healing(&self, choices: &[usize]) -> Result<Action, String> {
        let [choice] = choices else { return Err("healing needs exactly one choice".into()); };
        let view = self.healing_view().ok_or("healing is absent")?;
        if self.phase == Phase::HealingTarget { Ok(Action::ChooseHealingTarget { target: *view.targets.get(*choice).ok_or("invalid healing target")? }) }
        else { Ok(Action::ChooseHealingCondition { status: *view.conditions.get(*choice).ok_or("invalid condition")? }) }
    }
}
