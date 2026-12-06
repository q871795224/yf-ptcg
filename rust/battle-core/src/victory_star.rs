//! Resolve Victory Star before any attack choices, preserving the sampled coin group.
use super::*;

#[derive(Clone, Debug, Deserialize)]
#[serde(tag = "kind", rename_all = "snake_case", deny_unknown_fields)]
pub(super) enum CoinGroup {
    Fixed { count: usize },
    Energy { element: Option<Element> },
    UntilTails,
}

#[derive(Clone)]
pub(super) struct Pending {
    index: usize,
    target: Slot,
    groups: Vec<CoinGroup>,
    pub(super) results: Vec<bool>,
}

impl Battle {
    fn sample_attack_coins(&mut self, groups: &[CoinGroup], events: &mut Vec<Event>) -> Result<Vec<bool>, String> {
        let attacker = self.players[self.acting].active.as_ref().ok_or("attacker is absent")?;
        let counts = groups.iter().map(|group| match group {
            CoinGroup::Fixed { count } => Ok(Some(*count)),
            CoinGroup::UntilTails => Ok(None),
            CoinGroup::Energy { element } => attacker.energy.iter().try_fold(0usize, |count, uid| {
                let (kind, units) = self.energy_supply(uid, Some(attacker), self.acting)?;
                Ok(count + if element.is_none_or(|value| value == kind || kind == Element::Any) { usize::from(units) } else { 0 })
            }).map(Some),
        }).collect::<Result<Vec<_>, String>>()?;
        let mut results = Vec::new();
        for count in counts {
            match count {
                Some(count) => for _ in 0..count { results.push(conditions::flip(&mut self.random, self.acting, events)); },
                None => loop {
                    let heads = conditions::flip(&mut self.random, self.acting, events);
                    results.push(heads);
                    if !heads { break; }
                },
            }
        }
        Ok(results)
    }

    pub(super) fn start_victory(&mut self, index: usize, target: Slot, events: &mut Vec<Event>) -> Result<bool, String> {
        if !self.ongoing || self.victory_used_turn[self.acting] == Some(self.turn)
            || !self.side_field(self.acting).any(|pokemon| matches!(self.rules.passive(pokemon), Some(passive::Passive::VictoryStar))) {
            return Ok(false);
        }
        let groups = self.resolved_attack(&self.rules, index)?.coin_plan.clone();
        if groups.is_empty() { return Ok(false); }
        let results = self.sample_attack_coins(&groups, events)?;
        if results.is_empty() { return Ok(false); }
        self.pending_victory = Some(Pending { index, target, groups, results });
        self.phase = Phase::VictoryChoice;
        Ok(true)
    }

    pub(super) fn advance_victory(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        match (self.phase, action) {
            (Phase::VictoryChoice, Action::ChooseVictoryStar { reroll: true }) => {
                let groups = self.pending_victory.as_ref().ok_or("Victory Star is absent")?.groups.clone();
                let results = self.sample_attack_coins(&groups, events)?;
                self.pending_victory.as_mut().expect("Victory Star is pending").results = results;
                self.victory_used_turn[self.acting] = Some(self.turn);
                self.phase = Phase::VictoryResult;
                Ok(())
            }
            (Phase::VictoryChoice, Action::ChooseVictoryStar { reroll: false })
            | (Phase::VictoryResult, Action::ConfirmVictoryStar) => {
                let pending = self.pending_victory.take().ok_or("Victory Star is absent")?;
                self.random.install_coins(pending.results);
                self.victory_committed = true;
                self.phase = Phase::Main;
                self.begin_attack(pending.index, pending.target, events)
            }
            _ => Err("invalid Victory Star choice".into()),
        }
    }
}
