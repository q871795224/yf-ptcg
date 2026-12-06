//! Move an arbitrary distribution of opposing damage counters as one attack.
use super::*;

#[derive(Clone)]
pub(super) struct Pending {
    index: usize,
    target: Slot,
    sources: Vec<(Slot, usize)>,
    targets: Vec<Slot>,
    removed: Vec<Slot>,
    placed: Vec<Slot>,
    can_cancel: bool,
    pub(super) ready: bool,
}

#[derive(Serialize, Debug)]
struct Source { target: Slot, available: usize }

#[derive(Serialize, Debug)]
pub(super) struct View {
    sources: Vec<Source>,
    targets: Vec<Slot>,
    removed: Vec<Slot>,
    placed: Vec<Slot>,
}

impl Battle {
    pub(super) fn start_magic_counters(&mut self, index: usize, target: Slot, events: &mut Vec<Event>) -> Result<(), String> {
        let attacker = self.players[self.acting].active.as_ref().ok_or("attacker is absent")?;
        let enemy = 1 - self.acting;
        let mut sources = Vec::new();
        let mut targets = Vec::new();
        for slot in lifecycle::player_slots(&self.players[enemy]) {
            let pokemon = self.players[enemy].slot(slot).expect("field slot exists");
            let blocked = self.attack_effects_blocked(attacker, pokemon, slot, enemy);
            if !blocked && pokemon.damage >= 10 { sources.push((slot, (pokemon.damage / 10) as usize)); }
            if !blocked && !self.opposing_counters_blocked(enemy, slot) { targets.push(slot); }
        }
        let ready = sources.is_empty() || targets.is_empty();
        self.pending_magic_counters = Some(Pending {
            index, target, sources, targets, removed: Vec::new(), placed: Vec::new(),
            can_cancel: !attacker.attack_committed(index, self.turn), ready,
        });
        if ready { self.attack(index, target, &[], &[], None, None, events) }
        else { self.phase = Phase::MagicCounterRemove; Ok(()) }
    }

    pub(super) fn magic_counter_view(&self) -> Option<View> {
        let pending = self.pending_magic_counters.as_ref()?;
        Some(View {
            sources: pending.sources.iter().map(|&(target, available)| Source { target, available }).collect(),
            targets: pending.targets.clone(), removed: pending.removed.clone(), placed: pending.placed.clone(),
        })
    }

    pub(super) fn magic_counter_actions(&self, actions: &mut Vec<Action>) {
        let Some(pending) = &self.pending_magic_counters else { return; };
        let selected = if self.phase == Phase::MagicCounterRemove { &pending.removed } else { &pending.placed };
        let mut unique = Vec::new();
        for target in selected { if !unique.contains(target) { unique.push(*target); } }
        actions.extend(unique.into_iter().map(|target| Action::UnselectMagicCounter { target }));
        if self.phase == Phase::MagicCounterRemove {
            actions.extend(pending.sources.iter().filter(|(target, available)| selected.iter().filter(|&&slot| slot == *target).count() < *available)
                .map(|(target, _)| Action::SelectMagicCounter { target: *target }));
            actions.push(Action::ConfirmMagicCounters);
            if pending.can_cancel { actions.push(Action::CancelAttack); }
        } else {
            if pending.placed.len() < pending.removed.len() {
                actions.extend(pending.targets.iter().copied().map(|target| Action::SelectMagicCounter { target }));
            }
            if pending.placed.len() == pending.removed.len() { actions.push(Action::ConfirmMagicCounters); }
        }
    }

    pub(super) fn advance_magic_counters(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        let mut legal = Vec::new();
        self.magic_counter_actions(&mut legal);
        if !legal.contains(&action) { return Err("invalid magic counter choice".into()); }
        if action == Action::CancelAttack {
            self.pending_magic_counters = None;
            self.phase = Phase::Main;
            return Ok(());
        }
        let pending = self.pending_magic_counters.as_mut().expect("counter choice exists");
        let selected = if self.phase == Phase::MagicCounterRemove { &mut pending.removed } else { &mut pending.placed };
        match action {
            Action::SelectMagicCounter { target } => selected.push(target),
            Action::UnselectMagicCounter { target } => {
                if let Some(index) = selected.iter().rposition(|&slot| slot == target) { selected.remove(index); }
            }
            Action::ConfirmMagicCounters if self.phase == Phase::MagicCounterRemove && !pending.removed.is_empty() => {
                self.phase = Phase::MagicCounterPlace;
            }
            Action::ConfirmMagicCounters => {
                pending.ready = true;
                let (index, target) = (pending.index, pending.target);
                self.phase = Phase::Main;
                return self.attack(index, target, &[], &[], None, None, events);
            }
            _ => unreachable!(),
        }
        Ok(())
    }

    pub(super) fn apply_magic_counters(&mut self, pending: &Pending, events: &mut Vec<Event>) -> Result<(), String> {
        if !pending.ready || pending.removed.len() != pending.placed.len() { return Err("magic counters are incomplete".into()); }
        let enemy = &mut self.players[1 - self.acting];
        for &slot in &pending.removed { enemy.slot_mut(slot)?.damage -= 10; }
        for &slot in &pending.placed {
            let pokemon = enemy.slot_mut(slot)?;
            pokemon.damage = pokemon.damage.saturating_add(10);
            events.push(Event::Counters { side: self.acting, target: slot, amount: 10 });
        }
        Ok(())
    }

    pub(super) fn legacy_magic_counters(&mut self, side: usize, choices: &[serde_json::Value]) -> Result<(), String> {
        let pending = self.pending_magic_counters.as_ref().ok_or("magic counter choice is absent")?;
        let targets: Vec<_> = if self.phase == Phase::MagicCounterRemove {
            pending.sources.iter().map(|(slot, _)| *slot).collect()
        } else { pending.targets.clone() };
        let mut selected = Vec::new();
        for choice in choices {
            let [index, count]: [usize; 2] = serde_json::from_value(choice.clone()).map_err(|_| "invalid magic counter distribution")?;
            if count == 0 || count > 6553 { return Err("invalid magic counter count".into()); }
            let slot = *targets.get(index).ok_or("invalid magic counter target")?;
            selected.extend(std::iter::repeat_n(slot, count));
        }
        for target in selected { self.advance(side, Action::SelectMagicCounter { target })?; }
        self.advance(side, Action::ConfirmMagicCounters).map(|_| ())
    }
}
