//! Culling keeps three chosen Benched Pokémon and discards the others.
use super::*;

impl Battle {
    pub(super) fn start_culling(&mut self, source: Slot) -> Result<(), String> {
        if self.players[self.acting].bench.len() <= 3 { return Err("Culling needs more than three Benched Pokémon".into()); }
        self.pending_culling = Some(source);
        self.phase = Phase::CullingBench;
        Ok(())
    }

    pub(super) fn culling_actions(&self, actions: &mut Vec<Action>) {
        if self.pending_culling.is_none() { return; }
        let count = self.players[self.acting].bench.len();
        for first in 0..count {
            for second in first + 1..count {
                for third in second + 1..count { actions.push(Action::KeepCullingBench { indices: vec![first, second, third] }); }
            }
        }
        actions.push(Action::CancelCulling);
    }

    pub(super) fn advance_culling(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        if action == Action::CancelCulling { self.pending_culling = None; self.phase = Phase::Main; return Ok(()); }
        let Action::KeepCullingBench { mut indices } = action else { return Err("invalid Culling choice".into()); };
        indices.sort_unstable();
        let mut legal = Vec::new(); self.culling_actions(&mut legal);
        if !legal.contains(&Action::KeepCullingBench { indices: indices.clone() }) { return Err("invalid Culling targets".into()); }
        let source = self.pending_culling.take().ok_or("Culling is absent")?;
        let own = &mut self.players[self.acting];
        let uid = own.slot(source).ok_or("Culling source is absent")?.uid.clone();
        let mut kept = Vec::new();
        for (index, mut pokemon) in std::mem::take(&mut own.bench).into_iter().enumerate() {
            if indices.contains(&index) {
                if source == (Slot::Bench { index }) { pokemon.ability_used_turn = Some(self.turn); }
                kept.push(pokemon);
            } else {
                own.discard_cards(pokemon.underneath);
                own.discard_card(pokemon.uid);
                own.discard_cards(pokemon.energy);
                own.discard_cards(pokemon.tool.into_iter().chain(pokemon.extra_tools));
            }
        }
        own.bench = kept;
        if source == Slot::Active { own.slot_mut(source)?.ability_used_turn = Some(self.turn); }
        events.push(Event::AbilityUsed { side: self.acting, pokemon: uid, index: 0 });
        self.phase = Phase::Main;
        Ok(())
    }
}
