//! Exchange one attached Energy card for a basic Energy from the private deck.

use super::*;

#[derive(Clone)]
pub(super) struct Pending {
    uid: String,
    energy: Option<(Slot, usize)>,
}

#[derive(Debug, Serialize)]
pub(super) struct View {
    source: Slot,
    energy_index: usize,
    deck: Vec<String>,
    eligible: Vec<usize>,
}

impl Battle {
    pub(super) fn legacy_brush_choice(&self, choices: &[usize]) -> Result<Action, String> {
        match self.phase {
            Phase::BrushEnergy => {
                let [choice] = choices else {
                    return Err("Rainbow Brush needs one attached Energy".into());
                };
                let mut actions = Vec::new();
                self.brush_actions(&mut actions);
                actions
                    .into_iter()
                    .filter(|action| matches!(action, Action::ChooseBrushEnergy { .. }))
                    .nth(*choice)
                    .ok_or("invalid Rainbow Brush Energy choice".into())
            }
            Phase::BrushReplacement => {
                if choices.len() > 1 {
                    return Err("Rainbow Brush searches for at most one Energy".into());
                }
                let eligible = self.brush_view().ok_or("brush search is absent")?.eligible;
                let index = choices
                    .first()
                    .map(|&choice| {
                        eligible
                            .get(choice)
                            .copied()
                            .ok_or("invalid Rainbow Brush search choice")
                    })
                    .transpose()?;
                Ok(Action::ChooseBrushReplacement { index })
            }
            _ => Err("Rainbow Brush choice is absent".into()),
        }
    }
    pub(super) fn can_brush(&self) -> bool {
        self.side_field(self.acting)
            .any(|slot| !slot.energy.is_empty())
            && self.players[self.acting]
                .deck
                .iter()
                .any(|uid| self.rules.basic_energy.contains_key(uid))
    }

    pub(super) fn start_brush(&mut self, uid: String, target: Option<Slot>) -> Result<(), String> {
        if target.is_some() || !self.players[self.acting].hand.contains(&uid) || !self.can_brush() {
            return Err(
                "Rainbow Brush requires attached Energy and basic Energy in the deck".into(),
            );
        }
        self.pending_brush = Some(Pending { uid, energy: None });
        self.phase = Phase::BrushEnergy;
        Ok(())
    }

    pub(super) fn brush_view(&self) -> Option<View> {
        let (source, energy_index) = self.pending_brush.as_ref()?.energy?;
        let deck = &self.players[self.acting].deck;
        Some(View {
            source,
            energy_index,
            deck: deck.iter().cloned().collect(),
            eligible: deck
                .iter()
                .enumerate()
                .filter(|(_, uid)| self.rules.basic_energy.contains_key(*uid))
                .map(|(index, _)| index)
                .collect(),
        })
    }

    pub(super) fn brush_actions(&self, actions: &mut Vec<Action>) {
        if self.phase == Phase::BrushEnergy {
            let own = &self.players[self.acting];
            for source in lifecycle::player_slots(own) {
                let pokemon = own.slot(source).expect("field slot exists");
                actions.extend(
                    (0..pokemon.energy.len())
                        .map(|index| Action::ChooseBrushEnergy { source, index }),
                );
            }
            actions.push(Action::CancelTrainer);
        } else if let Some(view) = self.brush_view() {
            actions.extend(
                view.eligible
                    .into_iter()
                    .map(|index| Action::ChooseBrushReplacement { index: Some(index) }),
            );
            actions.push(Action::ChooseBrushReplacement { index: None });
        }
    }

    pub(super) fn advance_brush(
        &mut self,
        action: Action,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let mut legal = Vec::new();
        self.brush_actions(&mut legal);
        if !legal.contains(&action) {
            return Err("unavailable Rainbow Brush choice".into());
        }
        match action {
            Action::CancelTrainer => {
                self.pending_brush = None;
                self.phase = Phase::Main;
            }
            Action::ChooseBrushEnergy { source, index } => {
                self.pending_brush.as_mut().expect("brush started").energy = Some((source, index));
                self.phase = Phase::BrushReplacement;
            }
            Action::ChooseBrushReplacement { index } => {
                let pending = self.pending_brush.take().expect("brush started");
                let player = &mut self.players[self.acting];
                let card = player.take_hand(&pending.uid)?;
                if let Some(index) = index {
                    let replacement = player.deck.remove(index).expect("validated deck index");
                    let (source, index) = pending.energy.expect("Energy chosen");
                    let energy = &mut player.slot_mut(source)?.energy[index];
                    let old = std::mem::replace(energy, replacement);
                    player.deck.push_back(old);
                }
                self.random.shuffle(&mut player.deck);
                player.discard_card(card);
                events.push(Event::TrainerPlayed {
                    side: self.acting,
                    uid: pending.uid,
                });
                self.phase = Phase::Main;
            }
            _ => unreachable!(),
        }
        Ok(())
    }
}
