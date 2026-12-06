//! Energy Bomb discards its source's Energy, then accelerates Energy and knocks it out.
use super::*;

#[derive(Clone, Debug, Serialize)]
#[serde(tag = "kind", rename_all = "snake_case")]
enum Origin { Discard { index: usize }, Source { index: usize } }

#[derive(Clone, Debug, Serialize)]
struct Entry { uid: String, origin: Origin }

#[derive(Clone)]
pub(super) struct Pending {
    source: Slot,
    entries: Vec<Entry>,
    targets: Vec<Slot>,
    selected: Vec<usize>,
    assigned: Vec<Slot>,
}

#[derive(Debug, Serialize)]
pub(super) struct View { entries: Vec<Entry>, targets: Vec<Slot>, selected: Vec<usize>, assigned: Vec<Slot>, max: usize }

impl Battle {
    pub(super) fn start_energy_bomb(&mut self, source: Slot, events: &mut Vec<Event>) -> Result<(), String> {
        let own = &self.players[self.acting];
        let pokemon = own.slot(source).ok_or("Energy Bomb source is absent")?;
        let mut entries: Vec<_> = own.discard.iter().enumerate().filter(|(_, uid)| self.rules.is_energy(uid))
            .map(|(index, uid)| Entry { uid: uid.clone(), origin: Origin::Discard { index } }).collect();
        entries.extend(pokemon.energy.iter().enumerate().map(|(index, uid)| Entry { uid: uid.clone(), origin: Origin::Source { index } }));
        let targets = lifecycle::player_slots(own).filter(|&slot| own.slot(slot).is_some_and(|pokemon|
            !matches!(self.rules.pokemon[&pokemon.uid].mechanic, Mechanic::GX | Mechanic::EX))).collect::<Vec<_>>();
        let empty = entries.is_empty() || targets.is_empty();
        self.pending_energy_bomb = Some(Pending { source, entries, targets, selected: Vec::new(), assigned: Vec::new() });
        if empty { self.finish_energy_bomb(events) } else { self.phase = Phase::EnergyBombSelect; Ok(()) }
    }

    pub(super) fn energy_bomb_view(&self) -> Option<View> {
        let pending = self.pending_energy_bomb.as_ref()?;
        Some(View { entries: pending.entries.clone(), targets: pending.targets.clone(),
            selected: pending.selected.clone(), assigned: pending.assigned.clone(), max: pending.entries.len().min(5) })
    }

    pub(super) fn energy_bomb_actions(&self, actions: &mut Vec<Action>) {
        let Some(pending) = &self.pending_energy_bomb else { return; };
        if self.phase == Phase::EnergyBombSelect {
            actions.extend(pending.selected.iter().map(|&index| Action::UnselectBombEnergy { index }));
            if pending.selected.len() < pending.entries.len().min(5) {
                actions.extend((0..pending.entries.len()).filter(|index| !pending.selected.contains(index)).map(|index| Action::SelectBombEnergy { index }));
            }
            actions.push(Action::ConfirmBombEnergy);
            actions.push(Action::CancelBomb);
        } else {
            actions.extend(pending.targets.iter().copied().map(|target| Action::AssignBombEnergy { target }));
        }
    }

    pub(super) fn advance_energy_bomb(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        let mut legal = Vec::new(); self.energy_bomb_actions(&mut legal);
        if !legal.contains(&action) { return Err("invalid Energy Bomb choice".into()); }
        if action == Action::CancelBomb { self.pending_energy_bomb = None; self.phase = Phase::Main; return Ok(()); }
        let pending = self.pending_energy_bomb.as_mut().expect("Energy Bomb choice exists");
        match action {
            Action::SelectBombEnergy { index } => pending.selected.push(index),
            Action::UnselectBombEnergy { index } => pending.selected.retain(|&entry| entry != index),
            Action::ConfirmBombEnergy if !pending.selected.is_empty() => self.phase = Phase::EnergyBombTarget,
            Action::ConfirmBombEnergy => return self.finish_energy_bomb(events),
            Action::AssignBombEnergy { target } => {
                pending.assigned.push(target);
                if pending.assigned.len() == pending.selected.len() { return self.finish_energy_bomb(events); }
            }
            _ => unreachable!(),
        }
        Ok(())
    }

    fn finish_energy_bomb(&mut self, events: &mut Vec<Event>) -> Result<(), String> {
        let pending = self.pending_energy_bomb.take().ok_or("Energy Bomb is absent")?;
        let source = self.players[self.acting].slot(pending.source).ok_or("Energy Bomb source is absent")?;
        let hp = self.rules.hp(source);
        let pokemon = source.uid.clone();
        let own = &mut self.players[self.acting];
        let source = own.slot_mut(pending.source)?;
        source.ability_used_turn = Some(self.turn);
        source.damage = hp.saturating_add(10000);
        let energy = std::mem::take(&mut source.energy);
        let mut source_indices = Vec::new();
        for uid in energy {
            let index = (!own.prism_stars.contains(&uid)).then_some(own.discard.len());
            own.discard_card(uid);
            source_indices.push(index);
        }
        let mut chosen = Vec::new();
        for (&selected, &target) in pending.selected.iter().zip(&pending.assigned) {
            let entry = &pending.entries[selected];
            let index = match entry.origin { Origin::Discard { index } => Some(index), Origin::Source { index } => source_indices[index] };
            if let Some(index) = index { chosen.push((index, target)); }
        }
        let cards: Vec<_> = chosen.iter().map(|(index, _)| own.discard[*index].clone()).collect();
        let mut remove: Vec<_> = chosen.iter().map(|(index, _)| *index).collect();
        remove.sort_unstable();
        for index in remove.into_iter().rev() { own.discard.remove(index); }
        for ((_, target), uid) in chosen.into_iter().zip(cards) { own.slot_mut(target)?.energy.push(uid); }
        events.push(Event::AbilityUsed { side: self.acting, pokemon, index: 0 });
        self.phase = Phase::Main;
        self.return_to_main = true;
        self.check_knockouts(events);
        Ok(())
    }

    pub(super) fn legacy_energy_bomb(&mut self, side: usize, choices: &[serde_json::Value]) -> Result<(), String> {
        let pending = self.pending_energy_bomb.as_ref().ok_or("Energy Bomb is absent")?;
        if self.phase == Phase::EnergyBombSelect {
            let indices: Vec<usize> = serde_json::from_value(serde_json::Value::Array(choices.to_vec())).map_err(|_| "invalid Energy Bomb selection")?;
            for index in indices { self.advance(side, Action::SelectBombEnergy { index })?; }
            return self.advance(side, Action::ConfirmBombEnergy).map(|_| ());
        }
        let mut assigned = vec![None; pending.selected.len()];
        for choice in choices {
            let [source, target]: [usize; 2] = serde_json::from_value(choice.clone()).map_err(|_| "invalid Energy Bomb assignment")?;
            let slot = *pending.targets.get(target).ok_or("invalid Energy Bomb target")?;
            if assigned.get_mut(source).ok_or("invalid Energy Bomb source")?.replace(slot).is_some() { return Err("duplicate Energy Bomb source".into()); }
        }
        for target in assigned { self.advance(side, Action::AssignBombEnergy { target: target.ok_or("missing Energy Bomb assignment")? })?; }
        Ok(())
    }
}
