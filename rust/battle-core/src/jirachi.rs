//! Wish Upon a Star interrupts a normal prize take before its continuation.
use super::*;

#[derive(Clone)]
pub(super) struct Pending {
    pub(super) owner: usize,
    pub(super) uid: String,
    pub(super) remaining: usize,
}

impl Battle {
    pub(super) fn continue_prizes(&mut self, side: usize, remaining: usize, events: &mut Vec<Event>) {
        let left = self.players[side].prizes.iter().flatten().count();
        if self.ongoing && (left == 0 || remaining == 0) {
            self.resume_after_prizes(events);
        } else if left == 0 {
            self.win(WinReason::Prizes, events);
        } else if remaining == 0 {
            self.after_prizes(events);
        } else {
            self.phase = Phase::TakePrize { remaining };
        }
    }

    pub(super) fn advance_jirachi(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        let Action::ChooseJirachiPrize { use_ability } = action else { return Err("Jirachi requires a yes/no choice".into()); };
        let pending = self.pending_jirachi.take().ok_or("Jirachi prize choice is absent")?;
        if use_ability {
            if pending.owner != self.acting || self.players[pending.owner].bench.len() >= self.bench_limit(pending.owner) {
                return Err("Jirachi cannot enter the Bench".into());
            }
            let index = self.players[pending.owner].hand.len().checked_sub(1).ok_or("Jirachi left the hand")?;
            if self.players[pending.owner].hand[index] != pending.uid { return Err("Jirachi left the hand".into()); }
            self.players[pending.owner].preferred_hand = Some(index);
            let bench = self.players[pending.owner].bench.len();
            self.place_basic(pending.uid, Slot::Bench { index: bench }, events)?;
        }
        self.continue_prizes(pending.owner, pending.remaining + usize::from(use_ability), events);
        Ok(())
    }
}
