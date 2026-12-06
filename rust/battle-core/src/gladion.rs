//! Privately exchange Gladion for one facedown prize, then shuffle the hidden prizes.
use super::*;

#[derive(Debug, Serialize)]
pub(super) struct View { slots: Vec<Option<String>>, eligible: Vec<usize> }

impl Battle {
    pub(super) fn can_play_gladion(&self) -> bool {
        self.supporter_available() && self.has_hidden_prize(self.acting)
    }

    pub(super) fn start_gladion(&mut self, uid: String, target: Option<Slot>) -> Result<(), String> {
        if target.is_some() || !self.players[self.acting].has_trainer(&uid) || !self.can_play_gladion() {
            return Err("Gladion requires a facedown prize and an available Supporter".into());
        }
        self.pending_gladion = Some(uid);
        self.phase = Phase::GladionPrize;
        Ok(())
    }

    pub(super) fn gladion_view(&self) -> Option<View> {
        self.pending_gladion.as_ref()?;
        let player = &self.players[self.acting];
        let slots = player.prizes.iter().zip(&player.prize_face_up)
            .map(|(uid, face_up)| if *face_up { None } else { uid.clone() }).collect();
        let eligible = player.prizes.iter().zip(&player.prize_face_up).enumerate()
            .filter(|(_, (uid, face_up))| uid.is_some() && !**face_up).map(|(slot, _)| slot).collect();
        Some(View { slots, eligible })
    }

    pub(super) fn gladion_actions(&self, actions: &mut Vec<Action>) {
        if let Some(view) = self.gladion_view() {
            actions.extend(view.eligible.into_iter().map(|slot| Action::ChooseGladionPrize { slot }));
        }
    }

    pub(super) fn advance_gladion(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        let mut legal = Vec::new(); self.gladion_actions(&mut legal);
        if !legal.contains(&action) { return Err("invalid Gladion prize choice".into()); }
        let Action::ChooseGladionPrize { slot } = action else { unreachable!() };
        let uid = self.pending_gladion.take().expect("Gladion is pending");
        let player = &mut self.players[self.acting];
        let card = player.take_hand(&uid)?;
        let id = player.prize_ids[slot].expect("chosen prize has an identity");
        let prize = player.prizes[slot].replace(card).expect("chosen prize exists");
        let index = player.prize_order.iter().position(|(other, _)| *other == id).expect("chosen prize is in order");
        player.prize_order.remove(index);
        player.prize_order.push((id, uid.clone()));
        player.hand.push(prize);
        let mut hidden: VecDeque<_> = player.prizes.iter().zip(&player.prize_ids).zip(&player.prize_face_up)
            .filter_map(|((card, id), face_up)| (!face_up).then(|| card.as_ref().zip(*id).map(|(card, id)| (card.clone(), id))).flatten()).collect();
        self.random.shuffle(&mut hidden);
        for ((prize, id), face_up) in player.prizes.iter_mut().zip(&mut player.prize_ids).zip(&player.prize_face_up) {
            if prize.is_some() && !face_up {
                let (card, identity) = hidden.pop_front().expect("hidden prize counted");
                *prize = Some(card); *id = Some(identity);
            }
        }
        self.supporter_used = true;
        self.phase = Phase::Main;
        events.push(Event::TrainerPlayed { side: self.acting, uid });
        Ok(())
    }

    pub(super) fn legacy_gladion(&self, choices: &[usize]) -> Result<Action, String> {
        let [choice] = choices else { return Err("Gladion requires one prize".into()); };
        let player = &self.players[self.acting];
        let id = player.prize_order.iter().filter_map(|(id, _)| {
            player.prize_ids.iter().position(|candidate| *candidate == Some(*id))
                .filter(|&slot| !player.prize_face_up[slot]).map(|_| *id)
        }).nth(*choice).ok_or("invalid legacy Gladion prize")?;
        let slot = player.prize_ids.iter().position(|candidate| *candidate == Some(id)).ok_or("legacy prize identity is absent")?;
        Ok(Action::ChooseGladionPrize { slot })
    }
}
