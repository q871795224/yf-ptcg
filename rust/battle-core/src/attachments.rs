//! Public selection of Tools, Stadiums and special Energy attached to the field.

use super::*;

#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(rename_all = "snake_case")]
enum Filter {
    FieldCards,
    ToolOrStadium,
    OpponentEnergy,
    OpponentSpecialEnergy,
    OpponentToolEnergyOrStadium,
}

#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(rename_all = "snake_case")]
enum Scope {
    Own,
    Opponent,
    Both,
    OpponentActive,
    BothActive,
}
#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(rename_all = "snake_case")]
enum CardFilter {
    Tool,
    Energy,
    SpecialEnergy,
    ToolOrStadium,
    ToolSpecialEnergyOrStadium,
}
#[derive(Clone, Copy, Debug, Default, Deserialize)]
#[serde(rename_all = "snake_case")]
enum Destination {
    #[default]
    Discard,
    Hand,
    Lost,
    Deck,
    DeckTop,
}
#[derive(Clone, Copy)]
enum Origin {
    Trainer,
    Ability(Slot),
    Attack { index: usize, target: Slot },
}

#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(deny_unknown_fields)]
pub(super) struct Rule {
    filter: Filter,
    #[serde(default)]
    scope: Option<Scope>,
    #[serde(default)]
    card_filter: Option<CardFilter>,
    #[serde(default)]
    destination: Destination,
    #[serde(default)]
    all: bool,
    #[serde(default)]
    supporter: bool,
    #[serde(default)]
    opening_only: bool,
    limit: usize,
    optional: bool,
    #[serde(default)]
    cost_dark_pokemon: bool,
    #[serde(default)]
    hand_cost: usize,
    #[serde(default)]
    coin: bool,
}

impl Rule {
    fn cost_count(self) -> usize {
        self.hand_cost.max(usize::from(self.cost_dark_pokemon))
    }
}

#[derive(Clone, Debug, Serialize)]
#[serde(tag = "kind", rename_all = "snake_case")]
enum Candidate {
    Tool {
        owner: usize,
        target: Slot,
        uid: String,
    },
    Energy {
        owner: usize,
        target: Slot,
        index: usize,
        uid: String,
    },
    Stadium {
        owner: usize,
        uid: String,
    },
}

#[derive(Clone)]
pub(super) struct Pending {
    uid: String,
    origin: Origin,
    can_cancel: bool,
    rule: Rule,
    candidates: Vec<Candidate>,
    selected: Vec<usize>,
    cost: Vec<usize>,
}

#[derive(Debug, Serialize)]
pub(super) struct View {
    candidates: Vec<Candidate>,
    selected: Vec<usize>,
    min: usize,
    max: usize,
    #[serde(skip_serializing_if = "Option::is_none")]
    cost: Option<CostView>,
}

#[derive(Debug, Serialize)]
struct CostView {
    cards: Vec<String>,
    eligible: Vec<usize>,
    selected: Vec<usize>,
    required: usize,
}

impl Battle {
    pub(super) fn legacy_attachment_choices(
        &mut self,
        side: usize,
        choices: &[usize],
    ) -> Result<(), String> {
        let view = self
            .attachment_view()
            .ok_or("attachment choice is absent")?;
        if let Some(cost) = view.cost {
            let indices = choices
                .iter()
                .map(|&choice| {
                    cost.eligible
                        .get(choice)
                        .copied()
                        .ok_or("invalid legacy attachment cost")
                })
                .collect::<Result<Vec<_>, _>>()?;
            for index in indices {
                self.advance(side, Action::SelectTrainerCost { index })?;
            }
            self.advance(side, Action::ConfirmTrainerCost).map(|_| ())
        } else {
            for &index in choices {
                self.advance(side, Action::SelectAttachment { index })?;
            }
            self.advance(side, Action::ConfirmAttachments).map(|_| ())
        }
    }
    fn attachment_candidates(&self, rule: Rule, from_trainer: bool) -> Vec<Candidate> {
        let mut result = Vec::new();
        let sides: Vec<_> = match rule.filter {
            Filter::FieldCards => match rule.scope.unwrap_or(Scope::Opponent) {
                Scope::Own => vec![self.acting],
                Scope::Opponent | Scope::OpponentActive => vec![1 - self.acting],
                Scope::Both | Scope::BothActive => vec![0, 1],
            },
            Filter::ToolOrStadium => vec![0, 1],
            Filter::OpponentEnergy | Filter::OpponentSpecialEnergy => vec![1 - self.acting],
            Filter::OpponentToolEnergyOrStadium => vec![1 - self.acting],
        };
        for owner in sides {
            let player = &self.players[owner];
            let slots = player.active.iter().map(|slot| (Slot::Active, slot)).chain(
                player
                    .bench
                    .iter()
                    .enumerate()
                    .map(|(index, slot)| (Slot::Bench { index }, slot)),
            );
            for (target, pokemon) in slots {
                if from_trainer && self.protected_from_trainer(owner, target, rule.supporter) { continue; }
                if matches!(rule.scope, Some(Scope::OpponentActive | Scope::BothActive))
                    && target != Slot::Active
                {
                    continue;
                }
                match rule.filter {
                    Filter::FieldCards => {
                        let filter = rule.card_filter.unwrap_or(CardFilter::Energy);
                        if !matches!(filter, CardFilter::Energy | CardFilter::SpecialEnergy) {
                            for uid in pokemon.tool_ids() {
                                result.push(Candidate::Tool {
                                    owner,
                                    target,
                                    uid: uid.clone(),
                                });
                            }
                        }
                        if !matches!(filter, CardFilter::Tool | CardFilter::ToolOrStadium) {
                            for (index, uid) in pokemon.energy.iter().enumerate() {
                                if matches!(filter, CardFilter::Energy)
                                    || self.rules.card_kinds.get(uid)
                                        == Some(&zone::CardKind::SpecialEnergy)
                                {
                                    result.push(Candidate::Energy {
                                        owner,
                                        target,
                                        index,
                                        uid: uid.clone(),
                                    });
                                }
                            }
                        }
                    }
                    Filter::ToolOrStadium => {
                        for uid in pokemon.tool_ids() {
                            result.push(Candidate::Tool {
                                owner,
                                target,
                                uid: uid.clone(),
                            });
                        }
                    }
                    Filter::OpponentEnergy | Filter::OpponentSpecialEnergy => {
                        for (index, uid) in pokemon.energy.iter().enumerate() {
                            if matches!(rule.filter, Filter::OpponentEnergy)
                                || self.rules.card_kinds.get(uid)
                                    == Some(&zone::CardKind::SpecialEnergy)
                            {
                                result.push(Candidate::Energy {
                                    owner,
                                    target,
                                    index,
                                    uid: uid.clone(),
                                });
                            }
                        }
                    }
                    Filter::OpponentToolEnergyOrStadium => {
                        for uid in pokemon.tool_ids() {
                            result.push(Candidate::Tool {
                                owner,
                                target,
                                uid: uid.clone(),
                            });
                        }
                        for (index, uid) in pokemon.energy.iter().enumerate() {
                            if self.rules.card_kinds.get(uid)
                                == Some(&zone::CardKind::SpecialEnergy)
                            {
                                result.push(Candidate::Energy {
                                    owner,
                                    target,
                                    index,
                                    uid: uid.clone(),
                                });
                            }
                        }
                    }
                }
            }
        }
        if (matches!(
            rule.filter,
            Filter::ToolOrStadium | Filter::OpponentToolEnergyOrStadium
        ) || matches!(
            rule.card_filter,
            Some(CardFilter::ToolOrStadium | CardFilter::ToolSpecialEnergyOrStadium)
        )) && let Some(stadium) = &self.stadium
            && (!from_trainer || self.copied_supporter.is_some() || !self.rules.prism_stars.contains(&stadium.uid))
        {
            result.push(Candidate::Stadium {
                owner: stadium.owner,
                uid: stadium.uid.clone(),
            });
        }
        result
    }

    pub(super) fn can_discard_attachments(&self, rule: Rule) -> bool {
        (!rule.supporter || self.supporter_available())
            && (!rule.opening_only || self.turn == 2 && self.acting != self.first_side)
            && !self.attachment_candidates(rule, true).is_empty()
            && self.players[self.acting].hand.len() >= rule.cost_count() + usize::from(self.players[self.acting].virtual_trainer.is_none())
            && (!rule.cost_dark_pokemon
                || self.players[self.acting].hand.iter().any(|uid| {
                    self.rules
                        .pokemon
                        .get(uid)
                        .is_some_and(|pokemon| pokemon.element == Element::D)
                }))
    }

    pub(super) fn start_attachments(
        &mut self,
        uid: String,
        target: Option<Slot>,
        rule: Rule,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let candidates = self.attachment_candidates(rule, true);
        if target.is_some()
            || !self.players[self.acting].has_trainer(&uid)
            || !self.can_discard_attachments(rule)
            || rule.limit == 0
        {
            return Err("attachment removal is unavailable".into());
        }
        if rule.coin && !conditions::flip(&mut self.random, self.acting, events) {
            let trainer = self.players[self.acting].take_hand(&uid)?;
            self.players[self.acting].discard_card(trainer);
            events.push(Event::TrainerPlayed {
                side: self.acting,
                uid,
            });
            return Ok(());
        }
        self.pending_attachments = Some(Pending {
            uid,
            origin: Origin::Trainer,
            can_cancel: rule.cost_count() == 0 && !rule.coin,
            rule,
            candidates,
            selected: Vec::new(),
            cost: Vec::new(),
        });
        self.phase = if rule.cost_count() > 0 {
            Phase::TrainerAttachmentCost
        } else {
            Phase::TrainerAttachments
        };
        if rule.all {
            self.finish_attachments(events)?;
        }
        Ok(())
    }

    pub(super) fn attachment_view(&self) -> Option<View> {
        let pending = self.pending_attachments.as_ref()?;
        let max = pending.candidates.len().min(pending.rule.limit);
        let cost = (self.phase == Phase::TrainerAttachmentCost).then(|| {
            let hand = &self.players[self.acting].hand;
            CostView {
                cards: hand.clone(),
                eligible: hand
                    .iter()
                    .enumerate()
                    .filter(|(index, uid)| {
                        self.players[self.acting].hand_index(&pending.uid) != Some(*index)
                            && (!pending.rule.cost_dark_pokemon
                                || self
                                    .rules
                                    .pokemon
                                    .get(*uid)
                                    .is_some_and(|pokemon| pokemon.element == Element::D))
                    })
                    .map(|(index, _)| index)
                    .collect(),
                selected: pending.cost.clone(),
                required: pending.rule.cost_count(),
            }
        });
        Some(View {
            candidates: pending.candidates.clone(),
            selected: pending.selected.clone(),
            min: if pending.rule.optional { 0 } else { max },
            max,
            cost,
        })
    }

    pub(super) fn attachment_actions(&self, actions: &mut Vec<Action>) {
        let Some(view) = self.attachment_view() else {
            return;
        };
        if let Some(cost) = view.cost {
            for &index in &cost.selected {
                actions.push(Action::UnselectTrainerCost { index });
            }
            if cost.selected.len() < cost.required {
                actions.extend(
                    cost.eligible
                        .into_iter()
                        .filter(|index| !cost.selected.contains(index))
                        .map(|index| Action::SelectTrainerCost { index }),
                );
            } else {
                actions.push(Action::ConfirmTrainerCost);
            }
            actions.push(Action::CancelTrainer);
            return;
        }
        for &index in &view.selected {
            actions.push(Action::UnselectAttachment { index });
        }
        if view.selected.len() < view.max {
            actions.extend(
                (0..view.candidates.len())
                    .filter(|index| !view.selected.contains(index))
                    .map(|index| Action::SelectAttachment { index }),
            );
        }
        if view.selected.len() >= view.min {
            actions.push(Action::ConfirmAttachments);
        }
        if self
            .pending_attachments
            .as_ref()
            .is_some_and(|pending| pending.can_cancel)
        {
            actions.push(Action::CancelTrainer);
        }
    }

    pub(super) fn advance_attachments(
        &mut self,
        action: Action,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let mut legal = Vec::new();
        self.attachment_actions(&mut legal);
        if !legal.contains(&action) {
            return Err("attachment choice is unavailable".into());
        }
        let pending = self
            .pending_attachments
            .as_mut()
            .expect("attachment choice validated");
        match action {
            Action::SelectTrainerCost { index } => pending.cost.push(index),
            Action::UnselectTrainerCost { index } => pending.cost.retain(|&value| value != index),
            Action::ConfirmTrainerCost => self.phase = Phase::TrainerAttachments,
            Action::SelectAttachment { index } => pending.selected.push(index),
            Action::UnselectAttachment { index } => {
                pending.selected.retain(|&value| value != index)
            }
            Action::CancelTrainer => {
                self.pending_attachments = None;
                self.phase = Phase::Main;
            }
            Action::ConfirmAttachments => self.finish_attachments(events)?,
            _ => unreachable!("only attachment choices are enumerated"),
        }
        Ok(())
    }
    fn finish_attachments(&mut self, events: &mut Vec<Event>) -> Result<(), String> {
        let pending = self
            .pending_attachments
            .as_ref()
            .ok_or("attachment choice is absent")?;
        if let Origin::Attack { index, target } = pending.origin {
            self.phase = Phase::Main;
            return self.attack(index, target, &[], &[], None, None, events);
        }
        let pending = self.pending_attachments.take().expect("choice exists");
        match pending.origin {
            Origin::Trainer => {
                let player = &mut self.players[self.acting];
                let cost: Vec<_> = pending
                    .cost
                    .iter()
                    .map(|&index| player.hand[index].clone())
                    .collect();
                let mut indices = pending.cost.clone();
                indices.sort_unstable();
                for index in indices.into_iter().rev() {
                    player.remove_hand(index);
                }
                player.discard_cards(cost);
                let trainer = player.take_hand(&pending.uid)?;
                self.apply_field_attachments(&pending, false)?;
                self.players[self.acting].discard_card(trainer);
                if pending.rule.supporter {
                    self.supporter_used = true;
                }
                events.push(Event::TrainerPlayed {
                    side: self.acting,
                    uid: pending.uid,
                });
            }
            Origin::Ability(source) => {
                let pokemon = self.players[self.acting].slot_mut(source)?;
                pokemon.ability_used_turn = Some(self.turn);
                events.push(Event::AbilityUsed {
                    side: self.acting,
                    pokemon: pokemon.uid.clone(),
                    index: 0,
                });
                self.apply_field_attachments(&pending, false)?;
            }
            Origin::Attack { .. } => unreachable!(),
        }
        self.phase = Phase::Main;
        if self
            .side_field(0)
            .chain(self.side_field(1))
            .any(|pokemon| self.is_knocked_out(pokemon))
        {
            self.return_to_main = true;
            self.check_knockouts(events);
        }
        Ok(())
    }

    pub(super) fn take_attack_attachments(&mut self) -> Option<Pending> {
        if self
            .pending_attachments
            .as_ref()
            .is_some_and(|pending| matches!(pending.origin, Origin::Attack { .. }))
        {
            self.pending_attachments.take()
        } else {
            None
        }
    }

    pub(super) fn apply_field_attachments(
        &mut self,
        pending: &Pending,
        attack: bool,
    ) -> Result<(), String> {
        // Remove physical indices from the end, but append cards in the player's selection order.
        let selected = pending
            .selected
            .iter()
            .map(|&index| &pending.candidates[index])
            .filter(|candidate| {
                let (owner, target) = match candidate {
                    Candidate::Tool { owner, target, .. }
                    | Candidate::Energy { owner, target, .. } => (*owner, *target),
                    Candidate::Stadium { .. } => return true,
                };
                !attack
                    || owner == self.acting
                    || !self.players[owner].slot(target).is_some_and(|defender| {
                        let attacker = self.players[self.acting]
                            .active
                            .as_ref()
                            .expect("attacker exists");
                        self.attack_effects_blocked(attacker, defender, target, owner)
                    })
            })
            .cloned()
            .collect::<Vec<_>>();
        let mut energy = selected
            .iter()
            .filter_map(|candidate| match candidate {
                Candidate::Energy {
                    owner,
                    target,
                    index,
                    ..
                } => Some((*owner, *target, *index)),
                _ => None,
            })
            .collect::<Vec<_>>();
        energy.sort_by_key(|(owner, target, index)| {
            (
                *owner,
                match target {
                    Slot::Active => 0,
                    Slot::Bench { index } => index + 1,
                },
                *index,
            )
        });
        for (owner, target, index) in energy.into_iter().rev() {
            self.players[owner].slot_mut(target)?.energy.remove(index);
        }
        let mut shuffle = Vec::new();
        for candidate in selected {
            let (owner, uid, stadium) = match candidate {
                Candidate::Tool { owner, target, uid } => {
                    self.players[owner].slot_mut(target)?.remove_tool(&uid).ok_or("selected Tool is absent")?;
                    (owner, uid, false)
                }
                Candidate::Energy { owner, uid, .. } => (owner, uid, false),
                Candidate::Stadium { owner, uid } => {
                    self.stadium.take().ok_or("selected Stadium is absent")?;
                    (owner, uid, true)
                }
            };
            let player = &mut self.players[owner];
            match pending.rule.destination {
                Destination::Lost => player.lost.push(uid),
                _ if stadium => player.discard_card(uid),
                Destination::Discard => player.discard_card(uid),
                Destination::Hand => player.hand.push(uid),
                Destination::DeckTop => player.deck.push_front(uid),
                Destination::Deck => {
                    player.deck.push_back(uid);
                    if !shuffle.contains(&owner) {
                        shuffle.push(owner);
                    }
                }
            }
        }
        for owner in shuffle {
            self.random.shuffle(&mut self.players[owner].deck);
        }
        self.refresh_tool_suppression();
        Ok(())
    }

    pub(super) fn attachment_trigger_available(&self, source: Slot) -> bool {
        self.players[self.acting]
            .slot(source)
            .is_some_and(|pokemon| match self.rules.pokemon[&pokemon.uid].ability {
                Some(Ability::Attachments { rule, .. }) => {
                    !self.attachment_candidates(rule, false).is_empty()
                }
                _ => false,
            })
    }
    pub(super) fn can_attachment_ability(&self, source: Slot, index: usize) -> bool {
        self.players[self.acting]
            .slot(source)
            .is_some_and(|pokemon| match self.rules.pokemon[&pokemon.uid].ability {
                Some(Ability::Attachments { trigger, once, .. }) => {
                    index == 0
                        && (trigger == AbilityTrigger::Normal
                            || trigger == AbilityTrigger::Active && source == Slot::Active)
                        && (!once || pokemon.ability_used_turn != Some(self.turn))
                        && self.attachment_trigger_available(source)
                }
                _ => false,
            })
    }
    pub(super) fn start_attachment_ability(
        &mut self,
        source: Slot,
        can_cancel: bool,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let pokemon = self.players[self.acting]
            .slot(source)
            .ok_or("ability source is absent")?;
        let Some(Ability::Attachments { rule, .. }) = self.rules.pokemon[&pokemon.uid].ability
        else {
            return Err("attachment ability is absent".into());
        };
        let uid = pokemon.uid.clone();
        self.queue_attachment_effect(uid, Origin::Ability(source), can_cancel, rule);
        if rule.all
            || self
                .pending_attachments
                .as_ref()
                .is_some_and(|pending| pending.candidates.is_empty())
        {
            self.finish_attachments(events)?;
        }
        Ok(())
    }
    fn queue_attachment_effect(
        &mut self,
        uid: String,
        origin: Origin,
        can_cancel: bool,
        rule: Rule,
    ) {
        let candidates = self.attachment_candidates(rule, false);
        let selected = if rule.all {
            (0..candidates.len()).collect()
        } else {
            Vec::new()
        };
        self.pending_attachments = Some(Pending {
            uid,
            origin,
            can_cancel,
            rule,
            candidates,
            selected,
            cost: Vec::new(),
        });
        self.phase = Phase::TrainerAttachments;
    }
    pub(super) fn start_attack_attachments(
        &mut self,
        index: usize,
        target: Slot,
        rule: Rule,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let pokemon = self.players[self.acting]
            .active
            .as_ref()
            .ok_or("attacker is absent")?;
        let can_cancel = !pokemon.attack_committed(index, self.turn);
        self.queue_attachment_effect(
            pokemon.uid.clone(),
            Origin::Attack { index, target },
            can_cancel,
            rule,
        );
        if rule.all
            || self
                .pending_attachments
                .as_ref()
                .is_some_and(|pending| pending.candidates.is_empty())
        {
            self.finish_attachments(events)?;
        }
        Ok(())
    }
}
