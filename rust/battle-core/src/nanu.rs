//! Nanu swaps a field Pokémon for a Dark Basic from the discard pile.
use super::*;

#[derive(Clone)]
pub(super) struct Pending {
    uid: String,
    target: Option<Slot>,
}

#[derive(Debug, Serialize)]
pub(super) struct View {
    targets: Vec<Slot>,
    target: Option<Slot>,
    eligible: Vec<usize>,
}

impl Battle {
    fn nanu_candidates(&self) -> Vec<usize> {
        self.players[self.acting].discard.iter().enumerate()
            .filter(|(_, uid)| self.rules.is_basic(uid)
                && self.rules.pokemon.get(*uid).is_some_and(|pokemon| pokemon.element == Element::D))
            .map(|(index, _)| index).collect()
    }

    pub(super) fn can_play_nanu(&self) -> bool {
        self.supporter_available() && !self.nanu_candidates().is_empty()
            && lifecycle::player_slots(&self.players[self.acting]).next().is_some()
    }

    pub(super) fn start_nanu(&mut self, uid: String, target: Option<Slot>) -> Result<(), String> {
        if target.is_some() || !self.players[self.acting].has_trainer(&uid) || !self.can_play_nanu() {
            return Err("Nanu requires a field Pokémon and a Dark Basic in the discard pile".into());
        }
        self.pending_nanu = Some(Pending { uid, target: None });
        self.phase = Phase::NanuTarget;
        Ok(())
    }

    pub(super) fn nanu_view(&self) -> Option<View> {
        let pending = self.pending_nanu.as_ref()?;
        Some(View { targets: lifecycle::player_slots(&self.players[self.acting]).collect(),
            target: pending.target, eligible: self.nanu_candidates() })
    }

    pub(super) fn nanu_actions(&self, actions: &mut Vec<Action>) {
        let Some(view) = self.nanu_view() else { return; };
        if self.phase == Phase::NanuTarget {
            actions.extend(view.targets.into_iter().map(|target| Action::ChooseNanuTarget { target }));
            actions.push(Action::CancelTrainer);
        } else {
            actions.extend(view.eligible.into_iter().map(|index| Action::ChooseNanuReplacement { index }));
        }
    }

    pub(super) fn advance_nanu(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        let mut legal = Vec::new();
        self.nanu_actions(&mut legal);
        if !legal.contains(&action) { return Err("invalid Nanu choice".into()); }
        match action {
            Action::CancelTrainer => {
                self.pending_nanu = None;
                self.supporter_name = None;
                self.phase = Phase::Main;
            }
            Action::ChooseNanuTarget { target } => {
                self.pending_nanu.as_mut().expect("Nanu is pending").target = Some(target);
                self.phase = Phase::NanuReplacement;
            }
            Action::ChooseNanuReplacement { index } => {
                let pending = self.pending_nanu.take().expect("Nanu is pending");
                let player = &mut self.players[self.acting];
                let card = player.take_hand(&pending.uid)?;
                let replacement = player.discard.remove(index);
                let pokemon = player.slot_mut(pending.target.expect("Nanu target selected"))?;
                let mut old = std::mem::take(&mut pokemon.underneath);
                old.push(std::mem::replace(&mut pokemon.uid, replacement));
                player.discard_cards(old);
                player.discard_card(card);
                self.supporter_used = true;
                events.push(Event::TrainerPlayed { side: self.acting, uid: pending.uid });
                self.phase = Phase::Main;
                self.refresh_ability_suppression();
                self.return_to_main = true;
                self.check_knockouts(events);
            }
            _ => unreachable!(),
        }
        Ok(())
    }

    pub(super) fn legacy_nanu(&self, choices: &[usize]) -> Result<Action, String> {
        let [choice] = choices else { return Err("Nanu requires exactly one choice".into()); };
        let view = self.nanu_view().ok_or("Nanu is absent")?;
        if self.phase == Phase::NanuTarget {
            Ok(Action::ChooseNanuTarget { target: *view.targets.get(*choice).ok_or("invalid Nanu target")? })
        } else {
            Ok(Action::ChooseNanuReplacement { index: *view.eligible.get(*choice).ok_or("invalid Nanu replacement")? })
        }
    }
}
