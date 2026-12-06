//! Privately inspect one facedown opponent prize, then acknowledge its identity.
use super::*;

#[derive(Clone)]
pub(super) struct Pending {
    index: usize,
    target: Slot,
    slot: Option<usize>,
}

#[derive(Debug, Serialize)]
pub(super) struct View {
    eligible: Vec<usize>,
    #[serde(skip_serializing_if = "Option::is_none")]
    selected: Option<usize>,
    #[serde(skip_serializing_if = "Option::is_none")]
    card: Option<String>,
}

impl Battle {
    fn hidden_prize_slots(&self, side: usize) -> Vec<usize> {
        let player = &self.players[side];
        player.prizes.iter().zip(&player.prize_face_up).enumerate()
            .filter(|(_, (prize, face_up))| prize.is_some() && !**face_up)
            .map(|(slot, _)| slot).collect()
    }

    pub(super) fn has_hidden_prize(&self, side: usize) -> bool {
        !self.hidden_prize_slots(side).is_empty()
    }

    pub(super) fn start_prize_peek(&mut self, index: usize, target: Slot) -> Result<(), String> {
        if !self.has_hidden_prize(1 - self.acting) { return Err("opponent has no hidden prize".into()); }
        self.pending_prize_peek = Some(Pending { index, target, slot: None });
        self.phase = Phase::PrizePeekChoice;
        Ok(())
    }

    pub(super) fn prize_peek_view(&self) -> Option<View> {
        let pending = self.pending_prize_peek.as_ref()?;
        Some(View { eligible: self.hidden_prize_slots(1 - self.acting), selected: pending.slot,
            card: pending.slot.and_then(|slot| self.players[1 - self.acting].prizes[slot].clone()) })
    }

    pub(super) fn prize_peek_actions(&self, actions: &mut Vec<Action>) {
        let Some(view) = self.prize_peek_view() else { return; };
        if self.phase == Phase::PrizePeekChoice {
            actions.extend(view.eligible.into_iter().map(|slot| Action::ChoosePeekPrize { slot }));
        } else {
            actions.push(Action::ConfirmPeekPrize);
        }
    }

    pub(super) fn advance_prize_peek(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        let mut legal = Vec::new();
        self.prize_peek_actions(&mut legal);
        if !legal.contains(&action) { return Err("invalid prize inspection choice".into()); }
        let pending = self.pending_prize_peek.as_mut().expect("prize inspection exists");
        match action {
            Action::ChoosePeekPrize { slot } => { pending.slot = Some(slot); self.phase = Phase::PrizePeekConfirm; Ok(()) }
            Action::ConfirmPeekPrize => {
                let (index, target) = (pending.index, pending.target);
                self.phase = Phase::Main;
                self.attack(index, target, &[], &[], None, None, events)
            }
            _ => unreachable!(),
        }
    }

    pub(super) fn legacy_prize_peek(&self, choices: &[usize]) -> Result<Action, String> {
        if self.phase == Phase::PrizePeekConfirm {
            if !choices.is_empty() { return Err("prize reveal needs confirmation only".into()); }
            return Ok(Action::ConfirmPeekPrize);
        }
        let [index] = choices else { return Err("prize inspection needs one choice".into()); };
        let player = &self.players[1 - self.acting];
        let id = player.prize_order.iter().filter_map(|(id, _)| {
            player.prize_ids.iter().position(|candidate| *candidate == Some(*id))
                .filter(|&slot| !player.prize_face_up[slot]).map(|_| *id)
        }).nth(*index).ok_or("invalid legacy prize inspection")?;
        let slot = player.prize_ids.iter().position(|candidate| *candidate == Some(id))
            .ok_or("legacy prize identity is absent")?;
        Ok(Action::ChoosePeekPrize { slot })
    }
}
