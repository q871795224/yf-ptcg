//! Copy another Pokémon's attack while retaining the declaring attack's cost and identity.
use super::*;

#[derive(Clone)]
pub(super) struct Record {
    side: usize,
    turn: u64,
    uid: String,
    attack: usize,
    gx: bool,
}

#[derive(Clone)]
pub(super) struct Selected {
    pub(super) index: usize,
    pub(super) uid: String,
    pub(super) attack: usize,
}

#[derive(Clone, Debug, Serialize)]
struct OptionView {
    uid: String,
    attack: usize,
    name: String,
}

#[derive(Clone)]
pub(super) struct Pending {
    index: usize,
    target: Slot,
    options: Vec<OptionView>,
}

#[derive(Debug, Serialize)]
pub(super) struct View {
    options: Vec<OptionView>,
}

impl Battle {
    pub(super) fn record_attack(&mut self, index: usize) -> Result<(), String> {
        let (uid, attack) = if let Some(grant) = self.current_granted_attack.as_ref().filter(|grant| grant.internal_index == index) {
            (grant.uid.clone(), grant.attack)
        } else {
            (self.players[self.acting].active.as_ref().ok_or("attacker is absent")?.uid.clone(), index)
        };
        let gx = self.rules.pokemon(&uid)?.attacks.get(attack).ok_or("declared attack is absent")?.gx;
        self.last_attack = Some(Record { side: self.acting, turn: self.turn, uid, attack, gx });
        Ok(())
    }

    pub(super) fn start_copy_attack(&mut self, index: usize, target: Slot, previous: bool) -> bool {
        let sources = if previous {
            self.last_attack.as_ref().filter(|record| record.side == 1 - self.acting
                && record.turn + 1 == self.turn && !record.gx)
                .map(|record| vec![(record.uid.clone(), record.attack)]).unwrap_or_default()
        } else {
            self.players[1 - self.acting].active.iter().chain(&self.players[1 - self.acting].bench)
                .flat_map(|pokemon| (0..self.rules.pokemon[&pokemon.uid].attacks.len()).map(|attack| (pokemon.uid.clone(), attack)))
                .collect()
        };
        let options = sources.into_iter().map(|(uid, attack)| OptionView {
            name: self.rules.pokemon[&uid].attacks[attack].name.clone(), uid, attack,
        }).collect::<Vec<_>>();
        if options.is_empty() { return false; }
        self.pending_copy_attack = Some(Pending { index, target, options });
        self.phase = Phase::CopyAttackChoice;
        true
    }

    pub(super) fn copy_attack_view(&self) -> Option<View> {
        self.pending_copy_attack.as_ref().map(|pending| View { options: pending.options.clone() })
    }

    pub(super) fn copy_attack_actions(&self, actions: &mut Vec<Action>) {
        let Some(pending) = &self.pending_copy_attack else { return; };
        actions.extend((0..pending.options.len()).map(|index| Action::ChooseCopiedAttack { index }));
        if !self.victory_committed { actions.push(Action::CancelAttack); }
    }

    pub(super) fn advance_copy_attack(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        let mut legal = Vec::new();
        self.copy_attack_actions(&mut legal);
        if !legal.contains(&action) { return Err("copied attack choice is unavailable".into()); }
        let pending = self.pending_copy_attack.take().ok_or("copied attack choice is absent")?;
        self.phase = Phase::Main;
        let Action::ChooseCopiedAttack { index } = action else { return Ok(()); };
        let selected = &pending.options[index];
        self.current_copied_attack = Some(Selected { index: pending.index, uid: selected.uid.clone(), attack: selected.attack });
        let attack = self.resolved_attack(&self.rules, pending.index)?;
        let choose_target = attack.spread.is_some_and(|spread| spread.chosen() && !spread.needs_selection()
            && (!matches!(spread.scope, attack_effects::SpreadScope::OpponentBench) || !self.players[1 - self.acting].bench.is_empty()))
            || matches!(attack.target, TargetScope::OpponentAny);
        if choose_target {
            self.pending_attack_target = Some(pending.index);
            self.phase = Phase::AttackTarget;
            Ok(())
        } else {
            self.begin_attack(pending.index, pending.target, events)
        }
    }
}
