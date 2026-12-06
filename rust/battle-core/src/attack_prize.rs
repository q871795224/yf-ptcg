//! Choose and take one of the attacker's prizes as an attack effect.
use super::*;

#[derive(Clone)]
pub(super) struct Pending {
    index: usize,
    target: Slot,
    pub(super) slot: Option<usize>,
}

impl Battle {
    pub(super) fn start_attack_prize(&mut self, index: usize, target: Slot) -> Result<(), String> {
        if !self.players[self.acting].prizes.iter().any(Option::is_some) { return Err("no prize remains".into()); }
        self.pending_attack_prize = Some(Pending { index, target, slot: None });
        self.phase = Phase::AttackPrize;
        Ok(())
    }

    pub(super) fn attack_prize_actions(&self, actions: &mut Vec<Action>) {
        if self.pending_attack_prize.is_none() { return; }
        actions.extend(self.players[self.acting].prizes.iter().enumerate()
            .filter(|(_, prize)| prize.is_some()).map(|(slot, _)| Action::ChooseAttackPrize { slot }));
    }

    pub(super) fn advance_attack_prize(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        let mut legal = Vec::new(); self.attack_prize_actions(&mut legal);
        if !legal.contains(&action) { return Err("invalid attack prize choice".into()); }
        let Action::ChooseAttackPrize { slot } = action else { unreachable!() };
        let pending = self.pending_attack_prize.as_mut().expect("attack prize exists");
        pending.slot = Some(slot);
        let (index, target) = (pending.index, pending.target);
        self.phase = Phase::Main;
        self.attack(index, target, &[], &[], None, None, events)
    }

    pub(super) fn legacy_attack_prize(&self, choices: &[usize]) -> Result<Action, String> {
        let [choice] = choices else { return Err("attack needs one prize choice".into()); };
        let player = &self.players[self.acting];
        let id = player.prize_order.get(*choice).map(|(id, _)| *id).ok_or("invalid legacy attack prize")?;
        let slot = player.prize_ids.iter().position(|candidate| *candidate == Some(id)).ok_or("legacy prize identity is absent")?;
        Ok(Action::ChooseAttackPrize { slot })
    }
}
