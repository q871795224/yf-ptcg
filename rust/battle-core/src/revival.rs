//! Darkrai GX can return from the discard pile and attach a basic Darkness Energy.
use super::*;

#[derive(Clone)]
pub(super) struct Pending { card: usize, eligible: Vec<usize> }

#[derive(Debug, Serialize)]
pub(super) struct View { card: usize, eligible: Vec<usize> }

impl Battle {
    pub(super) fn can_revive(&self, index: usize) -> bool {
        let own = &self.players[self.acting];
        let Some(uid) = own.discard.get(index) else { return false; };
        own.bench.len() < self.bench_limit(self.acting)
            && self.rules.pokemon.get(uid).is_some_and(|rule| matches!(rule.ability, Some(Ability::Revival)))
            && !self.players[1 - self.acting].active.as_ref().is_some_and(|pokemon|
                matches!(self.rules.passive(pokemon), Some(passive::Passive::FreezingGaze)))
    }

    pub(super) fn start_revival(&mut self, card: usize, events: &mut Vec<Event>) -> Result<(), String> {
        if !self.can_revive(card) { return Err("discard ability is unavailable".into()); }
        let eligible = self.players[self.acting].discard.iter().enumerate()
            .filter_map(|(index, uid)| (self.rules.basic_energy.get(uid) == Some(&Element::D)).then_some(index)).collect::<Vec<_>>();
        self.pending_revival = Some(Pending { card, eligible });
        if self.pending_revival.as_ref().expect("Revival exists").eligible.is_empty() {
            self.finish_revival(None, events)
        } else { self.phase = Phase::RevivalEnergy; Ok(()) }
    }

    pub(super) fn revival_view(&self) -> Option<View> {
        let pending = self.pending_revival.as_ref()?;
        Some(View { card: pending.card, eligible: pending.eligible.clone() })
    }

    pub(super) fn revival_actions(&self, actions: &mut Vec<Action>) {
        let Some(pending) = &self.pending_revival else { return; };
        actions.extend(pending.eligible.iter().copied().map(|index| Action::ChooseRevivalEnergy { index }));
        actions.push(Action::CancelRevival);
    }

    pub(super) fn advance_revival(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        let mut legal = Vec::new(); self.revival_actions(&mut legal);
        if !legal.contains(&action) { return Err("invalid Revival choice".into()); }
        match action {
            Action::CancelRevival => { self.pending_revival = None; self.phase = Phase::Main; Ok(()) }
            Action::ChooseRevivalEnergy { index } => self.finish_revival(Some(index), events),
            _ => unreachable!(),
        }
    }

    fn finish_revival(&mut self, energy: Option<usize>, events: &mut Vec<Event>) -> Result<(), String> {
        let pending = self.pending_revival.take().ok_or("Revival is absent")?;
        let player = &mut self.players[self.acting];
        let uid = player.discard[pending.card].clone();
        let attached = energy.map(|index| player.discard[index].clone()).into_iter().collect();
        let mut removed = vec![pending.card];
        if let Some(index) = energy { removed.push(index); }
        removed.sort_unstable();
        for index in removed.into_iter().rev() { player.discard.remove(index); }
        let target = Slot::Bench { index: player.bench.len() };
        player.bench.push(Pokemon {
            uid: uid.clone(), damage: 0, energy: attached, underneath: Vec::new(),
            played_turn: self.turn, entered_active_turn: None, evolved_turn: 0,
            ability_used_turn: None, conditions: Default::default(), tool: None, extra_tools: Vec::new(),
            tools_suppressed: false, abilities_suppressed: false, team_hp_bonus: 0, guards: Vec::new(),
            turn_markers: Vec::new(), attack_lock: None, retreat_lock: None,
            knocked_out_by_attack: false, knocked_out_by_damage: false, confusion_ready: None,
        });
        events.push(Event::AbilityUsed { side: self.acting, pokemon: uid.clone(), index: 0 });
        events.push(Event::Placed { side: self.acting, pokemon: uid, target });
        self.phase = Phase::Main;
        Ok(())
    }
}
