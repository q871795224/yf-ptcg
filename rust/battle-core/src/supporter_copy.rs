//! Resolve a Supporter effect without playing or creating a physical Supporter card.
use super::*;

pub(super) const VIRTUAL_CARD_PREFIX: &str = "~copied-supporter:";

#[derive(Clone)]
pub(super) struct Pending {
    attack: usize,
    target: Slot,
    side: usize,
    turn: u64,
    discard_source: bool,
    supporter_used: bool,
    selected: Option<(usize, String)>,
    pre_discard: Option<usize>,
    committed: bool,
    gx: bool,
}

#[derive(Debug, Serialize)]
pub(super) struct View {
    hand: Vec<String>,
    eligible: Vec<usize>,
    healing_targets: Vec<Slot>,
}

impl Battle {
    pub(super) fn start_supporter_copy(&mut self, attack: usize, target: Slot, discard_source: bool) {
        self.copied_supporter = Some(Pending { attack, target, side: self.acting, turn: self.turn,
            discard_source, supporter_used: self.supporter_used, selected: None, pre_discard: None, committed: false, gx: false });
        self.players[self.acting].virtual_trainer_taken = false;
        self.phase = Phase::CopySupporterChoice;
    }

    fn supporter_candidates(&self) -> Vec<usize> {
        self.players[1 - self.acting].hand.iter().enumerate().filter(|(_, uid)|
            self.rules.card_kinds.get(*uid) == Some(&zone::CardKind::Supporter))
            .map(|(index, _)| index).collect()
    }

    pub(super) fn copy_supporter_candidate(&self, choice: usize) -> Result<usize, String> {
        self.supporter_candidates().get(choice).copied().ok_or("invalid copied Supporter".into())
    }

    pub(super) fn copy_supporter_heal_targets(&self) -> Vec<Slot> {
        let Some((_, uid)) = self.copied_supporter.as_ref().and_then(|pending| pending.selected.as_ref()) else { return Vec::new(); };
        let Some(&trainer) = self.rules.trainers.get(uid) else { return Vec::new(); };
        lifecycle::player_slots(&self.players[self.acting]).filter(|&target| self.can_heal(trainer, target)).collect()
    }

    pub(super) fn supporter_copy_view(&self) -> Option<View> {
        if !matches!(self.phase, Phase::CopySupporterChoice | Phase::CopySupporterHealTarget) { return None; }
        Some(View { hand: self.players[1 - self.acting].hand.clone(), eligible: self.supporter_candidates(),
            healing_targets: self.copy_supporter_heal_targets() })
    }

    pub(super) fn supporter_copy_actions(&self, actions: &mut Vec<Action>) {
        if self.copied_supporter.is_none() { return; }
        match self.phase {
            Phase::CopySupporterChoice => {
                actions.push(Action::ChooseCopiedSupporter { index: None });
                actions.extend(self.supporter_candidates().into_iter().map(|index| Action::ChooseCopiedSupporter { index: Some(index) }));
            }
            Phase::CopySupporterHealTarget => actions.extend(self.copy_supporter_heal_targets().into_iter().map(|target| Action::ChooseCopiedSupporterHeal { target })),
            _ => return,
        }
    }

    fn discard_copied_source(&mut self, index: usize, uid: &str) -> Result<(), String> {
        let player = &mut self.players[1 - self.acting];
        if player.hand.get(index).map(String::as_str) != Some(uid) { return Err("copied Supporter has left the opponent's hand".into()); }
        let original = player.remove_hand(index);
        player.discard_card(original);
        Ok(())
    }

    pub(super) fn prepare_supporter_copy_step(&mut self, side: usize, mut action: Action) -> Result<Action, String> {
        let Some(pending) = self.copied_supporter.as_ref() else { return Ok(action); };
        if self.supporter_copy_probe || pending.committed { return Ok(action); }
        let owner = pending.side;
        let mut probe = self.clone();
        probe.supporter_copy_probe = true;
        if probe.advance(side, action.clone()).is_err() || !probe.players[owner].virtual_trainer_taken { return Ok(action); }
        let (source_index, uid) = match (&pending.selected, &action) {
            (Some(selected), _) => selected.clone(),
            (None, Action::ChooseCopiedSupporter { index: Some(index) }) => (*index,
                self.players[1 - owner].hand.get(*index).ok_or("copied Supporter is absent")?.clone()),
            _ => return Ok(action),
        };
        let attack = pending.attack;
        let discard_source = pending.discard_source;
        let gx = self.declared_attack(&self.rules, attack)?.gx;
        self.record_attack(attack)?;
        let pending = self.copied_supporter.as_mut().expect("copy is pending");
        pending.committed = true;
        pending.gx = gx;
        if discard_source {
            if self.phase == Phase::CopySupporterChoice {
                self.copied_supporter.as_mut().expect("copy is pending").pre_discard = Some(source_index);
            } else {
                self.discard_copied_source(source_index, &uid)?;
                if let Action::ChooseOpponentHand { index } = &mut action {
                    *index = if *index == source_index { usize::MAX } else { *index - usize::from(*index > source_index) };
                }
                self.adjust_copied_opponent_hand(source_index);
            }
        }
        Ok(action)
    }

    pub(super) fn advance_supporter_copy(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        let mut legal = Vec::new(); self.supporter_copy_actions(&mut legal);
        if !legal.contains(&action) { return Err("copied Supporter choice is unavailable".into()); }
        match action {
            Action::CancelAttack => { self.phase = Phase::Main; Ok(()) }
            Action::ChooseCopiedSupporter { index: None } => {
                let pending = self.copied_supporter.take().ok_or("copied Supporter is absent")?;
                self.phase = Phase::Main;
                self.attack(pending.attack, pending.target, &[], &[], None, None, events)
            }
            Action::ChooseCopiedSupporter { index: Some(index) } => {
                let uid = self.players[1 - self.acting].hand[index].clone();
                let pre_discard = self.copied_supporter.as_ref().expect("copy is pending").pre_discard;
                self.copied_supporter.as_mut().expect("copy is pending").selected = Some((index, uid.clone()));
                if pre_discard == Some(index) { self.discard_copied_source(index, &uid)?; }
                self.players[self.acting].virtual_trainer = Some(uid.clone());
                if matches!(self.rules.trainers.get(&uid), Some(Trainer::Heal { .. })) && !self.copy_supporter_heal_targets().is_empty() {
                    self.phase = Phase::CopySupporterHealTarget;
                    return Ok(());
                }
                self.start_copied_supporter(uid, None, events)
            }
            Action::ChooseCopiedSupporterHeal { target } => {
                let uid = self.copied_supporter.as_ref().and_then(|pending| pending.selected.as_ref()).ok_or("copied Supporter is absent")?.1.clone();
                self.start_copied_supporter(uid, Some(target), events)
            }
            _ => unreachable!(),
        }
    }

    fn start_copied_supporter(&mut self, uid: String, target: Option<Slot>, events: &mut Vec<Event>) -> Result<(), String> {
        self.phase = Phase::Main;
        if matches!(self.rules.trainers.get(&uid), Some(Trainer::Gladion)) {
            // Gladion's exchange requires that physical card; the copy has none.
            self.players[self.acting].virtual_trainer = None;
            self.players[self.acting].virtual_trainer_taken = true;
            return Ok(());
        }
        let mut attempt = self.clone();
        let mut generated = Vec::new();
        let result = if let Some(&count) = attempt.rules.draw_supporters.get(&uid) {
            let player = &mut attempt.players[attempt.acting];
            let card = player.take_hand(&uid)?;
            player.discard_card(card);
            lifecycle::draw_cards(player, attempt.acting, count, &mut generated);
            Ok(())
        } else if attempt.rules.zone_trainers.contains_key(&uid) {
            attempt.start_zone(uid, target, &mut generated)
        } else {
            attempt.play_trainer(uid, target, &mut generated)
        };
        if result.is_ok() {
            *self = attempt;
            events.extend(generated);
        } else {
            self.players[self.acting].virtual_trainer = None;
            self.players[self.acting].virtual_trainer_taken = true;
        }
        Ok(())
    }

    pub(super) fn finish_supporter_copy_step(&mut self, events: &mut Vec<Event>) -> Result<(), String> {
        let Some(pending) = self.copied_supporter.as_ref() else { return Ok(()); };
        events.retain(|event| !matches!(event, Event::TrainerPlayed { .. } | Event::Supporter { .. }));
        let side = pending.side;
        if !self.players[side].virtual_trainer_taken { return Ok(()); }
        let turn = pending.turn;
        let supporter_used = pending.supporter_used;
        let gx = pending.gx;
        if gx { self.gx_used[side] = true; }
        self.players[side].virtual_trainer = None;
        if self.turn == turn && self.acting == side { self.supporter_used = supporter_used; }
        if self.turn != turn || matches!(self.phase, Phase::Won { .. } | Phase::TurnComplete) {
            self.copied_supporter = None;
        } else if self.phase == Phase::Main {
            self.copied_supporter = None;
            self.complete_turn(events);
        }
        Ok(())
    }

    pub(super) fn cancel_supporter_copy(&mut self) {
        if let Some(pending) = self.copied_supporter.take() {
            self.players[pending.side].virtual_trainer = None;
            self.players[pending.side].virtual_trainer_taken = false;
            self.supporter_used = pending.supporter_used;
        }
    }
}
