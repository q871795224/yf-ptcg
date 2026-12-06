//! Continuous Pokémon abilities used by native damage, cost and turn rules.

use super::*;

#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(tag = "kind", rename_all = "snake_case", deny_unknown_fields)]
pub(super) enum Passive {
    DoubleTools,
    VictoryStar,
    EffectShield,
    Princess,
    MetagrossExtend,
    FreezingGaze,
    VoltageStart,
    Harmonics,
    Roadblock,
    TrainerImmunity,
    MysteriousBuzz,
    Schooling,
    StatusShield { element: Element },
    DenseJungle,
    Sturdy,
    TyrantHeart,
    UltraBeastShield,
    BurningSpirit,
    IntimidatingPattern,
    AbsoluteSleep,
    ToolDiscardAttackCost,
    MultiTypeBonus { elements: [Element; 2], amount: u16 },
    DamageStatus { status: Condition },
    ReactiveCounters { count: u16, element: Option<Element> },
    LowHpBonus { amount: u16, threshold: u16, requires_damage: bool },
    DamageReduction { amount: u16, requires_basic: bool },
    TypeBonus { element: Element, amount: u16 },
    UltraBeastDefense,
    LowEnergyShield,
    TypeShield { element: Element },
    NonGxFreeRetreat,
    FirstTurnRetreat,
    RetreatLock,
    BasicAttackLock,
    WeatherGuard,
    BenchShield,
    Fluffy,
    IgnoreAffinity,
    DamageShield { against: Shield },
    PoisonBonus,
    RetreatAura { mode: RetreatAura },
    FreeRetreatWithEnergy { element: Option<Element> },
    FreeRetreatAgainstGx,
    FirstTurnEvolution,
    OpponentAttackTax,
    GxCountBonus,
    EnergyHeal,
}

#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(rename_all = "snake_case")]
pub(super) enum Shield {
    Colorless,
    Gx,
    Bench,
    SpecialEnergy,
}

#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(rename_all = "snake_case")]
pub(super) enum RetreatAura {
    BasicFree,
    OpponentPlus,
}

impl Battle {
    pub(super) fn protected_from_trainer(&self, owner: usize, target: Slot, supporter: bool) -> bool {
        if self.copied_supporter.is_some() { return false; }
        if owner == self.acting { return false; }
        let Some(pokemon) = self.players[owner].slot(target) else { return false; };
        matches!(self.rules.passive(pokemon), Some(Passive::TrainerImmunity))
            || supporter && self.rules.element(pokemon) == Element::Y
                && self.players[owner].bench.iter().any(|source| matches!(self.rules.passive(source), Some(Passive::MysteriousBuzz)))
    }

    pub(super) fn refresh_ability_suppression(&mut self) -> bool {
        let freezing = self.players.each_ref().map(|player| player.active.as_ref().is_some_and(|pokemon| matches!(self.rules.pokemon[&pokemon.uid].passive, Some(Passive::FreezingGaze))));
        for (owner, player) in self.players.iter_mut().enumerate() {
            for pokemon in player.active.iter_mut().chain(&mut player.bench) {
                let rule = &self.rules.pokemon[&pokemon.uid];
                pokemon.abilities_suppressed = freezing[1 - owner] && rule.mechanic == Mechanic::GX && !matches!(rule.passive, Some(Passive::FreezingGaze));
            }
        }
        let mut hp_changed = false;
        for player in &mut self.players {
            let count = player.active.iter().chain(&player.bench)
                .filter(|source| matches!(self.rules.passive(source), Some(Passive::Schooling))).count();
            for pokemon in player.active.iter_mut().chain(&mut player.bench) {
                let bonus = if self.rules.card_names.get(&pokemon.uid).map(String::as_str) == Some("弱丁鱼GX") {
                    20u16.saturating_mul(count.min(u16::MAX as usize) as u16)
                } else { 0 };
                hp_changed |= pokemon.team_hp_bonus != bonus;
                pokemon.team_hp_bonus = bonus;
            }
        }
        hp_changed
    }

    pub(super) fn after_energy_from_hand(
        &mut self,
        target: Slot,
        uid: &str,
        events: &mut Vec<Event>,
    ) {
        if !self.ongoing {
            return;
        }
        if self.rules.special_energy.get(uid) == Some(&special_energy::Special::Rainbow) {
            let pokemon = self.players[self.acting].slot_mut(target).expect("Energy recipient exists");
            pokemon.damage = pokemon.damage.saturating_add(10);
            events.push(Event::Counters { side: self.acting, target, amount: 10 });
        }
        let active_heals = self.players[self.acting]
            .active
            .as_ref()
            .is_some_and(|pokemon| {
                matches!(
                    self.rules.passive(pokemon),
                    Some(Passive::EnergyHeal)
                )
            });
        if target == Slot::Active && !self.status_protected(self.acting, target) && matches!(self.players[self.acting].active.as_ref()
            .and_then(|pokemon| self.rules.passive(pokemon)), Some(Passive::AbsoluteSleep))
        {
            self.players[self.acting].active.as_mut().expect("attachment recipient exists").conditions.apply(Condition::Asleep);
        }
        if active_heals {
            let pokemon = self.players[self.acting]
                .slot_mut(target)
                .expect("energy recipient exists");
            let amount = pokemon.heal(90, self.turn);
            if amount > 0 {
                events.push(Event::Healed {
                    side: self.acting,
                    target,
                    amount,
                });
            }
        }
        if let Some(&element) = self.rules.basic_energy.get(uid) {
            self.queue_energy_evolution(target, element);
        }
    }

    pub(super) fn clear_protected_conditions(&mut self) {
        for owner in 0..2 {
            let protected: Vec<_> = lifecycle::player_slots(&self.players[owner]).filter(|&target| self.status_protected(owner, target)).collect();
            for target in protected { self.players[owner].slot_mut(target).expect("protected slot exists").conditions.clear_all(); }
        }
    }

    pub(super) fn status_protected(&self, owner: usize, target: Slot) -> bool {
        let Some(pokemon) = self.players[owner].slot(target) else { return false; };
        self.side_field(owner).any(|source| match self.rules.passive(source) {
            Some(Passive::StatusShield { element }) => pokemon.energy.iter().any(|uid| self.supplies_type(pokemon, owner, uid, element)),
            _ => false,
        })
    }

    pub(super) fn side_field(&self, side: usize) -> impl Iterator<Item = &Pokemon> {
        let player = &self.players[side];
        player.active.iter().chain(&player.bench)
    }

    pub(super) fn retreat_ability(&self, slot: &Pokemon, owner: usize) -> i64 {
        let reduced = match self.rules.passive(slot) {
            Some(Passive::FreeRetreatWithEnergy { element })
                if slot.energy.iter().any(|uid| {
                    element.is_none_or(|element| self.supplies_type(slot, owner, uid, element))
                }) =>
            {
                self.rules.pokemon[&slot.uid].retreat as i64
            }
            Some(Passive::FreeRetreatAgainstGx)
                if self
                    .side_field(1 - owner)
                    .any(|other| self.rules.pokemon[&other.uid].mechanic == Mechanic::GX) =>
            {
                1000
            }
            Some(Passive::FirstTurnRetreat) if self.turn <= 2 => 1000,
            _ => 0,
        };
        let own_auras = if self.rules.is_field_basic(&slot.uid) {
            self.side_field(owner)
                .filter(|source| {
                    matches!(
                        self.rules.passive(source),
                        Some(Passive::RetreatAura {
                            mode: RetreatAura::BasicFree
                        })
                    )
                })
                .count() as i64
        } else {
            0
        };
        let enemy_auras = self
            .side_field(1 - owner)
            .filter(|source| {
                matches!(
                    self.rules.passive(source),
                    Some(Passive::RetreatAura {
                        mode: RetreatAura::OpponentPlus
                    })
                )
            })
            .count() as i64;
        let regular_free = self.rules.pokemon[&slot.uid].mechanic == Mechanic::Regular
            && self.side_field(owner).any(|source| matches!(self.rules.passive(source), Some(Passive::NonGxFreeRetreat)));
        enemy_auras - reduced - 1000 * own_auras - 1000 * i64::from(regular_free)
    }

    pub(super) fn passive_blocks_damage(&self, attacker: &Pokemon, defender: &Pokemon, target: Slot, owner: usize) -> bool {
        if self.rules.shield_blocks_damage(attacker, defender, target) { return true; }
        if owner == self.acting { return false; }
        if self.lusamine_protection[owner] == Some(self.turn) && self.rules.pokemon[&defender.uid].ultra_beast { return true; }
        if target != Slot::Active && self.stadium_rule() == Some(equipment::Stadium::SkyPillar) { return true; }
        if self.rules.pokemon[&attacker.uid].ultra_beast
            && self.side_field(owner).any(|source| matches!(self.rules.passive(source), Some(Passive::UltraBeastShield)))
            && defender.energy.iter().any(|uid| self.supplies_type(defender, owner, uid, Element::G)) { return true; }
        if matches!(target, Slot::Bench { .. }) && self.side_field(owner)
            .any(|source| matches!(self.rules.passive(source), Some(Passive::BenchShield))) { return true; }
        match self.rules.passive(defender) {
            Some(Passive::TypeShield { element }) => self.rules.element(attacker) == element,
            Some(Passive::LowEnergyShield) => attacker.energy.iter().map(|uid| self.energy_supply(uid, Some(attacker), self.acting)
                .map(|(_, units)| usize::from(units)).unwrap_or(0)).sum::<usize>() <= 2,
            _ => false,
        }
    }

    pub(super) fn attack_effects_blocked(&self, attacker: &Pokemon, defender: &Pokemon, target: Slot, owner: usize) -> bool {
        self.rules.shield_blocks_effects(attacker, defender) || self.attack_guard(defender, attacker).prevent_effects
            || owner != self.acting && target != Slot::Active && self.stadium_rule() == Some(equipment::Stadium::SkyPillar)
    }

    pub(super) fn opposing_counters_blocked(&self, owner: usize, target: Slot) -> bool {
        let Some(pokemon) = self.players[owner].slot(target) else { return true; };
        self.rules.element(pokemon) == Element::M
            && self.rules.active_tools(pokemon).any(|tool| matches!(tool, equipment::Tool::Defense { rule: equipment::Defense::Goggles }))
            || matches!(target, Slot::Bench { .. }) && self.side_field(owner)
                .any(|source| matches!(self.rules.passive(source), Some(Passive::BenchShield)))
    }

    pub(super) fn poison_bonus(&self, side: usize) -> u16 {
        self.side_field(1 - side)
            .filter(|slot| {
                matches!(
                    self.rules.passive(slot),
                    Some(Passive::PoisonBonus)
                )
            })
            .count() as u16
            * 10
    }

    pub(super) fn tyrant_heart_enabled(&self, owner: usize) -> bool {
        self.side_field(owner).count() <= self.side_field(1 - owner).count()
    }

    pub(super) fn burn_damage(&self, owner: usize) -> u16 {
        if self.side_field(1 - owner).any(|source| matches!(self.rules.passive(source), Some(Passive::BurningSpirit))) { 60 } else { 20 }
    }

    pub(super) fn can_pay_attack(
        &self,
        attacker: &Pokemon,
        attack: &Attack,
    ) -> Result<bool, String> {
        if matches!(self.rules.passive(attacker), Some(Passive::ToolDiscardAttackCost))
            && self.players[self.acting].discard.iter()
                .filter(|uid| self.rules.card_kinds.get(*uid) == Some(&zone::CardKind::Tool)).count() >= 9
        {
            return Ok(true);
        }
        let attack_tax = self.players[1 - self.acting]
            .active
            .as_ref()
            .is_some_and(|source| {
                matches!(
                    self.rules.passive(source),
                    Some(Passive::OpponentAttackTax)
                )
            });
        let counter_gain = if self.players[self.acting].prizes.iter().flatten().count()
            > self.players[1 - self.acting].prizes.iter().flatten().count() {
            self.rules.active_tools(attacker).filter(|tool| matches!(tool, equipment::Tool::CounterGain)).count()
        } else { 0 };
        let mut cost = attack.cost.clone();
        if self.stadium_rule() == Some(equipment::Stadium::ThunderMountain)
            && self.rules.element(attacker) == Element::L
            && let Some(index) = cost.iter().position(|element| *element == Element::L)
        {
            cost.remove(index);
        }
        if attack_tax && counter_gain == 0 {
            cost.push(Element::C);
        } else {
            for _ in 0..counter_gain.saturating_sub(usize::from(attack_tax)) {
                if let Some(index) = cost.iter().position(|element| *element == Element::C) { cost.remove(index); }
            }
        }
        self.has_attack_energy(attacker, &cost)
    }
}

impl Rules {
    pub(super) fn passive(&self, pokemon: &Pokemon) -> Option<Passive> {
        if pokemon.abilities_suppressed { None } else { self.pokemon[&pokemon.uid].passive }
    }

    pub(super) fn apply_attack_survival(&self, defender: &mut Pokemon, previous_damage: u16, amount: u16, turn: u64) {
        let sturdy = previous_damage == 0 && matches!(self.passive(defender), Some(Passive::Sturdy));
        let endure = defender.turn_markers.iter().any(|marker| marker.rule == turn_rules::Rule::Endure && marker.turn == turn);
        if amount > 0 && defender.damage >= self.hp(defender) && (sturdy || endure)
        {
            defender.damage = self.hp(defender).saturating_sub(10);
        }
    }

    pub(super) fn react_to_attack_damage(
        &self, defender: &Pokemon, attacker: &mut Pokemon, active: bool,
        damage: u16, side: usize, status_protected: bool, turn: u64, events: &mut Vec<Event>,
    ) {
        if !active || damage == 0 { return; }
        if !self.shield_blocks_effects(defender, attacker)
            && !(self.element(attacker) == Element::M && self.active_tools(attacker).any(|tool| matches!(tool, equipment::Tool::Defense { rule: equipment::Defense::Goggles }))) {
            let amount = defender.turn_markers.iter().filter(|marker| marker.rule == turn_rules::Rule::Shell && marker.turn == turn)
                .fold(0u16, |total, marker| total.saturating_add(marker.amount));
            if amount > 0 { attacker.damage = attacker.damage.saturating_add(amount); events.push(Event::Counters { side, target: Slot::Active, amount }); }
        }
        let reactions = self.active_tools(defender).filter_map(|tool| match tool {
            equipment::Tool::ReactiveCounters { count, element } => Some(Passive::ReactiveCounters { count, element }),
            _ => None,
        });
        for passive in self.passive(defender).into_iter().chain(reactions) {
        match passive {
            Passive::DamageStatus { status } => if !status_protected { attacker.conditions.apply(status); },
            Passive::ReactiveCounters { count, element }
                if element.is_none_or(|element| self.element(defender) == element)
                    && !(self.element(attacker) == Element::M && self.active_tools(attacker).any(|tool|
                        matches!(tool, equipment::Tool::Defense { rule: equipment::Defense::Goggles }))) =>
            {
                let amount = count.saturating_mul(10);
                attacker.damage = attacker.damage.saturating_add(amount);
                events.push(Event::Counters { side, target: Slot::Active, amount });
            }
            _ => {},
        }
        }
    }

    pub(super) fn shield_blocks_damage(
        &self,
        attacker: &Pokemon,
        defender: &Pokemon,
        target: Slot,
    ) -> bool {
        match self.passive(defender) {
            Some(Passive::DamageShield {
                against: Shield::Colorless,
            }) => self.element(attacker) == Element::C,
            Some(Passive::DamageShield {
                against: Shield::Gx,
            }) => self.pokemon[&attacker.uid].mechanic == Mechanic::GX,
            Some(Passive::DamageShield {
                against: Shield::Bench,
            }) => matches!(target, Slot::Bench { .. }),
            Some(Passive::DamageShield {
                against: Shield::SpecialEnergy,
            }) => attacker.energy.iter().any(|uid| {
                self.card_kinds.get(uid) == Some(&zone::CardKind::SpecialEnergy)
                    || self.colorless_energy.contains_key(uid)
            }),
            _ => false,
        }
    }

    pub(super) fn shield_blocks_effects(&self, attacker: &Pokemon, defender: &Pokemon) -> bool {
        matches!(self.passive(defender), Some(Passive::EffectShield)) || matches!(
            self.passive(defender),
            Some(Passive::DamageShield { against: Shield::Gx })
        ) && self.pokemon[&attacker.uid].mechanic == Mechanic::GX
    }
}
