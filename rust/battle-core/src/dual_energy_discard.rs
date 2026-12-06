//! An attack chooses one attached Energy from each active Pokémon in order.
use super::*;

#[derive(Clone)]
pub(super) struct Pending {
    index: usize,
    target: Slot,
    pub(super) own: Option<usize>,
    pub(super) opponent: Option<usize>,
    can_cancel: bool,
    optional_own: bool,
}

impl Battle {
    pub(super) fn start_dual_energy(&mut self, index: usize, target: Slot, optional_own: bool, events: &mut Vec<Event>) -> Result<(), String> {
        let attacker = self.players[self.acting].active.as_ref().ok_or("attacker is absent")?;
        let can_cancel = !attacker.attack_committed(index, self.turn);
        let has_own = !attacker.energy.is_empty();
        let has_opponent = self.players[1 - self.acting].active.as_ref().is_some_and(|pokemon| !pokemon.energy.is_empty());
        self.pending_dual_energy = Some(Pending { index, target, own: None, opponent: None, can_cancel, optional_own });
        if has_own { self.phase = Phase::DualEnergyOwn; Ok(()) }
        else if has_opponent && !optional_own { self.phase = Phase::DualEnergyOpponent; Ok(()) }
        else { self.attack(index, target, &[], &[], None, None, events) }
    }

    pub(super) fn dual_energy_actions(&self, actions: &mut Vec<Action>) {
        let Some(pending) = self.pending_dual_energy.as_ref() else { return; };
        let side = if self.phase == Phase::DualEnergyOwn { self.acting } else { 1 - self.acting };
        if let Some(active) = &self.players[side].active {
            actions.extend((0..active.energy.len()).map(|index| Action::ChooseDualEnergy { index }));
        }
        if self.phase == Phase::DualEnergyOwn && pending.optional_own { actions.push(Action::DeclineDualEnergy); }
        if pending.can_cancel && pending.own.is_none() { actions.push(Action::CancelAttack); }
    }

    pub(super) fn advance_dual_energy(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        let mut legal = Vec::new();
        self.dual_energy_actions(&mut legal);
        if !legal.contains(&action) { return Err("invalid dual Energy choice".into()); }
        if action == Action::CancelAttack {
            self.pending_dual_energy = None;
            self.phase = Phase::Main;
            return Ok(());
        }
        if action == Action::DeclineDualEnergy {
            let pending = self.pending_dual_energy.as_ref().expect("dual Energy choice exists");
            let (attack, target) = (pending.index, pending.target);
            self.phase = Phase::Main;
            return self.attack(attack, target, &[], &[], None, None, events);
        }
        let Action::ChooseDualEnergy { index } = action else { unreachable!() };
        let pending = self.pending_dual_energy.as_mut().expect("dual Energy choice exists");
        if self.phase == Phase::DualEnergyOwn {
            pending.own = Some(index);
            if self.players[1 - self.acting].active.as_ref().is_some_and(|pokemon| !pokemon.energy.is_empty()) {
                self.phase = Phase::DualEnergyOpponent;
                return Ok(());
            }
        } else {
            pending.opponent = Some(index);
        }
        let (attack, target) = (pending.index, pending.target);
        self.phase = Phase::Main;
        self.attack(attack, target, &[], &[], None, None, events)
    }
}
