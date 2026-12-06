//! Optional, variable attack costs are chosen before damage and paid exactly once.

use super::*;

#[derive(Clone, Copy, Debug, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
enum Source {
    Hand,
    SelfEnergy,
    FieldEnergy,
    Bench,
    Tools,
    Reveal,
}

#[derive(Clone, Copy, Debug, Default, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
enum Filter {
    #[default]
    Any,
    Basic,
    Item,
    Trainer,
}

#[derive(Clone, Copy, Debug, Default, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
enum Choice {
    #[default]
    Select,
    AllOrNone,
    Automatic,
}

#[derive(Clone, Debug, Deserialize)]
#[serde(deny_unknown_fields)]
pub(super) struct Rule {
    source: Source,
    bonus: u16,
    limit: usize,
    #[serde(default)]
    filter: Filter,
    #[serde(default)]
    choice: Choice,
    #[serde(default)]
    element: Option<Element>,
    #[serde(default)]
    name: Option<String>,
    #[serde(default)]
    can_cancel: bool,
    #[serde(default)]
    target_damage: Option<u16>,
}

#[derive(Clone, Debug, Serialize)]
#[serde(tag = "kind", rename_all = "snake_case")]
enum Candidate {
    Hand {
        index: usize,
        uid: String,
    },
    Energy {
        source: Slot,
        index: usize,
        uid: String,
    },
    Bench {
        index: usize,
        uid: String,
    },
    Tool {
        source: Slot,
        uid: String,
    },
}

#[derive(Clone)]
pub(super) struct Pending {
    index: usize,
    target: Slot,
    rule: Rule,
    candidates: Vec<Candidate>,
    selected: Vec<usize>,
    damage_target: Option<Slot>,
}

#[derive(Clone, Copy)]
pub(super) struct Paid {
    pub(super) bonus: u16,
    pub(super) target_damage: Option<(Slot, u16)>,
}

#[derive(Debug, Serialize)]
pub(super) struct View {
    candidates: Vec<Candidate>,
    selected: Vec<usize>,
    max: usize,
}

impl Battle {
    fn attack_cost_candidates(&self, rule: &Rule) -> Vec<Candidate> {
        let player = &self.players[self.acting];
        let mut candidates = Vec::new();
        if matches!(rule.source, Source::Hand | Source::Reveal) {
            for (index, uid) in player.hand.iter().enumerate() {
                let allowed = match rule.filter {
                    Filter::Any => true,
                    Filter::Basic => self.rules.basic_energy.contains_key(uid),
                    Filter::Item => self.rules.card_kinds.get(uid) == Some(&zone::CardKind::Item),
                    Filter::Trainer => matches!(
                        self.rules.card_kinds.get(uid),
                        Some(
                            zone::CardKind::Item
                                | zone::CardKind::Tool
                                | zone::CardKind::Supporter
                                | zone::CardKind::Stadium
                        )
                    ),
                } && rule
                    .name
                    .as_ref()
                    .is_none_or(|name| self.rules.card_names.get(uid) == Some(name));
                if allowed {
                    candidates.push(Candidate::Hand {
                        index,
                        uid: uid.clone(),
                    });
                }
            }
        } else if rule.source == Source::Bench {
            candidates.extend(player.bench.iter().enumerate().map(|(index, pokemon)| {
                Candidate::Bench {
                    index,
                    uid: pokemon.uid.clone(),
                }
            }));
        } else {
            for source in lifecycle::player_slots(player) {
                if rule.source == Source::SelfEnergy && source != Slot::Active {
                    continue;
                }
                let pokemon = player.slot(source).expect("field slot exists");
                if rule.source == Source::Tools {
                    for uid in pokemon.tool_ids() {
                        candidates.push(Candidate::Tool {
                            source,
                            uid: uid.clone(),
                        });
                    }
                } else {
                    for (index, uid) in pokemon.energy.iter().enumerate() {
                        if (rule.filter != Filter::Basic
                            || self.rules.basic_energy.contains_key(uid))
                            && rule.element.is_none_or(|element| {
                                self
                                    .energy_supply(uid, Some(pokemon), self.acting)
                                    .is_ok_and(|(kind, _)| kind == element || kind == Element::Any)
                            })
                        {
                            candidates.push(Candidate::Energy {
                                source,
                                index,
                                uid: uid.clone(),
                            });
                        }
                    }
                }
            }
        }
        candidates
    }

    pub(super) fn start_attack_cost(
        &mut self,
        index: usize,
        target: Slot,
        rule: Rule,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let candidates = self.attack_cost_candidates(&rule);
        let automatic = rule.choice == Choice::Automatic;
        let empty = candidates.is_empty() && rule.choice == Choice::Select;
        let selected = if automatic {
            (0..candidates.len()).collect()
        } else {
            Vec::new()
        };
        self.pending_attack_cost = Some(Pending {
            index,
            target,
            rule,
            candidates,
            selected,
            damage_target: None,
        });
        self.phase = Phase::AttackCost;
        if automatic || empty {
            self.finish_attack_cost(false, events)?;
        }
        Ok(())
    }

    pub(super) fn attack_cost_view(&self) -> Option<View> {
        let pending = self.pending_attack_cost.as_ref()?;
        Some(View {
            candidates: pending.candidates.clone(),
            selected: pending.selected.clone(),
            max: pending.rule.limit.min(pending.candidates.len()),
        })
    }

    pub(super) fn attack_cost_actions(&self, actions: &mut Vec<Action>) {
        let Some(pending) = &self.pending_attack_cost else {
            return;
        };
        if self.phase == Phase::AttackCostTarget {
            actions.extend(lifecycle::player_slots(&self.players[1 - self.acting]).map(|target| Action::ChooseCostDamageTarget { target }));
            return;
        }
        if pending.rule.choice == Choice::AllOrNone {
            actions.extend([true, false].map(|pay| Action::ChooseAttackCost { pay }));
        } else {
            actions.extend(
                pending
                    .selected
                    .iter()
                    .map(|&index| Action::UnselectAttackCost { index }),
            );
            if pending.selected.len() < pending.rule.limit {
                actions.extend(
                    (0..pending.candidates.len())
                        .filter(|index| !pending.selected.contains(index))
                        .map(|index| Action::SelectAttackCost { index }),
                );
            }
            if pending.rule.target_damage.is_none() || !pending.selected.is_empty() {
                actions.push(Action::ConfirmAttackCost);
            }
        }
        if pending.rule.can_cancel
            && self.players[self.acting]
                .active
                .as_ref()
                .is_some_and(|pokemon| !pokemon.attack_committed(pending.index, self.turn))
        {
            actions.push(Action::CancelAttack);
        }
    }

    pub(super) fn advance_attack_cost(
        &mut self,
        action: Action,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let mut legal = Vec::new();
        self.attack_cost_actions(&mut legal);
        if !legal.contains(&action) {
            return Err("unavailable attack cost choice".into());
        }
        let pending = self
            .pending_attack_cost
            .as_mut()
            .expect("attack cost exists");
        match action {
            Action::SelectAttackCost { index } => pending.selected.push(index),
            Action::UnselectAttackCost { index } => {
                pending.selected.retain(|&chosen| chosen != index)
            }
            Action::ConfirmAttackCost => self.finish_attack_cost(false, events)?,
            Action::ChooseCostDamageTarget { target } => {
                pending.damage_target = Some(target);
                self.finish_attack_cost(false, events)?;
            }
            Action::ChooseAttackCost { pay } => {
                pending.selected = if pay {
                    (0..pending.candidates.len()).collect()
                } else {
                    Vec::new()
                };
                self.finish_attack_cost(pay, events)?;
            }
            Action::CancelAttack => {
                self.pending_attack_cost = None;
                self.phase = Phase::Main;
            }
            _ => unreachable!(),
        }
        Ok(())
    }

    fn finish_attack_cost(&mut self, pay_all: bool, events: &mut Vec<Event>) -> Result<(), String> {
        if self.pending_attack_cost.as_ref().is_some_and(|pending|
            pending.rule.target_damage.is_some() && !pending.selected.is_empty() && pending.damage_target.is_none())
        {
            self.phase = Phase::AttackCostTarget;
            return Ok(());
        }
        let pending = self.pending_attack_cost.take().expect("attack cost exists");
        let chosen: Vec<_> = pending
            .selected
            .iter()
            .map(|&index| pending.candidates[index].clone())
            .collect();
        let units = if pending.rule.choice == Choice::AllOrNone {
            usize::from(pay_all)
        } else {
            chosen.len()
        };
        let player = &mut self.players[self.acting];
        let mut discarded = Vec::new();
        let mut hand_indices = Vec::new();
        let mut energy_indices = Vec::new();
        let mut bench_indices = Vec::new();
        for candidate in &chosen {
            match candidate {
                Candidate::Hand { index, uid } if pending.rule.source != Source::Reveal => {
                    hand_indices.push(*index);
                    discarded.push(uid.clone());
                }
                Candidate::Hand { .. } => {}
                Candidate::Energy { source, index, uid } => {
                    let position = match *source {
                        Slot::Active => 0,
                        Slot::Bench { index } => index + 1,
                    };
                    energy_indices.push((position, *source, *index));
                    discarded.push(uid.clone());
                }
                Candidate::Bench { index, .. } => {
                    let pokemon = &player.bench[*index];
                    discarded.extend(pokemon.underneath.clone());
                    discarded.push(pokemon.uid.clone());
                    discarded.extend(pokemon.energy.clone());
                    discarded.extend(pokemon.tool_ids().cloned());
                    bench_indices.push(*index);
                }
                Candidate::Tool { source, uid } => {
                    discarded.extend(player.slot_mut(*source)?.remove_tool(uid))
                }
            }
        }
        hand_indices.sort_unstable();
        for index in hand_indices.into_iter().rev() {
            player.remove_hand(index);
        }
        energy_indices.sort_by_key(|(position, _, index)| (*position, *index));
        for (_, source, index) in energy_indices.into_iter().rev() {
            player.slot_mut(source)?.energy.remove(index);
        }
        bench_indices.sort_unstable();
        for index in bench_indices.into_iter().rev() {
            player.bench.remove(index);
        }
        player.discard_cards(discarded);
        self.phase = Phase::Main;
        let paid = Paid {
            bonus: pending
                .rule
                .bonus
                .saturating_mul(units.min(u16::MAX as usize) as u16),
            target_damage: pending.damage_target.zip(pending.rule.target_damage),
        };
        self.attack(
            pending.index,
            pending.target,
            &[],
            &[],
            None,
            Some(paid),
            events,
        )
    }

    pub(super) fn legacy_attack_cost(
        &mut self,
        side: usize,
        choices: &[usize],
    ) -> Result<(), String> {
        let pending = self
            .pending_attack_cost
            .as_ref()
            .ok_or("attack cost is absent")?;
        if pending.rule.choice == Choice::AllOrNone {
            let [choice] = choices else {
                return Err("attack cost needs a yes/no choice".into());
            };
            if *choice > 1 {
                return Err("invalid attack cost choice".into());
            }
            self.advance(side, Action::ChooseAttackCost { pay: *choice == 0 })
                .map(|_| ())
        } else {
            for &index in choices {
                self.advance(side, Action::SelectAttackCost { index })?;
            }
            self.advance(side, Action::ConfirmAttackCost).map(|_| ())
        }
    }
}
