//! Transfer attached Energy without treating it as an attachment from the hand.
use super::*;

#[derive(Clone, Copy, Debug, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
enum From {
    Field,
    Bench,
    SelfOnly,
}

#[derive(Clone, Copy, Debug, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
enum To {
    Field,
    Bench,
    Active,
    Source,
}

#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(deny_unknown_fields)]
pub(super) struct Rule {
    #[serde(default)]
    opponent: bool,
    #[serde(default)]
    special_only: bool,
    source: From,
    destination: To,
    limit: i16,
    element: Option<Element>,
    optional: bool,
    switch_after: bool,
    #[serde(default)]
    switch_on_empty: bool,
    #[serde(default)]
    committed: bool,
    #[serde(default)]
    single_target: bool,
}

#[derive(Clone, Copy)]
enum Origin {
    Trainer,
    Ability(Slot),
    Attack { index: usize, target: Slot },
}
impl Origin {
    fn source(self) -> Slot {
        match self {
            Self::Ability(source) => source,
            Self::Attack { .. } | Self::Trainer => Slot::Active,
        }
    }
}

#[derive(Clone, Debug, Serialize)]
struct Entry {
    source: Slot,
    index: usize,
    uid: String,
}

#[derive(Clone)]
pub(super) struct Pending {
    origin: Origin,
    rule: Rule,
    entries: Vec<Entry>,
    selected: Vec<usize>,
    assigned: Vec<Slot>,
    can_cancel: bool,
}

#[derive(Debug, Serialize)]
pub(super) struct View {
    entries: Vec<Entry>,
    selected: Vec<usize>,
    assigned: Vec<Slot>,
    targets: Vec<Slot>,
    min: usize,
    max: usize,
}

impl Battle {
    fn transfer_targets(&self, rule: Rule, source: Slot) -> Vec<Slot> {
        let targets: Vec<_> = match rule.destination {
            To::Active => vec![Slot::Active],
            To::Source => vec![source],
            To::Bench => (0..self.players[if rule.opponent { 1 - self.acting } else { self.acting }].bench.len())
                .map(|index| Slot::Bench { index })
                .collect(),
            To::Field => lifecycle::player_slots(&self.players[if rule.opponent { 1 - self.acting } else { self.acting }]).collect(),
        };
        let owner = if rule.opponent { 1 - self.acting } else { self.acting };
        targets.into_iter().filter(|&target| !rule.opponent || !self.protected_from_trainer(owner, target, false)).collect()
    }

    fn transfer_entries(&self, rule: Rule, source: Slot) -> Vec<Entry> {
        let owner = if rule.opponent { 1 - self.acting } else { self.acting };
        let player = &self.players[owner];
        let targets = self.transfer_targets(rule, source);
        let mut entries = Vec::new();
        for slot in lifecycle::player_slots(player) {
            if rule.source == From::Bench && slot == Slot::Active
                || rule.source == From::SelfOnly && slot != source
                || !targets.iter().any(|&target| target != slot)
                || rule.opponent && self.protected_from_trainer(owner, slot, false)
            {
                continue;
            }
            for (index, uid) in player
                .slot(slot)
                .expect("field slot exists")
                .energy
                .iter()
                .enumerate()
            {
                if (!rule.special_only || self.rules.card_kinds.get(uid) == Some(&zone::CardKind::SpecialEnergy)) && rule.element.is_none_or(|element| {
                    self.energy_supply(uid, player.slot(slot), owner)
                        .is_ok_and(|(kind, _)| kind == element || kind == Element::Any)
                }) {
                    entries.push(Entry {
                        source: slot,
                        index,
                        uid: uid.clone(),
                    });
                }
            }
        }
        entries
    }

    pub(super) fn can_transfer_trainer(&self, rule: Rule) -> bool {
        !self.transfer_entries(rule, Slot::Active).is_empty()
    }

    pub(super) fn start_transfer_trainer(&mut self, uid: String, target: Option<Slot>, rule: Rule) -> Result<(), String> {
        if target.is_some() || !self.players[self.acting].has_trainer(&uid) || !self.can_transfer_trainer(rule) {
            return Err("Energy transfer Item is unavailable".into());
        }
        self.pending_trainer = Some(uid);
        self.queue_transfer(Origin::Trainer, rule, false);
        Ok(())
    }

    pub(super) fn transfer_trigger_available(&self, source: Slot) -> bool {
        let Some(pokemon) = self.players[self.acting].slot(source) else {
            return false;
        };
        match self.rules.pokemon[&pokemon.uid].ability {
            Some(Ability::Transfer { rule, .. }) => {
                rule.switch_on_empty && matches!(source, Slot::Bench { .. })
                    || !rule.switch_on_empty && !self.transfer_entries(rule, source).is_empty()
            }
            _ => false,
        }
    }

    pub(super) fn can_transfer_ability(&self, source: Slot, index: usize) -> bool {
        let Some(pokemon) = self.players[self.acting].slot(source) else {
            return false;
        };
        match self.rules.pokemon[&pokemon.uid].ability {
            Some(Ability::Transfer { trigger, once, .. }) => {
                index == 0
                    && (trigger == AbilityTrigger::Normal
                        || trigger == AbilityTrigger::Active && source == Slot::Active)
                    && (!once || pokemon.ability_used_turn != Some(self.turn))
                    && self.transfer_trigger_available(source)
            }
            _ => false,
        }
    }

    pub(super) fn start_ability_transfer(
        &mut self,
        source: Slot,
        can_cancel: bool,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let pokemon = self.players[self.acting]
            .slot(source)
            .ok_or("transfer source is absent")?;
        let Some(Ability::Transfer { rule, .. }) = self.rules.pokemon[&pokemon.uid].ability else {
            return Err("transfer ability is absent".into());
        };
        self.queue_transfer(Origin::Ability(source), rule, can_cancel);
        if rule.switch_on_empty
            && self
                .pending_transfer
                .as_ref()
                .is_some_and(|pending| pending.entries.is_empty())
        {
            self.finish_transfer(events)?;
        }
        Ok(())
    }

    pub(super) fn start_attack_transfer(
        &mut self,
        index: usize,
        target: Slot,
        rule: Rule,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        if self.transfer_entries(rule, Slot::Active).is_empty() {
            return self.attack(index, target, &[], &[], None, None, events);
        }
        let committed = self.players[self.acting]
            .active
            .as_ref()
            .is_some_and(|pokemon| pokemon.attack_committed(index, self.turn));
        self.queue_transfer(Origin::Attack { index, target }, rule, !committed);
        Ok(())
    }

    fn queue_transfer(&mut self, origin: Origin, rule: Rule, can_cancel: bool) {
        let entries = self.transfer_entries(rule, origin.source());
        self.pending_transfer = Some(Pending {
            origin,
            rule,
            entries,
            selected: Vec::new(),
            assigned: Vec::new(),
            can_cancel: can_cancel && !rule.committed,
        });
        self.phase = Phase::TransferSelect;
    }

    pub(super) fn transfer_view(&self) -> Option<View> {
        let pending = self.pending_transfer.as_ref()?;
        let max = pending.entries.len().min(if pending.rule.limit < 0 {
            usize::MAX
        } else {
            pending.rule.limit as usize
        });
        Some(View {
            entries: pending.entries.clone(),
            selected: pending.selected.clone(),
            assigned: pending.assigned.clone(),
            targets: self.transfer_targets(pending.rule, pending.origin.source()),
            min: if pending.rule.optional { 0 } else { max },
            max,
        })
    }

    pub(super) fn transfer_actions(&self, actions: &mut Vec<Action>) {
        let Some(pending) = &self.pending_transfer else {
            return;
        };
        let view = self.transfer_view().expect("transfer exists");
        if self.phase == Phase::TransferSelect {
            actions.extend(
                pending
                    .selected
                    .iter()
                    .map(|&index| Action::UnselectTransferEnergy { index }),
            );
            if pending.selected.len() < view.max {
                actions.extend(
                    (0..pending.entries.len())
                        .filter(|index| !pending.selected.contains(index))
                        .map(|index| Action::SelectTransferEnergy { index }),
                );
            }
            if pending.selected.len() >= view.min {
                actions.push(Action::ConfirmTransferEnergy);
            }
            if pending.can_cancel {
                actions.push(Action::CancelTransfer);
            }
        } else {
            let entry = &pending.entries[pending.selected[pending.assigned.len()]];
            actions.extend(
                view.targets
                    .into_iter()
                    .filter(|target| *target != entry.source)
                    .map(|target| Action::AssignTransferEnergy { target }),
            );
        }
    }

    pub(super) fn advance_transfer(
        &mut self,
        action: Action,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let mut legal = Vec::new();
        self.transfer_actions(&mut legal);
        if !legal.contains(&action) {
            return Err("unavailable Energy transfer choice".into());
        }
        let pending = self
            .pending_transfer
            .as_mut()
            .expect("transfer choice exists");
        match action {
            Action::SelectTransferEnergy { index } => pending.selected.push(index),
            Action::UnselectTransferEnergy { index } => {
                pending.selected.retain(|&selected| selected != index)
            }
            Action::CancelTransfer => {
                self.pending_transfer = None;
                self.phase = Phase::Main;
            }
            Action::ConfirmTransferEnergy => {
                if matches!(pending.rule.destination, To::Active | To::Source) {
                    let target = if pending.rule.destination == To::Active {
                        Slot::Active
                    } else {
                        pending.origin.source()
                    };
                    pending.assigned.resize(pending.selected.len(), target);
                    self.finish_transfer(events)?;
                } else if pending.selected.is_empty() {
                    self.finish_transfer(events)?;
                } else {
                    self.phase = Phase::TransferTarget;
                }
            }
            Action::AssignTransferEnergy { target } => {
                if pending.rule.single_target {
                    pending.assigned.resize(pending.selected.len(), target);
                } else {
                    pending.assigned.push(target);
                }
                if pending.assigned.len() == pending.selected.len() {
                    self.finish_transfer(events)?;
                }
            }
            _ => unreachable!(),
        }
        Ok(())
    }

    fn finish_transfer(&mut self, events: &mut Vec<Event>) -> Result<(), String> {
        let origin = self
            .pending_transfer
            .as_ref()
            .ok_or("transfer is absent")?
            .origin;
        self.phase = Phase::Main;
        match origin {
            Origin::Trainer => {
                let uid = self.pending_trainer.take().ok_or("transfer Item is absent")?;
                let card = self.players[self.acting].take_hand(&uid)?;
                let pending = self.pending_transfer.take().expect("transfer exists");
                self.apply_energy_transfer(pending, events)?;
                self.players[self.acting].discard_card(card);
                events.push(Event::TrainerPlayed { side: self.acting, uid });
                Ok(())
            }
            Origin::Attack { index, target } => {
                self.attack(index, target, &[], &[], None, None, events)
            }
            Origin::Ability(source) => {
                let pending = self.pending_transfer.take().expect("transfer exists");
                let pokemon = self.players[self.acting].slot_mut(source)?;
                pokemon.ability_used_turn = Some(self.turn);
                events.push(Event::AbilityUsed {
                    side: self.acting,
                    pokemon: pokemon.uid.clone(),
                    index: 0,
                });
                self.apply_energy_transfer(pending, events)
            }
        }
    }

    pub(super) fn apply_energy_transfer(
        &mut self,
        pending: Pending,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let owner = if pending.rule.opponent { 1 - self.acting } else { self.acting };
        let player = &mut self.players[owner];
        let mut remove = pending
            .selected
            .iter()
            .map(|&index| {
                let entry = &pending.entries[index];
                let position = match entry.source {
                    Slot::Active => 0,
                    Slot::Bench { index } => index + 1,
                };
                (position, entry.source, entry.index)
            })
            .collect::<Vec<_>>();
        remove.sort_by_key(|(position, _, index)| (*position, *index));
        for (_, source, index) in remove.into_iter().rev() {
            player.slot_mut(source)?.energy.remove(index);
        }
        for (&index, &target) in pending.selected.iter().zip(&pending.assigned) {
            player
                .slot_mut(target)?
                .energy
                .push(pending.entries[index].uid.clone());
        }
        if pending.rule.switch_after
            && (pending.rule.switch_on_empty || !pending.selected.is_empty())
        {
            if let Slot::Bench { index } = pending.origin.source() {
                let pokemon = player.switch_active(index, self.turn)?;
                events.push(Event::Switched {
                    side: self.acting,
                    pokemon,
                });
            }
        }
        Ok(())
    }

    pub(super) fn legacy_transfer_choices(
        &mut self,
        side: usize,
        choices: &[serde_json::Value],
    ) -> Result<(), String> {
        if self.phase == Phase::TransferSelect {
            let indices: Vec<usize> =
                serde_json::from_value(serde_json::Value::Array(choices.to_vec()))
                    .map_err(|_| "invalid Energy transfer selection")?;
            for index in indices {
                self.advance(side, Action::SelectTransferEnergy { index })?;
            }
            self.advance(side, Action::ConfirmTransferEnergy)?;
        } else {
            let pending = self
                .pending_transfer
                .as_ref()
                .ok_or("Energy transfer is absent")?;
            let targets = self.transfer_targets(pending.rule, pending.origin.source());
            if pending.rule.single_target {
                let [choice] = choices else { return Err("Energy transfer needs one destination".into()); };
                let index: usize = serde_json::from_value(choice.clone()).map_err(|_| "invalid Energy transfer target")?;
                let target = *targets.get(index).ok_or("invalid Energy transfer target")?;
                return self.advance(side, Action::AssignTransferEnergy { target }).map(|_| ());
            }
            if matches!(pending.origin, Origin::Trainer) {
                let [choice] = choices else { return Err("Energy transfer Item needs one target".into()); };
                let index: usize = serde_json::from_value(choice.clone()).map_err(|_| "invalid Energy transfer target")?;
                let entry = &pending.entries[pending.selected[0]];
                let target = *targets.iter().filter(|target| **target != entry.source).nth(index).ok_or("invalid Energy transfer target")?;
                return self.advance(side, Action::AssignTransferEnergy { target }).map(|_| ());
            }
            let mut assignment = vec![None; pending.selected.len()];
            for choice in choices {
                let [source, target]: [usize; 2] = serde_json::from_value(choice.clone())
                    .map_err(|_| "invalid Energy transfer assignment")?;
                let target = *targets
                    .get(target)
                    .ok_or("invalid Energy transfer destination")?;
                let selected = assignment
                    .get_mut(source)
                    .ok_or("invalid Energy transfer source")?;
                if selected.replace(target).is_some() {
                    return Err("duplicate Energy transfer assignment".into());
                }
            }
            let assignment = assignment
                .into_iter()
                .map(|target| target.ok_or("missing Energy transfer assignment"))
                .collect::<Result<Vec<_>, _>>()?;
            for target in assignment {
                self.advance(side, Action::AssignTransferEnergy { target })?;
            }
        }
        Ok(())
    }
}
