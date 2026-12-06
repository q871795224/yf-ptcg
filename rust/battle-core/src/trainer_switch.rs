//! Trainer effects that let either player select a replacement Pokémon.

use super::*;

#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(deny_unknown_fields)]
pub(super) struct Rule {
    pub(super) both: bool,
    pub(super) opponent_chooses: bool,
    pub(super) supporter: bool,
    #[serde(default)]
    pub(super) prize_deficit: bool,
    #[serde(default)]
    pub(super) coin: bool,
    #[serde(default)]
    pub(super) own_only: bool,
    #[serde(default)]
    pub(super) active_type: Option<Element>,
    #[serde(default)]
    pub(super) heal_old_active: u16,
}

#[derive(Clone, Copy)]
struct Step {
    side: usize,
    chooser: usize,
}

#[derive(Clone)]
enum Origin { Trainer(String), Ability(Slot), PaidZoneAbility, Attack { index: usize, target: Slot } }

#[derive(Clone)]
pub(super) struct Pending {
    origin: Origin,
    can_cancel: bool,
    rule: Rule,
    steps: Vec<Step>,
    choices: Vec<usize>,
}

impl Pending {
    pub(super) fn chooser(&self) -> usize {
        self.steps[self.choices.len()].chooser
    }
}

impl Battle {
    pub(super) fn can_field_switch(&self, rule: Rule) -> bool {
        (!rule.supporter || self.supporter_available())
            && (!rule.prize_deficit
                || self.players[self.acting].prizes.iter().flatten().count()
                    > self.players[1 - self.acting]
                        .prizes
                        .iter()
                        .flatten()
                        .count())
            && rule.active_type.is_none_or(|element| {
                self.players[self.acting]
                    .active
                    .as_ref()
                    .is_some_and(|pokemon| self.rules.element(pokemon) == element)
            })
            && (if rule.own_only {
                !self.players[self.acting].bench.is_empty()
            } else {
                !self.players[1 - self.acting].bench.is_empty()
                    || rule.both && !self.players[self.acting].bench.is_empty()
            })
    }

    pub(super) fn start_field_switch(
        &mut self,
        uid: String,
        target: Option<Slot>,
        rule: Rule,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        if target.is_some()
            || !self.players[self.acting].has_trainer(&uid)
            || !self.can_field_switch(rule)
        {
            return Err("switching trainer is unavailable".into());
        }
        if rule.coin && !conditions::flip(&mut self.random, self.acting, events) {
            let trainer = self.players[self.acting].take_hand(&uid)?;
            self.players[self.acting].discard_card(trainer);
            events.push(Event::TrainerPlayed {
                side: self.acting,
                uid,
            });
            return Ok(());
        }
        self.queue_field_switch(Origin::Trainer(uid), rule, !rule.coin);
        Ok(())
    }

    pub(super) fn can_switch_ability(&self, source: Slot, index: usize) -> bool {
        let Some(pokemon) = self.players[self.acting].slot(source) else { return false; };
        match self.rules.pokemon[&pokemon.uid].ability {
            Some(Ability::FieldSwitch { trigger, once, rule }) => index == 0
                && (trigger == AbilityTrigger::Normal || trigger == AbilityTrigger::Active && source == Slot::Active)
                && (!once || pokemon.ability_used_turn != Some(self.turn)) && self.can_field_switch(rule),
            _ => false,
        }
    }

    pub(super) fn start_switch_ability(&mut self, source: Slot, can_cancel: bool) -> Result<(), String> {
        let pokemon = self.players[self.acting].slot(source).ok_or("switch ability source is absent")?;
        let Some(Ability::FieldSwitch { rule, .. }) = self.rules.pokemon[&pokemon.uid].ability else { return Err("switch ability is absent".into()); };
        if !self.can_field_switch(rule) { return Err("switch ability has no targets".into()); }
        self.queue_field_switch(Origin::Ability(source), rule, can_cancel);
        Ok(())
    }

    pub(super) fn start_paid_zone_switch(&mut self, can_cancel: bool) {
        let rule = Rule { both: false, opponent_chooses: true, supporter: false, prize_deficit: false,
            coin: false, own_only: false, active_type: None, heal_old_active: 0 };
        self.queue_field_switch(Origin::PaidZoneAbility, rule, can_cancel);
    }

    pub(super) fn start_attack_gust(&mut self, index: usize, target: Slot, opponent_chooses: bool, can_cancel: bool, both: bool) {
        let committed = self.players[self.acting].active.as_ref().is_some_and(|pokemon| pokemon.attack_committed(index, self.turn));
        let rule = Rule { both, opponent_chooses, supporter: false, prize_deficit: false, coin: false, own_only: false, active_type: None, heal_old_active: 0 };
        self.queue_field_switch(Origin::Attack { index, target }, rule, can_cancel && !committed);
    }

    pub(super) fn take_attack_gust(&mut self) -> (Option<usize>, Option<usize>) {
        if !self.pending_field_switch.as_ref().is_some_and(|pending| matches!(pending.origin, Origin::Attack { .. })) {
            return (None, None);
        }
        let pending = self.pending_field_switch.take().expect("attack switching exists");
        let mut choices = [None, None];
        for (step, bench) in pending.steps.iter().zip(pending.choices) {
            choices[usize::from(step.side == self.acting)] = Some(bench);
        }
        (choices[0], choices[1])
    }

    fn queue_field_switch(&mut self, origin: Origin, rule: Rule, can_cancel: bool) {
        let mut steps = Vec::new();
        let enemy = 1 - self.acting;
        if !rule.own_only && !self.players[enemy].bench.is_empty() {
            steps.push(Step {
                side: enemy,
                chooser: if rule.opponent_chooses {
                    enemy
                } else {
                    self.acting
                },
            });
        }
        if (rule.both || rule.own_only) && !self.players[self.acting].bench.is_empty() {
            steps.push(Step {
                side: self.acting,
                chooser: self.acting,
            });
        }
        self.pending_field_switch = Some(Pending {
            origin,
            can_cancel,
            rule,
            steps,
            choices: Vec::new(),
        });
        self.phase = Phase::TrainerFieldSwitch;
    }

    pub(super) fn field_switch_actions(&self, actions: &mut Vec<Action>) {
        let Some(pending) = &self.pending_field_switch else {
            return;
        };
        let step = pending.steps[pending.choices.len()];
        actions.extend(
            (0..self.players[step.side].bench.len())
                .map(|bench| Action::ChooseSwitchBench { bench }),
        );
        if pending.choices.is_empty() && pending.can_cancel {
            actions.push(Action::CancelTrainer);
        }
    }

    pub(super) fn advance_field_switch(
        &mut self,
        action: Action,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let mut legal = Vec::new();
        self.field_switch_actions(&mut legal);
        if !legal.contains(&action) {
            return Err("switching trainer choice is unavailable".into());
        }
        if action == Action::CancelTrainer {
            if self.pending_field_switch.as_ref().is_some_and(|pending| matches!(pending.origin, Origin::PaidZoneAbility)) {
                self.pending_zone = None;
            }
            self.pending_field_switch = None;
            self.phase = Phase::Main;
            return Ok(());
        }
        let Action::ChooseSwitchBench { bench } = action else {
            unreachable!()
        };
        let pending = self
            .pending_field_switch
            .as_mut()
            .expect("switch choice validated");
        pending.choices.push(bench);
        if pending.choices.len() != pending.steps.len() {
            return Ok(());
        }
        let pending = self
            .pending_field_switch
            .take()
            .expect("switch choice complete");
        if let Origin::Attack { index, target } = pending.origin {
            self.pending_field_switch = Some(pending);
            self.phase = Phase::Main;
            return self.attack(index, target, &[], &[], None, None, events);
        }
        let trainer_origin = matches!(pending.origin, Origin::Trainer(_));
        let trainer = match &pending.origin {
            Origin::Attack { .. } => unreachable!("attack switching resolves with its damage"),
            Origin::Trainer(uid) => Some(self.players[self.acting].take_hand(uid)?),
            Origin::PaidZoneAbility => {
                self.finish_zone(events)?;
                None
            }
            Origin::Ability(source) => {
                let pokemon = self.players[self.acting].slot_mut(*source)?;
                pokemon.ability_used_turn = Some(self.turn);
                events.push(Event::AbilityUsed { side: self.acting, pokemon: pokemon.uid.clone(), index: 0 });
                None
            }
        };
        for (step, bench) in pending.steps.iter().zip(pending.choices) {
            if trainer_origin && step.side != self.acting
                && (self.protected_from_trainer(step.side, Slot::Active, pending.rule.supporter)
                    || self.protected_from_trainer(step.side, Slot::Bench { index: bench }, pending.rule.supporter))
            { continue; }
            let pokemon = self.players[step.side].switch_active(bench, self.turn)?;
            events.push(Event::Switched {
                side: step.side,
                pokemon,
            });
            if step.side == self.acting && pending.rule.heal_old_active > 0 {
                let index = self.players[step.side].bench.len() - 1;
                let old = &mut self.players[step.side].bench[index];
                let amount = old.heal(pending.rule.heal_old_active, self.turn);
                if amount > 0 {
                    events.push(Event::Healed {
                        side: step.side,
                        target: Slot::Bench { index },
                        amount,
                    });
                }
            }
        }
        if let Some(trainer) = trainer {
            self.players[self.acting].discard_card(trainer.clone());
            if pending.rule.supporter { self.supporter_used = true; }
            events.push(Event::TrainerPlayed { side: self.acting, uid: trainer });
        }
        self.phase = Phase::Main;
        Ok(())
    }
}
