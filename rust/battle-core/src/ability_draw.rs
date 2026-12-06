//! Immediate draw abilities preserve the source slot and once-per-turn usage.
use super::*;

#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(rename_all = "snake_case")]
pub(super) enum Mode {
    Fixed,
    ToHand,
    DiscardHand,
    ShuffleBoth,
}

impl Battle {
    fn draw_ability_available(&self, mode: Mode, count: usize) -> bool {
        let player = &self.players[self.acting];
        match mode {
            Mode::Fixed => !player.deck.is_empty(),
            Mode::ToHand => player.hand.len() < count,
            Mode::DiscardHand => !player.hand.is_empty() || !player.deck.is_empty(),
            Mode::ShuffleBoth => true,
        }
    }

    pub(super) fn draw_trigger_available(&self, source: Slot) -> bool {
        let Some(pokemon) = self.players[self.acting].slot(source) else {
            return false;
        };
        match self.rules.pokemon[&pokemon.uid].ability {
            Some(Ability::Draw { mode, count, .. }) => self.draw_ability_available(mode, count),
            _ => false,
        }
    }

    pub(super) fn can_draw_ability(&self, source: Slot, index: usize) -> bool {
        let Some(pokemon) = self.players[self.acting].slot(source) else {
            return false;
        };
        match self.rules.pokemon[&pokemon.uid].ability {
            Some(Ability::Draw {
                trigger,
                once,
                mode,
                count,
            }) => {
                index == 0
                    && (trigger == AbilityTrigger::Normal
                        || trigger == AbilityTrigger::Active && source == Slot::Active)
                    && (!once || pokemon.ability_used_turn != Some(self.turn))
                    && self.draw_ability_available(mode, count)
            }
            _ => false,
        }
    }

    pub(super) fn use_draw_ability(
        &mut self,
        source: Slot,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let player = &mut self.players[self.acting];
        let pokemon = player.slot_mut(source)?;
        let Some(Ability::Draw { mode, count, .. }) = self.rules.pokemon[&pokemon.uid].ability
        else {
            return Err("draw ability is absent".into());
        };
        pokemon.ability_used_turn = Some(self.turn);
        events.push(Event::AbilityUsed {
            side: self.acting,
            pokemon: pokemon.uid.clone(),
            index: 0,
        });
        let count = match mode {
            Mode::ToHand => count.saturating_sub(player.hand.len()),
            Mode::DiscardHand => {
                let hand = std::mem::take(&mut player.hand);
                player.discard_cards(hand);
                count
            }
            _ => count,
        };
        if matches!(mode, Mode::ShuffleBoth) {
            for side in [self.acting, 1 - self.acting] {
                let player = &mut self.players[side];
                player.deck.extend(player.hand.drain(..));
                self.random.shuffle(&mut player.deck);
                lifecycle::draw_cards(player, side, count, events);
            }
        } else {
            lifecycle::draw_cards(player, self.acting, count, events);
        }
        self.phase = Phase::Main;
        Ok(())
    }
}
