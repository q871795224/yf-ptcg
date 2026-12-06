//! Shared search, recovery and Energy placement used by the catalog's zone recipes.

use super::*;

#[derive(Clone, Copy, Debug, Deserialize, Serialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
pub(super) enum Source {
    Deck,
    Discard,
    Hand,
}

#[derive(Clone, Copy, Debug, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
pub(super) enum Destination {
    DeckTop,
    Lost,
    Hand,
    Bench,
    Deck,
    DeckBottom,
    Discard,
    Attach,
    Evolve,
    ReplaceLost,
}

#[derive(Clone, Copy, Debug, Default, Deserialize)]
#[serde(rename_all = "snake_case")]
pub(super) enum FieldScope {
    Source,
    #[default]
    All,
    Active,
    Bench,
    OneField,
    OneBench,
}

#[derive(Clone, Copy, Debug, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
pub(super) enum CardKind {
    Pokemon,
    BasicEnergy,
    SpecialEnergy,
    Tool,
    Item,
    Supporter,
    Stadium,
}

#[derive(Clone, Copy, Debug, Default, Deserialize)]
#[serde(rename_all = "snake_case")]
enum CostDestination {
    Lost,
    #[default]
    Discard,
    Deck,
}

#[derive(Clone, Copy, Debug, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
enum AbilityFollowup {
    SwitchOpponent,
    ParalyzeOpponent,
}

#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(rename_all = "snake_case")]
enum EvolutionTargets { BenchBasic, FieldStageTwo }

#[derive(Clone, Debug, Default, Deserialize)]
#[serde(default, deny_unknown_fields)]
pub(super) struct Filter {
    pub(super) card_type: Vec<CardKind>,
    basic: bool,
    basic_if_pokemon: bool,
    evolved: bool,
    types: Vec<Element>,
    #[serde(rename = "type")]
    element: Option<Element>,
    name: Option<String>,
    names: Vec<String>,
    name_contains: Option<String>,
    mechanic: Vec<Mechanic>,
    max_hp: Option<u16>,
    opponent_field_type: bool,
    ultra_beast: bool,
    evolves_from: Option<String>,
    evolves_from_field: bool,
}

#[derive(Clone, Debug, Deserialize)]
#[serde(deny_unknown_fields)]
pub(super) struct ZoneRule {
    #[serde(default)]
    requires_full_selection: bool,
    #[serde(default)]
    ability_followup: Option<AbilityFollowup>,
    #[serde(default)]
    evolution_targets: Option<EvolutionTargets>,
    #[serde(default)]
    cost_filter: Option<Filter>,
    #[serde(default)]
    limit_to_opponent_bench: bool,
    pub(super) supporter: bool,
    #[serde(default)]
    own_field_name: Option<String>,
    #[serde(default)]
    look_bottom: bool,
    #[serde(default)]
    order_bottom: bool,
    #[serde(default)]
    stay_rest: bool,
    #[serde(default)]
    opponent: bool,
    source: Source,
    destination: Destination,
    limit: usize,
    #[serde(default)]
    filter: Filter,
    #[serde(default)]
    field: FieldScope,
    #[serde(default)]
    target_type: Option<Element>,
    #[serde(default)]
    target_ultra_beast: bool,
    #[serde(default)]
    target_attack: Option<String>,
    #[serde(default)]
    one_per_target: bool,
    #[serde(default)]
    opponent_prizes: Vec<usize>,
    #[serde(default)]
    required: bool,
    #[serde(default)]
    up_to: bool,
    #[serde(default)]
    one_each: bool,
    #[serde(default)]
    one_each_type: bool,
    #[serde(default)]
    end_turn: bool,
    #[serde(default)]
    second_player_first_turn_max: Option<usize>,
    #[serde(default)]
    discard_cost: usize,
    #[serde(default)]
    cost_destination: CostDestination,
    #[serde(default)]
    requires_opponent_knockout: bool,
    #[serde(default)]
    requires_knockout_type: Option<Element>,
    #[serde(default)]
    draw_after: Option<usize>,
    #[serde(default)]
    draw_to_hand: Option<usize>,
    #[serde(default)]
    skip_zone_selection: bool,
    #[serde(default = "default_cancel")]
    can_cancel: bool,
    #[serde(default)]
    look_top: Option<usize>,
    #[serde(default)]
    coin_flips: Option<u8>,
    #[serde(default)]
    order_top: bool,
    #[serde(default)]
    discard_rest: bool,
    #[serde(default)]
    pub(super) optional_switch: bool,
}

fn default_cancel() -> bool {
    true
}

impl ZoneRule {
    fn deck_search(filter: Filter, limit: usize, look_top: Option<usize>) -> Self {
        Self {
            requires_full_selection: false,
            ability_followup: None,
            evolution_targets: None,
            supporter: false,
            limit_to_opponent_bench: false,
            own_field_name: None,
            look_bottom: false, order_bottom: false, stay_rest: false, opponent: false,
            source: Source::Deck,
            destination: Destination::Hand,
            limit,
            filter,
            field: FieldScope::All,
            target_type: None,
            target_ultra_beast: false,
            target_attack: None,
            one_per_target: false,
            opponent_prizes: Vec::new(),
            required: false,
            up_to: true,
            one_each: false,
            one_each_type: false,
            end_turn: false,
            second_player_first_turn_max: None,
            discard_cost: 0,
            cost_filter: None,
            cost_destination: CostDestination::Discard,
            requires_opponent_knockout: false,
            requires_knockout_type: None,
            draw_after: None,
            draw_to_hand: None,
            skip_zone_selection: false,
            can_cancel: false,
            look_top,
            coin_flips: None,
            order_top: false,
            discard_rest: false,
            optional_switch: false,
        }
    }
}

#[derive(Clone)]
pub(super) struct ZoneInteraction {
    origin: ZoneOrigin,
    rule: ZoneRule,
    selected: Vec<usize>,
    cost: Vec<usize>,
    order: Vec<usize>,
    targets: Vec<Slot>,
    can_cancel: bool,
    switch_bench: Option<usize>,
}

impl ZoneInteraction {
    pub(super) fn switch_bench(&self) -> Option<usize> {
        self.switch_bench
    }
    pub(super) fn draw_to_hand(&self) -> Option<usize> { self.rule.draw_to_hand }
}

#[derive(Clone)]
enum ZoneOrigin {
    Stadium(String),
    Trainer(String),
    Attack { index: usize, target: Slot },
    Ability { source: Slot },
    ZoneAbility { source: Slot },
    BenchAbility { source: Slot },
    EnergyEvolution { source: Slot },
}

#[derive(Clone, Copy)]
pub(super) struct EnergyEvolution {
    pub(super) source: Slot,
    element: Element,
}

#[derive(Serialize, Debug)]
pub(super) struct ZoneView {
    source: Source,
    cards: Vec<String>,
    eligible: Vec<usize>,
    selected: Vec<usize>,
    min: usize,
    max: usize,
}

impl Battle {
    pub(super) fn can_activate_ability(&self, source: Slot, index: usize) -> bool {
        if self.players[self.acting].slot(source).is_none_or(|pokemon| pokemon.abilities_suppressed) { return false; }
        if self.can_healing_ability(source, index) { return true; }
        if self.can_attachment_ability(source, index) { return true; }
        if self.can_arrange_ability(source, index) { return true; }
        if self.can_transfer_ability(source, index) { return true; }
        if self.can_switch_ability(source, index) { return true; }
        if self.can_draw_ability(source, index) { return true; }
        if self.can_hand_ability(source, index) { return true; }
        if self.can_unown_victory(source, index) { return true; }
        if self.can_counter_ability(source, index) { return true; }
        if self.can_mill_ability(source, index) { return true; }
        if self.can_use_stellar_wish(source, index) { return true; }
        let Some(pokemon) = self.players[self.acting].slot(source) else { return false; };
        match &self.rules.pokemon[&pokemon.uid].ability {
            Some(Ability::LifeVessel) => index == 0 && pokemon.ability_used_turn != Some(self.turn) && !self.life_vessel_targets(source).is_empty(),
            Some(Ability::Culling) => index == 0 && pokemon.ability_used_turn != Some(self.turn) && self.players[self.acting].bench.len() > 3,
            Some(Ability::EnergyBomb) => index == 0 && pokemon.ability_used_turn != Some(self.turn),
            Some(Ability::Shady) => index == 0 && source == Slot::Active
                && pokemon.ability_used_turn != Some(self.turn) && self.shady_has_sources(),
            Some(Ability::BenchShuffle) => index == 0 && matches!(source, Slot::Bench { .. }),
            Some(Ability::BurningEnergy) => index == 0 && pokemon.ability_used_turn != Some(self.turn),
            Some(Ability::DiscardFossil) => index == 0,
            Some(Ability::Status { trigger, once, .. }) => index == 0
                && (*trigger == AbilityTrigger::Normal || *trigger == AbilityTrigger::Active && source == Slot::Active)
                && (!once || pokemon.ability_used_turn != Some(self.turn)),
            Some(Ability::Zone { trigger, once, rule }) => index == 0
                && (*trigger == AbilityTrigger::Normal || *trigger == AbilityTrigger::Active && source == Slot::Active)
                && (!once || pokemon.ability_used_turn != Some(self.turn)) && self.can_start_zone(rule),
            _ => false,
        }
    }

    pub(super) fn queue_zone_trigger(&mut self, source: Slot, trigger: AbilityTrigger) {
        self.refresh_ability_suppression();
        let Some(pokemon) = self.players[self.acting].slot(source) else { return; };
        if pokemon.abilities_suppressed { return; }
        let available = match &self.rules.pokemon[&pokemon.uid].ability {
            Some(Ability::DevolveOnEvolution) => trigger == AbilityTrigger::Evolve,
            Some(Ability::Healing { trigger: expected, rule, .. }) => *expected == trigger && self.can_healing_trainer(*rule, false),
            Some(Ability::Status { trigger: expected, .. }) => *expected == trigger,
            Some(Ability::Attachments { trigger: expected, .. }) => *expected == trigger && self.attachment_trigger_available(source),
            Some(Ability::Arrange { trigger: expected, .. }) => *expected == trigger && self.arrange_trigger_available(source),
            Some(Ability::Transfer { trigger: expected, once, .. }) => *expected == trigger
                && (!once || pokemon.ability_used_turn != Some(self.turn)) && self.transfer_trigger_available(source),
            Some(Ability::FieldSwitch { trigger: expected, rule, .. }) => *expected == trigger && self.can_field_switch(*rule),
            Some(Ability::Draw { trigger: expected, .. }) => *expected == trigger && self.draw_trigger_available(source),
            Some(Ability::Hand { trigger: expected, .. }) => *expected == trigger && !self.players[1 - self.acting].hand.is_empty(),
            Some(Ability::BenchSupporterSearch) => trigger == AbilityTrigger::Bench && !self.players[self.acting].deck.is_empty(),
            Some(Ability::Zone { trigger: expected, rule, .. }) => *expected == trigger && self.can_start_zone(rule),
            Some(Ability::MillAttach { trigger: expected, .. }) => *expected == trigger && !self.players[self.acting].deck.is_empty(),
            Some(Ability::Counters { trigger: expected, .. }) => *expected == trigger && self.side_field(1 - self.acting).next().is_some(),
            _ => false,
        };
        if available {
            self.pending_bench_ability = Some(source);
            self.phase = Phase::BenchAbilityChoice;
        }
    }

    pub(super) fn start_ability(&mut self, source: Slot, index: usize, events: &mut Vec<Event>) -> Result<(), String> {
        if !self.can_activate_ability(source, index) { return Err("ability is unavailable".into()); }
        if self.can_healing_ability(source, index) { return self.start_healing_ability(source, events); }
        if self.can_attachment_ability(source, index) { return self.start_attachment_ability(source, true, events); }
        if self.can_arrange_ability(source, index) { return self.start_arrange_ability(source, true); }
        if self.can_transfer_ability(source, index) { return self.start_ability_transfer(source, true, events); }
        if self.can_switch_ability(source, index) { return self.start_switch_ability(source, true); }
        if self.can_draw_ability(source, index) { return self.use_draw_ability(source, events); }
        if self.can_hand_ability(source, index) { return self.start_hand_ability(source); }
        if self.can_unown_victory(source, index) { return self.use_unown_victory(source, events); }
        let pokemon = self.players[self.acting].slot(source).ok_or("ability source is absent")?;
        if matches!(self.rules.pokemon[&pokemon.uid].ability, Some(Ability::LifeVessel)) { return self.start_life_vessel(source); }
        if matches!(self.rules.pokemon[&pokemon.uid].ability, Some(Ability::Culling)) { return self.start_culling(source); }
        if matches!(self.rules.pokemon[&pokemon.uid].ability, Some(Ability::EnergyBomb)) { return self.start_energy_bomb(source, events); }
        if matches!(self.rules.pokemon[&pokemon.uid].ability, Some(Ability::Shady)) {
            return self.start_shady(source);
        }
        if matches!(self.rules.pokemon[&pokemon.uid].ability, Some(Ability::BenchShuffle)) {
            let Slot::Bench { index } = source else { return Err("ability requires a benched Pokémon".into()); };
            let player = &mut self.players[self.acting];
            let pokemon = player.bench.remove(index);
            let uid = pokemon.uid.clone();
            player.deck.extend(pokemon.underneath);
            player.deck.push_back(pokemon.uid);
            player.deck.extend(pokemon.energy);
            player.deck.extend(pokemon.tool.into_iter().chain(pokemon.extra_tools));
            self.random.shuffle(&mut player.deck);
            events.push(Event::AbilityUsed { side: self.acting, pokemon: uid, index: 0 });
            return Ok(());
        }
        if matches!(self.rules.pokemon[&pokemon.uid].ability, Some(Ability::BurningEnergy)) {
            let pokemon = self.players[self.acting].slot_mut(source)?;
            pokemon.ability_used_turn = Some(self.turn);
            events.push(Event::AbilityUsed { side: self.acting, pokemon: pokemon.uid.clone(), index: 0 });
            self.card_locks[self.acting][5] = Some(self.turn);
            return Ok(());
        }
        if matches!(self.rules.pokemon[&pokemon.uid].ability, Some(Ability::DiscardFossil)) { return self.discard_fossil(source, events); }
        if matches!(self.rules.pokemon[&pokemon.uid].ability, Some(Ability::Counters { .. })) {
            return self.start_counter_ability(source, true, events);
        }
        if matches!(self.rules.pokemon[&pokemon.uid].ability, Some(Ability::MillAttach { .. })) {
            return self.start_mill_ability(source);
        }
        if matches!(self.rules.pokemon[&pokemon.uid].ability, Some(Ability::Status { .. })) { return self.use_status_ability(source, events); }
        if let Some(Ability::Zone { rule, .. }) = &self.rules.pokemon[&pokemon.uid].ability {
            let rule = rule.clone();
            self.start_zone_ability(source, rule, events)
        } else {
            self.start_stellar_wish(source, index)
        }
    }

    fn use_status_ability(&mut self, source: Slot, events: &mut Vec<Event>) -> Result<(), String> {
        let pokemon = self.players[self.acting].slot_mut(source)?;
        let Some(Ability::Status { ref statuses, both, .. }) = self.rules.pokemon[&pokemon.uid].ability else { return Err("status ability is absent".into()); };
        let statuses = statuses.clone();
        pokemon.ability_used_turn = Some(self.turn);
        events.push(Event::AbilityUsed { side: self.acting, pokemon: pokemon.uid.clone(), index: 0 });
        for side in 0..2 {
            if (both || side != self.acting) && !self.status_protected(side, Slot::Active) {
                if let Some(pokemon) = self.players[side].active.as_mut() {
                    for &status in &statuses { pokemon.conditions.apply(status); }
                }
            }
        }
        self.phase = Phase::Main;
        Ok(())
    }

    fn start_zone_ability(&mut self, source: Slot, mut rule: ZoneRule, events: &mut Vec<Event>) -> Result<(), String> {
        if let Some(flips) = rule.coin_flips {
            rule.limit = (0..flips).filter(|_| conditions::flip(&mut self.random, self.acting, events)).count();
        }
        let no_coin_success = rule.coin_flips.is_some() && rule.limit == 0;
        let can_cancel = rule.can_cancel && rule.coin_flips.is_none();
        self.pending_zone = Some(ZoneInteraction {
            origin: ZoneOrigin::ZoneAbility { source }, rule, selected: Vec::new(),
            cost: Vec::new(), order: Vec::new(), targets: Vec::new(), can_cancel, switch_bench: None,
        });
        self.phase = Phase::ZoneSelect;
        if no_coin_success { self.finish_zone(events)?; }
        Ok(())
    }

    pub(super) fn legacy_zone_targets(
        &mut self,
        side: usize,
        choices: &[serde_json::Value],
    ) -> Result<(), String> {
        let pending = self
            .pending_zone
            .as_ref()
            .ok_or("zone interaction is absent")?;
        if pending.rule.evolution_targets.is_some() {
            let targets: Vec<_> = lifecycle::player_slots(&self.players[self.acting]).collect();
            let mut allocation = vec![None; pending.selected.len()];
            for choice in choices {
                let [source, target]: [usize; 2] = serde_json::from_value(choice.clone())
                    .map_err(|_| "invalid evolution assignment")?;
                let target = *targets.get(target).ok_or("invalid evolution target")?;
                let selected = allocation.get_mut(source).ok_or("invalid evolution source")?;
                if selected.replace(target).is_some() { return Err("duplicate evolution source".into()); }
            }
            for target in allocation {
                self.advance(side, Action::AssignZone { target: target.ok_or("missing evolution assignment")? })?;
            }
            return Ok(());
        }
        let targets = self.zone_targets(&pending.rule);
        if pending.rule.destination == Destination::Evolve || matches!(
            pending.rule.field,
            FieldScope::OneField | FieldScope::OneBench
        ) {
            let [choice] = choices else {
                return Err("zone placement needs one target".into());
            };
            let index: usize =
                serde_json::from_value(choice.clone()).map_err(|_| "invalid zone target index")?;
            let target = *targets.get(index).ok_or("invalid zone target")?;
            return self
                .advance(side, Action::AssignZone { target })
                .map(|_| ());
        }
        let mut allocation = vec![None; pending.selected.len()];
        for choice in choices {
            let [source, target]: [usize; 2] = serde_json::from_value(choice.clone())
                .map_err(|_| "invalid legacy zone assignment")?;
            let target = *targets.get(target).ok_or("invalid legacy zone target")?;
            let assigned = allocation
                .get_mut(source)
                .ok_or("invalid legacy zone source")?;
            if assigned.replace(target).is_some() {
                return Err("duplicate legacy zone source".into());
            }
        }
        let allocation = allocation
            .into_iter()
            .map(|target| target.ok_or("missing legacy zone assignment"))
            .collect::<Result<Vec<_>, _>>()?;
        for target in allocation {
            self.advance(side, Action::AssignZone { target })?;
        }
        Ok(())
    }

    pub(super) fn legacy_zone_choice(
        &mut self,
        side: usize,
        choices: &[usize],
    ) -> Result<(), String> {
        let view = self.zone_view().ok_or("zone interaction is absent")?;
        let indices = choices
            .iter()
            .map(|&choice| {
                view.eligible
                    .get(choice)
                    .copied()
                    .ok_or("invalid legacy zone choice")
            })
            .collect::<Result<Vec<_>, _>>()?;
        for index in indices {
            self.advance(side, Action::SelectZone { index })?;
        }
        self.advance(side, Action::ConfirmZone).map(|_| ())
    }
    pub(super) fn queue_energy_evolution(&mut self, source: Slot, element: Element) {
        if self.ongoing
            && !self.players[self.acting].deck.is_empty()
            && self.players[self.acting]
                .slot(source)
                .is_some_and(|pokemon| {
                    !pokemon.abilities_suppressed && matches!(self.rules.pokemon[&pokemon.uid].ability, Some(Ability::EnergyEvolution))
                })
        {
            self.pending_energy_evolution = Some(EnergyEvolution { source, element });
        }
    }

    pub(super) fn choose_bench_ability(&mut self, use_ability: bool, events: &mut Vec<Event>) -> Result<(), String> {
        let source = self
            .pending_bench_ability
            .take()
            .ok_or("bench ability is absent")?;
        if !use_ability {
            self.phase = Phase::Main;
            return Ok(());
        }
        let pokemon = self.players[self.acting].slot(source).ok_or("trigger source is absent")?;
        if matches!(self.rules.pokemon[&pokemon.uid].ability, Some(Ability::DevolveOnEvolution)) {
            let pokemon = self.players[self.acting].slot_mut(source)?;
            pokemon.ability_used_turn = Some(self.turn);
            events.push(Event::AbilityUsed { side: self.acting, pokemon: pokemon.uid.clone(), index: 0 });
            let preserve_conditions = self.stadium_rule() == Some(equipment::Stadium::Sea);
            let opponent = &mut self.players[1 - self.acting];
            let removed: Vec<_> = opponent.active.iter_mut().chain(&mut opponent.bench)
                .filter_map(|target| target.devolve(preserve_conditions)).collect();
            opponent.hand.extend(removed);
            self.refresh_ability_suppression();
            self.phase = Phase::Main;
            if self.side_field(1 - self.acting).any(|target| self.is_knocked_out(target)) {
                self.return_to_main = true;
                self.check_knockouts(events);
            }
            return Ok(());
        }
        if matches!(self.rules.pokemon[&pokemon.uid].ability, Some(Ability::Healing { .. })) { return self.start_healing_ability(source, events); }
        if matches!(self.rules.pokemon[&pokemon.uid].ability, Some(Ability::Status { .. })) { return self.use_status_ability(source, events); }
        if matches!(self.rules.pokemon[&pokemon.uid].ability, Some(Ability::Attachments { .. })) { return self.start_attachment_ability(source, false, events); }
        if matches!(self.rules.pokemon[&pokemon.uid].ability, Some(Ability::Arrange { .. })) { return self.start_arrange_ability(source, false); }
        if matches!(self.rules.pokemon[&pokemon.uid].ability, Some(Ability::Transfer { .. })) { return self.start_ability_transfer(source, false, events); }
        if matches!(self.rules.pokemon[&pokemon.uid].ability, Some(Ability::FieldSwitch { .. })) { return self.start_switch_ability(source, false); }
        if matches!(self.rules.pokemon[&pokemon.uid].ability, Some(Ability::Draw { .. })) { return self.use_draw_ability(source, events); }
        if matches!(self.rules.pokemon[&pokemon.uid].ability, Some(Ability::Hand { .. })) { return self.start_hand_ability(source); }
        if matches!(self.rules.pokemon[&pokemon.uid].ability, Some(Ability::Counters { .. })) {
            return self.start_counter_ability(source, false, events);
        }
        if matches!(self.rules.pokemon[&pokemon.uid].ability, Some(Ability::MillAttach { .. })) {
            return self.start_mill_ability(source);
        }
        if let Some(Ability::Zone { rule, .. }) = &self.rules.pokemon[&pokemon.uid].ability {
            let mut rule = rule.clone();
            rule.can_cancel = false;
            return self.start_zone_ability(source, rule, events);
        }
        let rule = ZoneRule::deck_search(
            Filter {
                card_type: vec![CardKind::Supporter],
                ..Filter::default()
            },
            1,
            None,
        );
        self.pending_zone = Some(ZoneInteraction {
            origin: ZoneOrigin::BenchAbility { source },
            rule,
            selected: Vec::new(),
            cost: Vec::new(),
            order: Vec::new(),
            targets: Vec::new(),
            can_cancel: false,
            switch_bench: None,
        });
        self.phase = Phase::ZoneSelect;
        Ok(())
    }

    pub(super) fn choose_energy_evolution(&mut self, use_ability: bool) -> Result<(), String> {
        let pending = self
            .pending_energy_evolution
            .take()
            .ok_or("Energy Evolution is absent")?;
        if !use_ability {
            self.phase = Phase::Main;
            return Ok(());
        }
        let source_uid = self.players[self.acting]
            .slot(pending.source)
            .ok_or("Energy Evolution source is absent")?
            .uid
            .clone();
        let rule = ZoneRule::deck_search(
            Filter {
                card_type: vec![CardKind::Pokemon],
                evolved: true,
                element: Some(pending.element),
                evolves_from: Some(source_uid),
                ..Filter::default()
            },
            1,
            None,
        );
        self.pending_zone = Some(ZoneInteraction {
            origin: ZoneOrigin::EnergyEvolution {
                source: pending.source,
            },
            rule,
            selected: Vec::new(),
            cost: Vec::new(),
            order: Vec::new(),
            targets: Vec::new(),
            can_cancel: false,
            switch_bench: None,
        });
        self.phase = Phase::ZoneSelect;
        Ok(())
    }

    pub(super) fn can_use_stellar_wish(&self, source: Slot, index: usize) -> bool {
        if source != Slot::Active || index != 0 || self.players[self.acting].deck.is_empty() {
            return false;
        }
        self.players[self.acting]
            .slot(source)
            .is_some_and(|pokemon| {
                matches!(self.rules.pokemon[&pokemon.uid].ability, Some(Ability::StellarWish))
                    && pokemon.ability_used_turn != Some(self.turn)
            })
    }

    pub(super) fn start_stellar_wish(&mut self, source: Slot, index: usize) -> Result<(), String> {
        if !self.can_use_stellar_wish(source, index) {
            return Err("Stellar Wish is unavailable".into());
        }
        let rule = ZoneRule::deck_search(
            Filter {
                card_type: vec![
                    CardKind::Item,
                    CardKind::Tool,
                    CardKind::Supporter,
                    CardKind::Stadium,
                ],
                ..Filter::default()
            },
            1,
            Some(5),
        );
        self.pending_zone = Some(ZoneInteraction {
            origin: ZoneOrigin::Ability { source },
            rule,
            selected: Vec::new(),
            cost: Vec::new(),
            order: Vec::new(),
            targets: Vec::new(),
            can_cancel: false,
            switch_bench: None,
        });
        self.phase = Phase::ZoneSelect;
        Ok(())
    }

    fn stadium_zone_rule(&self) -> Option<ZoneRule> {
        use equipment::Stadium;
        let rule = match self.stadium_rule()? {
            Stadium::BrookletHill => {
                let mut rule = ZoneRule::deck_search(Filter { card_type: vec![CardKind::Pokemon], basic: true,
                    types: vec![Element::W, Element::F], ..Filter::default() }, 1, None);
                rule.destination = Destination::Bench; rule
            }
            Stadium::UltraSpace => ZoneRule::deck_search(Filter { card_type: vec![CardKind::Pokemon], ultra_beast: true, ..Filter::default() }, 1, None),
            Stadium::HeatFactory => {
                let filter = Filter {
                    card_type: vec![CardKind::BasicEnergy, CardKind::SpecialEnergy],
                    element: Some(Element::R),
                    ..Filter::default()
                };
                let mut rule = ZoneRule::deck_search(filter, 1, None);
                rule.source = Source::Hand;
                rule.destination = Destination::Discard;
                rule.required = true;
                rule.can_cancel = true;
                rule.draw_after = Some(3);
                rule
            }
            _ => return None,
        };
        Some(rule)
    }
    pub(super) fn can_use_stadium(&self) -> bool {
        self.phase == Phase::Main && self.stadium_effect_used != self.stadium_rule()
            && (self.stadium_zone_rule().is_some_and(|rule| self.can_start_zone(&rule))
                || self.stadium_rule() == Some(equipment::Stadium::LifeForest) && self.can_heal_with_forest())
    }
    pub(super) fn start_stadium_zone(&mut self, events: &mut Vec<Event>) -> Result<(), String> {
        if !self.can_use_stadium() { return Err("stadium action is unavailable".into()); }
        let uid = self.stadium.as_ref().expect("stadium exists").uid.clone();
        if self.stadium_rule() == Some(equipment::Stadium::LifeForest) {
            return self.start_healing(healing::Origin::Stadium { uid }, Self::forest_healing_rule(), events);
        }
        let rule = self.stadium_zone_rule().expect("stadium action exists");
        let can_cancel = rule.can_cancel;
        self.pending_zone = Some(ZoneInteraction { origin: ZoneOrigin::Stadium(uid), rule, selected: Vec::new(), cost: Vec::new(),
            order: Vec::new(), targets: Vec::new(), can_cancel, switch_bench: None });
        self.phase = Phase::ZoneSelect;
        Ok(())
    }

    pub(super) fn can_start_zone(&self, rule: &ZoneRule) -> bool {
        if rule.supporter && !self.supporter_available()
            || !rule.opponent_prizes.is_empty()
                && !rule.opponent_prizes.contains(
                    &self.players[1 - self.acting]
                        .prizes
                        .iter()
                        .flatten()
                        .count(),
                )
            || rule.requires_opponent_knockout
                && self.last_opponent_knockout[self.acting] != self.turn.checked_sub(1)
            || rule.requires_knockout_type.is_some_and(|element| self.last_opponent_knockout[self.acting] != self.turn.checked_sub(1)
                || !self.last_knockout_types[self.acting].contains(&element))
            || rule.discard_cost > 0 && if let Some(filter) = &rule.cost_filter {
                self.players[self.acting].hand.iter().filter(|uid| self.zone_matches(uid, filter)).count() < rule.discard_cost
            } else { self.players[self.acting].hand.len() < rule.discard_cost + usize::from(self.players[self.acting].virtual_trainer.is_none()) }
            || rule.draw_to_hand.is_some()
                && self.players[self.acting].deck.is_empty()
                && self.players[self.acting].hand.len() <= usize::from(self.players[self.acting].virtual_trainer.is_none())
            || matches!(rule.destination, Destination::Bench)
                && self.players[if rule.opponent { 1 - self.acting } else { self.acting }].bench.len()
                    >= self.bench_limit(if rule.opponent { 1 - self.acting } else { self.acting })
            || matches!(rule.destination, Destination::Attach) && self.zone_targets(rule).is_empty()
            || rule.ability_followup == Some(AbilityFollowup::SwitchOpponent) && self.players[1 - self.acting].bench.is_empty()
        {
            return false;
        }
        if rule.own_field_name.as_ref().is_some_and(|name| !self.side_field(self.acting).any(|pokemon| self.rules.card_names.get(&pokemon.uid) == Some(name))) { return false; }
        let zone = self.zone_window_cards(rule);
        if rule.requires_full_selection && zone.iter().filter(|uid| self.zone_matches(uid, &rule.filter)).count() < rule.limit {
            return false;
        }
        if rule.source == Source::Deck {
            !zone.is_empty()
        } else {
            zone.iter().any(|uid| self.zone_matches(uid, &rule.filter) && self.zone_evolution_eligible(rule, uid))
        }
    }

    pub(super) fn start_zone(
        &mut self,
        uid: String,
        target: Option<Slot>,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let rule = self
            .rules
            .zone_trainers
            .get(&uid)
            .ok_or("unknown zone trainer")?;
        if target.is_some()
            || rule.optional_switch
            || !self.players[self.acting].has_trainer(&uid)
            || !self.can_start_zone(rule)
        {
            return Err("zone trainer cannot be started".into());
        }
        let mut rule = rule.clone();
        let no_discard_choice =
            rule.draw_to_hand.is_some() && self.players[self.acting].hand.len() == usize::from(self.players[self.acting].virtual_trainer.is_none());
        if let Some(flips) = rule.coin_flips {
            rule.limit = (0..flips)
                .filter(|_| conditions::flip(&mut self.random, self.acting, events))
                .count();
        }
        let no_coin_success = rule.coin_flips.is_some() && rule.limit == 0;
        let can_cancel = rule.can_cancel && rule.coin_flips.is_none();
        self.pending_zone = Some(ZoneInteraction {
            origin: ZoneOrigin::Trainer(uid),
            rule,
            selected: Vec::new(),
            cost: Vec::new(),
            order: Vec::new(),
            targets: Vec::new(),
            can_cancel,
            switch_bench: None,
        });
        self.phase = if self
            .pending_zone
            .as_ref()
            .expect("zone pending")
            .rule
            .discard_cost
            > 0
        {
            Phase::ZoneCost
        } else {
            Phase::ZoneSelect
        };
        if no_discard_choice || no_coin_success {
            self.finish_zone(events)?;
        }
        Ok(())
    }

    pub(super) fn start_attack_zone(
        &mut self,
        index: usize,
        target: Slot,
        mut rule: ZoneRule,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        if rule.destination == Destination::Evolve && matches!(rule.field, FieldScope::Active) {
            rule.filter.evolves_from = self.players[self.acting]
                .active
                .as_ref()
                .map(|pokemon| pokemon.uid.clone());
        }
        let interactive = if rule.draw_to_hand.is_some() && rule.source == Source::Hand {
            !self.players[self.acting].hand.is_empty()
        } else {
            self.can_start_zone(&rule) && !(rule.limit_to_opponent_bench && self.players[1 - self.acting].bench.is_empty())
        };
        let can_cancel = rule.draw_to_hand.is_none();
        self.pending_zone = Some(ZoneInteraction {
            origin: ZoneOrigin::Attack { index, target },
            rule,
            selected: Vec::new(),
            cost: Vec::new(),
            order: Vec::new(),
            targets: Vec::new(),
            can_cancel,
            switch_bench: None,
        });
        self.phase = Phase::ZoneSelect;
        if !interactive {
            self.finish_zone(events)?;
        }
        Ok(())
    }

    pub(super) fn start_recovery_mode(
        &mut self,
        uid: String,
        mode: u8,
        kind: CardKind,
    ) -> Result<(), String> {
        if mode > 1 {
            return Err("unknown recovery mode".into());
        }
        let rule = ZoneRule {
            requires_full_selection: false,
            ability_followup: None,
            evolution_targets: None,
            supporter: false,
            limit_to_opponent_bench: false,
            own_field_name: None,
            look_bottom: false, order_bottom: false, stay_rest: false, opponent: false,
            source: Source::Discard,
            destination: if mode == 0 {
                Destination::Hand
            } else {
                Destination::Deck
            },
            limit: if mode == 0 { 1 } else { 3 },
            filter: Filter {
                card_type: vec![kind],
                ..Filter::default()
            },
            field: FieldScope::All,
            target_type: None,
            target_ultra_beast: false,
            target_attack: None,
            one_per_target: false,
            opponent_prizes: Vec::new(),
            required: false,
            up_to: false,
            one_each: false,
            one_each_type: false,
            end_turn: false,
            second_player_first_turn_max: None,
            discard_cost: 0,
            cost_filter: None,
            cost_destination: CostDestination::Discard,
            requires_opponent_knockout: false,
            requires_knockout_type: None,
            draw_after: None,
            draw_to_hand: None,
            skip_zone_selection: false,
            can_cancel: true,
            look_top: None,
            coin_flips: None,
            order_top: false,
            discard_rest: false,
            optional_switch: false,
        };
        if !self.players[self.acting].has_trainer(&uid) || !self.can_start_zone(&rule) {
            return Err("recovery trainer is unavailable".into());
        }
        self.pending_zone = Some(ZoneInteraction {
            origin: ZoneOrigin::Trainer(uid),
            rule,
            selected: Vec::new(),
            cost: Vec::new(),
            order: Vec::new(),
            targets: Vec::new(),
            can_cancel: false,
            switch_bench: None,
        });
        self.phase = Phase::ZoneSelect;
        Ok(())
    }

    pub(super) fn zone_view(&self) -> Option<ZoneView> {
        let pending = self.pending_zone.as_ref()?;
        let rule = &pending.rule;
        if self.phase == Phase::ZoneCost {
            let trainer = match &pending.origin {
                ZoneOrigin::Trainer(uid) => uid,
                _ => return None,
            };
            let cards = &self.players[self.acting].hand;
            let source_index = self.players[self.acting].hand_index(trainer);
            return Some(ZoneView {
                source: Source::Hand,
                cards: cards.clone(),
                eligible: (0..cards.len())
                    .filter(|&index| Some(index) != source_index && rule.cost_filter.as_ref().is_none_or(|filter| self.zone_matches(&cards[index], filter)))
                    .collect(),
                selected: pending.cost.clone(),
                min: rule.discard_cost,
                max: rule.discard_cost,
            });
        }
        let cards = self.zone_window_cards(rule);
        if self.phase == Phase::ZoneOrder {
            let eligible: Vec<_> = (0..cards.len())
                .filter(|index| !pending.selected.contains(index))
                .collect();
            let required = eligible.len();
            return Some(ZoneView {
                source: rule.source,
                cards: cards.into_iter().cloned().collect(),
                eligible,
                selected: pending.order.clone(),
                min: required,
                max: required,
            });
        }
        let trainer_index = if rule.source == Source::Hand {
            match &pending.origin {
                ZoneOrigin::Trainer(uid) => self.players[self.acting].hand_index(uid),
                _ => None,
            }
        } else {
            None
        };
        let eligible: Vec<_> = cards
            .iter()
            .enumerate()
            .filter(|(index, uid)| {
                Some(*index) != trainer_index && self.zone_matches(uid, &rule.filter) && self.zone_evolution_eligible(rule, uid)
            })
            .map(|(index, _)| index)
            .collect();
        let limit = if self.turn == 2 {
            rule.second_player_first_turn_max.unwrap_or(rule.limit)
        } else {
            rule.limit
        };
        let capacity = if rule.destination == Destination::Bench {
            let owner = if rule.opponent { 1 - self.acting } else { self.acting };
            self.bench_limit(owner).saturating_sub(self.players[owner].bench.len())
        } else {
            limit
        };
        let limit = if rule.limit_to_opponent_bench { limit.min(self.players[1 - self.acting].bench.len()) } else { limit };
        let limit = if rule.one_per_target { limit.min(self.zone_targets(rule).len()) } else { limit };
        let limit = if matches!(rule.evolution_targets, Some(EvolutionTargets::BenchBasic)) { limit.min(self.players[self.acting].bench.len()) } else { limit };
        let max = eligible.len().min(limit).min(capacity);
        let min = if rule.required || (!rule.up_to && rule.source != Source::Deck) {
            max
        } else {
            0
        };
        Some(ZoneView {
            source: rule.source,
            cards: cards.into_iter().cloned().collect(),
            eligible,
            selected: pending.selected.clone(),
            min,
            max,
        })
    }

    pub(super) fn zone_actions(&self, actions: &mut Vec<Action>) {
        let Some(pending) = &self.pending_zone else {
            return;
        };
        let rule = &pending.rule;
        if self.phase == Phase::ZoneCost {
            let view = self.zone_view().expect("trainer cost is pending");
            for &index in &view.selected {
                actions.push(Action::UnselectZone { index });
            }
            if view.selected.len() < view.max {
                actions.extend(
                    view.eligible
                        .into_iter()
                        .filter(|index| !view.selected.contains(index))
                        .map(|index| Action::SelectZone { index }),
                );
            }
            if view.selected.len() == view.max {
                actions.push(Action::ConfirmZone);
            }
            actions.push(Action::CancelZone);
            return;
        }
        if self.phase == Phase::ZoneOrder {
            let view = self.zone_view().expect("deck ordering is pending");
            for &index in &view.selected {
                actions.push(Action::UnselectZone { index });
            }
            actions.extend(
                view.eligible
                    .into_iter()
                    .filter(|index| !view.selected.contains(index))
                    .map(|index| Action::SelectZone { index }),
            );
            if view.selected.len() == view.max {
                actions.push(Action::ConfirmZone);
            }
            return;
        }
        if self.phase == Phase::ZoneSwitch {
            actions.push(Action::ChooseZoneSwitch { bench: None });
            actions.extend(
                (0..self.players[self.acting].bench.len() + pending.selected.len())
                    .map(|bench| Action::ChooseZoneSwitch { bench: Some(bench) }),
            );
            return;
        }
        if self.phase == Phase::ZoneTarget {
            actions.extend(
                self.zone_targets(rule)
                    .into_iter()
                    .filter(|target| !rule.one_per_target || !pending.targets.contains(target))
                    .map(|target| Action::AssignZone { target }),
            );
            return;
        }
        let view = self.zone_view().expect("zone selection is pending");
        for &index in &view.selected {
            actions.push(Action::UnselectZone { index });
        }
        if view.selected.len() < view.max {
            actions.extend(
                view.eligible
                    .iter()
                    .copied()
                    .filter(|&index| {
                        !view.selected.contains(&index) && self.zone_distinct(rule, &view, index)
                    })
                    .map(|index| Action::SelectZone { index }),
            );
        }
        let count = view.selected.len();
        if count >= view.min {
            actions.push(Action::ConfirmZone);
        }
        let committed = match &pending.origin {
            ZoneOrigin::Attack { index, .. } => self.players[self.acting]
                .active
                .as_ref()
                .is_some_and(|slot| slot.attack_committed(*index, self.turn)),
            ZoneOrigin::Trainer(_)
            | ZoneOrigin::Stadium(_)
            | ZoneOrigin::Ability { .. }
            | ZoneOrigin::ZoneAbility { .. }
            | ZoneOrigin::BenchAbility { .. }
            | ZoneOrigin::EnergyEvolution { .. } => false,
        };
        if pending.can_cancel && rule.source != Source::Deck && !committed {
            actions.push(Action::CancelZone);
        }
    }

    pub(super) fn advance_zone(
        &mut self,
        action: Action,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let mut legal = Vec::new();
        self.zone_actions(&mut legal);
        if !legal.contains(&action) {
            return Err("unavailable zone choice".into());
        }
        let pending = self.pending_zone.as_mut().expect("validated zone choice");
        let rule = &pending.rule;
        if self.phase == Phase::ZoneSwitch {
            if let Action::ChooseZoneSwitch { bench } = action {
                pending.switch_bench = bench;
                self.finish_zone(events)?;
                return Ok(());
            }
            unreachable!("only switch choices are enumerated");
        }
        if self.phase == Phase::ZoneOrder {
            match action {
                Action::SelectZone { index } => pending.order.push(index),
                Action::UnselectZone { index } => {
                    pending.order.retain(|&selected| selected != index)
                }
                Action::ConfirmZone => self.finish_zone(events)?,
                _ => unreachable!("only deck ordering actions are enumerated"),
            }
            return Ok(());
        }
        if self.phase == Phase::ZoneCost {
            match action {
                Action::SelectZone { index } => pending.cost.push(index),
                Action::UnselectZone { index } => {
                    pending.cost.retain(|&selected| selected != index)
                }
                Action::ConfirmZone => {
                    if rule.skip_zone_selection {
                        self.finish_zone(events)?;
                    } else {
                        self.phase = Phase::ZoneSelect;
                    }
                }
                Action::CancelZone => {
                    self.pending_zone = None;
                    self.phase = Phase::Main;
                }
                _ => unreachable!("only trainer cost actions are enumerated"),
            }
            return Ok(());
        }
        match action {
            Action::SelectZone { index } => pending.selected.push(index),
            Action::UnselectZone { index } => {
                pending.selected.retain(|&selected| selected != index)
            }
            Action::CancelZone => {
                self.pending_zone = None;
                self.phase = Phase::Main;
            }
            Action::ConfirmZone => {
                if (rule.order_top || rule.order_bottom)
                    && rule
                        .look_top
                        .unwrap_or(0)
                        .min(self.players[if rule.opponent { 1 - self.acting } else { self.acting }].deck.len())
                        > pending.selected.len()
                {
                    self.phase = Phase::ZoneOrder;
                } else if rule.ability_followup == Some(AbilityFollowup::SwitchOpponent) {
                    let can_cancel = pending.can_cancel;
                    self.start_paid_zone_switch(can_cancel);
                } else if rule.optional_switch && !pending.selected.is_empty() {
                    self.phase = Phase::ZoneSwitch;
                } else if rule.destination == Destination::Evolve && (matches!(rule.field, FieldScope::All) || rule.evolution_targets.is_some()) && !pending.selected.is_empty() {
                    self.phase = Phase::ZoneTarget;
                } else if rule.destination == Destination::Attach && !pending.selected.is_empty() {
                    if matches!(rule.field, FieldScope::Active | FieldScope::Source) {
                        let target = if matches!(rule.field, FieldScope::Source) { match pending.origin {
                            ZoneOrigin::ZoneAbility { source } | ZoneOrigin::BenchAbility { source } | ZoneOrigin::Ability { source } => source,
                            _ => Slot::Active,
                        } } else { Slot::Active };
                        pending.targets.resize(pending.selected.len(), target);
                        self.finish_zone(events)?;
                    } else {
                        self.phase = Phase::ZoneTarget;
                    }
                } else {
                    self.finish_zone(events)?;
                }
            }
            Action::AssignZone { target } => {
                if matches!(rule.field, FieldScope::OneField | FieldScope::OneBench) {
                    pending.targets.resize(pending.selected.len(), target);
                } else {
                    pending.targets.push(target);
                }
                if pending.targets.len() == pending.selected.len() {
                    self.finish_zone(events)?;
                }
            }
            _ => unreachable!("only zone actions are enumerated"),
        }
        Ok(())
    }

    fn zone_distinct(&self, rule: &ZoneRule, view: &ZoneView, index: usize) -> bool {
        let candidate = &view.cards[index];
        view.selected.iter().all(|&other| {
            let prior = &view.cards[other];
            (!rule.one_each || self.rules.card_name(candidate) != self.rules.card_name(prior))
                && (!rule.one_each_type
                    || self.rules.card_kinds.get(candidate) != self.rules.card_kinds.get(prior))
        })
    }

    fn zone_targets(&self, rule: &ZoneRule) -> Vec<Slot> {
        let own = &self.players[self.acting];
        let active = own
            .active
            .iter()
            .filter(|_| !matches!(rule.field, FieldScope::Bench | FieldScope::OneBench))
            .map(|pokemon| (Slot::Active, pokemon));
        let bench = own
            .bench
            .iter()
            .enumerate()
            .filter(|_| !matches!(rule.field, FieldScope::Active))
            .map(|(index, pokemon)| (Slot::Bench { index }, pokemon));
        active
            .chain(bench)
            .filter(|(slot, pokemon)| {
                rule.target_type
                    .is_none_or(|kind| self.rules.element(pokemon) == kind)
                    && (!rule.target_ultra_beast || self.rules.pokemon[&pokemon.uid].ultra_beast)
                    && rule.target_attack.as_ref().is_none_or(|name| self.rules.pokemon[&pokemon.uid].attacks.iter().any(|attack| &attack.name == name))
                    && (rule.evolution_targets.is_none() || self.pending_zone.as_ref().is_some_and(|pending| {
                        let Some(&index) = pending.selected.get(pending.targets.len()) else { return false; };
                        let Some(uid) = self.zone_window_cards(rule).get(index).copied() else { return false; };
                        !pending.targets.contains(slot) && self.matches_evolution_target(rule.evolution_targets.expect("mode exists"), uid, pokemon)
                    }))
                    && (rule.destination != Destination::Evolve || rule.evolution_targets.is_some() || self.pending_zone.as_ref()
                        .and_then(|pending| pending.selected.first())
                        .and_then(|&index| self.players[self.acting].deck.get(index))
                        .and_then(|uid| self.rules.pokemon.get(uid))
                        .is_some_and(|evolution| evolution.evolves_from.contains(&pokemon.uid)))
            })
            .map(|(slot, _)| slot)
            .collect()
    }

    fn matches_evolution_target(&self, mode: EvolutionTargets, uid: &str, target: &Pokemon) -> bool {
        let Some(evolution) = self.rules.pokemon.get(uid) else { return false; };
        if !self.rules.is_field_basic(&target.uid) { return false; }
        match mode {
            EvolutionTargets::BenchBasic => evolution.evolves_from.contains(&target.uid),
            EvolutionTargets::FieldStageTwo => evolution.evolution_stage == 2 && evolution.evolves_from.iter().any(|middle| {
                self.rules.pokemon.get(middle).is_some_and(|rule| rule.evolves_from.contains(&target.uid))
            }),
        }
    }

    fn zone_evolution_eligible(&self, rule: &ZoneRule, uid: &str) -> bool {
        let Some(mode) = rule.evolution_targets else { return true; };
        let own = &self.players[self.acting];
        own.active.iter().filter(|_| matches!(mode, EvolutionTargets::FieldStageTwo))
            .chain(&own.bench).any(|target| self.matches_evolution_target(mode, uid, target))
    }

    fn zone_window_cards(&self, rule: &ZoneRule) -> Vec<&String> {
        let player = &self.players[if rule.opponent { 1 - self.acting } else { self.acting }];
        let cards: Vec<_> = match rule.source {
            Source::Deck => player.deck.iter().collect(),
            Source::Discard => player.discard.iter().collect(),
            Source::Hand => player.hand.iter().collect(),
        };
        let count = rule.look_top.unwrap_or(cards.len()).min(cards.len());
        let start = if rule.look_bottom { cards.len() - count } else { 0 };
        cards.into_iter().skip(start).take(count).collect()
    }

    fn zone_matches(&self, uid: &str, filter: &Filter) -> bool {
        let kind = self.rules.card_kinds.get(uid);
        let pokemon = self.rules.pokemon.get(uid);
        let element = pokemon
            .map(|p| p.element)
            .or_else(|| self.energy_supply(uid, None, self.acting).ok().map(|(element, _)| element));
        let name = self.rules.card_name(uid);
        (filter.card_type.is_empty() || kind.is_some_and(|kind| filter.card_type.contains(kind)))
            && (!filter.evolves_from_field || pokemon.is_some_and(|evolution|
                self.side_field(self.acting).any(|source| evolution.evolves_from.contains(&source.uid))))
            && (!filter.basic || self.rules.is_basic(uid))
            && (!filter.basic_if_pokemon
                || kind != Some(&CardKind::Pokemon)
                || self.rules.is_basic(uid))
            && (!filter.evolved || self.rules.is_pokemon(uid) && !self.rules.is_field_basic(uid))
            && (!filter.ultra_beast || pokemon.is_some_and(|p| p.ultra_beast))
            && filter.evolves_from.as_deref().is_none_or(|parent| {
                pokemon.is_some_and(|p| p.evolves_from.iter().any(|uid| uid == parent))
            })
            && (filter.types.is_empty() || element.is_some_and(|e| filter.types.contains(&e)))
            && filter
                .element
                .is_none_or(|required| element == Some(required))
            && filter
                .name
                .as_deref()
                .is_none_or(|required| name == required)
            && (filter.names.is_empty() || filter.names.iter().any(|entry| entry == name))
            && filter
                .name_contains
                .as_deref()
                .is_none_or(|part| name.contains(part))
            && (filter.mechanic.is_empty()
                || pokemon.is_some_and(|p| filter.mechanic.contains(&p.mechanic)))
            && filter
                .max_hp
                .is_none_or(|limit| pokemon.is_some_and(|p| p.hp <= limit))
            && (!filter.opponent_field_type
                || self.players[1 - self.acting]
                    .active
                    .iter()
                    .chain(&self.players[1 - self.acting].bench)
                    .any(|slot| element == Some(self.rules.element(slot))))
    }

    pub(super) fn finish_zone(&mut self, events: &mut Vec<Event>) -> Result<(), String> {
        let pending = self.pending_zone.take().expect("zone resolution started");
        match &pending.origin {
            ZoneOrigin::Stadium(uid) => {
                self.resolve_zone_cards(&pending, events)?;
                if let Some(count) = pending.rule.draw_after {
                    lifecycle::draw_cards(&mut self.players[self.acting], self.acting, count, events);
                }
                self.stadium_effect_used = self.stadium_rule();
                events.push(Event::StadiumUsed { side: self.acting, uid: uid.clone() });
                self.phase = Phase::Main;
                Ok(())
            }
            ZoneOrigin::ZoneAbility { source } => {
                let source = *source;
                let source_uid = self.players[self.acting].slot(source).ok_or("ability source is absent")?.uid.clone();
                self.resolve_zone_cards(&pending, events)?;
                if let Some(count) = pending.rule.draw_after { lifecycle::draw_cards(&mut self.players[self.acting], self.acting, count, events); }
                if pending.rule.ability_followup == Some(AbilityFollowup::ParalyzeOpponent)
                    && !self.status_protected(1 - self.acting, Slot::Active)
                {
                    if let Some(target) = self.players[1 - self.acting].active.as_mut() {
                        target.conditions.apply(Condition::Paralyzed);
                    }
                }
                if self.players[self.acting].slot(source).is_some_and(|pokemon| pokemon.uid == source_uid) {
                    self.players[self.acting].slot_mut(source)?.ability_used_turn = Some(self.turn);
                }
                events.push(Event::AbilityUsed { side: self.acting, pokemon: source_uid, index: 0 });
                self.phase = if self.pending_energy_evolution.is_some() {
                    Phase::EnergyEvolutionChoice
                } else {
                    Phase::Main
                };
                Ok(())
            }
            ZoneOrigin::BenchAbility { source } => {
                let source = *source;
                self.resolve_zone_cards(&pending, events)?;
                let pokemon = self.players[self.acting].slot_mut(source)?;
                pokemon.ability_used_turn = Some(self.turn);
                events.push(Event::AbilityUsed {
                    side: self.acting,
                    pokemon: pokemon.uid.clone(),
                    index: 0,
                });
                self.phase = Phase::Main;
                Ok(())
            }
            ZoneOrigin::EnergyEvolution { source } => {
                let stadium = self.stadium_rule();
                let player = &mut self.players[self.acting];
                if let Some(&index) = pending.selected.first() {
                    let card = player
                        .deck
                        .remove(index)
                        .ok_or("evolution card is absent")?;
                    let pokemon = player.slot_mut(*source)?;
                    pokemon
                        .underneath
                        .push(std::mem::replace(&mut pokemon.uid, card));
                    pokemon.evolved_turn = self.turn;
                    pokemon.ability_used_turn = None;
                    if stadium != Some(equipment::Stadium::Sea) {
                        pokemon.clear_in_play_effects();
                    } else {
                        pokemon.guards.clear();
                        pokemon.attack_lock = None;
                        pokemon.retreat_lock = None;
                        pokemon.confusion_ready = None;
                    }
                    events.push(Event::Evolved {
                        side: self.acting,
                        pokemon: pokemon.uid.clone(),
                        target: *source,
                    });
                }
                self.random.shuffle(&mut player.deck);
                self.phase = Phase::Main;
                Ok(())
            }
            ZoneOrigin::Ability { source } => {
                let source = *source;
                self.resolve_zone_cards(&pending, events)?;
                let pokemon = self.players[self.acting].slot_mut(source)?;
                pokemon.ability_used_turn = Some(self.turn);
                pokemon.conditions.apply(Condition::Asleep);
                events.push(Event::AbilityUsed {
                    side: self.acting,
                    pokemon: pokemon.uid.clone(),
                    index: 0,
                });
                self.phase = Phase::Main;
                Ok(())
            }
            ZoneOrigin::Attack { index, target } => {
                let (index, target) = (*index, *target);
                self.phase = Phase::Main;
                self.attack(index, target, &[], &[], Some(pending), None, events)
            }
            ZoneOrigin::Trainer(uid) => {
                let trainer = uid.clone();
                let trainer_uid = trainer.clone();
                let player = &mut self.players[self.acting];
                let cards: Vec<_> = pending
                    .cost
                    .iter()
                    .map(|&index| player.hand[index].clone())
                    .collect();
                let mut remove = pending.cost.clone();
                remove.sort_unstable();
                for index in remove.into_iter().rev() {
                    player.remove_hand(index);
                }
                match pending.rule.cost_destination {
                    CostDestination::Lost => player.lost.extend(cards),
                    CostDestination::Discard => player.discard_cards(cards),
                    CostDestination::Deck => {
                        player.deck.extend(cards);
                        self.random.shuffle(&mut player.deck);
                    }
                }
                if pending.rule.coin_flips.is_none() || pending.rule.limit > 0 {
                    self.resolve_zone_cards(&pending, events)?;
                }
                let player = &mut self.players[self.acting];
                let trainer = player.take_hand(&trainer)?;
                if pending.rule.supporter {
                    self.supporter_used = true;
                }
                let draw = pending.rule.draw_after.unwrap_or(0)
                    + pending
                        .rule
                        .draw_to_hand
                        .map_or(0, |size| size.saturating_sub(player.hand.len()));
                lifecycle::draw_cards(player, self.acting, draw, events);
                events.push(Event::TrainerPlayed {
                    side: self.acting,
                    uid: trainer_uid.clone(),
                });
                player.discard_card(trainer.clone());
                let steven_extension = self.rules.card_names.get(&trainer_uid).map(String::as_str) == Some("大吾的决断")
                    && self.players[self.acting].active.as_ref().is_some_and(|pokemon| matches!(self.rules.passive(pokemon), Some(passive::Passive::MetagrossExtend)));
                if pending.rule.end_turn && !steven_extension {
                    self.pending_energy_evolution = None;
                    self.complete_turn(events);
                } else {
                    self.phase = if self.pending_energy_evolution.is_some() {
                        Phase::EnergyEvolutionChoice
                    } else {
                        Phase::Main
                    };
                }
                Ok(())
            }
        }
    }

    pub(super) fn resolve_zone_cards(
        &mut self,
        pending: &ZoneInteraction,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let rule = &pending.rule;
        let zone = self.zone_window_cards(rule);
        let cards: Vec<_> = pending
            .selected
            .iter()
            .map(|&index| zone[index].clone())
            .collect();
        let ordered: Vec<_> = pending
            .order
            .iter()
            .map(|&index| zone[index].clone())
            .collect();
        let stadium = self.stadium_rule();
        let owner = if rule.opponent { 1 - self.acting } else { self.acting };
        let player = &mut self.players[owner];
        let window_size = rule.look_top.unwrap_or(player.deck.len()).min(player.deck.len());
        let offset = if rule.look_bottom { player.deck.len() - window_size } else { 0 };
        let mut remove = pending.selected.clone();
        remove.sort_unstable();
        if rule.discard_rest || rule.order_top || rule.order_bottom {
            for index in 0..window_size {
                let card = player.deck.remove(offset).expect("inspected card counted");
                if rule.discard_rest && !pending.selected.contains(&index) { player.discard_card(card); }
            }
        } else {
            for index in remove.into_iter().rev() {
                match rule.source {
                    Source::Deck => {
                        player.deck.remove(index + offset);
                    }
                    Source::Discard => {
                        player.discard.remove(index);
                    }
                    Source::Hand => {
                        player.remove_hand(index);
                    }
                }
            }
        }
        let mut energy_triggers = Vec::new();
        let mut top_cards = Vec::new();
        for (index, uid) in cards.into_iter().enumerate() {
            match rule.destination {
                Destination::DeckTop => top_cards.push(uid),
                Destination::Hand => player.hand.push(uid),
                Destination::Deck | Destination::DeckBottom => player.deck.push_back(uid),
                Destination::Lost => player.lost.push(uid),
                Destination::Discard => player.discard_card(uid),
                Destination::Bench => {
                    player.bench.push(Pokemon {
                        uid,
                        damage: 0,
                        energy: Vec::new(),
                        underneath: Vec::new(),
                        played_turn: self.turn,
                entered_active_turn: None,
                        evolved_turn: 0,
                        ability_used_turn: None,
                        conditions: Default::default(),
                        tool: None,
                        extra_tools: Vec::new(),
                tools_suppressed: false,
                abilities_suppressed: false,
                team_hp_bonus: 0,
                        guards: Vec::new(),
                turn_markers: Vec::new(),
                        attack_lock: None,
                        retreat_lock: None,
                        knocked_out_by_attack: false,
                        knocked_out_by_damage: false,
                        confusion_ready: None,
                    });
                }
                Destination::Attach => {
                    let target = pending.targets[index];
                    if rule.source == Source::Hand {
                        energy_triggers.push((target, uid.clone()));
                    }
                    player.slot_mut(target)?.energy.push(uid);
                }
                Destination::Evolve => {
                    let target = if rule.evolution_targets.is_some() { pending.targets.get(index).copied() } else { pending.targets.first().copied() }.unwrap_or(Slot::Active);
                    let pokemon = player.slot_mut(target)?;
                    pokemon
                        .underneath
                        .push(std::mem::replace(&mut pokemon.uid, uid));
                    pokemon.evolved_turn = self.turn;
                    pokemon.ability_used_turn = None;
                    if stadium != Some(equipment::Stadium::Sea) {
                        pokemon.clear_in_play_effects();
                    } else {
                        pokemon.guards.clear();
                        pokemon.attack_lock = None;
                        pokemon.retreat_lock = None;
                        pokemon.confusion_ready = None;
                    }
                    events.push(Event::Evolved {
                        side: self.acting,
                        pokemon: pokemon.uid.clone(),
                        target,
                    });
                }
                Destination::ReplaceLost => {
                    let ZoneOrigin::ZoneAbility { source } = pending.origin else { return Err("replacement needs an ability source".into()); };
                    let old = player.slot_mut(source)?;
                    let replacement = Pokemon {
                        uid, damage: 0, energy: Vec::new(), underneath: Vec::new(), played_turn: self.turn,
                        entered_active_turn: None, evolved_turn: 0, ability_used_turn: None,
                        conditions: Default::default(), tool: None, extra_tools: Vec::new(), tools_suppressed: false,
                        abilities_suppressed: false, team_hp_bonus: 0, guards: Vec::new(), turn_markers: Vec::new(),
                        attack_lock: None, retreat_lock: None, knocked_out_by_attack: false,
                        knocked_out_by_damage: false, confusion_ready: None,
                    };
                    let old = std::mem::replace(old, replacement);
                    player.lost.extend(old.underneath);
                    player.lost.push(old.uid);
                    player.lost.extend(old.energy);
                    player.lost.extend(old.tool.into_iter().chain(old.extra_tools));
                }
            }
        }
        if rule.order_bottom { player.deck.extend(ordered); }
        else if rule.order_top {
            for uid in ordered.into_iter().rev() { player.deck.push_front(uid); }
        } else if !rule.discard_rest && !rule.stay_rest
            && (rule.source == Source::Deck || rule.destination == Destination::Deck)
        {
            self.random.shuffle(&mut player.deck);
        }
        for uid in top_cards.into_iter().rev() { player.deck.push_front(uid); }
        for (source, uid) in energy_triggers {
            self.after_energy_from_hand(source, &uid, events);
        }
        Ok(())
    }
}

impl Rules {
    fn card_name<'a>(&'a self, uid: &'a str) -> &'a str {
        self.card_names.get(uid).map_or(uid, String::as_str)
    }
}
