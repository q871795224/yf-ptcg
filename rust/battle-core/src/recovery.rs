//! Public discard choices shared by card recovery and shuffle-back effects.

use super::*;

#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(rename_all = "snake_case")]
pub(super) enum RecoveryFilter {
    BasicEnergy,
    Supporter,
}

impl Battle {
    pub(super) fn can_recover(&self, filter: RecoveryFilter) -> bool {
        self.players[self.acting]
            .discard
            .iter()
            .any(|uid| self.rules.matches_recovery(uid, filter))
    }

    fn recovery(&self) -> Result<(&str, RecoveryFilter, usize, bool, bool), String> {
        let uid = self
            .pending_trainer
            .as_deref()
            .ok_or("discard recovery is not pending")?;
        let Some(Trainer::RecoverDiscard {
            filter,
            count,
            shuffle,
            optional,
        }) = self.rules.trainers.get(uid)
        else {
            return Err("discard recovery rule is absent".into());
        };
        if !(1..=2).contains(count) {
            return Err("unsupported recovery selection size".into());
        }
        Ok((uid, *filter, usize::from(*count), *shuffle, *optional))
    }

    pub(super) fn recovery_candidates(&self) -> Result<Vec<usize>, String> {
        let (_, filter, _, _, _) = self.recovery()?;
        Ok(self.players[self.acting]
            .discard
            .iter()
            .enumerate()
            .filter(|(_, uid)| self.rules.matches_recovery(uid, filter))
            .map(|(index, _)| index)
            .collect())
    }

    pub(super) fn recovery_actions(&self, actions: &mut Vec<Action>) -> Result<(), String> {
        let (_, _, count, _, optional) = self.recovery()?;
        let candidates = self.recovery_candidates()?;
        let limit = count.min(candidates.len());
        actions.push(Action::CancelRecovery);
        if optional {
            actions.push(Action::SelectDiscard {
                indices: Vec::new(),
            });
        }
        for (offset, &first) in candidates.iter().enumerate() {
            if optional || limit == 1 {
                actions.push(Action::SelectDiscard {
                    indices: vec![first],
                });
            }
            if limit == 2 {
                for &second in &candidates[offset + 1..] {
                    actions.push(Action::SelectDiscard {
                        indices: vec![first, second],
                    });
                }
            }
        }
        Ok(())
    }

    pub(super) fn finish_recovery(
        &mut self,
        indices: Vec<usize>,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let (uid, _, count, shuffle, optional) = self.recovery()?;
        let possible = self.recovery_candidates()?;
        let limit = count.min(possible.len());
        let mut sorted = indices.clone();
        sorted.sort_unstable();
        if indices.len() > limit
            || (!optional && indices.len() != limit)
            || sorted.windows(2).any(|pair| pair[0] == pair[1])
            || indices.iter().any(|index| !possible.contains(index))
        {
            return Err("invalid discard recovery selections".into());
        }
        let uid = uid.to_owned();
        let player = &mut self.players[self.acting];
        let card = player.take_hand(&uid)?;
        let selected: Vec<_> = indices
            .into_iter()
            .map(|index| player.discard[index].clone())
            .collect();
        for index in sorted.into_iter().rev() {
            player.discard.remove(index);
        }
        if shuffle {
            player.deck.extend(selected);
            self.random.shuffle(&mut player.deck);
        } else {
            player.hand.extend(selected);
        }
        events.push(Event::TrainerPlayed {
            side: self.acting,
            uid: card.clone(),
        });
        player.discard_card(card);
        self.pending_trainer = None;
        self.phase = Phase::Main;
        Ok(())
    }
}

impl Rules {
    fn matches_recovery(&self, uid: &str, filter: RecoveryFilter) -> bool {
        match filter {
            RecoveryFilter::BasicEnergy => self.basic_energy.contains_key(uid),
            RecoveryFilter::Supporter => {
                self.card_kinds.get(uid) == Some(&zone::CardKind::Supporter)
                    || self.draw_supporters.contains_key(uid)
                    || self.trainers.get(uid).is_some_and(|trainer| {
                        matches!(
                            trainer,
                            Trainer::Lillie
                                | Trainer::ShuffleDraw { .. }
                                | Trainer::DiscardDraw { .. }
                        )
                    })
            }
        }
    }
}
