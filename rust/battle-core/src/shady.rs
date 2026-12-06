//! Move one counter between any two Pokémon in play.
use super::*;

#[derive(Clone, Copy, Debug, Serialize, PartialEq, Eq)]
struct FieldSlot { side: usize, target: Slot }

#[derive(Clone)]
pub(super) struct Pending { actor: Slot, source: Option<FieldSlot> }

#[derive(Debug, Serialize)]
pub(super) struct View { sources: Vec<FieldSlot>, targets: Vec<FieldSlot>, source: Option<FieldSlot> }

impl Battle {
    fn shady_field(&self) -> Vec<FieldSlot> {
        (0..2).flat_map(|side| lifecycle::player_slots(&self.players[side]).map(move |target| FieldSlot { side, target })).collect()
    }

    pub(super) fn shady_has_sources(&self) -> bool {
        self.shady_field().into_iter().any(|slot| self.players[slot.side].slot(slot.target).is_some_and(|pokemon| pokemon.damage >= 10))
    }

    pub(super) fn start_shady(&mut self, actor: Slot) -> Result<(), String> {
        if !self.shady_has_sources() { return Err("Shady has no damaged Pokémon".into()); }
        self.pending_shady = Some(Pending { actor, source: None });
        self.phase = Phase::ShadySource;
        Ok(())
    }

    pub(super) fn shady_view(&self) -> Option<View> {
        let pending = self.pending_shady.as_ref()?;
        let field = self.shady_field();
        Some(View {
            sources: field.iter().copied().filter(|slot| self.players[slot.side].slot(slot.target).is_some_and(|pokemon| pokemon.damage >= 10)).collect(),
            targets: field.into_iter().filter(|slot| Some(*slot) != pending.source).collect(),
            source: pending.source,
        })
    }

    pub(super) fn shady_actions(&self, actions: &mut Vec<Action>) {
        let Some(view) = self.shady_view() else { return; };
        if view.source.is_none() {
            actions.extend(view.sources.into_iter().map(|slot| Action::ChooseShadySource { side: slot.side, target: slot.target }));
            actions.push(Action::CancelShady);
        } else {
            actions.extend(view.targets.into_iter().map(|slot| Action::ChooseShadyTarget { side: slot.side, target: slot.target }));
        }
    }

    pub(super) fn advance_shady(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        let mut legal = Vec::new(); self.shady_actions(&mut legal);
        if !legal.contains(&action) { return Err("invalid Shady choice".into()); }
        match action {
            Action::CancelShady => { self.pending_shady = None; self.phase = Phase::Main; }
            Action::ChooseShadySource { side, target } => {
                self.pending_shady.as_mut().expect("Shady is pending").source = Some(FieldSlot { side, target });
                self.phase = Phase::ShadyTarget;
            }
            Action::ChooseShadyTarget { side, target } => {
                let pending = self.pending_shady.take().expect("Shady is pending");
                let actor = self.players[self.acting].slot_mut(pending.actor)?;
                actor.ability_used_turn = Some(self.turn);
                events.push(Event::AbilityUsed { side: self.acting, pokemon: actor.uid.clone(), index: 0 });
                if side == self.acting || !self.opposing_counters_blocked(side, target) {
                    let source = pending.source.expect("source is chosen");
                    self.players[source.side].slot_mut(source.target)?.damage -= 10;
                    let recipient = self.players[side].slot_mut(target)?;
                    recipient.damage = recipient.damage.saturating_add(10);
                    events.push(Event::Counters { side, target, amount: 10 });
                }
                self.phase = Phase::Main;
                if self.players.iter().any(|player| player.active.iter().chain(&player.bench).any(|pokemon| self.is_knocked_out(pokemon))) {
                    self.return_to_main = true;
                    self.check_knockouts(events);
                }
            }
            _ => unreachable!(),
        }
        Ok(())
    }
}
