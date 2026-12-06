//! Choose recipients for attacks that damage several Pokémon.
use super::*;

#[derive(Clone)]
pub(super) struct Pending {
    index: usize,
    target: Slot,
    spread: attack_effects::Spread,
    selected: Vec<Slot>,
    energy: Option<Vec<usize>>,
    pub(super) ready: bool,
}

#[derive(Debug, Serialize)]
pub(super) struct View { targets: Vec<Slot>, selected: Vec<Slot>, required: usize, side: usize }

impl Battle {
    fn damage_recipients(&self, spread: attack_effects::Spread) -> (usize, Vec<Slot>) {
        use attack_effects::SpreadScope;
        let side = if matches!(spread.scope, SpreadScope::OwnBench) { self.acting } else { 1 - self.acting };
        let targets = lifecycle::player_slots(&self.players[side]).filter(|&target| {
            (matches!(spread.scope, SpreadScope::OpponentAny) || target != Slot::Active)
                && self.players[side].slot(target).is_some_and(|pokemon| {
                    (!spread.target_damaged || pokemon.damage > 0)
                        && (!spread.target_with_energy || !pokemon.energy.is_empty())
                        && (!spread.target_gx || matches!(self.rules.pokemon[&pokemon.uid].mechanic, Mechanic::GX | Mechanic::EX))
                })
        }).collect();
        (side, targets)
    }

    pub(super) fn start_damage_targets(&mut self, index: usize, target: Slot, spread: attack_effects::Spread, events: &mut Vec<Event>) -> Result<(), String> {
        let empty = self.damage_recipients(spread).1.is_empty();
        self.pending_damage_targets = Some(Pending { index, target, spread, selected: Vec::new(), energy: None, ready: empty });
        if empty { self.begin_attack(index, target, events) }
        else { self.phase = Phase::DamageTargets; Ok(()) }
    }

    pub(super) fn damage_targets_view(&self) -> Option<View> {
        let pending = self.pending_damage_targets.as_ref()?;
        let (side, targets) = self.damage_recipients(pending.spread);
        let required = if pending.spread.allow_repeat && !targets.is_empty() { pending.spread.count } else { pending.spread.count.min(targets.len()) };
        Some(View { targets, selected: pending.selected.clone(), required, side })
    }

    pub(super) fn damage_target_actions(&self, actions: &mut Vec<Action>) {
        let Some(view) = self.damage_targets_view() else { return; };
        let pending = self.pending_damage_targets.as_ref().expect("damage selection exists");
        let mut selected = Vec::new();
        for target in &view.selected { if !selected.contains(target) { selected.push(*target); } }
        actions.extend(selected.into_iter().map(|target| Action::UnselectDamageTarget { target }));
        if view.selected.len() < view.required {
            actions.extend(view.targets.into_iter().filter(|target| pending.spread.allow_repeat || !view.selected.contains(target)).map(|target| Action::SelectDamageTarget { target }));
        }
        if view.selected.len() == view.required { actions.push(Action::ConfirmDamageTargets); }
        if pending.energy.is_none() && self.players[self.acting].active.as_ref().is_some_and(|pokemon| !pokemon.attack_committed(pending.index, self.turn)) {
            actions.push(Action::CancelAttack);
        }
    }

    pub(super) fn advance_damage_targets(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        let mut legal = Vec::new(); self.damage_target_actions(&mut legal);
        if !legal.contains(&action) { return Err("unavailable damage recipient".into()); }
        let pending = self.pending_damage_targets.as_mut().expect("damage selection exists");
        match action {
            Action::SelectDamageTarget { target } => pending.selected.push(target),
            Action::UnselectDamageTarget { target } => {
                if let Some(index) = pending.selected.iter().rposition(|&selected| selected == target) { pending.selected.remove(index); }
            }
            Action::ConfirmDamageTargets => {
                pending.ready = true;
                let (index, target) = (pending.index, pending.target);
                let energy = pending.energy.clone();
                self.phase = Phase::Main;
                return if let Some(energy) = energy { self.attack(index, target, &energy, &[], None, None, events) }
                    else { self.begin_attack(index, target, events) };
            }
            Action::CancelAttack => { self.pending_damage_targets = None; self.phase = Phase::Main; }
            _ => unreachable!(),
        }
        Ok(())
    }

    pub(super) fn set_damage_target_payment(&mut self, energy: Vec<usize>) {
        if let Some(pending) = self.pending_damage_targets.as_mut() { pending.energy = Some(energy); }
    }

    pub(super) fn selected_damage_targets(&self) -> Option<&[Slot]> {
        self.pending_damage_targets.as_ref().filter(|pending| pending.ready).map(|pending| pending.selected.as_slice())
    }

    pub(super) fn legacy_damage_targets(&mut self, side: usize, choices: &[usize]) -> Result<(), String> {
        let view = self.damage_targets_view().ok_or("damage selection is absent")?;
        for &index in choices {
            let target = *view.targets.get(index).ok_or("invalid damage recipient")?;
            self.advance(side, Action::SelectDamageTarget { target })?;
        }
        self.advance(side, Action::ConfirmDamageTargets).map(|_| ())
    }

    pub(super) fn legacy_distributed_damage(&mut self, side: usize, choices: &[serde_json::Value]) -> Result<(), String> {
        let pending = self.pending_damage_targets.as_ref().ok_or("damage selection is absent")?;
        if !pending.spread.allow_repeat { return Err("damage selection does not allow distribution".into()); }
        let view = self.damage_targets_view().ok_or("damage selection is absent")?;
        let mut selected = Vec::new();
        for choice in choices {
            let [index, count]: [usize; 2] = serde_json::from_value(choice.clone()).map_err(|_| "invalid damage distribution")?;
            if count == 0 || count > view.required { return Err("invalid damage distribution count".into()); }
            let target = *view.targets.get(index).ok_or("invalid damage distribution target")?;
            selected.extend(std::iter::repeat_n(target, count));
            if selected.len() > view.required { return Err("too many distributed hits".into()); }
        }
        if selected.len() != view.required { return Err("missing distributed hits".into()); }
        for target in selected { self.advance(side, Action::SelectDamageTarget { target })?; }
        self.advance(side, Action::ConfirmDamageTargets).map(|_| ())
    }
}
