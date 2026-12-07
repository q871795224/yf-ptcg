//! Damage Mover moves three counters, or all counters if the source has fewer.
use super::*;

#[derive(Clone)]
pub(super) struct Pending {
    uid: String,
    source: Option<Slot>,
}

#[derive(Debug, Serialize)]
pub(super) struct View { sources: Vec<Slot>, targets: Vec<Slot>, source: Option<Slot> }

impl Battle {
    pub(super) fn can_move_counters(&self) -> bool {
        let player = &self.players[self.acting];
        player.active.iter().chain(&player.bench).count() > 1
            && player.active.iter().chain(&player.bench).any(|pokemon| pokemon.damage >= 10)
    }

    pub(super) fn start_counter_move(&mut self, uid: String, target: Option<Slot>) -> Result<(), String> {
        if target.is_some() || !self.players[self.acting].hand.contains(&uid) || !self.can_move_counters() {
            return Err("Damage Mover needs a damaged source and another Pokémon".into());
        }
        self.pending_counter_move = Some(Pending { uid, source: None });
        self.phase = Phase::CounterMoveSource;
        Ok(())
    }

    pub(super) fn counter_move_view(&self) -> Option<View> {
        let pending = self.pending_counter_move.as_ref()?;
        let player = &self.players[self.acting];
        let mut sources: Vec<_> = lifecycle::player_slots(player)
            .filter(|&slot| player.slot(slot).is_some_and(|pokemon| pokemon.damage >= 10))
            .collect();
        // Preserve the source indices used by earlier battle journals.
        sources.sort_by_key(|&slot| player.slot(slot).is_some_and(|pokemon| pokemon.damage < 30));
        Some(View {
            sources,
            targets: lifecycle::player_slots(player).filter(|target| Some(*target) != pending.source).collect(),
            source: pending.source,
        })
    }

    pub(super) fn counter_move_actions(&self, actions: &mut Vec<Action>) {
        let Some(view) = self.counter_move_view() else { return; };
        if view.source.is_none() {
            actions.extend(view.sources.into_iter().map(|source| Action::ChooseCounterSource { source }));
            actions.push(Action::CancelCounterMove);
        } else {
            actions.extend(view.targets.into_iter().map(|target| Action::ChooseCounterTarget { target }));
        }
    }

    pub(super) fn advance_counter_move(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        let mut legal = Vec::new(); self.counter_move_actions(&mut legal);
        if !legal.contains(&action) { return Err("unavailable counter movement choice".into()); }
        match action {
            Action::CancelCounterMove => { self.pending_counter_move = None; self.phase = Phase::Main; }
            Action::ChooseCounterSource { source } => {
                self.pending_counter_move.as_mut().expect("counter movement exists").source = Some(source);
                self.phase = Phase::CounterMoveTarget;
            }
            Action::ChooseCounterTarget { target } => {
                let pending = self.pending_counter_move.take().expect("counter movement exists");
                let player = &mut self.players[self.acting];
                let card = player.take_hand(&pending.uid)?;
                let source = player.slot_mut(pending.source.expect("source was chosen"))?;
                let moved = (source.damage / 10).min(3) * 10;
                source.damage -= moved;
                let pokemon = player.slot_mut(target)?;
                pokemon.damage = pokemon.damage.saturating_add(moved);
                player.discard_card(card);
                events.push(Event::TrainerPlayed { side: self.acting, uid: pending.uid });
                self.phase = Phase::Main;
                self.return_to_main = true;
                self.check_knockouts(events);
            }
            _ => unreachable!(),
        }
        Ok(())
    }

    pub(super) fn legacy_counter_move(&self, choices: &[usize]) -> Result<Action, String> {
        let [index] = choices else { return Err("counter movement needs one Pokémon".into()); };
        let view = self.counter_move_view().ok_or("counter movement is absent")?;
        if view.source.is_none() {
            Ok(Action::ChooseCounterSource { source: *view.sources.get(*index).ok_or("invalid counter source")? })
        } else {
            Ok(Action::ChooseCounterTarget { target: *view.targets.get(*index).ok_or("invalid counter target")? })
        }
    }
}
