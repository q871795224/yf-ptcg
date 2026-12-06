//! Counter placement is chosen atomically and is distinct from attack damage.

use super::*;

#[derive(Clone, Copy, Debug, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
enum Scope { Active, Chosen, All }

#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(deny_unknown_fields)]
pub(super) struct Rule {
    count: i16,
    scope: Scope,
    #[serde(default)]
    distributed: bool,
}

#[derive(Clone, Copy)]
enum Origin { Ability { source: Slot }, Attack { index: usize, target: Slot } }

#[derive(Clone)]
pub(super) struct Pending {
    origin: Origin,
    rule: Rule,
    total: usize,
    selected: Vec<Slot>,
    can_cancel: bool,
}

#[derive(Debug, Serialize)]
pub(super) struct View {
    remaining: usize,
    selected: Vec<Slot>,
}

impl Battle {
    fn counter_targets(&self) -> Vec<Slot> {
        let player = &self.players[1 - self.acting];
        player.active.iter().map(|_| Slot::Active)
            .chain((0..player.bench.len()).map(|index| Slot::Bench { index })).collect()
    }

    fn counter_total(&self, rule: Rule) -> usize {
        match rule.count {
            -2 => self.counter_targets().len(),
            -1 => self.players[1 - self.acting].discard.iter().filter(|uid| self.rules.is_pokemon(uid)).count(),
            count => usize::try_from(count).unwrap_or(0),
        }
    }

    pub(super) fn can_counter_ability(&self, source: Slot, index: usize) -> bool {
        let Some(pokemon) = self.players[self.acting].slot(source) else { return false; };
        match self.rules.pokemon[&pokemon.uid].ability {
            Some(Ability::Counters { trigger, once, .. }) => index == 0
                && (trigger == AbilityTrigger::Normal || trigger == AbilityTrigger::Active && source == Slot::Active)
                && (!once || pokemon.ability_used_turn != Some(self.turn)) && !self.counter_targets().is_empty(),
            _ => false,
        }
    }

    pub(super) fn start_counter_ability(&mut self, source: Slot, can_cancel: bool, events: &mut Vec<Event>) -> Result<(), String> {
        let pokemon = self.players[self.acting].slot(source).ok_or("counter source is absent")?;
        let Some(Ability::Counters { rule, .. }) = self.rules.pokemon[&pokemon.uid].ability else { return Err("counter ability is absent".into()); };
        let total = self.counter_total(rule);
        self.pending_counters = Some(Pending { origin: Origin::Ability { source }, rule, total, selected: Vec::new(), can_cancel });
        if rule.scope != Scope::Chosen || total == 0 {
            self.finish_counter_ability(events)
        } else { self.phase = Phase::CounterPlacement; Ok(()) }
    }

    pub(super) fn start_attack_counters(&mut self, index: usize, target: Slot, rule: Rule, events: &mut Vec<Event>) -> Result<(), String> {
        let total = self.counter_total(rule);
        let can_cancel = self.players[self.acting].active.as_ref().is_some_and(|pokemon| !pokemon.attack_committed(index, self.turn));
        self.pending_counters = Some(Pending { origin: Origin::Attack { index, target }, rule, total, selected: Vec::new(), can_cancel });
        if rule.scope != Scope::Chosen || total == 0 {
            self.attack(index, target, &[], &[], None, None, events)
        } else { self.phase = Phase::CounterPlacement; Ok(()) }
    }

    pub(super) fn counter_view(&self) -> Option<View> {
        let pending = self.pending_counters.as_ref()?;
        Some(View { remaining: if pending.rule.distributed { pending.total - pending.selected.len() } else { pending.total }, selected: pending.selected.clone() })
    }

    pub(super) fn counter_actions(&self, actions: &mut Vec<Action>) {
        let Some(pending) = &self.pending_counters else { return; };
        actions.extend(self.counter_targets().into_iter().map(|target| Action::PlaceCounter { target }));
        if pending.can_cancel { actions.push(Action::CancelCounters); }
    }

    fn counter_hits(&self, pending: &Pending, attacker: &Pokemon, attack: bool) -> Vec<(Slot, u16)> {
        let targets = match pending.rule.scope {
            Scope::Active => vec![Slot::Active], Scope::All => self.counter_targets(), Scope::Chosen => pending.selected.clone(),
        };
        let amount = if pending.rule.distributed { 10 } else { pending.total.saturating_mul(10).min(u16::MAX as usize) as u16 };
        targets.into_iter().filter(|&target| {
            let Some(pokemon) = self.players[1 - self.acting].slot(target) else { return false; };
            !self.opposing_counters_blocked(1 - self.acting, target)
                && (!attack || !self.attack_effects_blocked(attacker, pokemon, target, 1 - self.acting))
        }).map(|target| (target, amount)).collect()
    }

    pub(super) fn attack_counter_hits(&self, attacker: &Pokemon) -> Vec<(Slot, u16)> {
        self.pending_counters.as_ref().filter(|pending| matches!(pending.origin, Origin::Attack { .. }))
            .map(|pending| self.counter_hits(pending, attacker, true)).unwrap_or_default()
    }

    pub(super) fn advance_counters(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        let mut legal = Vec::new(); self.counter_actions(&mut legal);
        if !legal.contains(&action) { return Err("unavailable counter placement".into()); }
        if action == Action::CancelCounters { self.pending_counters = None; self.phase = Phase::Main; return Ok(()); }
        let Action::PlaceCounter { target } = action else { unreachable!() };
        let pending = self.pending_counters.as_mut().expect("counter choice exists");
        pending.selected.push(target);
        if pending.rule.distributed && pending.selected.len() < pending.total { return Ok(()); }
        match pending.origin {
            Origin::Attack { index, target } => { self.phase = Phase::Main; self.attack(index, target, &[], &[], None, None, events) }
            Origin::Ability { .. } => self.finish_counter_ability(events),
        }
    }

    fn finish_counter_ability(&mut self, events: &mut Vec<Event>) -> Result<(), String> {
        let pending = self.pending_counters.take().expect("counter ability exists");
        let Origin::Ability { source } = pending.origin else { return Err("not a counter ability".into()); };
        let pokemon = self.players[self.acting].slot(source).ok_or("counter source disappeared")?;
        let hits = self.counter_hits(&pending, pokemon, false);
        let pokemon = self.players[self.acting].slot_mut(source)?;
        pokemon.ability_used_turn = Some(self.turn);
        events.push(Event::AbilityUsed { side: self.acting, pokemon: pokemon.uid.clone(), index: 0 });
        for (target, amount) in hits {
            let pokemon = self.players[1 - self.acting].slot_mut(target)?;
            pokemon.damage = pokemon.damage.saturating_add(amount);
            events.push(Event::Counters { side: self.acting, target, amount });
        }
        self.phase = Phase::Main;
        if self.side_field(1 - self.acting).any(|pokemon| self.is_knocked_out(pokemon)) {
            self.return_to_main = true;
            self.check_knockouts(events);
        }
        Ok(())
    }

    pub(super) fn legacy_counter_choices(&mut self, side: usize, choices: &[serde_json::Value]) -> Result<(), String> {
        let pending = self.pending_counters.as_ref().ok_or("counter choice is absent")?;
        let targets = self.counter_targets();
        let mut allocation = Vec::new();
        if pending.rule.distributed {
            for choice in choices {
                let [target, count]: [usize; 2] = serde_json::from_value(choice.clone()).map_err(|_| "invalid counter distribution")?;
                if count == 0 || count > pending.total { return Err("invalid counter count".into()); }
                allocation.extend(std::iter::repeat_n(*targets.get(target).ok_or("invalid counter target")?, count));
            }
            if allocation.len() != pending.total { return Err("counter total does not match".into()); }
        } else {
            let [choice] = choices else { return Err("counter placement needs one target".into()); };
            let index: usize = serde_json::from_value(choice.clone()).map_err(|_| "invalid counter index")?;
            allocation.push(*targets.get(index).ok_or("invalid counter target")?);
        }
        for target in allocation { self.advance(side, Action::PlaceCounter { target })?; }
        Ok(())
    }
}
