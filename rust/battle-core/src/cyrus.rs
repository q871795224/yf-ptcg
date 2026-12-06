//! Cyrus lets the opponent choose two Benched Pokémon to keep.
use super::*;

impl Battle {
    pub(super) fn can_play_cyrus(&self) -> bool {
        self.supporter_available()
            && self.players[self.acting].active.as_ref().is_some_and(|pokemon|
                matches!(self.rules.element(pokemon), Element::W | Element::M))
            && self.players[1 - self.acting].bench.len() > 2
    }

    pub(super) fn start_cyrus(&mut self, uid: String, target: Option<Slot>) -> Result<(), String> {
        if target.is_some() || !self.players[self.acting].has_trainer(&uid) || !self.can_play_cyrus() {
            return Err("Cyrus requires an active Water or Metal Pokémon and more than two opposing Benched Pokémon".into());
        }
        self.pending_cyrus = Some(uid);
        self.phase = Phase::CyrusBench;
        Ok(())
    }

    pub(super) fn cyrus_actions(&self, actions: &mut Vec<Action>) {
        if self.pending_cyrus.is_none() { return; }
        let count = self.players[1 - self.acting].bench.len();
        for first in 0..count {
            for second in first + 1..count {
                actions.push(Action::KeepCyrusBench { indices: vec![first, second] });
            }
        }
    }

    pub(super) fn advance_cyrus(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        let Action::KeepCyrusBench { mut indices } = action else { return Err("invalid Cyrus choice".into()); };
        indices.sort_unstable();
        let mut legal = Vec::new(); self.cyrus_actions(&mut legal);
        if !legal.contains(&Action::KeepCyrusBench { indices: indices.clone() }) { return Err("invalid Cyrus bench selection".into()); }
        let uid = self.pending_cyrus.take().expect("Cyrus is pending");
        let trainer = self.players[self.acting].take_hand(&uid)?;
        let protected: Vec<_> = (0..self.players[1 - self.acting].bench.len()).map(|index|
            self.protected_from_trainer(1 - self.acting, Slot::Bench { index }, true)).collect();
        let opponent = &mut self.players[1 - self.acting];
        let mut kept = Vec::new();
        for (index, pokemon) in std::mem::take(&mut opponent.bench).into_iter().enumerate() {
            if indices.contains(&index) || protected[index] { kept.push(pokemon); continue; }
            opponent.deck.extend(pokemon.underneath);
            opponent.deck.push_back(pokemon.uid);
            opponent.deck.extend(pokemon.energy);
            opponent.deck.extend(pokemon.tool.into_iter().chain(pokemon.extra_tools));
        }
        opponent.bench = kept;
        self.random.shuffle(&mut opponent.deck);
        self.players[self.acting].discard_card(trainer);
        self.supporter_used = true;
        events.push(Event::TrainerPlayed { side: self.acting, uid });
        self.phase = Phase::Main;
        self.refresh_ability_suppression();
        self.return_to_main = true;
        self.check_knockouts(events);
        Ok(())
    }
}
