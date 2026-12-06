//! Beast Ball's private prize inspection and optional exchange.

use super::*;

#[derive(Serialize, Debug)]
pub(super) struct View {
    slots: Vec<Option<String>>,
}

impl Battle {
    pub(super) fn legacy_beast_prize(&self, choices: &[usize]) -> Result<Action, String> {
        if choices.len() > 1 { return Err("Beast Ball takes at most one prize".into()); }
        let player = &self.players[self.acting];
        let slot = choices.first().map(|&choice| {
            let (id, _) = player.prize_order.iter().filter(|(id, uid)| {
                player.prize_ids.iter().position(|candidate| *candidate == Some(*id))
                    .is_some_and(|slot| !player.prize_face_up[slot])
                    && self.rules.pokemon.get(uid).is_some_and(|rule| rule.ultra_beast)
            }).nth(choice).ok_or("invalid legacy Beast Ball choice")?;
            player.prize_ids.iter().position(|other| *other == Some(*id))
                .ok_or("legacy prize identity is absent")
        }).transpose()?;
        Ok(Action::ChooseBeastPrize { slot })
    }
    pub(super) fn beast_ball_view(&self) -> Option<View> {
        (self.phase == Phase::BeastPrize).then(|| View {
            slots: self.players[self.acting].prizes.clone(),
        })
    }

    pub(super) fn can_play_beast_ball(&self) -> bool {
        let player = &self.players[self.acting];
        player.prizes.iter().zip(&player.prize_face_up).any(|(prize, face_up)| prize.is_some() && !face_up)
    }

    pub(super) fn beast_prize_actions(&self, actions: &mut Vec<Action>) {
        actions.push(Action::ChooseBeastPrize { slot: None });
        actions.extend(
            self.players[self.acting]
                .prizes
                .iter()
                .enumerate()
                .filter_map(|(slot, card)| {
                    if self.players[self.acting].prize_face_up[slot] { return None; }
                    card.as_ref()
                        .and_then(|uid| self.rules.pokemon.get(uid))
                        .filter(|rule| rule.ultra_beast)
                        .map(|_| Action::ChooseBeastPrize { slot: Some(slot) })
                }),
        );
    }

    pub(super) fn finish_beast_ball(
        &mut self,
        slot: Option<usize>,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let uid = self
            .pending_trainer
            .as_ref()
            .ok_or("Beast Ball is absent")?;
        if !matches!(self.rules.trainers.get(uid), Some(Trainer::BeastBall))
            || slot.is_some_and(|slot| {
                self.players[self.acting].prize_face_up.get(slot).copied().unwrap_or(true)
                    || !self.players[self.acting]
                    .prizes
                    .get(slot)
                    .and_then(Option::as_ref)
                    .and_then(|card| self.rules.pokemon.get(card))
                    .is_some_and(|rule| rule.ultra_beast)
            })
        {
            return Err("invalid Beast Ball prize selection".into());
        }
        let player = &mut self.players[self.acting];
        let ball = player.take_hand(uid)?;
        if let Some(slot) = slot {
            let id = player.prize_ids[slot].expect("selected prize has an identity");
            let chosen = player.prizes[slot].replace(ball).expect("validated prize");
            let index = player
                .prize_order
                .iter()
                .position(|(original_id, _)| *original_id == id)
                .expect("prize order contains the selected card");
            player.prize_order[index].1 = uid.clone();
            player.hand.push(chosen);
        } else {
            player.discard_card(ball);
        }
        let mut hidden: VecDeque<_> = player
            .prizes
            .iter()
            .zip(&player.prize_ids)
            .zip(&player.prize_face_up)
            .filter_map(|((card, id), face_up)| (!face_up).then(|| card.as_ref().zip(*id).map(|(card, id)| (card.clone(), id))).flatten())
            .collect();
        self.random.shuffle(&mut hidden);
        for ((prize, id), face_up) in player.prizes.iter_mut().zip(&mut player.prize_ids).zip(&player.prize_face_up) {
            if prize.is_some() && !face_up {
                let (uid, prize_id) = hidden.pop_front().expect("hidden prize was counted");
                *prize = Some(uid);
                *id = Some(prize_id);
            }
        }
        events.push(Event::TrainerPlayed {
            side: self.acting,
            uid: uid.clone(),
        });
        self.pending_trainer = None;
        self.phase = Phase::Main;
        Ok(())
    }
}
