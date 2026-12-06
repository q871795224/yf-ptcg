//! Resolve an attack's optional Stadium discard before committing the attack.
use super::*;

#[derive(Clone)]
pub(super) struct Pending {
    index: usize,
    target: Slot,
    pub(super) discard: bool,
    can_cancel: bool,
}

impl Battle {
    pub(super) fn start_optional_stadium(&mut self, index: usize, target: Slot) -> Result<(), String> {
        let attacker = self.players[self.acting].active.as_ref().ok_or("attacker is absent")?;
        self.pending_optional_stadium = Some(Pending { index, target, discard: false,
            can_cancel: !attacker.attack_committed(index, self.turn) });
        self.phase = Phase::OptionalStadium;
        Ok(())
    }

    pub(super) fn optional_stadium_actions(&self, actions: &mut Vec<Action>) {
        let Some(pending) = &self.pending_optional_stadium else { return; };
        actions.push(Action::ChooseOptionalStadium { discard: false });
        actions.push(Action::ChooseOptionalStadium { discard: true });
        if pending.can_cancel { actions.push(Action::CancelAttack); }
    }

    pub(super) fn advance_optional_stadium(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        let mut legal = Vec::new();
        self.optional_stadium_actions(&mut legal);
        if !legal.contains(&action) { return Err("invalid optional Stadium choice".into()); }
        if action == Action::CancelAttack {
            self.pending_optional_stadium = None;
            self.phase = Phase::Main;
            return Ok(());
        }
        let Action::ChooseOptionalStadium { discard } = action else { unreachable!() };
        let pending = self.pending_optional_stadium.as_mut().expect("Stadium choice exists");
        pending.discard = discard;
        let (index, target) = (pending.index, pending.target);
        self.phase = Phase::Main;
        self.attack(index, target, &[], &[], None, None, events)
    }
}
