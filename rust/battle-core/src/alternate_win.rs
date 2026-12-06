//! Alternate victory abilities require an explicit action from the active Pokémon.
use super::*;

#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(rename_all = "snake_case")]
pub(super) enum Condition {
    Hand,
    Damage,
    Lost,
}

impl Battle {
    pub(super) fn can_unown_victory(&self, source: Slot, index: usize) -> bool {
        if source != Slot::Active || index != 0 {
            return false;
        }
        let player = &self.players[self.acting];
        let Some(pokemon) = player.active.as_ref() else {
            return false;
        };
        match self.rules.pokemon[&pokemon.uid].ability {
            Some(Ability::UnownVictory { condition }) => match condition {
                Condition::Hand => player.hand.len() >= 35,
                Condition::Damage => {
                    player
                        .bench
                        .iter()
                        .map(|pokemon| usize::from(pokemon.damage))
                        .sum::<usize>()
                        >= 660
                }
                Condition::Lost => {
                    self.players[1 - self.acting]
                        .lost
                        .iter()
                        .filter(|uid| {
                            self.rules.card_kinds.get(*uid) == Some(&zone::CardKind::Supporter)
                        })
                        .count()
                        >= 12
                }
            },
            _ => false,
        }
    }

    pub(super) fn use_unown_victory(
        &mut self,
        source: Slot,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        if !self.can_unown_victory(source, 0) {
            return Err("alternate victory condition is unmet".into());
        }
        let pokemon = self.players[self.acting]
            .slot(source)
            .ok_or("Unown is absent")?;
        events.push(Event::AbilityUsed {
            side: self.acting,
            pokemon: pokemon.uid.clone(),
            index: 0,
        });
        self.win_for(self.acting, WinReason::Unown, events);
        Ok(())
    }
}
