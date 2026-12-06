//! An attack may offer its player a choice to draw up to a hand size.
use super::*;

#[derive(Clone)]
pub(super) struct Pending {
    index: usize,
    target: Slot,
    pub(super) draw: bool,
    can_cancel: bool,
}

impl Battle {
    pub(super) fn start_attack_draw(&mut self, index: usize, target: Slot) -> Result<(), String> {
        let attacker = self.players[self.acting].active.as_ref().ok_or("attacker is absent")?;
        self.pending_attack_draw = Some(Pending { index, target, draw: false,
            can_cancel: !attacker.attack_committed(index, self.turn) });
        self.phase = Phase::AttackDrawToHand;
        Ok(())
    }

    pub(super) fn attack_draw_actions(&self, actions: &mut Vec<Action>) {
        let Some(pending) = &self.pending_attack_draw else { return; };
        actions.extend([false, true].map(|draw| Action::ChooseAttackDraw { draw }));
        if pending.can_cancel { actions.push(Action::CancelAttack); }
    }

    pub(super) fn advance_attack_draw(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        let mut legal = Vec::new(); self.attack_draw_actions(&mut legal);
        if !legal.contains(&action) { return Err("invalid draw choice".into()); }
        if action == Action::CancelAttack {
            self.pending_attack_draw = None;
            self.phase = Phase::Main;
            return Ok(());
        }
        let Action::ChooseAttackDraw { draw } = action else { unreachable!() };
        let pending = self.pending_attack_draw.as_mut().expect("draw choice exists");
        pending.draw = draw;
        let (index, target) = (pending.index, pending.target);
        self.phase = Phase::Main;
        self.attack(index, target, &[], &[], None, None, events)
    }
}
