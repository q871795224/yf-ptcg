//! The Minior and Trumbeak abilities are activated from physical cards in hand.
use super::*;

#[derive(Clone)]
pub(super) struct Pending { card: usize }

#[derive(Debug, Serialize)]
pub(super) struct View { card: usize, top: Option<String>, can_banish: bool }

impl Battle {
    pub(super) fn can_use_hand_ability(&self, index: usize) -> bool {
        let own = &self.players[self.acting];
        let Some(uid) = own.hand.get(index) else { return false; };
        match self.rules.pokemon.get(uid).and_then(|rule| rule.ability.as_ref()) {
            Some(Ability::MiniorHand) => own.active.is_some() && own.bench.len() < self.bench_limit(self.acting),
            Some(Ability::TrumbeakHand) => true,
            _ => false,
        }
    }

    pub(super) fn start_hand_ability_card(&mut self, index: usize, events: &mut Vec<Event>) -> Result<(), String> {
        if !self.can_use_hand_ability(index) { return Err("hand ability is unavailable".into()); }
        let uid = self.players[self.acting].hand[index].clone();
        if matches!(self.rules.pokemon[&uid].ability, Some(Ability::TrumbeakHand)) {
            self.pending_trumbeak = Some(Pending { card: index });
            self.phase = Phase::TrumbeakTop;
            return Ok(());
        }
        let player = &mut self.players[self.acting];
        let uid = player.remove_hand(index);
        player.bench.push(Pokemon {
            uid: uid.clone(), damage: 0, energy: Vec::new(), underneath: Vec::new(),
            played_turn: self.turn, entered_active_turn: None, evolved_turn: 0,
            ability_used_turn: None, conditions: Default::default(), tool: None, extra_tools: Vec::new(),
            tools_suppressed: false, abilities_suppressed: false, team_hp_bonus: 0, guards: Vec::new(),
            turn_markers: Vec::new(), attack_lock: None, retreat_lock: None,
            knocked_out_by_attack: false, knocked_out_by_damage: false, confusion_ready: None,
        });
        let bench = player.bench.len() - 1;
        let pokemon = player.switch_active(bench, self.turn)?;
        events.push(Event::AbilityUsed { side: self.acting, pokemon: uid, index: 0 });
        events.push(Event::Switched { side: self.acting, pokemon });
        Ok(())
    }

    pub(super) fn trumbeak_view(&self) -> Option<View> {
        let pending = self.pending_trumbeak.as_ref()?;
        let top = self.players[1 - self.acting].deck.front().cloned();
        let can_banish = top.as_ref().is_some_and(|uid| self.rules.card_kinds.get(uid) == Some(&zone::CardKind::Supporter));
        Some(View { card: pending.card, top, can_banish })
    }

    pub(super) fn trumbeak_actions(&self, actions: &mut Vec<Action>) {
        let Some(view) = self.trumbeak_view() else { return; };
        actions.push(Action::ChooseTrumbeakTop { banish: false });
        if view.can_banish { actions.push(Action::ChooseTrumbeakTop { banish: true }); }
    }

    pub(super) fn advance_trumbeak(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        let mut legal = Vec::new(); self.trumbeak_actions(&mut legal);
        if !legal.contains(&action) { return Err("invalid Trumbeak choice".into()); }
        let Action::ChooseTrumbeakTop { banish } = action else { unreachable!() };
        let pending = self.pending_trumbeak.take().expect("Trumbeak choice exists");
        let uid = self.players[self.acting].remove_hand(pending.card);
        self.players[self.acting].lost.push(uid.clone());
        if banish {
            let opponent = &mut self.players[1 - self.acting];
            let card = opponent.deck.pop_front().expect("selectable top card exists");
            opponent.lost.push(card);
        }
        events.push(Event::AbilityUsed { side: self.acting, pokemon: uid, index: 0 });
        self.phase = Phase::Main;
        Ok(())
    }
}
