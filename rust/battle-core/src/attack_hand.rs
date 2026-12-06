//! Attack hand choices are collected before damage and committed during resolution.
use super::*;

#[derive(Clone, Copy, Debug, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
enum Operation {
    ShuffleOption,
    Reveal,
    Discard,
    Deck,
    DiscardAll,
    Lost,
    Prize,
}

#[derive(Clone, Copy, Debug, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
enum Filter {
    Supporter,
    Energy,
    Item,
}

#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(deny_unknown_fields)]
pub(super) struct Rule {
    operation: Operation,
    hidden: bool,
    count: usize,
    filter: Option<Filter>,
    #[serde(default)]
    knockout_type: Option<Element>,
}

#[derive(Clone)]
enum Origin {
    Attack { index: usize, target: Slot },
    Ability { source: Slot },
    Trainer { uid: String, supporter: bool },
}

#[derive(Clone)]
pub(super) struct Pending {
    origin: Origin,
    rule: Rule,
    eligible: Vec<usize>,
    selected: Vec<usize>,
    required: usize,
    shuffle: bool,
}

#[derive(Debug, Serialize)]
pub(super) struct View {
    cards: Vec<Option<String>>,
    eligible: Vec<usize>,
    selected: Vec<usize>,
    required: usize,
}

impl Battle {
    pub(super) fn adjust_copied_opponent_hand(&mut self, removed: usize) {
        let Some(pending) = self.pending_hand.as_mut() else { return; };
        let selected_removed = pending.selected.contains(&removed);
        pending.eligible.retain(|&index| index != removed);
        pending.selected.retain(|&index| index != removed);
        for index in pending.eligible.iter_mut().chain(&mut pending.selected) {
            if *index > removed { *index -= 1; }
        }
        pending.required = pending.required.saturating_sub(usize::from(selected_removed)).min(pending.eligible.len());
    }

    pub(super) fn start_attack_hand(
        &mut self,
        index: usize,
        target: Slot,
        rule: Rule,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let hand = &self.players[1 - self.acting].hand;
        let eligible: Vec<_> = hand
            .iter()
            .enumerate()
            .filter(|(_, uid)| {
                rule.hidden
                    || rule.operation == Operation::DiscardAll
                    || hand_filter(&self.rules, uid, rule.filter)
            })
            .map(|(index, _)| index)
            .collect();
        let required = rule.count.min(eligible.len());
        let empty = hand.is_empty();
        self.pending_hand = Some(Pending {
            origin: Origin::Attack { index, target },
            rule,
            eligible,
            selected: Vec::new(),
            required,
            shuffle: false,
        });
        if empty {
            self.attack(index, target, &[], &[], None, None, events)
        } else {
            self.phase = Phase::AttackHand;
            Ok(())
        }
    }

    pub(super) fn can_hand_ability(&self, source: Slot, index: usize) -> bool {
        let Some(pokemon) = self.players[self.acting].slot(source) else {
            return false;
        };
        match self.rules.pokemon[&pokemon.uid].ability {
            Some(Ability::Hand { trigger, once, .. }) => {
                index == 0
                    && !self.players[1 - self.acting].hand.is_empty()
                    && (trigger == AbilityTrigger::Normal
                        || trigger == AbilityTrigger::Active && source == Slot::Active)
                    && (!once || pokemon.ability_used_turn != Some(self.turn))
            }
            _ => false,
        }
    }

    pub(super) fn start_hand_ability(&mut self, source: Slot) -> Result<(), String> {
        let pokemon = self.players[self.acting]
            .slot(source)
            .ok_or("hand ability source is absent")?;
        let Some(Ability::Hand { rule, .. }) = self.rules.pokemon[&pokemon.uid].ability else {
            return Err("hand ability is absent".into());
        };
        self.start_hand_origin(Origin::Ability { source }, rule);
        Ok(())
    }

    pub(super) fn can_hand_trainer(&self, rule: Rule, supporter: bool) -> bool {
        !self.players[1 - self.acting].hand.is_empty() && (!supporter || self.supporter_available())
            && rule.knockout_type.is_none_or(|element| self.last_opponent_knockout[self.acting] == self.turn.checked_sub(1)
                && self.last_knockout_types[self.acting].contains(&element))
    }

    pub(super) fn start_hand_trainer(
        &mut self,
        uid: String,
        target: Option<Slot>,
        rule: Rule,
        supporter: bool,
    ) -> Result<(), String> {
        if target.is_some()
            || !self.players[self.acting].has_trainer(&uid)
            || !self.can_hand_trainer(rule, supporter)
        {
            return Err("hand trainer cannot be started".into());
        }
        self.start_hand_origin(Origin::Trainer { uid, supporter }, rule);
        Ok(())
    }

    fn start_hand_origin(&mut self, origin: Origin, rule: Rule) {
        let hand = &self.players[1 - self.acting].hand;
        let eligible: Vec<_> = hand
            .iter()
            .enumerate()
            .filter(|(_, uid)| {
                rule.hidden
                    || rule.operation == Operation::DiscardAll
                    || hand_filter(&self.rules, uid, rule.filter)
            })
            .map(|(index, _)| index)
            .collect();
        let required = rule.count.min(eligible.len());
        self.pending_hand = Some(Pending {
            origin,
            rule,
            eligible,
            selected: Vec::new(),
            required,
            shuffle: false,
        });
        self.phase = Phase::AttackHand;
    }

    fn finish_hand_origin(&mut self, events: &mut Vec<Event>) -> Result<(), String> {
        let pending = self
            .pending_hand
            .as_ref()
            .ok_or("hand interaction is absent")?;
        match &pending.origin {
            Origin::Attack { index, target } => {
                let (index, target) = (*index, *target);
                self.phase = Phase::Main;
                self.attack(index, target, &[], &[], None, None, events)
            }
            _ => {
                let pending = self.pending_hand.take().expect("hand interaction exists");
                let origin = pending.origin.clone();
                apply(
                    pending,
                    &self.rules,
                    &mut self.players[1 - self.acting],
                    &mut self.random,
                    1 - self.acting,
                    events,
                );
                match origin {
                    Origin::Ability { source } => {
                        let pokemon = self.players[self.acting].slot_mut(source)?;
                        pokemon.ability_used_turn = Some(self.turn);
                        events.push(Event::AbilityUsed {
                            side: self.acting,
                            pokemon: pokemon.uid.clone(),
                            index: 0,
                        });
                    }
                    Origin::Trainer { uid, supporter } => {
                        let player = &mut self.players[self.acting];
                        let card = player.take_hand(&uid)?;
                        player.discard_card(card);
                        self.supporter_used |= supporter;
                        events.push(Event::TrainerPlayed {
                            side: self.acting,
                            uid,
                        });
                    }
                    _ => unreachable!(),
                }
                self.phase = Phase::Main;
                Ok(())
            }
        }
    }

    pub(super) fn attack_hand_view(&self) -> Option<View> {
        let pending = self.pending_hand.as_ref()?;
        Some(View {
            cards: self.players[1 - self.acting]
                .hand
                .iter()
                .enumerate()
                .map(|(index, uid)| {
                    (!pending.rule.hidden
                        || self.phase == Phase::AttackHandReveal
                            && pending.selected.contains(&index))
                    .then(|| uid.clone())
                })
                .collect(),
            eligible: pending.eligible.clone(),
            selected: pending.selected.clone(),
            required: pending.required,
        })
    }

    pub(super) fn attack_hand_actions(&self, actions: &mut Vec<Action>) {
        let Some(pending) = &self.pending_hand else {
            return;
        };
        if self.phase == Phase::AttackHandShuffle {
            actions.extend([true, false].map(|shuffle| Action::ChooseHandShuffle { shuffle }));
            return;
        }
        if self.phase == Phase::AttackHandReveal {
            actions.push(Action::ConfirmAttackHand);
            return;
        }
        if pending.selected.len() < pending.required {
            actions.extend(
                pending
                    .eligible
                    .iter()
                    .filter(|index| !pending.selected.contains(index))
                    .map(|&index| Action::SelectAttackHand { index }),
            );
        }
        actions.extend(
            pending
                .selected
                .iter()
                .map(|&index| Action::UnselectAttackHand { index }),
        );
        if pending.selected.len() == pending.required {
            actions.push(Action::ConfirmAttackHand);
        }
    }

    pub(super) fn advance_attack_hand(
        &mut self,
        action: Action,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let mut legal = Vec::new();
        self.attack_hand_actions(&mut legal);
        if !legal.contains(&action) {
            return Err("unavailable attack hand choice".into());
        }
        let pending = self.pending_hand.as_mut().expect("attack hand exists");
        match action {
            Action::SelectAttackHand { index } => pending.selected.push(index),
            Action::UnselectAttackHand { index } => {
                pending.selected.retain(|&selected| selected != index)
            }
            Action::ChooseHandShuffle { shuffle } => { pending.shuffle = shuffle; self.finish_hand_origin(events)?; }
            Action::ConfirmAttackHand if pending.rule.operation == Operation::ShuffleOption => { self.phase = Phase::AttackHandShuffle; }
            Action::ConfirmAttackHand
                if self.phase == Phase::AttackHand
                    && pending.rule.hidden
                    && pending.rule.operation != Operation::Discard =>
            {
                self.phase = Phase::AttackHandReveal
            }
            Action::ConfirmAttackHand => {
                self.finish_hand_origin(events)?;
            }
            _ => unreachable!(),
        }
        Ok(())
    }

    pub(super) fn legacy_attack_hand(
        &mut self,
        side: usize,
        choices: &[usize],
    ) -> Result<(), String> {
        if self.phase == Phase::AttackHandShuffle {
            let [choice] = choices else { return Err("hand shuffling needs one choice".into()); };
            if *choice > 1 { return Err("invalid hand shuffle choice".into()); }
            return self.advance(side, Action::ChooseHandShuffle { shuffle: *choice == 0 }).map(|_| ());
        }
        if self.phase != Phase::AttackHandReveal {
            let pending = self.pending_hand.as_ref().ok_or("attack hand is absent")?;
            let indices = choices
                .iter()
                .map(|&index| {
                    pending
                        .eligible
                        .get(index)
                        .copied()
                        .ok_or("invalid hand choice")
                })
                .collect::<Result<Vec<_>, _>>()?;
            for index in indices {
                self.advance(side, Action::SelectAttackHand { index })?;
            }
        } else if !choices.is_empty() {
            return Err("hand reveal takes no selection".into());
        }
        self.advance(side, Action::ConfirmAttackHand).map(|_| ())
    }
}

fn hand_filter(rules: &Rules, uid: &str, filter: Option<Filter>) -> bool {
    match filter {
        None => true,
        Some(Filter::Energy) => rules.is_energy(uid),
        Some(Filter::Supporter) => rules.card_kinds.get(uid) == Some(&zone::CardKind::Supporter),
        Some(Filter::Item) => rules.card_kinds.get(uid) == Some(&zone::CardKind::Item),
    }
}

pub(super) fn apply(
    pending: Pending,
    rules: &Rules,
    opponent: &mut Player,
    random: &mut random::Random,
    side: usize,
    events: &mut Vec<Event>,
) {
    if pending.rule.operation == Operation::ShuffleOption {
        if pending.shuffle {
            let count = opponent.hand.len();
            opponent.deck.extend(opponent.hand.drain(..)); random.shuffle(&mut opponent.deck);
            lifecycle::draw_cards(opponent, side, count, events);
        }
        return;
    }
    if pending.rule.operation == Operation::Reveal {
        return;
    }
    let indices = if pending.rule.operation == Operation::DiscardAll {
        opponent
            .hand
            .iter()
            .enumerate()
            .filter(|(_, uid)| hand_filter(rules, uid, pending.rule.filter))
            .map(|(index, _)| index)
            .collect()
    } else {
        pending
            .selected
            .into_iter()
            .filter(|&index| hand_filter(rules, &opponent.hand[index], pending.rule.filter))
            .collect::<Vec<_>>()
    };
    let cards: Vec<_> = indices
        .iter()
        .map(|&index| opponent.hand[index].clone())
        .collect();
    let mut remove = indices;
    remove.sort_unstable();
    for index in remove.into_iter().rev() {
        opponent.remove_hand(index);
    }
    if pending.rule.operation == Operation::Deck {
        opponent.deck.extend(cards);
        random.shuffle(&mut opponent.deck);
    } else if pending.rule.operation == Operation::Lost {
        opponent.lost.extend(cards);
    } else if pending.rule.operation == Operation::Prize {
        for uid in cards {
            let identity = opponent.prizes.len();
            opponent.prizes.push(Some(uid.clone()));
            opponent.prize_ids.push(Some(identity));
            opponent.prize_face_up.push(opponent.reveal_future_prizes);
            opponent.prize_order.push((identity, uid));
        }
    } else {
        opponent.discard_cards(cards);
    }
}
