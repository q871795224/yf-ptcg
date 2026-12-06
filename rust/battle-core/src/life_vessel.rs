//! Shedinja leaves play and becomes a physical Pokémon Tool on an ally.
use super::*;

impl Battle {
    pub(super) fn life_vessel_targets(&self, source: Slot) -> Vec<Slot> {
        let own = &self.players[self.acting];
        lifecycle::player_slots(own).filter(|&target| target != source && own.slot(target).is_some_and(|pokemon|
            !self.is_knocked_out(pokemon) && pokemon.tool_ids().count() < self.tool_limit(pokemon))).collect()
    }

    pub(super) fn start_life_vessel(&mut self, source: Slot) -> Result<(), String> {
        if self.life_vessel_targets(source).is_empty() { return Err("Life Vessel has no eligible target".into()); }
        self.pending_life_vessel = Some(source);
        self.phase = Phase::LifeVesselTarget;
        Ok(())
    }

    pub(super) fn life_vessel_actions(&self, actions: &mut Vec<Action>) {
        let Some(source) = self.pending_life_vessel else { return; };
        actions.extend(self.life_vessel_targets(source).into_iter().map(|target| Action::ChooseLifeVessel { target }));
        actions.push(Action::CancelLifeVessel);
    }

    pub(super) fn advance_life_vessel(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        let source = self.pending_life_vessel.ok_or("Life Vessel is absent")?;
        if action == Action::CancelLifeVessel {
            self.pending_life_vessel = None;
            self.phase = Phase::Main;
            return Ok(());
        }
        let Action::ChooseLifeVessel { target } = action else { return Err("invalid Life Vessel action".into()); };
        if !self.life_vessel_targets(source).contains(&target) { return Err("invalid Life Vessel target".into()); }
        let own = &mut self.players[self.acting];
        let pokemon = match source {
            Slot::Active => own.active.take().ok_or("Life Vessel source is absent")?,
            Slot::Bench { index } => own.bench.remove(index),
        };
        let target = match (source, target) {
            (Slot::Bench { index: from }, Slot::Bench { index: to }) if from < to => Slot::Bench { index: to - 1 },
            (_, target) => target,
        };
        own.discard_cards(pokemon.energy);
        own.discard_cards(pokemon.tool.into_iter().chain(pokemon.extra_tools));
        own.discard_cards(pokemon.underneath);
        let uid = pokemon.uid;
        own.slot_mut(target)?.add_tool(uid.clone());
        events.push(Event::AbilityUsed { side: self.acting, pokemon: uid, index: 0 });
        self.pending_life_vessel = None;
        self.phase = Phase::Main;
        if source == Slot::Active {
            self.return_to_main = true;
            self.check_knockouts(events);
        }
        Ok(())
    }
}
