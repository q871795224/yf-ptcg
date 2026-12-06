//! Persistent cards attached to Pokémon and shared effects from the stadium slot.

use super::*;

#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(tag = "kind", rename_all = "snake_case", deny_unknown_fields)]
pub(super) enum Tool {
    LifeVessel,
    ExpShare,
    WishfulBaton,
    ReactiveCounters { count: u16, element: Option<Element> },
    SpellTag,
    ChoiceBand,
    WeaknessPolicy,
    BodybuildingDumbbells,
    PoisonBarb,
    EscapeBoard,
    DashPouch,
    CounterGain,
    FairyCharm {
        element: Element,
    },
    Memory {
        element: Element,
    },
    Defense {
        rule: Defense,
    },
    LowHpBonus {
        amount: u16,
        threshold: u16,
        requires_damage: bool,
    },
}

#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(rename_all = "snake_case")]
pub(super) enum Defense {
    Helmet,
    Pan,
    Goggles,
}

#[derive(Clone, Copy, Debug, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
pub(super) enum Stadium {
    JammingTower,
    Volcano,
    SkyPillar,
    BrookletHill,
    UltraSpace,
    Sea,
    Aether,
    Moon,
    Sun,
    PoTown,
    Mountain,
    ThunderMountain,
    HeatFactory,
    BlackMarket,
    LifeForest,
}

#[derive(Clone, Debug, Deserialize, Serialize)]
#[serde(deny_unknown_fields)]
pub(super) struct StadiumCard {
    pub(super) uid: String,
    pub(super) owner: usize,
}

impl Battle {
    pub(super) fn tool_limit(&self, pokemon: &Pokemon) -> usize {
        if matches!(self.rules.passive(pokemon), Some(passive::Passive::DoubleTools)) { 2 } else { 1 }
    }

    pub(super) fn can_attach_tool(&self, uid: &str, target: Slot) -> bool {
        self.rules.tools.contains_key(uid)
            && self.rules.card_kinds.get(uid) != Some(&zone::CardKind::Pokemon)
            && self.players[self.acting]
                .slot(target)
                .is_some_and(|pokemon| pokemon.tool_ids().count() < self.tool_limit(pokemon))
    }

    pub(super) fn attach_tool(
        &mut self,
        uid: String,
        target: Slot,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        if !self.can_attach_tool(&uid, target) {
            return Err("tool cannot be attached to the selected Pokémon".into());
        }
        let player = &mut self.players[self.acting];
        let card = player.take_hand(&uid)?;
        player.slot_mut(target)?.add_tool(card);
        events.push(Event::TrainerPlayed {
            side: self.acting,
            uid,
        });
        Ok(())
    }

    pub(super) fn can_play_stadium(&self, uid: &str) -> bool {
        !self.stadium_played
            && self.rules.stadiums.contains_key(uid)
            && !self
                .stadium
                .as_ref()
                .is_some_and(|s| self.rules.same_name(&s.uid, uid))
    }

    pub(super) fn play_stadium(
        &mut self,
        uid: String,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        if !self.can_play_stadium(&uid) {
            return Err("stadium is unavailable or has the same name as the active stadium".into());
        }
        let card = self.players[self.acting].take_hand(&uid)?;
        if let Some(old) = self.stadium.replace(StadiumCard {
            uid: card,
            owner: self.acting,
        }) {
            self.players[old.owner].discard_card(old.uid);
        }
        self.stadium_played = true;
        events.push(Event::TrainerPlayed {
            side: self.acting,
            uid,
        });
        if self.refresh_tool_suppression() {
            self.return_to_main = true;
            self.check_knockouts(events);
        }
        Ok(())
    }

    pub(super) fn refresh_tool_suppression(&mut self) -> bool {
        let suppressed = self.stadium_rule() == Some(Stadium::JammingTower);
        let mut changed = false;
        for player in &mut self.players {
            for pokemon in player.active.iter_mut().chain(&mut player.bench) {
                changed |= pokemon.tools_suppressed != suppressed;
                pokemon.tools_suppressed = suppressed;
            }
        }
        changed
    }

    pub(super) fn stadium_rule(&self) -> Option<Stadium> {
        self.stadium
            .as_ref()
            .and_then(|card| self.rules.stadiums.get(&card.uid))
            .copied()
    }

    pub(super) fn effective_retreat(&self, pokemon: &Pokemon, owner: usize) -> usize {
        let rule = &self.rules.pokemon[&pokemon.uid];
        let tool = self.rules.active_tools(pokemon).filter(|tool| matches!(tool, Tool::EscapeBoard)).count();
        let (added, reduced) = match self.stadium_rule() {
            Some(Stadium::Mountain) if self.rules.is_field_basic(&pokemon.uid) => (1, 0),
            Some(Stadium::Moon)
                if pokemon.energy.iter().any(|uid| {
                    self.energy_supply(uid, Some(pokemon), owner)
                        .is_ok_and(|(element, _)| matches!(element, Element::P | Element::D | Element::Any))
                }) =>
            {
                (0, 2)
            }
            _ => (0, 0),
        };
        (rule.retreat as i64 + added - reduced - tool as i64 + self.retreat_ability(pokemon, owner))
            .max(0) as usize
    }

    pub(super) fn can_retreat_with_status(&self, pokemon: &Pokemon) -> bool {
        !self.rules.pokemon[&pokemon.uid].field_item
            && !self.players[1 - self.acting].active.as_ref().is_some_and(|opponent|
            matches!(self.rules.passive(opponent), Some(passive::Passive::RetreatLock)))
            && pokemon.retreat_lock != Some(self.turn)
            && (!pokemon.conditions.prevents_action()
                || self.rules.active_tools(pokemon).any(|tool| matches!(tool, Tool::EscapeBoard)))
    }
}

impl Rules {
    pub(super) fn element(&self, pokemon: &Pokemon) -> Element {
        if self.card_names.get(&pokemon.uid).map(String::as_str) == Some("银伴战兽GX") {
            if let Some(element) = self.active_tools(pokemon).find_map(|tool| match tool { Tool::Memory { element } => Some(element), _ => None }) {
                return element;
            }
        }
        self.pokemon[&pokemon.uid].element
    }

    pub(super) fn active_tools<'a>(&'a self, pokemon: &'a Pokemon) -> impl Iterator<Item = Tool> + 'a {
        pokemon.tool_ids().filter_map(|uid| (!pokemon.tools_suppressed).then(|| self.tools.get(uid)).flatten().copied())
    }

    pub(super) fn tool_blocks_damage(&self, attacker: &Pokemon, defender: &Pokemon) -> bool {
        self.active_tools(defender).any(|tool| matches!(tool, Tool::FairyCharm { element }
            if self.element(defender) == Element::Y
                && self.element(attacker) == element
                && self.pokemon[&attacker.uid].mechanic == Mechanic::GX))
    }

    pub(super) fn hp(&self, pokemon: &Pokemon) -> u16 {
        let rule = &self.pokemon[&pokemon.uid];
        let bonus = if rule.evolution_stage == 1 { 40u16.saturating_mul(
            self.active_tools(pokemon).filter(|tool| matches!(tool, Tool::BodybuildingDumbbells)).count() as u16) } else { 0 };
        rule.hp.saturating_add(bonus).saturating_add(pokemon.team_hp_bonus)
    }

    pub(super) fn same_name(&self, first: &str, second: &str) -> bool {
        first == second
            || self
                .card_names
                .get(first)
                .is_some_and(|name| self.card_names.get(second) == Some(name))
    }
}

pub(super) struct Modifiers {
    pub(super) outgoing: u16,
    pub(super) outgoing_reduction: u16,
    pub(super) incoming: u16,
    pub(super) remove_weakness: bool,
}

impl Battle {
    pub(super) fn attack_modifiers(
        &self,
        attacker: &Pokemon,
        defender: &Pokemon,
        target: Slot,
        ignore_effects: bool,
        owner: usize,
    ) -> Modifiers {
        let own = &self.rules.pokemon[&attacker.uid];
        let enemy = &self.rules.pokemon[&defender.uid];
        let defender_element = self.rules.element(defender);
        let mut modifiers = Modifiers {
            outgoing: 0,
            outgoing_reduction: if self.players[1 - self.acting].active.as_ref().is_some_and(|source|
                matches!(self.rules.passive(source), Some(passive::Passive::IntimidatingPattern))) { 30 } else { 0 },
            incoming: 0,
            remove_weakness: false,
        };
        if target == Slot::Active {
            modifiers.outgoing = self.rules.active_tools(attacker).map(|tool| match tool {
                Tool::ChoiceBand if enemy.mechanic == Mechanic::GX => 30,
                Tool::LowHpBonus {
                    amount,
                    threshold,
                    requires_damage,
                } if (!requires_damage || attacker.damage > 0)
                    && self.rules.hp(attacker).saturating_sub(attacker.damage) <= threshold =>
                {
                    amount
                }
                _ => 0,
            }).fold(0u16, u16::saturating_add);
            modifiers.outgoing = modifiers
                .outgoing
                .saturating_add(self.supporter_attack_bonus);
            if own.ultra_beast {
                let beast_energy_count = attacker.energy.iter()
                    .filter(|uid| self.rules.special_energy.get(*uid) == Some(&special_energy::Special::BeastEnergy))
                    .count() as u16;
                modifiers.outgoing = modifiers.outgoing.saturating_add(30 * beast_energy_count);
            }
            if matches!(self.rules.passive(attacker), Some(passive::Passive::GxCountBonus)) {
                modifiers.outgoing += 30
                    * self
                        .side_field(1 - self.acting)
                        .filter(|slot| self.rules.pokemon[&slot.uid].mechanic == Mechanic::GX)
                        .count() as u16;
            }
        }
        if target == Slot::Active {
            if matches!(self.rules.passive(attacker), Some(passive::Passive::TyrantHeart)) && self.tyrant_heart_enabled(self.acting) {
                modifiers.outgoing = modifiers.outgoing.saturating_add(60);
            }
            if let Some(passive::Passive::LowHpBonus { amount, threshold, requires_damage }) = self.rules.passive(attacker) {
                if (!requires_damage || attacker.damage > 0) && self.rules.hp(attacker).saturating_sub(attacker.damage) <= threshold {
                    modifiers.outgoing = modifiers.outgoing.saturating_add(amount);
                }
            }
            let bonus = self.side_field(self.acting).filter_map(|source| match self.rules.passive(source) {
                Some(passive::Passive::TypeBonus { element, amount }) if self.rules.element(attacker) == element => Some(amount),
                Some(passive::Passive::MultiTypeBonus { elements, amount }) if elements.contains(&self.rules.element(attacker)) => Some(amount),
                Some(passive::Passive::Schooling) if self.rules.card_names.get(&attacker.uid).map(String::as_str) == Some("弱丁鱼GX") => Some(20),
                _ => None,
            }).fold(0u16, u16::saturating_add);
            modifiers.outgoing = modifiers.outgoing.saturating_add(bonus);
            if self.rules.element(attacker) == Element::F {
                modifiers.outgoing = modifiers.outgoing.saturating_add(20u16.saturating_mul(self.players[self.acting].bench.iter()
                    .filter(|pokemon| matches!(self.rules.passive(pokemon), Some(passive::Passive::Princess))).count() as u16));
            }
        }
        modifiers.remove_weakness = self.rules.active_tools(defender).any(|tool| matches!(tool, Tool::WeaknessPolicy))
            || (self.rules.active_tools(defender).any(|tool| matches!(tool, Tool::Defense { rule: Defense::Pan })) && defender_element == Element::M)
            || (self.stadium_rule() == Some(Stadium::Sun)
                && matches!(defender_element, Element::R | Element::M));
        modifiers.remove_weakness |= defender_element == Element::G && self.side_field(owner)
            .any(|source| matches!(self.rules.passive(source), Some(passive::Passive::WeatherGuard)));
        if !ignore_effects {
            let tool: u16 = self.rules.active_tools(defender).map(|tool| match tool {
                Tool::Defense {
                    rule: Defense::Helmet,
                } if own.mechanic == Mechanic::GX => 30,
                Tool::Defense {
                    rule: Defense::Pan | Defense::Goggles,
                } if defender_element == Element::M => 30,
                _ => 0,
            }).fold(0u16, u16::saturating_add);
            let stadium = if self.stadium_rule() == Some(Stadium::Aether)
                && self.rules.is_field_basic(&defender.uid)
                && matches!(defender_element, Element::G | Element::L)
            {
                30
            } else {
                0
            };
            let own_reduction = match self.rules.passive(defender) {
                Some(passive::Passive::DamageReduction { amount, requires_basic })
                    if !requires_basic || defender.energy.iter().any(|uid| self.rules.basic_energy.contains_key(uid)) => amount,
                Some(passive::Passive::Fluffy) if self.rules.element(attacker) != Element::R => 30,
                Some(passive::Passive::TyrantHeart) if self.tyrant_heart_enabled(owner) => 30,
                _ => 0,
            };
            let team = if enemy.ultra_beast && owner != self.acting {
                10 * self.side_field(owner).filter(|source| matches!(self.rules.passive(source),
                    Some(passive::Passive::UltraBeastDefense))).count() as u16
            } else { 0 };
            modifiers.incoming = tool.saturating_add(stadium).saturating_add(own_reduction).saturating_add(team);
        }
        modifiers
    }
}
