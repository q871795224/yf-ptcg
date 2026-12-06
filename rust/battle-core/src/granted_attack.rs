//! Attacks made available by an Ability or an attached Memory Energy.
use super::*;
use std::collections::BTreeSet;

#[derive(Clone)]
pub(super) struct Selected {
    pub(super) uid: String,
    pub(super) attack: usize,
    pub(super) internal_index: usize,
}

#[derive(Debug, Serialize)]
pub(super) struct View {
    index: usize,
    uid: String,
    original_index: usize,
    name: String,
}

impl Battle {
    fn granted_attacks(&self) -> Vec<(String, usize)> {
        let Some(attacker) = self.players[self.acting].active.as_ref() else { return Vec::new(); };
        let mut result = Vec::new();
        if !attacker.abilities_suppressed
            && matches!(self.rules.pokemon[&attacker.uid].ability, Some(Ability::ShadowHunt))
        {
            let mut seen = BTreeSet::new();
            for uid in &self.players[self.acting].discard {
                let Some(pokemon) = self.rules.pokemon.get(uid) else { continue; };
                if pokemon.evolution_stage != 0 || pokemon.field_item { continue; }
                let identity = self.rules.card_effect_ids.get(uid).unwrap_or(uid);
                for index in 0..pokemon.attacks.len() {
                    if seen.insert((identity, index)) { result.push((uid.clone(), index)); }
                }
            }
        }
        for energy in &attacker.energy {
            if self.rules.special_energy.get(energy) != Some(&special_energy::Special::Memory) { continue; }
            for uid in &attacker.underneath {
                if let Some(pokemon) = self.rules.pokemon.get(uid) {
                    result.extend((0..pokemon.attacks.len()).map(|index| (uid.clone(), index)));
                }
            }
        }
        result
    }

    pub(super) fn granted_attack_view(&self) -> Vec<View> {
        if self.phase != Phase::Main { return Vec::new(); }
        self.granted_attacks().into_iter().enumerate().map(|(index, (uid, original_index))| {
            let name = self.rules.pokemon[&uid].attacks[original_index].name.clone();
            View { index, uid, original_index, name }
        }).collect()
    }

    pub(super) fn resolved_attack<'a>(&self, rules: &'a Rules, index: usize) -> Result<&'a Attack, String> {
        if let Some(selected) = &self.current_copied_attack {
            if selected.index == index {
                return rules.pokemon(&selected.uid)?.attacks.get(selected.attack).ok_or("copied attack is absent".into());
            }
        }
        self.declared_attack(rules, index)
    }

    pub(super) fn declared_attack<'a>(&self, rules: &'a Rules, index: usize) -> Result<&'a Attack, String> {
        if let Some(selected) = &self.current_granted_attack {
            if selected.internal_index == index {
                return rules.pokemon(&selected.uid)?.attacks.get(selected.attack).ok_or("granted attack is absent".into());
            }
        }
        let attacker = self.players[self.acting].active.as_ref().ok_or("attacker is absent")?;
        rules.pokemon(&attacker.uid)?.attacks.get(index).ok_or("attack is absent".into())
    }

    pub(super) fn granted_attack_actions(&self, actions: &mut Vec<Action>) -> Result<(), String> {
        let Some(attacker) = self.players[self.acting].active.as_ref() else { return Ok(()); };
        let printed = self.rules.pokemon(&attacker.uid)?.attacks.len();
        for (index, (uid, original)) in self.granted_attacks().into_iter().enumerate() {
            let attack = &self.rules.pokemon[&uid].attacks[original];
            let chosen_name_locked = attacker.turn_markers.iter().any(|marker|
                marker.rule == turn_rules::Rule::ChosenAttackLock && marker.turn == self.turn
                    && self.rules.pokemon[&attacker.uid].attacks.get(marker.attack).is_some_and(|locked| locked.name == attack.name));
            if !self.attack_allowed(attack) || attacker.attack_locked(printed + index, self.turn, &attack.name) || chosen_name_locked
                || !self.can_pay_attack(attacker, attack)? { continue; }
            actions.extend(self.attack_targets(attack).into_iter().map(|target| Action::GrantedAttack { index, target }));
        }
        Ok(())
    }

    pub(super) fn select_granted_attack(&mut self, index: usize, target: Slot) -> Result<usize, String> {
        if !self.legal_actions()?.contains(&Action::GrantedAttack { index, target }) {
            return Err("granted attack is unavailable".into());
        }
        let (uid, attack) = self.granted_attacks().get(index).cloned().ok_or("granted attack is absent")?;
        let attacker = self.players[self.acting].active.as_ref().ok_or("attacker is absent")?;
        let internal_index = self.rules.pokemon(&attacker.uid)?.attacks.len() + index;
        self.current_granted_attack = Some(Selected { uid, attack, internal_index });
        Ok(internal_index)
    }

    pub(super) fn begin_granted_attack(&mut self, index: usize, target: Slot, events: &mut Vec<Event>) -> Result<(), String> {
        let internal = self.select_granted_attack(index, target)?;
        self.begin_attack(internal, target, events)
    }
}
