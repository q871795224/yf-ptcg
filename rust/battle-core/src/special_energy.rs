//! Context-sensitive Energy supplies used consistently by costs, formulas and retreat.
use super::*;

#[derive(Clone, Copy, Debug, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
pub(super) enum Special {
    Rainbow,
    Counter,
    Warp,
    BeastEnergy,
    SuperBoost,
    Memory,
}

impl Rules {
    pub(super) fn is_energy(&self, uid: &str) -> bool {
        self.basic_energy.contains_key(uid)
            || self
                .colorless_energy
                .get(uid)
                .is_some_and(|&count| count > 0)
            || self.special_energy.contains_key(uid)
    }
}

impl Battle {
    pub(super) fn energy_supply(
        &self,
        uid: &str,
        attached_to: Option<&Pokemon>,
        owner: usize,
    ) -> Result<(Element, u8), String> {
        let mut supply = match self.rules.special_energy.get(uid) {
            Some(Special::Rainbow) => (
                if attached_to.is_some() {
                    Element::Any
                } else {
                    Element::C
                },
                1,
            ),
            Some(Special::Counter)
                if attached_to.is_some_and(|pokemon| {
                    self.rules.pokemon[&pokemon.uid].mechanic == Mechanic::Regular
                }) && self.players[owner].prizes.iter().flatten().count()
                    > self.players[1 - owner].prizes.iter().flatten().count() =>
            {
                (Element::Any, 2)
            }
            Some(Special::BeastEnergy)
                if attached_to.is_some_and(|pokemon| self.rules.pokemon[&pokemon.uid].ultra_beast) =>
            {
                (Element::Any, 1)
            }
            Some(Special::SuperBoost)
                if attached_to.is_some_and(|pokemon| self.rules.pokemon[&pokemon.uid].evolution_stage == 2) =>
            {
                let stage_twos = self.side_field(owner)
                    .filter(|pokemon| self.rules.pokemon[&pokemon.uid].evolution_stage == 2)
                    .count();
                (Element::Any, if stage_twos >= 3 { 4 } else { 1 })
            }
            Some(Special::Counter | Special::Warp | Special::BeastEnergy | Special::SuperBoost | Special::Memory) => (Element::C, 1),
            None => self.rules.unattached_energy(uid)?,
        };
        if attached_to.is_some()
            && self.rules.basic_energy.get(uid) == Some(&Element::G)
            && self.side_field(owner).any(|pokemon| {
                matches!(
                    self.rules.passive(pokemon),
                    Some(passive::Passive::DenseJungle)
                )
            })
        {
            supply.1 = 2;
        }
        if attached_to.is_some() && self.card_locks[owner][5] == Some(self.turn) { supply.0 = Element::R; }
        Ok(supply)
    }

    pub(super) fn supplies_type(
        &self,
        pokemon: &Pokemon,
        owner: usize,
        uid: &str,
        required: Element,
    ) -> bool {
        self.energy_supply(uid, Some(pokemon), owner)
            .is_ok_and(|(element, _)| element == required || element == Element::Any)
    }

    pub(super) fn energy_owner(&self, pokemon: &Pokemon) -> usize {
        self.players
            .iter()
            .position(|player| {
                player
                    .active
                    .iter()
                    .chain(&player.bench)
                    .any(|candidate| std::ptr::eq(candidate, pokemon))
            })
            .unwrap_or(self.acting)
    }

    pub(super) fn has_attack_energy(
        &self,
        pokemon: &Pokemon,
        cost: &[Element],
    ) -> Result<bool, String> {
        let mut pools = pokemon
            .energy
            .iter()
            .map(|uid| {
                let (element, count) = self.energy_supply(uid, Some(pokemon), self.acting)?;
                Ok(energy::EnergyPool {
                    types: vec![element],
                    amount: i64::from(count),
                })
            })
            .collect::<Result<Vec<_>, String>>()?;
        Ok(energy::can_pay(
            cost,
            &mut pools,
            &Element::C,
            &Element::Any,
        ))
    }
}
