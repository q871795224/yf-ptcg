//! Deck inspection delays reordering and shuffling until choices are complete.
use super::*;

#[derive(Clone, Copy, Debug, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
enum Mode {
    Order,
    OrderOrShuffle,
    Hiker,
}

#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(deny_unknown_fields)]
pub(super) struct Rule {
    count: usize,
    mode: Mode,
}

#[derive(Clone)]
enum Origin {
    Trainer { uid: String, supporter: bool },
    Ability(Slot),
    Attack { index: usize, target: Slot },
}

#[derive(Clone)]
pub(super) struct Pending {
    origin: Origin,
    rule: Rule,
    side: usize,
    selected: Vec<usize>,
    shuffle: bool,
    can_cancel: bool,
}

#[derive(Debug, Serialize)]
pub(super) struct View {
    side: usize,
    top: Vec<String>,
    selected: Vec<usize>,
}

impl Battle {
    pub(super) fn can_arrange(&self, rule: Rule) -> bool {
        !self.players[self.acting].deck.is_empty()
            || rule.mode == Mode::Hiker && !self.players[1 - self.acting].deck.is_empty()
    }

    pub(super) fn can_arrange_ability(&self, source: Slot, index: usize) -> bool {
        let Some(pokemon) = self.players[self.acting].slot(source) else {
            return false;
        };
        match self.rules.pokemon[&pokemon.uid].ability {
            Some(Ability::Arrange {
                trigger,
                once,
                rule,
            }) => {
                index == 0
                    && (trigger == AbilityTrigger::Normal
                        || trigger == AbilityTrigger::Active && source == Slot::Active)
                    && (!once || pokemon.ability_used_turn != Some(self.turn))
                    && self.can_arrange(rule)
            }
            _ => false,
        }
    }

    pub(super) fn arrange_trigger_available(&self, source: Slot) -> bool {
        self.players[self.acting]
            .slot(source)
            .is_some_and(|pokemon| match self.rules.pokemon[&pokemon.uid].ability {
                Some(Ability::Arrange { rule, .. }) => self.can_arrange(rule),
                _ => false,
            })
    }

    pub(super) fn start_arrange_ability(
        &mut self,
        source: Slot,
        can_cancel: bool,
    ) -> Result<(), String> {
        let pokemon = self.players[self.acting]
            .slot(source)
            .ok_or("arrange ability source is absent")?;
        let Some(Ability::Arrange { rule, .. }) = self.rules.pokemon[&pokemon.uid].ability else {
            return Err("arrange ability is absent".into());
        };
        self.queue_arrange(Origin::Ability(source), rule, can_cancel);
        Ok(())
    }

    pub(super) fn start_arrange_trainer(
        &mut self,
        uid: String,
        target: Option<Slot>,
        rule: Rule,
        supporter: bool,
    ) -> Result<(), String> {
        if target.is_some()
            || !self.players[self.acting].has_trainer(&uid)
            || !self.can_arrange(rule)
            || supporter && !self.supporter_available()
        {
            return Err("arrange trainer cannot be started".into());
        }
        self.queue_arrange(Origin::Trainer { uid, supporter }, rule, true);
        Ok(())
    }

    pub(super) fn start_arrange_attack(
        &mut self,
        index: usize,
        target: Slot,
        rule: Rule,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        if !self.can_arrange(rule) {
            return self.attack(index, target, &[], &[], None, None, events);
        }
        let committed = self.players[self.acting]
            .active
            .as_ref()
            .is_some_and(|pokemon| pokemon.attack_committed(index, self.turn));
        self.queue_arrange(Origin::Attack { index, target }, rule, !committed);
        Ok(())
    }

    fn queue_arrange(&mut self, origin: Origin, rule: Rule, can_cancel: bool) {
        self.phase = match rule.mode {
            Mode::Order => Phase::ArrangeOrder,
            Mode::OrderOrShuffle => Phase::ArrangePeek,
            Mode::Hiker => Phase::ArrangeSide,
        };
        self.pending_arrange = Some(Pending {
            origin,
            rule,
            side: self.acting,
            selected: Vec::new(),
            shuffle: false,
            can_cancel,
        });
    }

    pub(super) fn arrange_view(&self) -> Option<View> {
        let pending = self.pending_arrange.as_ref()?;
        Some(View {
            side: pending.side,
            top: if self.phase == Phase::ArrangeSide {
                Vec::new()
            } else {
                self.players[pending.side]
                    .deck
                    .iter()
                    .take(pending.rule.count)
                    .cloned()
                    .collect()
            },
            selected: pending.selected.clone(),
        })
    }

    pub(super) fn arrange_actions(&self, actions: &mut Vec<Action>) {
        let Some(pending) = &self.pending_arrange else {
            return;
        };
        match self.phase {
            Phase::ArrangeSide => {
                actions.extend(
                    [self.acting, 1 - self.acting]
                        .into_iter()
                        .filter(|&side| !self.players[side].deck.is_empty())
                        .map(|side| Action::ChooseArrangeSide { side }),
                );
                if pending.can_cancel {
                    actions.push(Action::CancelArrange);
                }
            }
            Phase::ArrangePeek => actions.push(Action::ConfirmArrange),
            Phase::ArrangeMode => {
                actions.extend([true, false].map(|order| Action::ChooseArrangeMode { order }))
            }
            Phase::ArrangeTop => actions.extend(
                (0..pending
                    .rule
                    .count
                    .min(self.players[pending.side].deck.len()))
                    .map(|index| Action::ChooseArrangeTop { index }),
            ),
            Phase::ArrangeOrder => {
                let count = pending
                    .rule
                    .count
                    .min(self.players[pending.side].deck.len());
                actions.extend(
                    (0..count)
                        .filter(|index| !pending.selected.contains(index))
                        .map(|index| Action::SelectArrange { index }),
                );
                actions.extend(
                    pending
                        .selected
                        .iter()
                        .map(|&index| Action::UnselectArrange { index }),
                );
                if pending.selected.len() == count {
                    actions.push(Action::ConfirmArrange);
                }
            }
            _ => {}
        }
    }

    pub(super) fn advance_arrange(
        &mut self,
        action: Action,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let mut legal = Vec::new();
        self.arrange_actions(&mut legal);
        if !legal.contains(&action) {
            return Err("unavailable deck arrangement".into());
        }
        let pending = self
            .pending_arrange
            .as_mut()
            .expect("deck arrangement exists");
        match action {
            Action::ChooseArrangeSide { side } => {
                pending.side = side;
                self.phase = Phase::ArrangeTop;
            }
            Action::ChooseArrangeTop { index } => {
                pending.selected.push(index);
                self.finish_arrange(events)?;
            }
            Action::ChooseArrangeMode { order } => {
                if order {
                    self.phase = Phase::ArrangeOrder;
                } else {
                    pending.shuffle = true;
                    self.finish_arrange(events)?;
                }
            }
            Action::SelectArrange { index } => pending.selected.push(index),
            Action::UnselectArrange { index } => {
                pending.selected.retain(|&selected| selected != index)
            }
            Action::ConfirmArrange if self.phase == Phase::ArrangePeek => {
                self.phase = Phase::ArrangeMode
            }
            Action::ConfirmArrange => self.finish_arrange(events)?,
            Action::CancelArrange => {
                self.pending_arrange = None;
                self.phase = Phase::Main;
            }
            _ => unreachable!(),
        }
        Ok(())
    }

    fn finish_arrange(&mut self, events: &mut Vec<Event>) -> Result<(), String> {
        let pending = self
            .pending_arrange
            .as_ref()
            .ok_or("deck arrangement is absent")?;
        if let Origin::Attack { index, target } = pending.origin {
            self.phase = Phase::Main;
            return self.attack(index, target, &[], &[], None, None, events);
        }
        let pending = self
            .pending_arrange
            .take()
            .expect("deck arrangement exists");
        let origin = pending.origin.clone();
        self.apply_deck_arrangement(pending);
        match origin {
            Origin::Ability(source) => {
                let pokemon = self.players[self.acting].slot_mut(source)?;
                pokemon.ability_used_turn = Some(self.turn);
                events.push(Event::AbilityUsed {
                    side: self.acting,
                    pokemon: pokemon.uid.clone(),
                    index: 0,
                });
            }
            Origin::Trainer { uid, supporter } => {
                let card = self.players[self.acting].take_hand(&uid)?;
                self.players[self.acting].discard_card(card);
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

    pub(super) fn apply_deck_arrangement(&mut self, pending: Pending) {
        let deck = &mut self.players[pending.side].deck;
        if pending.shuffle {
            self.random.shuffle(deck);
        } else if pending.rule.mode == Mode::Hiker {
            let chosen = deck
                .remove(pending.selected[0])
                .expect("deck index selected");
            self.random.shuffle(deck);
            deck.push_front(chosen);
        } else {
            let top: Vec<_> = deck.drain(..pending.selected.len()).collect();
            for &index in pending.selected.iter().rev() {
                deck.push_front(top[index].clone());
            }
        }
    }

    pub(super) fn legacy_arrange(&mut self, side: usize, choices: &[usize]) -> Result<(), String> {
        let single = || {
            let [index] = choices else {
                return Err("deck arrangement needs one choice");
            };
            Ok(*index)
        };
        match self.phase {
            Phase::ArrangeSide => {
                let mut legal = Vec::new();
                self.arrange_actions(&mut legal);
                let action = legal
                    .into_iter()
                    .filter(|action| matches!(action, Action::ChooseArrangeSide { .. }))
                    .nth(single()?)
                    .ok_or("invalid deck side")?;
                self.advance(side, action)?;
            }
            Phase::ArrangeTop => {
                self.advance(side, Action::ChooseArrangeTop { index: single()? })?;
            }
            Phase::ArrangeMode => {
                let index = single()?;
                if index > 1 {
                    return Err("invalid arrangement mode".into());
                }
                self.advance(side, Action::ChooseArrangeMode { order: index == 0 })?;
            }
            Phase::ArrangeOrder => {
                for &index in choices {
                    self.advance(side, Action::SelectArrange { index })?;
                }
                self.advance(side, Action::ConfirmArrange)?;
            }
            Phase::ArrangePeek if choices.is_empty() => {
                self.advance(side, Action::ConfirmArrange)?;
            }
            _ => return Err("invalid arrangement choice".into()),
        }
        Ok(())
    }
}
