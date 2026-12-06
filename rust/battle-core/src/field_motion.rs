//! Return or remove whole Pokémon stacks while preserving physical selection order.
use super::*;

#[derive(Clone, Copy, Debug, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
enum Scope {
    OwnActive,
    OpponentActive,
    OpponentActiveWithBench,
    OpponentActiveStatus,
    OpponentBasic,
    OpponentBench,
    Own,
    OwnDamaged,
    OwnAll,
}
#[derive(Clone, Copy, Debug, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
enum Destination {
    Hand,
    Deck,
    Discard,
    Knockout,
}
#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(deny_unknown_fields)]
pub(super) struct Rule {
    scope: Scope,
    destination: Destination,
    count: usize,
    optional: bool,
    coin: bool,
}

impl Rule {
    fn owner(self, acting: usize) -> usize {
        if matches!(
            self.scope,
            Scope::OwnActive | Scope::Own | Scope::OwnDamaged | Scope::OwnAll
        ) {
            acting
        } else {
            1 - acting
        }
    }
    fn automatic(self) -> bool {
        matches!(
            self.scope,
            Scope::OpponentActive | Scope::OpponentActiveWithBench | Scope::OpponentActiveStatus
        )
    }
}
#[derive(Clone)]
enum Origin {
    Trainer { uid: String, supporter: bool },
    Attack { index: usize, target: Slot },
}
#[derive(Clone)]
pub(super) struct Pending {
    origin: Origin,
    rule: Rule,
    targets: Vec<Slot>,
    selected: Vec<Slot>,
    replacement: Option<usize>,
    can_cancel: bool,
}
#[derive(Debug, Serialize)]
pub(super) struct View {
    side: usize,
    targets: Vec<Slot>,
    selected: Vec<Slot>,
    min: usize,
    max: usize,
    replacements: Vec<usize>,
}

impl Battle {
    fn motion_targets(&self, rule: Rule) -> Vec<Slot> {
        let owner = rule.owner(self.acting);
        let player = &self.players[owner];
        lifecycle::player_slots(player)
            .filter(|&target| {
                let pokemon = player.slot(target).expect("field slot exists");
                match rule.scope {
                    Scope::OwnActive | Scope::OpponentActive => target == Slot::Active,
                    Scope::OpponentActiveWithBench => {
                        target == Slot::Active && !player.bench.is_empty()
                    }
                    Scope::OpponentActiveStatus => {
                        target == Slot::Active && !pokemon.conditions.is_empty()
                    }
                    Scope::OpponentBasic => {
                        self.rules.is_field_basic(&pokemon.uid)
                            && self.rules.pokemon[&pokemon.uid].mechanic != Mechanic::GX
                    }
                    Scope::OpponentBench => target != Slot::Active,
                    Scope::Own | Scope::OwnDamaged => {
                        (target != Slot::Active || !player.bench.is_empty())
                            && (rule.scope != Scope::OwnDamaged || pokemon.damage > 0)
                    }
                    Scope::OwnAll => true,
                }
            })
            .collect()
    }
    pub(super) fn can_motion_trainer(&self, rule: Rule, supporter: bool) -> bool {
        (!supporter || self.supporter_available()) && !self.motion_targets(rule).is_empty()
    }
    pub(super) fn start_motion_trainer(
        &mut self,
        uid: String,
        target: Option<Slot>,
        rule: Rule,
        supporter: bool,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        if target.is_some()
            || !self.players[self.acting].has_trainer(&uid)
            || !self.can_motion_trainer(rule, supporter)
        {
            return Err("field movement trainer is unavailable".into());
        }
        if rule.coin && !conditions::flip(&mut self.random, self.acting, events) {
            let trainer = self.players[self.acting].take_hand(&uid)?;
            self.players[self.acting].discard_card(trainer);
            self.supporter_used |= supporter;
            events.push(Event::TrainerPlayed {
                side: self.acting,
                uid,
            });
            return Ok(());
        }
        self.queue_motion(Origin::Trainer { uid, supporter }, rule, !rule.coin);
        if rule.automatic() {
            self.finish_motion(events)?;
        }
        Ok(())
    }
    pub(super) fn start_attack_motion(
        &mut self,
        index: usize,
        target: Slot,
        rule: Rule,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let can_cancel = !rule.coin
            && self.players[self.acting]
                .active
                .as_ref()
                .is_some_and(|pokemon| !pokemon.attack_committed(index, self.turn));
        self.queue_motion(Origin::Attack { index, target }, rule, can_cancel);
        if rule.automatic()
            || self
                .pending_motion
                .as_ref()
                .is_some_and(|pending| pending.targets.is_empty())
        {
            self.finish_motion(events)?;
        }
        Ok(())
    }
    fn queue_motion(&mut self, origin: Origin, rule: Rule, can_cancel: bool) {
        let targets = self.motion_targets(rule);
        let selected = if rule.automatic() {
            targets.iter().copied().take(rule.count).collect()
        } else {
            Vec::new()
        };
        self.pending_motion = Some(Pending {
            origin,
            rule,
            targets,
            selected,
            replacement: None,
            can_cancel,
        });
        self.phase = Phase::MotionTargets;
    }
    pub(super) fn motion_view(&self) -> Option<View> {
        let pending = self.pending_motion.as_ref()?;
        let max = pending.rule.count.min(pending.targets.len());
        Some(View {
            side: pending.rule.owner(self.acting),
            targets: pending.targets.clone(),
            selected: pending.selected.clone(),
            min: if pending.rule.optional { 0 } else { max },
            max,
            replacements: (0..self.players[self.acting].bench.len())
                .filter(|&index| !pending.selected.contains(&Slot::Bench { index }))
                .collect(),
        })
    }
    pub(super) fn motion_actions(&self, actions: &mut Vec<Action>) {
        let Some(pending) = &self.pending_motion else {
            return;
        };
        let view = self.motion_view().expect("motion exists");
        if self.phase == Phase::MotionReplacement {
            actions.extend(
                view.replacements
                    .into_iter()
                    .map(|bench| Action::ChooseMotionReplacement { bench }),
            );
            return;
        }
        actions.extend(
            pending
                .selected
                .iter()
                .copied()
                .map(|target| Action::UnselectMotion { target }),
        );
        if pending.selected.len() < view.max {
            actions.extend(
                view.targets
                    .into_iter()
                    .filter(|target| !pending.selected.contains(target))
                    .map(|target| Action::SelectMotion { target }),
            );
        }
        if pending.selected.len() >= view.min {
            actions.push(Action::ConfirmMotion);
        }
        if pending.can_cancel {
            actions.push(Action::CancelMotion);
        }
    }
    pub(super) fn advance_motion(
        &mut self,
        action: Action,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let mut legal = Vec::new();
        self.motion_actions(&mut legal);
        if !legal.contains(&action) {
            return Err("unavailable whole Pokémon selection".into());
        }
        let pending = self.pending_motion.as_mut().expect("motion exists");
        match action {
            Action::SelectMotion { target } => pending.selected.push(target),
            Action::UnselectMotion { target } => {
                pending.selected.retain(|selected| *selected != target)
            }
            Action::CancelMotion => {
                self.pending_motion = None;
                self.phase = Phase::Main;
            }
            Action::ChooseMotionReplacement { bench } => {
                pending.replacement = Some(bench);
                self.finish_motion(events)?;
            }
            Action::ConfirmMotion => {
                if matches!(pending.rule.scope, Scope::Own | Scope::OwnDamaged)
                    && pending.selected.contains(&Slot::Active)
                {
                    self.phase = Phase::MotionReplacement;
                } else {
                    self.finish_motion(events)?;
                }
            }
            _ => unreachable!(),
        }
        Ok(())
    }
    fn finish_motion(&mut self, events: &mut Vec<Event>) -> Result<(), String> {
        let pending = self.pending_motion.as_ref().ok_or("motion is absent")?;
        if let Origin::Attack { index, target } = pending.origin {
            self.phase = Phase::Main;
            return self.attack(index, target, &[], &[], None, None, events);
        }
        let pending = self.pending_motion.take().expect("motion exists");
        let Origin::Trainer { ref uid, supporter } = pending.origin else {
            unreachable!()
        };
        let trainer = self.players[self.acting].take_hand(uid)?;
        self.apply_field_motion(&pending, false, events)?;
        self.players[self.acting].discard_card(trainer);
        self.supporter_used |= supporter;
        events.push(Event::TrainerPlayed {
            side: self.acting,
            uid: uid.clone(),
        });
        self.phase = Phase::Main;
        self.return_to_main = true;
        self.check_knockouts(events);
        Ok(())
    }
    pub(super) fn apply_field_motion(
        &mut self,
        pending: &Pending,
        attack: bool,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        if attack && pending.rule.coin && !conditions::flip(&mut self.random, self.acting, events) {
            return Ok(());
        }
        let owner = pending.rule.owner(self.acting);
        let selected = pending
            .selected
            .iter()
            .copied()
            .filter(|&target| {
                !attack
                    || owner == self.acting
                    || !self.players[owner].slot(target).is_some_and(|defender| {
                        let attacker = self.players[self.acting]
                            .active
                            .as_ref()
                            .expect("attacker exists");
                        self.attack_effects_blocked(attacker, defender, target, owner)
                    })
            })
            .collect::<Vec<_>>();
        if pending.rule.destination == Destination::Knockout {
            for target in selected {
                let pokemon = self.players[owner].slot_mut(target)?;
                pokemon.damage = self.rules.hp(pokemon);
            }
            return Ok(());
        }
        let mut removals = selected.iter().copied().enumerate().collect::<Vec<_>>();
        removals.sort_by_key(|(_, target)| match target {
            Slot::Active => 0,
            Slot::Bench { index } => index + 1,
        });
        let mut removed: Vec<Option<Pokemon>> = vec![None; selected.len()];
        for (position, target) in removals.into_iter().rev() {
            removed[position] = Some(match target {
                Slot::Active => self.players[owner]
                    .active
                    .take()
                    .ok_or("active motion target is absent")?,
                Slot::Bench { index } => self.players[owner].bench.remove(index),
            });
        }
        for pokemon in removed.into_iter().flatten() {
            let mut cards = pokemon.underneath;
            cards.push(pokemon.uid);
            cards.extend(pokemon.energy);
            cards.extend(pokemon.tool.into_iter().chain(pokemon.extra_tools));
            let player = &mut self.players[owner];
            match pending.rule.destination {
                Destination::Hand => player.hand.extend(cards),
                Destination::Discard => player.discard_cards(cards),
                Destination::Deck => {
                    player.deck.extend(cards);
                    self.random.shuffle(&mut player.deck);
                }
                Destination::Knockout => unreachable!(),
            }
        }
        if let Some(bench) = pending.replacement {
            let shifted = selected
                .iter()
                .filter(|target| matches!(target, Slot::Bench { index } if *index < bench))
                .count();
            let mut pokemon = self.players[owner].bench.remove(bench - shifted);
            pokemon.entered_active_turn = Some(self.turn);
            events.push(Event::Promoted {
                side: owner,
                pokemon: pokemon.uid.clone(),
            });
            self.players[owner].active = Some(pokemon);
        }
        Ok(())
    }
    pub(super) fn legacy_motion_choices(
        &mut self,
        side: usize,
        choices: &[usize],
    ) -> Result<(), String> {
        if self.phase == Phase::MotionReplacement {
            let [index] = choices else {
                return Err("motion needs one replacement".into());
            };
            let replacements = self.motion_view().ok_or("motion absent")?.replacements;
            let bench = *replacements
                .get(*index)
                .ok_or("invalid motion replacement")?;
            self.advance(side, Action::ChooseMotionReplacement { bench })?;
        } else {
            let targets = self
                .pending_motion
                .as_ref()
                .ok_or("motion absent")?
                .targets
                .clone();
            for &index in choices {
                let target = *targets.get(index).ok_or("invalid motion target")?;
                self.advance(side, Action::SelectMotion { target })?;
            }
            self.advance(side, Action::ConfirmMotion)?;
        }
        Ok(())
    }
}
