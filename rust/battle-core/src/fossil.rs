//! A physical Item becomes a Basic Pokémon only while it is in play.
use super::*;

impl Battle {
    pub(super) fn play_fossil(&mut self, uid: String, target: Option<Slot>, events: &mut Vec<Event>) -> Result<(), String> {
        let side = self.acting;
        let limit = self.bench_limit(side);
        let player = &mut self.players[side];
        if target.is_some() || player.bench.len() >= limit {
            return Err("Fossil requires an open Bench space".into());
        }
        let card = player.take_hand(&uid)?;
        let target = Slot::Bench { index: player.bench.len() };
        player.bench.push(Pokemon {
            uid: card, damage: 0, energy: Vec::new(), underneath: Vec::new(),
            played_turn: self.turn, entered_active_turn: None, evolved_turn: 0,
            ability_used_turn: None, conditions: Default::default(), tool: None, extra_tools: Vec::new(),
            tools_suppressed: false, abilities_suppressed: false, team_hp_bonus: 0, guards: Vec::new(),
            turn_markers: Vec::new(), attack_lock: None, retreat_lock: None,
            knocked_out_by_attack: false, knocked_out_by_damage: false, confusion_ready: None,
        });
        events.push(Event::TrainerPlayed { side, uid: uid.clone() });
        events.push(Event::Placed { side, pokemon: uid, target });
        Ok(())
    }

    pub(super) fn discard_fossil(&mut self, source: Slot, events: &mut Vec<Event>) -> Result<(), String> {
        let side = self.acting;
        let player = &mut self.players[side];
        let removed = match source {
            Slot::Active => player.active.take().ok_or("Fossil is absent")?,
            Slot::Bench { index } => player.bench.remove(index),
        };
        events.push(Event::AbilityUsed { side, pokemon: removed.uid.clone(), index: 0 });
        player.discard_cards(removed.underneath);
        player.discard_card(removed.uid);
        player.discard_cards(removed.energy);
        player.discard_cards(removed.tool.into_iter().chain(removed.extra_tools));
        self.return_to_main = true;
        self.check_knockouts(events);
        Ok(())
    }
}
