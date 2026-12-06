//! Damage expressions evaluated against the native field before type and effect modifiers.

use super::*;

#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(rename_all = "snake_case")]
pub(super) enum Scope {
    OwnActive,
    Defender,
    BothActive,
    OwnBench,
    OpponentBench,
    BothBench,
    OwnField,
    OpponentField,
    BothField,
}

#[derive(Debug, Deserialize)]
#[serde(tag = "kind", rename_all = "snake_case", deny_unknown_fields)]
pub(super) enum Metric {
    OpponentPrizesLastTurn,
    LostPokemon,
    Counters {
        scope: Scope,
    },
    Pokemon {
        scope: Scope,
        #[serde(default)]
        names: Vec<String>,
        #[serde(default)]
        evolved: bool,
        #[serde(default)]
        ultra_beast: bool,
        #[serde(default)]
        element: Option<Element>,
        #[serde(default)]
        name_contains: Option<String>,
    },
    Energy {
        scope: Scope,
        #[serde(default)]
        types: Vec<Element>,
        #[serde(default)]
        basic: bool,
        #[serde(default)]
        count_cards: bool,
    },
    Prizes {
        opponent: bool,
        taken: bool,
    },
    DefenderRetreat,
    DefenderStatuses,
    BenchTypes,
    BasicEnergyTypes {
        discard: bool,
        max_types: Option<usize>,
    },
    DiscardCards {
        opponent: bool,
        card_type: Option<zone::CardKind>,
        name: Option<String>,
    },
    OpponentTrainerHand,
    AttachedTools {
        scope: Scope,
    },
    Condition {
        check: Check,
    },
}

#[derive(Debug, Deserialize)]
#[serde(tag = "kind", rename_all = "snake_case", deny_unknown_fields)]
pub(super) enum Check {
    OwnAttackDamageKnockout,
    EnteredActive,
    FairyCharm,
    LostLightning,
    NamedSupporter { name: String },
    StadiumName { name: String },
    SelfDamaged,
    SelfUndamaged,
    BenchDamaged,
    DefenderDamaged,
    DefenderEvolved,
    DefenderStatus,
    DefenderBasic,
    DefenderGx,
    DefenderType { element: Element },
    DefenderStatusNamed { status: Condition },
    DefenderLowerHp,
    OpponentPrizesEqual { count: usize },
    OwnPrizesEqual { count: usize },
    OwnHandEmpty,
    SecondPlayerFirstTurn,
    OwnHandLarger,
    SupporterPlayed,
    EvolvedThisTurn { name: String },
    OpponentFieldHasType { element: Element },
    OpponentGx,
    OpponentUltraBeast,
    Stadium,
    Tool,
    SelfCounterThreshold { threshold: u16 },
    OpponentHandEnergy,
    OpponentHandPokemon,
}

impl Battle {
    pub(super) fn measure(&self, metric: &Metric, defender: &Pokemon) -> Result<i64, String> {
        let own = &self.players[self.acting];
        let opponent = &self.players[1 - self.acting];
        let attacker = own.active.as_ref().ok_or("no attacking Pokémon")?;
        let slots = |scope: Scope| -> Vec<&Pokemon> {
            match scope {
                Scope::OwnActive => vec![attacker],
                Scope::Defender => vec![defender],
                Scope::BothActive => vec![attacker, defender],
                Scope::OwnBench => own.bench.iter().collect(),
                Scope::OpponentBench => opponent.bench.iter().collect(),
                Scope::BothBench => own.bench.iter().chain(&opponent.bench).collect(),
                Scope::OwnField => own.active.iter().chain(&own.bench).collect(),
                Scope::OpponentField => opponent.active.iter().chain(&opponent.bench).collect(),
                Scope::BothField => self
                    .players
                    .iter()
                    .flat_map(|player| player.active.iter().chain(&player.bench))
                    .collect(),
            }
        };
        Ok(match metric {
            Metric::OpponentPrizesLastTurn => { let (turn, count) = self.turn_prizes_taken[1 - self.acting]; if turn.checked_add(1) == Some(self.turn) { i64::from(count) } else { 0 } },
            Metric::LostPokemon => own.lost.iter().filter(|uid| self.rules.is_pokemon(uid) && self.rules.pokemon.get(*uid).is_some_and(|pokemon| !pokemon.prism_star)).count() as i64,
            Metric::Counters { scope } => slots(*scope)
                .iter()
                .map(|slot| i64::from(slot.damage / 10))
                .sum(),
            Metric::Pokemon {
                scope,
                names,
                evolved,
                ultra_beast,
                element,
                name_contains,
            } => slots(*scope)
                .into_iter()
                .filter(|p| {
                    (!evolved || !self.rules.is_field_basic(&p.uid))
                        && (!ultra_beast || self.rules.pokemon[&p.uid].ultra_beast)
                        && (names.is_empty()
                            || names
                                .iter()
                                .any(|name| self.rules.card_names.get(&p.uid) == Some(name)))
                        && element.is_none_or(|element| self.rules.element(p) == element)
                        && name_contains.as_deref().is_none_or(|part| {
                            self.rules
                                .card_names
                                .get(&p.uid)
                                .is_some_and(|name| name.contains(part))
                        })
                })
                .count() as i64,
            Metric::Energy {
                scope,
                types,
                basic,
                count_cards,
            } => {
                let mut count = 0;
                for slot in slots(*scope) {
                    let owner = self.energy_owner(slot);
                    for uid in &slot.energy {
                        if *basic && !self.rules.basic_energy.contains_key(uid) { continue; }
                        let (element, units) = self.energy_supply(uid, Some(slot), owner)?;
                        if types.is_empty() || types.contains(&element) || element == Element::Any {
                            count += if *count_cards { 1 } else { i64::from(units) };
                        }
                    }
                }
                count
            }
            Metric::Prizes {
                opponent: enemy,
                taken,
            } => {
                let side = if *enemy { 1 - self.acting } else { self.acting };
                (if *taken {
                    self.prizes_taken[side]
                } else {
                    self.players[side].prizes.iter().flatten().count()
                }) as i64
            }
            Metric::DefenderRetreat => self.effective_retreat(defender, 1 - self.acting) as i64,
            Metric::DefenderStatuses => defender.conditions.count() as i64,
            Metric::BenchTypes => {
                let types: std::collections::BTreeSet<_> = own
                    .bench
                    .iter()
                    .map(|slot| self.rules.element(slot))
                    .collect();
                types.len() as i64
            }
            Metric::BasicEnergyTypes { discard, max_types } => {
                let cards = if *discard {
                    &own.discard
                } else {
                    &attacker.energy
                };
                let types: std::collections::BTreeSet<_> = cards
                    .iter()
                    .filter_map(|uid| self.rules.basic_energy.get(uid))
                    .collect();
                types.len().min(max_types.unwrap_or(usize::MAX)) as i64
            }
            Metric::DiscardCards {
                opponent: enemy,
                card_type,
                name,
            } => {
                let player = if *enemy { opponent } else { own };
                player
                    .discard
                    .iter()
                    .filter(|uid| {
                        card_type.is_none_or(|kind| self.rules.card_kinds.get(*uid) == Some(&kind))
                            && name.as_deref().is_none_or(|required| {
                                self.rules
                                    .card_names
                                    .get(*uid)
                                    .is_some_and(|value| value == required)
                            })
                    })
                    .count() as i64
            }
            Metric::OpponentTrainerHand => opponent
                .hand
                .iter()
                .filter(|uid| {
                    matches!(
                        self.rules.card_kinds.get(*uid),
                        Some(
                            zone::CardKind::Item
                                | zone::CardKind::Supporter
                                | zone::CardKind::Tool
                                | zone::CardKind::Stadium
                        )
                    )
                })
                .count() as i64,
            Metric::AttachedTools { scope } => slots(*scope)
                .iter()
                .map(|slot| slot.tool_ids().count() as i64)
                .sum(),
            Metric::Condition { check } => i64::from(match check {
                Check::OwnAttackDamageKnockout => self.last_attack_damage_knockout[self.acting] == self.turn.checked_sub(1),
                Check::EnteredActive => attacker.entered_active_turn == Some(self.turn),
                Check::FairyCharm => self.rules.active_tools(attacker).any(|tool| matches!(tool, equipment::Tool::FairyCharm { .. })),
                Check::LostLightning => own.lost.iter().any(|uid| self.rules.unattached_energy(uid).is_ok_and(|(element, _)| element == Element::L)),
                Check::NamedSupporter { name } => self.supporter_used && self.supporter_name.as_ref() == Some(name),
                Check::StadiumName { name } => self.stadium.as_ref().is_some_and(|stadium| self.rules.card_names.get(&stadium.uid) == Some(name)),
                Check::SelfDamaged => attacker.damage > 0,
                Check::SelfUndamaged => attacker.damage == 0,
                Check::BenchDamaged => own.bench.iter().any(|slot| slot.damage > 0),
                Check::DefenderDamaged => defender.damage > 0,
                Check::DefenderEvolved => !self.rules.is_field_basic(&defender.uid),
                Check::DefenderStatus => !defender.conditions.is_empty(),
                Check::DefenderBasic => self.rules.is_field_basic(&defender.uid),
                Check::DefenderGx => self.rules.pokemon[&defender.uid].mechanic == Mechanic::GX,
                Check::DefenderType { element } => self.rules.element(defender) == *element,
                Check::DefenderStatusNamed { status } => defender.conditions.has(*status),
                Check::DefenderLowerHp => {
                    self.rules.hp(defender).saturating_sub(defender.damage)
                        < self.rules.hp(attacker).saturating_sub(attacker.damage)
                }
                Check::OpponentPrizesEqual { count } => {
                    opponent.prizes.iter().flatten().count() == *count
                }
                Check::OwnPrizesEqual { count } => own.prizes.iter().flatten().count() == *count,
                Check::OwnHandEmpty => own.hand.is_empty(),
                Check::SecondPlayerFirstTurn => self.turn == 2,
                Check::OwnHandLarger => own.hand.len() > opponent.hand.len(),
                Check::SupporterPlayed => self.supporter_used,
                Check::EvolvedThisTurn { name } => {
                    attacker.evolved_turn == self.turn
                        && attacker
                            .underneath
                            .last()
                            .and_then(|uid| self.rules.card_names.get(uid))
                            == Some(name)
                }
                Check::OpponentFieldHasType { element } => opponent
                    .active
                    .iter()
                    .chain(&opponent.bench)
                    .any(|slot| self.rules.element(slot) == *element),
                Check::OpponentGx => self.gx_used[1 - self.acting],
                Check::OpponentUltraBeast => self.side_field(1 - self.acting)
                    .any(|pokemon| self.rules.pokemon[&pokemon.uid].ultra_beast),
                Check::Stadium => self.stadium.is_some(),
                Check::Tool => attacker.tool.is_some(),
                Check::SelfCounterThreshold { threshold } => attacker.damage / 10 >= *threshold,
                Check::OpponentHandEnergy => opponent
                    .hand
                    .iter()
                    .any(|uid| self.rules.is_energy(uid)),
                Check::OpponentHandPokemon => opponent
                    .hand
                    .iter()
                    .any(|uid| self.rules.is_pokemon(uid)),
            }),
        })
    }
}
