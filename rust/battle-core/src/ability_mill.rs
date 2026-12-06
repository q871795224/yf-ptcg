//! View and discard the library top, then attach Energy without hand-attachment triggers.

use super::*;

#[derive(Clone, Copy, Debug, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
pub(super) enum Mode { FireSelf, TopBasic, DiscardBasic }

#[derive(Clone)]
pub(super) struct Pending {
    source: Slot,
    count: usize,
    mode: Mode,
}

#[derive(Debug, Serialize)]
pub(super) struct View {
    source: Slot,
    top: Vec<String>,
    energy: Vec<String>,
}

impl Battle {
    pub(super) fn can_mill_ability(&self, source: Slot, index: usize) -> bool {
        let Some(pokemon) = self.players[self.acting].slot(source) else { return false; };
        match &self.rules.pokemon[&pokemon.uid].ability {
            Some(Ability::MillAttach { trigger, once, .. }) => index == 0
                && (*trigger == AbilityTrigger::Normal || *trigger == AbilityTrigger::Active && source == Slot::Active)
                && (!once || pokemon.ability_used_turn != Some(self.turn))
                && !self.players[self.acting].deck.is_empty(),
            _ => false,
        }
    }

    pub(super) fn start_mill_ability(&mut self, source: Slot) -> Result<(), String> {
        let pokemon = self.players[self.acting].slot(source).ok_or("ability source is absent")?;
        let Some(Ability::MillAttach { count, mode, .. }) = &self.rules.pokemon[&pokemon.uid].ability else {
            return Err("mill ability rule is absent".into());
        };
        if *count == 0 || self.players[self.acting].deck.is_empty() { return Err("mill ability has no cards to view".into()); }
        self.pending_mill_ability = Some(Pending { source, count: *count, mode: *mode });
        self.phase = Phase::AbilityMillPeek;
        Ok(())
    }

    fn mill_energy_candidates(&self, pending: &Pending) -> Vec<usize> {
        let player = &self.players[self.acting];
        player.discard.iter().chain(player.deck.iter().take(pending.count)).enumerate()
            .filter(|(_, uid)| self.rules.basic_energy.contains_key(*uid)).map(|(index, _)| index).collect()
    }

    pub(super) fn mill_ability_view(&self) -> Option<View> {
        let pending = self.pending_mill_ability.as_ref()?;
        let player = &self.players[self.acting];
        let projected: Vec<_> = player.discard.iter().chain(player.deck.iter().take(pending.count)).collect();
        Some(View { source: pending.source, top: player.deck.iter().take(pending.count).cloned().collect(),
            energy: if pending.mode == Mode::DiscardBasic {
                self.mill_energy_candidates(pending).into_iter().map(|index| projected[index].clone()).collect()
            } else { Vec::new() },
        })
    }

    pub(super) fn mill_ability_actions(&self, actions: &mut Vec<Action>) {
        let Some(pending) = &self.pending_mill_ability else { return; };
        match self.phase {
            Phase::AbilityMillPeek => actions.push(Action::ConfirmAbilityMill),
            Phase::AbilityMillEnergy => actions.extend((0..self.mill_energy_candidates(pending).len())
                .map(|index| Action::ChooseAbilityMillEnergy { index })),
            Phase::AbilityMillTarget => actions.extend(lifecycle::player_slots(&self.players[self.acting])
                .map(|target| Action::ChooseAbilityMillTarget { target })),
            _ => {},
        }
    }

    pub(super) fn advance_mill_ability(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        let mut legal = Vec::new();
        self.mill_ability_actions(&mut legal);
        if !legal.contains(&action) { return Err("unavailable mill ability choice".into()); }
        let pending = self.pending_mill_ability.as_ref().expect("mill choice exists");
        match action {
            Action::ConfirmAbilityMill => {
                if pending.mode == Mode::DiscardBasic && !self.mill_energy_candidates(pending).is_empty() {
                    self.phase = Phase::AbilityMillEnergy;
                } else if pending.mode == Mode::TopBasic && self.players[self.acting].deck.front()
                    .is_some_and(|uid| self.rules.basic_energy.contains_key(uid)) {
                    self.phase = Phase::AbilityMillTarget;
                } else { self.finish_mill_ability(None, None, events)?; }
            }
            Action::ChooseAbilityMillEnergy { index } => {
                let index = self.mill_energy_candidates(pending)[index];
                self.finish_mill_ability(Some(index), None, events)?;
            }
            Action::ChooseAbilityMillTarget { target } => self.finish_mill_ability(None, Some(target), events)?,
            _ => unreachable!(),
        }
        Ok(())
    }

    fn finish_mill_ability(&mut self, energy: Option<usize>, target: Option<Slot>, events: &mut Vec<Event>) -> Result<(), String> {
        let pending = self.pending_mill_ability.take().expect("mill ability exists");
        let player = &mut self.players[self.acting];
        let old_discard = player.discard.len();
        let top: Vec<_> = player.deck.drain(..pending.count.min(player.deck.len())).collect();
        let fire: Vec<_> = top.iter().enumerate().filter(|(_, uid)| self.rules.unattached_energy(uid)
            .is_ok_and(|(element, _)| element == Element::R)).map(|(index, _)| old_discard + index).collect();
        player.discard_cards(top);
        let (indices, target) = match pending.mode {
            Mode::FireSelf => (fire, pending.source),
            Mode::TopBasic => (if target.is_some() { vec![old_discard] } else { Vec::new() }, target.unwrap_or(pending.source)),
            Mode::DiscardBasic => (energy.into_iter().collect(), pending.source),
        };
        let cards: Vec<_> = indices.iter().map(|&index| player.discard[index].clone()).collect();
        for index in indices.into_iter().rev() { player.discard.remove(index); }
        player.slot_mut(target)?.energy.extend(cards);
        let source = player.slot_mut(pending.source)?;
        source.ability_used_turn = Some(self.turn);
        events.push(Event::AbilityUsed { side: self.acting, pokemon: source.uid.clone(), index: 0 });
        self.phase = Phase::Main;
        Ok(())
    }
}
