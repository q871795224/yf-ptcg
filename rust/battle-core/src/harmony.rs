//! Harmonics optionally attaches a second Energy to the same Pokémon.
use super::*;

impl Battle {
    fn harmony_eligible(&self) -> Vec<usize> {
        self.players[self.acting].hand.iter().enumerate().filter_map(|(index, uid)| {
            (self.rules.is_energy(uid)
                && !(self.card_locks[self.acting][1] == Some(self.turn)
                    && self.rules.card_kinds.get(uid) == Some(&zone::CardKind::SpecialEnergy)))
                .then_some(index)
        }).collect()
    }

    pub(super) fn harmony_actions(&self, actions: &mut Vec<Action>) {
        if self.pending_harmony.is_none() { return; }
        actions.push(Action::ChooseHarmonyEnergy { index: None });
        actions.extend(self.harmony_eligible().into_iter().map(|index| Action::ChooseHarmonyEnergy { index: Some(index) }));
    }

    pub(super) fn advance_harmony(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        let Action::ChooseHarmonyEnergy { index } = action else { return Err("invalid Harmonics choice".into()); };
        if index.is_some_and(|index| !self.harmony_eligible().contains(&index)) { return Err("Harmonics Energy is unavailable".into()); }
        let target = self.pending_harmony.take().ok_or("Harmonics target is absent")?;
        self.phase = Phase::Main;
        let Some(index) = index else { return Ok(()); };
        let player = &mut self.players[self.acting];
        let uid = player.remove_hand(index);
        let pokemon = player.slot_mut(target)?;
        pokemon.energy.push(uid.clone());
        events.push(Event::Attached { side: self.acting, uid: uid.clone(), pokemon: pokemon.uid.clone() });
        self.after_energy_from_hand(target, &uid, events);
        if self.pending_energy_evolution.is_some() { self.phase = Phase::EnergyEvolutionChoice; }
        if self.rules.special_energy.get(&uid) == Some(&special_energy::Special::Warp)
            && target == Slot::Active && !self.players[self.acting].bench.is_empty()
        {
            self.phase = Phase::WarpEnergyChoice;
        }
        if self.ongoing && self.side_field(self.acting).any(|pokemon| self.is_knocked_out(pokemon)) {
            self.return_to_main = true;
            self.check_knockouts(events);
        }
        Ok(())
    }

    pub(super) fn legacy_harmony(&self, choices: &[usize]) -> Result<Action, String> {
        match choices {
            [] => Ok(Action::ChooseHarmonyEnergy { index: None }),
            [choice] => Ok(Action::ChooseHarmonyEnergy {
                index: Some(*self.harmony_eligible().get(*choice).ok_or("invalid Harmonics Energy")?),
            }),
            _ => Err("Harmonics permits at most one Energy".into()),
        }
    }
}
