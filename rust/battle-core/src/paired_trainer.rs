//! One-card and paired use of Custom Catcher and Mixed Herbs.

use super::*;

#[derive(Clone)]
pub(super) struct Pending {
    uid: String,
    partner: Option<usize>,
}

#[derive(Debug, Serialize)]
pub(super) struct View {
    cards: Vec<String>,
    eligible: Vec<usize>,
}

impl Battle {
    pub(super) fn legacy_pair_choice(&self, choice: usize) -> Result<Action, String> {
        let mut actions = Vec::new();
        self.pair_actions(&mut actions);
        actions.get(choice).cloned().ok_or("invalid legacy paired trainer choice".into())
    }
    fn pair_partners(&self, uid: &str) -> Vec<usize> {
        let hand = &self.players[self.acting].hand;
        let Some(source) = self.players[self.acting].hand_index(uid) else {
            return Vec::new();
        };
        hand.iter()
            .enumerate()
            .filter(|(index, card)| *index != source && self.rules.same_name(uid, card))
            .map(|(index, _)| index)
            .collect()
    }

    fn is_mixed_herb(&self, uid: &str) -> bool { matches!(self.rules.trainers.get(uid), Some(Trainer::MixedHerb)) }

    fn herb_conditions(&self) -> Vec<Condition> {
        let Some(pokemon) = self.players[self.acting].active.as_ref() else { return Vec::new(); };
        [Condition::Poisoned, Condition::Burned, Condition::Asleep, Condition::Paralyzed, Condition::Confused]
            .into_iter().filter(|&status| pokemon.conditions.has(status)).collect()
    }

    fn finish_mixed_herb(&mut self, status: Option<Condition>, events: &mut Vec<Event>) -> Result<(), String> {
        let pending = self.pending_pair.take().ok_or("Mixed Herbs is absent")?;
        let player = &mut self.players[self.acting];
        let paired = pending.partner.is_some();
        if let Some(index) = pending.partner { let card = player.remove_hand(index); player.discard_card(card); }
        let trainer = player.take_hand(&pending.uid)?;
        let pokemon = player.active.as_mut().ok_or("Mixed Herbs needs an active Pokémon")?;
        if paired {
            let amount = pokemon.heal(90, self.turn);
            pokemon.conditions.clear_all();
            if amount > 0 { events.push(Event::Healed { side: self.acting, target: Slot::Active, amount }); }
        } else { pokemon.conditions.clear(status.ok_or("Mixed Herbs needs one condition")?); }
        player.discard_card(trainer);
        events.push(Event::TrainerPlayed { side: self.acting, uid: pending.uid });
        self.phase = Phase::Main;
        Ok(())
    }

    fn pair_modes(&self, uid: &str) -> (bool, bool) {
        let own = &self.players[self.acting];
        if self.is_mixed_herb(uid) {
            let active = own.active.as_ref();
            let present = own.hand.iter().any(|card| card == uid);
            return (present && active.is_some_and(|pokemon| !pokemon.conditions.is_empty()),
                !self.pair_partners(uid).is_empty() && active.is_some_and(|pokemon| pokemon.damage > 0 && pokemon.can_heal(self.turn) || !pokemon.conditions.is_empty()));
        }
        let single =
            own.hand.contains(&uid.to_owned()) && own.hand.len() - 1 < 3 && !own.deck.is_empty();
        let pair =
            !self.pair_partners(uid).is_empty() && !self.players[1 - self.acting].bench.is_empty();
        (single, pair)
    }

    pub(super) fn can_start_pair(&self, uid: &str) -> bool {
        let (single, pair) = self.pair_modes(uid);
        single || pair
    }

    pub(super) fn start_pair(&mut self, uid: String, target: Option<Slot>) -> Result<(), String> {
        if target.is_some() || !self.can_start_pair(&uid) {
            return Err("Custom Catcher is unavailable".into());
        }
        self.pending_pair = Some(Pending { uid, partner: None });
        self.phase = Phase::PairMode;
        Ok(())
    }

    pub(super) fn pair_view(&self) -> Option<View> {
        if self.phase != Phase::PairPartner {
            return None;
        }
        let pending = self.pending_pair.as_ref()?;
        Some(View {
            cards: self.players[self.acting].hand.clone(),
            eligible: self.pair_partners(&pending.uid),
        })
    }

    pub(super) fn pair_actions(&self, actions: &mut Vec<Action>) {
        let Some(pending) = &self.pending_pair else {
            return;
        };
        match self.phase {
            Phase::PairMode => {
                let (single, pair) = self.pair_modes(&pending.uid);
                if single {
                    actions.push(Action::ChoosePairCount { count: 1 });
                }
                if pair {
                    actions.push(Action::ChoosePairCount { count: 2 });
                }
            }
            Phase::PairPartner => actions.extend(
                self.pair_partners(&pending.uid)
                    .into_iter()
                    .map(|index| Action::ChoosePairPartner { index }),
            ),
            Phase::PairCondition => actions.extend(self.herb_conditions().into_iter().map(|status| Action::ChoosePairCondition { status })),
            Phase::PairTarget => actions.extend(
                (0..self.players[1 - self.acting].bench.len())
                    .map(|bench| Action::ChoosePairTarget { bench }),
            ),
            _ => {}
        }
    }

    pub(super) fn advance_pair(
        &mut self,
        action: Action,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let mut legal = Vec::new();
        self.pair_actions(&mut legal);
        if !legal.contains(&action) {
            return Err("Custom Catcher choice is unavailable".into());
        }
        let herb = self.pending_pair.as_ref().is_some_and(|pending| self.is_mixed_herb(&pending.uid));
        match action {
            Action::ChoosePairCondition { status } => self.finish_mixed_herb(Some(status), events)?,
            Action::ChoosePairCount { count: 1 } if herb => {
                let statuses = self.herb_conditions();
                if statuses.len() == 1 { self.finish_mixed_herb(Some(statuses[0]), events)?; }
                else { self.phase = Phase::PairCondition; }
            }
            Action::ChoosePairCount { count: 1 } => {
                let pending = self.pending_pair.take().expect("pair choice validated");
                let player = &mut self.players[self.acting];
                let trainer = player.take_hand(&pending.uid)?;
                let count = 3usize.saturating_sub(player.hand.len());
                lifecycle::draw_cards(player, self.acting, count, events);
                player.discard_card(trainer);
                events.push(Event::TrainerPlayed {
                    side: self.acting,
                    uid: pending.uid,
                });
                self.phase = Phase::Main;
            }
            Action::ChoosePairCount { count: 2 } => self.phase = Phase::PairPartner,
            Action::ChoosePairPartner { index } => {
                self.pending_pair
                    .as_mut()
                    .expect("pair choice validated")
                    .partner = Some(index);
                if herb { self.finish_mixed_herb(None, events)?; } else { self.phase = Phase::PairTarget; }
            }
            Action::ChoosePairTarget { bench } => {
                let pending = self.pending_pair.take().expect("pair choice validated");
                let own = &mut self.players[self.acting];
                let partner = own.remove_hand(pending.partner.expect("partner was selected"));
                let trainer = own.take_hand(&pending.uid)?;
                own.discard_card(partner);
                own.discard_card(trainer);
                let enemy = 1 - self.acting;
                if !self.protected_from_trainer(enemy, Slot::Active, false)
                    && !self.protected_from_trainer(enemy, Slot::Bench { index: bench }, false)
                {
                    let pokemon = self.players[enemy].switch_active(bench, self.turn)?;
                    events.push(Event::Switched { side: enemy, pokemon });
                }
                events.push(Event::TrainerPlayed {
                    side: self.acting,
                    uid: pending.uid,
                });
                self.phase = Phase::Main;
            }
            _ => unreachable!("only Custom Catcher choices are enumerated"),
        }
        Ok(())
    }
}
