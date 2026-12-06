//! Special conditions and between-turn knockout settlement.

use super::*;

#[derive(Clone, Copy, Debug, Deserialize, Serialize, Eq, PartialEq)]
#[serde(rename_all = "snake_case")]
pub enum Condition {
    Poisoned,
    Burned,
    Asleep,
    Paralyzed,
    Confused,
}

#[derive(Clone, Copy, Debug, Default, Deserialize, Serialize)]
#[serde(default, deny_unknown_fields)]
pub(super) struct Conditions {
    #[serde(skip)]
    double_sleep: bool,
    #[serde(skip)]
    poison_bonus: u16,
    #[serde(skip_serializing_if = "is_false")]
    poisoned: bool,
    #[serde(skip_serializing_if = "is_false")]
    burned: bool,
    #[serde(skip_serializing_if = "Option::is_none")]
    movement: Option<Condition>,
}

fn is_false(value: &bool) -> bool {
    !value
}

impl Conditions {
    pub(super) fn double_sleep(&mut self) { self.double_sleep = true; }
    pub(super) fn add_poison_bonus(&mut self, amount: u16) { self.poison_bonus = self.poison_bonus.saturating_add(amount); }

    pub(super) fn clear_all(&mut self) {
        *self = Self::default();
    }

    pub(super) fn is_empty(&self) -> bool {
        !self.poisoned && !self.burned && self.movement.is_none()
    }

    pub(super) fn count(&self) -> usize {
        usize::from(self.poisoned) + usize::from(self.burned) + usize::from(self.movement.is_some())
    }

    pub(super) fn has(&self, status: Condition) -> bool {
        match status {
            Condition::Poisoned => self.poisoned,
            Condition::Burned => self.burned,
            _ => self.movement == Some(status),
        }
    }

    pub(super) fn clear(&mut self, status: Condition) {
        if status == Condition::Asleep { self.double_sleep = false; }
        match status {
            Condition::Poisoned => { self.poisoned = false; self.poison_bonus = 0; },
            Condition::Burned => self.burned = false,
            _ if self.movement == Some(status) => self.movement = None,
            _ => {},
        }
    }

    pub(super) fn prevents_action(&self) -> bool {
        matches!(
            self.movement,
            Some(Condition::Asleep | Condition::Paralyzed)
        )
    }

    pub(super) fn is_confused(&self) -> bool {
        self.movement == Some(Condition::Confused)
    }

    pub(super) fn apply(&mut self, status: Condition) {
        match status {
            Condition::Poisoned => { self.poisoned = true; self.poison_bonus = 0; },
            Condition::Burned => self.burned = true,
            _ => { self.movement = Some(status); self.double_sleep = false; },
        }
    }
}

impl Battle {
    pub(super) fn complete_turn(&mut self, events: &mut Vec<Event>) {
        if !self.ongoing {
            self.finish_turn(events);
            return;
        }
        self.refresh_ability_suppression();
        if self.start_tool_limit_cleanup(tool_limit::Resume::Turn) { return; }
        for side in 0..2 {
            if self.status_protected(side, Slot::Active) {
                if let Some(pokemon) = self.players[side].active.as_mut() { pokemon.conditions.clear_all(); }
            }
        }
        let poison_bonus = [self.poison_bonus(0), self.poison_bonus(1)];
        let burn_damage = [self.burn_damage(0), self.burn_damage(1)];
        let burn_recovery = self.stadium_rule() != Some(equipment::Stadium::Volcano);
        for (side, player) in self.players.iter_mut().enumerate() {
            let Some(pokemon) = player.active.as_mut() else {
                continue;
            };
            let conditions = &mut pokemon.conditions;
            let added = u16::from(conditions.poisoned) * (10u16.saturating_add(poison_bonus[side]).saturating_add(conditions.poison_bonus))
                + u16::from(conditions.burned) * burn_damage[side];
            pokemon.damage = pokemon.damage.saturating_add(added);
            if added > 0 {
                events.push(Event::StatusDamage {
                    side,
                    amount: added,
                });
            }
            if conditions.burned && flip(&mut self.random, side, events) && burn_recovery {
                conditions.burned = false;
            }
            if conditions.movement == Some(Condition::Asleep) {
                let first = flip(&mut self.random, side, events);
                let second = !conditions.double_sleep || flip(&mut self.random, side, events);
                if first && second { conditions.movement = None; conditions.double_sleep = false; }
            } else if conditions.movement == Some(Condition::Paralyzed) && side == self.acting {
                conditions.movement = None;
            }
        }
        for player in &mut self.players {
            for pokemon in player.active.iter_mut().chain(&mut player.bench) {
                if pokemon.turn_markers.iter().any(|marker| marker.rule == turn_rules::Rule::DoomDream && marker.turn == self.turn) {
                    pokemon.damage = self.rules.hp(pokemon);
                    pokemon.knocked_out_by_attack = false;
                    pokemon.knocked_out_by_damage = false;
                }
            }
        }
        self.check_knockouts(events);
    }

    pub(super) fn check_knockouts(&mut self, events: &mut Vec<Event>) {
        self.refresh_ability_suppression();
        if self.start_tool_limit_cleanup(tool_limit::Resume::Knockouts) { return; }
        if self.check_winner(events) {
            return;
        }
        for side in 0..2 {
            let player = &self.players[side];
            let target = if player
                .active
                .as_ref()
                .is_some_and(|slot| self.is_knocked_out(slot))
            {
                Some(Slot::Active)
            } else {
                player
                    .bench
                    .iter()
                    .position(|slot| self.is_knocked_out(slot))
                    .map(|index| Slot::Bench { index })
            };
            if let Some(target) = target {
                if self.start_spell_tag(side, target) {
                    return;
                }
                self.finalize_knockout(side, target, events);
                return;
            }
        }
        for side in [1 - self.acting, self.acting] {
            if self.players[side].active.is_none() {
                self.request_promotion(side);
                return;
            }
        }
        self.pending_actor = None;
        if std::mem::take(&mut self.return_to_main) {
            self.phase = Phase::Main;
        } else {
            self.finish_turn(events);
        }
    }

    pub(super) fn finalize_knockout(&mut self, side: usize, target: Slot, events: &mut Vec<Event>) {
        if !self.start_knockout_energy(side, target) { self.remove_knockout(side, target, events); }
    }

    pub(super) fn remove_knockout(&mut self, side: usize, target: Slot, events: &mut Vec<Event>) {
        let market_reduction = self.stadium_rule() == Some(equipment::Stadium::BlackMarket)
            && side != self.acting
            && self.players[side].slot(target).is_some_and(|pokemon| {
                pokemon.knocked_out_by_damage && self.rules.element(pokemon) == Element::D
                    && pokemon.energy.iter().any(|uid| self.supplies_type(pokemon, side, uid, Element::D))
            });
        let vessel_reduction = self.players[side].slot(target).map_or(0, |pokemon| self.rules.active_tools(pokemon)
            .filter(|tool| matches!(tool, equipment::Tool::LifeVessel)).count());
        let player = &mut self.players[side];
        let removed = match target {
            Slot::Active => player.active.take().expect("active knockout was found"),
            Slot::Bench { index } => player.bench.remove(index),
        };
        if side != self.acting && (removed.knocked_out_by_attack || self.return_to_main) {
            if self.last_opponent_knockout[side] != Some(self.turn) { self.last_knockout_types[side].clear(); }
            let element = self.rules.element(&removed);
            if !self.last_knockout_types[side].contains(&element) { self.last_knockout_types[side].push(element); }
            self.last_opponent_knockout[side] = Some(self.turn);
            if removed.knocked_out_by_damage { self.last_attack_damage_knockout[side] = Some(self.turn); }
        }
        let prizes = self
            .rules
            .pokemon(&removed.uid)
            .expect("known Pokémon")
            .prize_count();
        let extra = if side != self.acting && removed.knocked_out_by_damage {
            removed.turn_markers.iter().filter(|marker| marker.rule == turn_rules::Rule::ExtraPrizes && marker.turn == self.turn)
                .map(|marker| usize::from(marker.amount)).sum()
        } else { 0 };
        let delayed = if side != self.acting {
            removed.turn_markers.iter().filter(|marker| marker.rule == turn_rules::Rule::DelayedExtraPrizes && marker.turn == self.turn)
                .map(|marker| usize::from(marker.amount)).sum()
        } else { 0 };
        let prizes = if side != self.acting && removed.turn_markers.iter().any(|marker| marker.rule == turn_rules::Rule::NoPrizes && marker.turn == self.turn) { 0 } else { prizes.saturating_add(extra).saturating_add(delayed).saturating_sub(usize::from(market_reduction)).saturating_sub(vessel_reduction) };
        events.push(Event::Knockout {
            side,
            pokemon: removed.uid.clone(),
            prizes,
        });
        player.discard_cards(removed.underneath);
        player.discard_card(removed.uid);
        player.discard_cards(removed.energy);
        player.discard_cards(removed.tool.into_iter().chain(removed.extra_tools));
        if prizes == 0 { self.check_knockouts(events); return; }
        self.pending_actor = Some(1 - side);
        self.phase = Phase::TakePrize {
            remaining: prizes.min(self.players[1 - side].prizes.iter().flatten().count()),
        };
        self.after_prize_promote = if matches!(target, Slot::Active)
            && !self.players[1 - side]
                .active
                .as_ref()
                .is_some_and(|slot| self.is_knocked_out(slot))
            && self.players[side]
                .bench
                .iter()
                .any(|slot| !self.is_knocked_out(slot))
        {
            Some(side)
        } else {
            None
        };
    }

    pub(super) fn resume_after_prizes(&mut self, events: &mut Vec<Event>) {
        if self.check_winner(events) {
            return;
        }
        if let Some(side) = self.after_prize_promote.take()
            && self.players[1 - side].active.is_some()
        {
            self.request_promotion(side);
            return;
        }
        self.check_knockouts(events);
    }

    pub(super) fn is_knocked_out(&self, slot: &Pokemon) -> bool {
        slot.damage >= self.rules.hp(slot)
    }

    fn request_promotion(&mut self, side: usize) {
        self.pending_actor = Some(side);
        self.phase = Phase::Promote;
    }

    fn check_winner(&mut self, events: &mut Vec<Event>) -> bool {
        for side in 0..2 {
            if self.players[side].prizes.iter().all(Option::is_none) {
                self.win_for(side, WinReason::Prizes, events);
                return true;
            }
        }
        for side in 0..2 {
            if self.players[side].active.is_none() && self.players[side].bench.is_empty() {
                self.win_for(1 - side, WinReason::NoPokemon, events);
                return true;
            }
        }
        false
    }
}

pub(super) fn flip(random: &mut random::Random, side: usize, events: &mut Vec<Event>) -> bool {
    let (heads, fresh) = random.draw_coin();
    if fresh { events.push(Event::Coin { side, heads }); }
    heads
}
