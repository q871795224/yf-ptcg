//! Full-turn orchestration for the native rules. Card catalog data is immutable across branches.

use super::*;
use crate::random::Random;
use std::collections::BTreeSet;

const DECK_SIZE: usize = 60;
const OPENING_HAND: usize = 7;
const PRIZE_COUNT: usize = 6;
pub(super) const BENCH_LIMIT: usize = 5;
const MAX_MULLIGANS: usize = 64;

#[derive(Debug, Deserialize)]
#[serde(untagged)]
pub(super) enum Start {
    Dealt(Box<Initial>),
    Ordered(Opening),
    Seeded(SeededOpening),
}

#[derive(Debug, Deserialize)]
#[serde(deny_unknown_fields)]
pub(super) struct Opening {
    pub(super) first_side: usize,
    pub(super) ordered_decks: [VecDeque<String>; 2],
    #[serde(default)]
    seed: i64,
}

#[derive(Debug, Deserialize)]
#[serde(deny_unknown_fields)]
pub(super) struct SeededOpening {
    pub(super) seed: i64,
    pub(super) decks: [VecDeque<String>; 2],
}

#[derive(Debug, Deserialize)]
#[serde(deny_unknown_fields)]
struct Configuration {
    schema: u32,
    rules: Rules,
    initial: Start,
}

/// A battle owns its mutable game state. Clones share the immutable card catalog.
#[derive(Clone)]
pub struct Battle {
    pub(super) rules: Arc<Rules>,
    pub(super) acting: usize,
    pub(super) players: [Player; 2],
    pub(super) phase: Phase,
    pub(super) ongoing: bool,
    pub(super) attached: bool,
    pub(super) gx_used: [bool; 2],
    pub(super) prizes_taken: [usize; 2],
    pub(super) last_opponent_knockout: [Option<u64>; 2],
    pub(super) last_knockout_types: [Vec<Element>; 2],
    pub(super) last_attack_damage_knockout: [Option<u64>; 2],
    pub(super) first_side: usize,
    pub(super) turn: u64,
    pub(super) supporter_used: bool,
    pub(super) supporter_name: Option<String>,
    pub(super) turn_prizes_taken: [(u64, u16); 2],
    pub(super) card_locks: [[Option<u64>; 6]; 2],
    pub(super) supporter_attack_bonus: u16,
    pub(super) extra_turn: bool,
    pub(super) bonnie_active: bool,
    pub(super) lusamine_protection: [Option<u64>; 2],
    retreated: bool,
    pub(super) random: Random,
    pub(super) pending_victory: Option<victory_star::Pending>,
    pub(super) pending_jirachi: Option<jirachi::Pending>,
    pub(super) pending_tool_limit: Option<tool_limit::Pending>,
    pub(super) pending_life_vessel: Option<Slot>,
    pub(super) current_granted_attack: Option<granted_attack::Selected>,
    pub(super) current_copied_attack: Option<copy_attack::Selected>,
    pub(super) pending_copy_attack: Option<copy_attack::Pending>,
    pub(super) last_attack: Option<copy_attack::Record>,
    pub(super) copied_supporter: Option<supporter_copy::Pending>,
    pub(super) supporter_copy_probe: bool,
    pub(super) victory_committed: bool,
    pub(super) victory_used_turn: [Option<u64>; 2],
    pub(super) pending_trainer: Option<String>,
    pub(super) pending_zone: Option<zone::ZoneInteraction>,
    pub(super) pending_energy_evolution: Option<zone::EnergyEvolution>,
    pub(super) pending_bench_ability: Option<Slot>,
    pub(super) pending_bench_limit: Option<bench_limit::Pending>,
    pub(super) pending_harmony: Option<Slot>,
    pub(super) pending_magic_counters: Option<magic_counters::Pending>,
    pub(super) pending_energy_bomb: Option<energy_bomb::Pending>,
    pub(super) pending_culling: Option<Slot>,
    pub(super) pending_mill_ability: Option<ability_mill::Pending>,
    pub(super) pending_counters: Option<counters::Pending>,
    pub(super) pending_damage_targets: Option<damage_targets::Pending>,
    pub(super) pending_counter_move: Option<counter_move::Pending>,
    pub(super) pending_nanu: Option<nanu::Pending>,
    pub(super) pending_dual_energy: Option<dual_energy_discard::Pending>,
    pub(super) pending_optional_stadium: Option<optional_stadium::Pending>,
    pub(super) pending_prize_peek: Option<prize_peek::Pending>,
    pub(super) pending_attack_prize: Option<attack_prize::Pending>,
    pub(super) pending_gladion: Option<String>,
    pub(super) pending_cyrus: Option<String>,
    pub(super) pending_defender_attack_lock: Option<attack_effects::DefenderAttackLock>,
    pub(super) pending_attack_draw: Option<attack_draw::Pending>,
    pub(super) pending_shady: Option<shady::Pending>,
    pub(super) pending_revival: Option<revival::Pending>,
    pub(super) pending_trumbeak: Option<hand_ability::Pending>,
    pub(super) pending_field_switch: Option<trainer_switch::Pending>,
    pub(super) pending_motion: Option<field_motion::Pending>,
    pub(super) pending_attachments: Option<attachments::Pending>,
    pub(super) pending_pair: Option<paired_trainer::Pending>,
    pub(super) pending_brush: Option<rainbow_brush::Pending>,
    pub(super) pending_knockout_energy: Option<knockout_energy::Pending>,
    pub(super) pending_healing: Option<healing::Pending>,
    pub(super) pending_spell: Option<spell_tag::Pending>,
    pub(super) legacy_target: Option<Vec<Action>>,
    pub(super) attack_payment: Option<attack_effects::AttackPayment>,
    pub(super) attack_heal: Option<attack_effects::AttackHeal>,
    pub(super) attack_switch: Option<attack_effects::AttackSwitch>,
    pub(super) pending_arrange: Option<deck_arrange::Pending>,
    pub(super) pending_transfer: Option<energy_transfer::Pending>,
    pub(super) pending_attack_target: Option<usize>,
    pub(super) pending_hand: Option<attack_hand::Pending>,
    pub(super) pending_attack_cost: Option<attack_cost::Pending>,
    pub(super) stadium: Option<equipment::StadiumCard>,
    pub(super) stadium_played: bool,
    pub(super) stadium_effect_used: Option<equipment::Stadium>,
    pub(super) return_to_main: bool,
    pub(super) pending_actor: Option<usize>,
    pub(super) after_prize_promote: Option<usize>,
}

#[derive(Debug, Serialize)]
pub struct Position {
    #[serde(skip_serializing_if = "Option::is_none")]
    copy_supporter: Option<supporter_copy::View>,
    #[serde(skip_serializing_if = "Option::is_none")]
    copy_attack: Option<copy_attack::View>,
    #[serde(skip_serializing_if = "Vec::is_empty")]
    granted_attacks: Vec<granted_attack::View>,
    #[serde(skip_serializing_if = "Option::is_none")]
    tool_limit: Option<tool_limit::View>,
    #[serde(skip_serializing_if = "Option::is_none")]
    victory_coins: Option<Vec<bool>>,
    #[serde(skip_serializing_if = "Option::is_none")]
    harmony_target: Option<Slot>,
    #[serde(skip_serializing_if = "Option::is_none")]
    magic_counters: Option<magic_counters::View>,
    #[serde(skip_serializing_if = "Option::is_none")]
    energy_bomb: Option<energy_bomb::View>,
    #[serde(skip_serializing_if = "Option::is_none")]
    damage_targets: Option<damage_targets::View>,
    #[serde(skip_serializing_if = "Option::is_none")]
    counter_move: Option<counter_move::View>,
    #[serde(skip_serializing_if = "Option::is_none")]
    nanu: Option<nanu::View>,
    #[serde(skip_serializing_if = "Option::is_none")]
    prize_peek: Option<prize_peek::View>,
    #[serde(skip_serializing_if = "Option::is_none")]
    gladion: Option<gladion::View>,
    #[serde(skip_serializing_if = "Option::is_none")]
    shady: Option<shady::View>,
    #[serde(skip_serializing_if = "Option::is_none")]
    revival: Option<revival::View>,
    #[serde(skip_serializing_if = "Option::is_none")]
    trumbeak: Option<hand_ability::View>,
    #[serde(skip_serializing_if = "Option::is_none")]
    motion: Option<field_motion::View>,
    #[serde(skip_serializing_if = "Option::is_none")]
    attack_cost: Option<attack_cost::View>,
    #[serde(skip_serializing_if = "Option::is_none")]
    attack_hand: Option<attack_hand::View>,
    #[serde(skip_serializing_if = "Option::is_none")]
    transfer: Option<energy_transfer::View>,
    #[serde(skip_serializing_if = "Option::is_none")]
    arrange: Option<deck_arrange::View>,
    #[serde(skip_serializing_if = "Option::is_none")]
    counters: Option<counters::View>,
    #[serde(skip_serializing_if = "Option::is_none")]
    mill_ability: Option<ability_mill::View>,
    #[serde(skip_serializing_if = "Option::is_none")]
    brush: Option<rainbow_brush::View>,
    #[serde(skip_serializing_if = "Option::is_none")]
    spell: Option<spell_tag::Pending>,
    #[serde(skip_serializing_if = "Option::is_none")]
    healing: Option<healing::View>,
    #[serde(skip_serializing_if = "Option::is_none")]
    knockout_energy: Option<knockout_energy::View>,
    actor: Option<usize>,
    turn: u64,
    phase: Phase,
    gx_used: [bool; 2],
    random_events: usize,
    #[serde(skip_serializing_if = "Option::is_none")]
    zone: Option<zone::ZoneView>,
    #[serde(skip_serializing_if = "Option::is_none")]
    energy_evolution_source: Option<Slot>,
    #[serde(skip_serializing_if = "Option::is_none")]
    bench_ability_source: Option<Slot>,
    #[serde(skip_serializing_if = "Option::is_none")]
    peek_top: Option<String>,
    #[serde(skip_serializing_if = "Option::is_none")]
    tv: Option<TvView>,
    #[serde(skip_serializing_if = "Option::is_none")]
    attachments: Option<attachments::View>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pair: Option<paired_trainer::View>,
    #[serde(skip_serializing_if = "Option::is_none")]
    beast_ball: Option<beast_ball::View>,
    #[serde(skip_serializing_if = "Option::is_none")]
    stadium: Option<equipment::StadiumCard>,
    #[serde(skip_serializing_if = "Option::is_none")]
    public_prizes: Option<[Option<Vec<Option<String>>>; 2]>,
    #[serde(skip_serializing_if = "Vec::is_empty")]
    search_choices: Vec<SearchChoice>,
    #[serde(skip_serializing_if = "Option::is_none")]
    search_deck: Option<Vec<String>>,
    board: [PlayerView; 2],
    slot_max_hp: [Vec<u16>; 2],
    legal_actions: Vec<Action>,
}

#[derive(Debug, Serialize)]
pub(super) struct SearchChoice {
    pub(super) index: usize,
    uid: String,
}

#[derive(Debug, Serialize)]
struct TvView {
    hand: Vec<String>,
    top: Vec<String>,
    trainer_index: usize,
}

impl Battle {
    pub fn open_json(input: &str) -> Result<Self, String> {
        let config: Configuration =
            serde_json::from_str(input).map_err(|error| error.to_string())?;
        Self::start(Arc::new(config.rules), config.initial, config.schema)
    }

    pub(super) fn start(rules: Arc<Rules>, start: Start, schema: u32) -> Result<Self, String> {
        if !(1..=2).contains(&schema) {
            return Err(format!("unsupported replay schema {schema}"));
        }
        let validate_hp = matches!(&start, Start::Dealt(_));
        let mut random;
        let (acting, first_side, turn, phase, gx_used, last_opponent_knockout, mut players) =
            match start {
                Start::Dealt(initial) => {
                    random = Random::new(initial.seed);
                    for player in &initial.players {
                        validate_field(player, &rules)?;
                    }
                    let turn = if schema == 2 {
                        initial
                            .turn
                            .filter(|&turn| turn > 0 && turn < u64::MAX)
                            .ok_or("ongoing snapshots require a positive turn")?
                    } else {
                        1
                    };
                    let first_side = initial.first_side.unwrap_or(initial.acting_side);
                    (
                        initial.acting_side,
                        first_side,
                        turn,
                        Phase::Main,
                        initial.gx_used,
                        initial.last_opponent_knockout,
                        initial.players,
                    )
                }
                Start::Ordered(opening) if schema == 2 => {
                    random = Random::new(opening.seed);
                    let [left, right] = opening.ordered_decks;
                    let players = [initial_hand(left, &rules)?, initial_hand(right, &rules)?];
                    (
                        0,
                        opening.first_side,
                        0,
                        Phase::Setup,
                        [false; 2],
                        [None; 2],
                        players,
                    )
                }
                Start::Seeded(opening) if schema == 2 => {
                    random = Random::new(opening.seed);
                    let chooser = usize::from(!random.coin());
                    let [left, right] = opening.decks;
                    let mut players = [opening_deck(left, &rules)?, opening_deck(right, &rules)?];
                    for player in &mut players {
                        random.shuffle(&mut player.deck);
                    }
                    (
                        chooser,
                        chooser,
                        0,
                        Phase::ChooseFirst,
                        [false; 2],
                        [None; 2],
                        players,
                    )
                }
                Start::Ordered(_) | Start::Seeded(_) => {
                    return Err("opening setup requires schema 2".into());
                }
            };
        if acting >= 2 || first_side >= 2 {
            return Err("player index must be 0 or 1".into());
        }
        if schema == 2 {
            for player in &players {
                for uid in player
                    .deck
                    .iter()
                    .chain(&player.hand)
                    .chain(player.prizes.iter().flatten())
                    .chain(&player.discard)
                    .chain(&player.lost)
                {
                    if !rules.supports(uid) {
                        return Err(format!("unsupported card {uid}"));
                    }
                }
            }
        }
        let prism_stars = Arc::new(rules.prism_stars.iter().cloned()
            .chain(rules.pokemon.iter().filter(|(_, rule)| rule.prism_star).map(|(uid, _)| uid.clone())).collect());
        for player in &mut players {
            player.prism_stars = Arc::clone(&prism_stars);
            player.reset_prize_identity();
        }
        let prizes_taken = players
            .each_ref()
            .map(|player| player.prizes.iter().filter(|slot| slot.is_none()).count());
        let mut battle = Self {
            rules,
            acting,
            players,
            phase,
            ongoing: schema == 2,
            attached: false,
            gx_used,
            prizes_taken,
            last_opponent_knockout,
            last_knockout_types: [Vec::new(), Vec::new()],
            last_attack_damage_knockout: [None; 2],
            first_side,
            turn,
            supporter_used: false,
            supporter_name: None,
            turn_prizes_taken: [(0, 0); 2],
            card_locks: [[None; 6]; 2],
            supporter_attack_bonus: 0,
            extra_turn: false,
            bonnie_active: false,
            lusamine_protection: [None; 2],
            retreated: false,
            random,
            pending_victory: None,
            pending_jirachi: None,
            pending_tool_limit: None,
            pending_life_vessel: None,
            current_granted_attack: None,
            current_copied_attack: None,
            pending_copy_attack: None,
            last_attack: None,
            copied_supporter: None,
            supporter_copy_probe: false,
            victory_committed: false,
            victory_used_turn: [None; 2],
            pending_trainer: None,
            pending_zone: None,
            pending_energy_evolution: None,
            pending_bench_ability: None,
            pending_bench_limit: None,
            pending_harmony: None,
            pending_magic_counters: None,
            pending_energy_bomb: None,
            pending_culling: None,
            pending_mill_ability: None,
            pending_counters: None,
            pending_damage_targets: None,
            pending_counter_move: None,
            pending_nanu: None,
            pending_dual_energy: None,
            pending_optional_stadium: None,
            pending_prize_peek: None,
            pending_attack_prize: None,
            pending_gladion: None,
            pending_cyrus: None,
            pending_defender_attack_lock: None,
            pending_attack_draw: None,
            pending_shady: None,
            pending_revival: None,
            pending_trumbeak: None,
            pending_field_switch: None,
            pending_attachments: None,
            pending_motion: None,
            pending_pair: None,
            pending_brush: None,
            pending_spell: None,
            pending_healing: None,
            pending_knockout_energy: None,
            legacy_target: None,
            attack_payment: None,
            attack_heal: None,
            attack_switch: None,
            pending_arrange: None,
            pending_transfer: None,
            pending_attack_target: None,
            pending_hand: None,
            pending_attack_cost: None,
            stadium: None,
            stadium_played: false,
            stadium_effect_used: None,
            return_to_main: false,
            pending_actor: None,
            after_prize_promote: None,
        };
        battle.refresh_ability_suppression();
        if validate_hp {
            for player in &battle.players {
                for pokemon in player.active.iter().chain(&player.bench) {
                    if pokemon.damage >= battle.rules.hp(pokemon) {
                        return Err(format!("{} starts knocked out", pokemon.uid));
                    }
                }
            }
        }
        Ok(battle)
    }

    pub fn actor(&self) -> Option<usize> {
        match self.phase {
            Phase::ToolLimitCleanup => self.pending_tool_limit.as_ref().map(|pending| pending.owner),
            Phase::JirachiPrize => self.pending_jirachi.as_ref().map(|pending| pending.owner),
            Phase::BenchLimitCleanup => self.pending_bench_limit.as_ref().map(|pending| pending.owner),
            Phase::KnockoutEnergy | Phase::KnockoutEnergyTarget => self.pending_knockout_energy.as_ref().map(|pending| pending.owner),
            Phase::SpellCounters => self.pending_spell.as_ref().map(|pending| pending.owner),
            Phase::CyrusBench => Some(1 - self.acting),
            Phase::TrainerFieldSwitch => self
                .pending_field_switch
                .as_ref()
                .map(|pending| pending.chooser()),
            Phase::TakePrize { .. } | Phase::Promote if self.ongoing => self.pending_actor,
            Phase::Promote => Some(1 - self.acting),
            Phase::Won { .. } | Phase::TurnComplete => None,
            _ => Some(self.acting),
        }
    }

    pub fn position(&self) -> Result<Position, String> {
        Ok(Position {
            copy_supporter: self.supporter_copy_view(),
            copy_attack: self.copy_attack_view(),
            granted_attacks: self.granted_attack_view(),
            tool_limit: self.tool_limit_view(),
            victory_coins: self.pending_victory.as_ref().map(|pending| pending.results.clone()),
            motion: self.motion_view(),
            attack_cost: self.attack_cost_view(),
            attack_hand: self.attack_hand_view(),
            transfer: self.transfer_view(),
            arrange: self.arrange_view(),
            counters: self.counter_view(),
            damage_targets: self.damage_targets_view(),
            counter_move: self.counter_move_view(),
            nanu: self.nanu_view(),
            prize_peek: self.prize_peek_view(),
            gladion: self.gladion_view(),
            shady: self.shady_view(),
            revival: self.revival_view(),
            trumbeak: self.trumbeak_view(),
            mill_ability: self.mill_ability_view(),
            brush: self.brush_view(),
            spell: self.pending_spell.clone(),
            healing: self.healing_view(),
            knockout_energy: self.knockout_energy_view(),
            actor: self.actor(),
            turn: self.turn,
            phase: self.phase,
            gx_used: self.gx_used,
            random_events: self.random.events,
            zone: self.zone_view(),
            energy_evolution_source: self.pending_energy_evolution.map(|pending| pending.source),
            bench_ability_source: self.pending_bench_ability,
            harmony_target: self.pending_harmony,
            magic_counters: self.magic_counter_view(),
            energy_bomb: self.energy_bomb_view(),
            peek_top: if matches!(self.phase, Phase::TrainerPeek | Phase::TrainerMode)
                && self
                    .pending_trainer
                    .as_ref()
                    .and_then(|uid| self.rules.trainers.get(uid))
                    .is_some_and(|trainer| matches!(trainer, Trainer::IngoEmmet))
            {
                self.players[self.acting].deck.front().cloned()
            } else {
                None
            },
            tv: self.tv_view()?,
            attachments: self.attachment_view(),
            pair: self.pair_view(),
            beast_ball: self.beast_ball_view(),
            stadium: self.stadium.clone(),
            public_prizes: self.public_prizes(),
            search_choices: self.search_choices(),
            search_deck: (self.phase == Phase::SearchDeck)
                .then(|| self.players[self.acting].deck.iter().cloned().collect()),
            board: self.players.each_ref().map(PlayerView::from),
            slot_max_hp: self.players.each_ref().map(|player| {
                std::iter::once(player.active.as_ref().map_or(0, |pokemon| self.rules.hp(pokemon)))
                    .chain(player.bench.iter().map(|pokemon| self.rules.hp(pokemon)))
                    .collect()
            }),
            legal_actions: self.legal_actions()?,
        })
    }

    pub(super) fn attack_allowed(&self, attack: &Attack) -> bool {
        if self.card_locks[self.acting][3] == Some(self.turn) { return false; }
        !self.ongoing
            || ((self.turn > 1 || self.turn == 1 && attack.allow_first_turn)
                && attack.requires_bench_types.iter().all(|element| self.players[self.acting].bench.iter().any(|pokemon| self.rules.element(pokemon) == *element))
                && !self.players[1 - self.acting].active.as_ref().is_some_and(|opponent|
                    matches!(self.rules.passive(opponent), Some(passive::Passive::BasicAttackLock))
                        && self.players[self.acting].active.as_ref().is_some_and(|attacker| self.rules.is_field_basic(&attacker.uid)))
                && (!attack.gx || !self.gx_used[self.acting] || self.bonnie_active
                    && self.players[self.acting].active.as_ref().is_some_and(|pokemon|
                        self.rules.card_names.get(&pokemon.uid).is_some_and(|name| name == "基格尔德GX")))
                && (!attack.only_second_player_first_turn || self.turn == 2 && self.acting != self.first_side)
                && attack.combined_prize_limit.is_none_or(|limit| self.players.iter().map(|player| player.prizes.iter().flatten().count()).sum::<usize>() <= limit)
                && self.players[self.acting]
                    .active
                    .as_ref()
                    .is_some_and(|slot| !slot.conditions.prevents_action() || attack.allow_sleep && slot.conditions.has(Condition::Asleep)))
    }

    fn public_prizes(&self) -> Option<[Option<Vec<Option<String>>>; 2]> {
        let visible = self.players.each_ref().map(|player| {
            player.prize_face_up.iter().any(|face_up| *face_up).then(|| {
                player.prizes.iter().zip(&player.prize_face_up)
                    .map(|(uid, face_up)| if *face_up { uid.clone() } else { None }).collect()
            })
        });
        visible.iter().any(Option::is_some).then_some(visible)
    }

    pub(super) fn begin_turn(&mut self, side: usize) {
        self.current_granted_attack = None;
        self.current_copied_attack = None;
        self.acting = side;
        self.turn += 1;
        self.phase = Phase::Main;
        self.attached = false;
        self.supporter_used = false;
        self.supporter_name = None;
        self.supporter_attack_bonus = 0;
        self.bonnie_active = false;
        self.retreated = false;
        self.stadium_played = false;
        self.stadium_effect_used = None;
    }

    pub(super) fn setup_actions(&self, actions: &mut Vec<Action>) {
        let own = &self.players[self.acting];
        if own.active.is_some() {
            actions.push(Action::Ready);
        }
        for uid in unique_hand(own).filter(|uid| self.can_setup_card(uid, self.acting)) {
            if own.active.is_none() {
                actions.push(Action::Lead { uid: uid.clone() });
            } else if own.bench.len() < self.bench_limit(self.acting) {
                actions.push(Action::Bench { uid: uid.clone() });
            }
        }
    }

    pub(super) fn turn_actions(&self, actions: &mut Vec<Action>) -> Result<(), String> {
        if self.can_use_stadium() { actions.push(Action::UseStadium); }
        let own = &self.players[self.acting];
        for index in 0..own.discard.len() {
            if self.can_revive(index) { actions.push(Action::UseDiscardAbility { index }); }
        }
        for index in 0..own.hand.len() {
            if self.can_use_hand_ability(index) { actions.push(Action::UseHandAbility { index }); }
        }
        for source in player_slots(own).filter(|&source| self.can_activate_ability(source, 0)) {
            actions.push(Action::ActivateAbility { source, index: 0 });
        }
        for uid in unique_hand(own) {
            if self.rules.is_basic(uid) && own.bench.len() < self.bench_limit(self.acting) {
                actions.push(Action::Bench { uid: uid.clone() });
            }
            if self.can_play_supporter(uid) {
                actions.push(Action::DrawSupporter { uid: uid.clone() });
            }
            match self.rules.trainers.get(uid) {
                Some(Trainer::MoveCounters) => {
                    if self.can_move_counters() { actions.push(Action::PlayTrainer { uid: uid.clone(), target: None }); }
                }
                Some(Trainer::Transfer { rule }) => {
                    if self.can_transfer_trainer(*rule) { actions.push(Action::PlayTrainer { uid: uid.clone(), target: None }); }
                }
                Some(Trainer::Fossil) => {
                    if own.bench.len() < self.bench_limit(self.acting) { actions.push(Action::PlayTrainer { uid: uid.clone(), target: None }); }
                }
                Some(Trainer::Healing { rule, supporter }) => {
                    if self.can_healing_trainer(*rule, *supporter) { actions.push(Action::PlayTrainer { uid: uid.clone(), target: None }); }
                }
                Some(Trainer::Motion { rule, supporter }) => {
                    if self.can_motion_trainer(*rule, *supporter) { actions.push(Action::PlayTrainer { uid: uid.clone(), target: None }); }
                }
                Some(Trainer::Arrange { rule, supporter }) => {
                    if self.can_arrange(*rule) && (!supporter || self.supporter_available()) { actions.push(Action::PlayTrainer { uid: uid.clone(), target: None }); }
                }
                Some(Trainer::Hand { supporter, rule }) => {
                    if self.can_hand_trainer(*rule, *supporter) {
                        actions.push(Action::PlayTrainer { uid: uid.clone(), target: None });
                    }
                }
                Some(Trainer::RainbowBrush) => {
                    if self.can_brush() {
                        actions.push(Action::PlayTrainer { uid: uid.clone(), target: None });
                    }
                }
                Some(trainer @ Trainer::Heal { .. }) => {
                    for target in
                        player_slots(own).filter(|&target| self.can_heal(*trainer, target))
                    {
                        actions.push(Action::PlayTrainer {
                            uid: uid.clone(),
                            target: Some(target),
                        });
                    }
                }
                Some(Trainer::SearchBasicToBench) => {
                    if own.bench.len() < self.bench_limit(self.acting) {
                        actions.push(Action::PlayTrainer {
                            uid: uid.clone(),
                            target: None,
                        });
                    }
                }
                Some(Trainer::RecoverDiscard { filter, count, .. }) => {
                    if (1..=2).contains(count) && self.can_recover(*filter) {
                        actions.push(Action::PlayTrainer {
                            uid: uid.clone(),
                            target: None,
                        });
                    }
                }
                Some(Trainer::Lillie) => {
                    if self.supporter_available() && own.hand.len() <= self.lillie_limit() {
                        actions.push(Action::PlayTrainer {
                            uid: uid.clone(),
                            target: None,
                        });
                    }
                }
                Some(Trainer::ConditionalDraw { rule }) => {
                    if self.supporter_available() && self.can_conditional_draw(*rule) {
                        actions.push(Action::PlayTrainer {
                            uid: uid.clone(),
                            target: None,
                        });
                    }
                }
                Some(Trainer::Lana) => {
                    if self.supporter_available() && self.can_play_lana() {
                        actions.push(Action::PlayTrainer {
                            uid: uid.clone(),
                            target: None,
                        });
                    }
                }
                Some(Trainer::Kahili) => {
                    if self.supporter_available() && !own.deck.is_empty() {
                        actions.push(Action::PlayTrainer {
                            uid: uid.clone(),
                            target: None,
                        });
                    }
                }
                Some(Trainer::Bonnie) => {
                    if self.supporter_available() && self.can_play_bonnie() {
                        actions.push(Action::PlayTrainer { uid: uid.clone(), target: None });
                    }
                }
                Some(Trainer::Nanu) => {
                    if self.can_play_nanu() {
                        actions.push(Action::PlayTrainer { uid: uid.clone(), target: None });
                    }
                }
                Some(Trainer::Lusamine) => {
                    if self.supporter_available() && self.can_play_lusamine() {
                        actions.push(Action::PlayTrainer { uid: uid.clone(), target: None });
                    }
                }
                Some(Trainer::Gladion) => {
                    if self.can_play_gladion() {
                        actions.push(Action::PlayTrainer { uid: uid.clone(), target: None });
                    }
                }
                Some(Trainer::Cyrus) => {
                    if self.can_play_cyrus() {
                        actions.push(Action::PlayTrainer { uid: uid.clone(), target: None });
                    }
                }
                Some(trainer @ (Trainer::EnergySwitch | Trainer::MultiSwitch)) => {
                    for source in player_slots(own) {
                        if matches!(trainer, Trainer::MultiSwitch) && source == Slot::Active {
                            continue;
                        }
                        let pokemon = own.slot(source).expect("field slot exists");
                        for (index, energy) in pokemon.energy.iter().enumerate() {
                            if matches!(trainer, Trainer::EnergySwitch)
                                && !self.rules.basic_energy.contains_key(energy)
                            {
                                continue;
                            }
                            for target in player_slots(own).filter(|&target| {
                                target != source
                                    && (!matches!(trainer, Trainer::MultiSwitch)
                                        || target == Slot::Active)
                            }) {
                                actions.push(Action::MoveEnergy {
                                    item: uid.clone(),
                                    source,
                                    index,
                                    target,
                                });
                            }
                        }
                    }
                }
                Some(Trainer::RotomDex) => {
                    if own.prizes.iter().any(Option::is_some) {
                        actions.push(Action::PlayTrainer {
                            uid: uid.clone(),
                            target: None,
                        });
                    }
                }
                Some(Trainer::EnergyRecycle) => {
                    if self.can_recover(recovery::RecoveryFilter::BasicEnergy) {
                        actions.push(Action::PlayTrainer {
                            uid: uid.clone(),
                            target: None,
                        });
                    }
                }
                Some(Trainer::RescueStretcher) => {
                    if self.can_recover_pokemon() {
                        actions.push(Action::PlayTrainer {
                            uid: uid.clone(),
                            target: None,
                        });
                    }
                }
                Some(Trainer::TvReporter) => {
                    if self.supporter_available() && self.can_play_tv() {
                        actions.push(Action::PlayTrainer {
                            uid: uid.clone(),
                            target: None,
                        });
                    }
                }
                Some(Trainer::Mars) => {
                    if self.supporter_available() && self.can_play_mars() {
                        actions.push(Action::PlayTrainer {
                            uid: uid.clone(),
                            target: None,
                        });
                    }
                }
                Some(Trainer::FieldSwitch { rule }) => {
                    if self.can_field_switch(*rule) {
                        actions.push(Action::PlayTrainer {
                            uid: uid.clone(),
                            target: None,
                        });
                    }
                }
                Some(Trainer::DiscardAttachments { rule }) => {
                    if self.can_discard_attachments(*rule) {
                        actions.push(Action::PlayTrainer {
                            uid: uid.clone(),
                            target: None,
                        });
                    }
                }
                Some(Trainer::CustomCatcher | Trainer::MixedHerb) => {
                    if self.can_start_pair(uid) {
                        actions.push(Action::PlayTrainer {
                            uid: uid.clone(),
                            target: None,
                        });
                    }
                }
                Some(Trainer::BeastBall) => {
                    if self.can_play_beast_ball() {
                        actions.push(Action::PlayTrainer {
                            uid: uid.clone(),
                            target: None,
                        });
                    }
                }
                Some(Trainer::IngoEmmet) => {
                    if self.supporter_available() && !own.deck.is_empty() {
                        actions.push(Action::PlayTrainer {
                            uid: uid.clone(),
                            target: None,
                        });
                    }
                }
                Some(_) if self.supporter_available() => {
                    actions.push(Action::PlayTrainer {
                        uid: uid.clone(),
                        target: None,
                    });
                }
                _ => {}
            }
            if self
                .rules
                .zone_trainers
                .get(uid)
                .is_some_and(|rule| !rule.optional_switch && self.can_start_zone(rule))
            {
                actions.push(Action::PlayTrainer {
                    uid: uid.clone(),
                    target: None,
                });
            }
            if self.can_play_stadium(uid) {
                actions.push(Action::PlayStadium { uid: uid.clone() });
            }
            if self.rules.rare_candy_items.contains(uid) {
                for evolution in unique_hand(own) {
                    for target in player_slots(own) {
                        if self.can_rare_candy(uid, evolution, target) {
                            actions.push(Action::RareCandy {
                                item: uid.clone(),
                                evolution: evolution.clone(),
                                target,
                            });
                        }
                    }
                }
            }
            for target in player_slots(own) {
                if self.can_attach_tool(uid, target) {
                    actions.push(Action::AttachTool {
                        uid: uid.clone(),
                        target,
                    });
                }
                if self.can_evolve(uid, target) {
                    actions.push(Action::Evolve {
                        uid: uid.clone(),
                        target,
                    });
                }
            }
        }
        if !self.retreated && !own.bench.is_empty() {
            let active = own.active.as_ref().ok_or("active slot is empty")?;
            let cost = self.effective_retreat(active, self.acting);
            let payments = if !self.can_retreat_with_status(active) {
                Vec::new()
            } else {
                retreat_payments(active, cost, self, self.acting)?
            };
            for energy in payments {
                for bench in 0..own.bench.len() {
                    actions.push(Action::Retreat {
                        bench,
                        energy: energy.clone(),
                    });
                }
            }
        }
        actions.push(Action::End);
        Ok(())
    }

    pub(super) fn advance_turn(
        &mut self,
        phase: Phase,
        action: Action,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let side = self.acting;
        match (phase, action) {
            (Phase::CopySupporterChoice | Phase::CopySupporterHealTarget, action) => self.advance_supporter_copy(action, events)?,
            (Phase::CopyAttackChoice, action) => self.advance_copy_attack(action, events)?,
            (Phase::LifeVesselTarget, action) => self.advance_life_vessel(action, events)?,
            (Phase::ToolLimitCleanup, action) => self.advance_tool_limit(action, events)?,
            (Phase::JirachiPrize, action) => self.advance_jirachi(action, events)?,
            (Phase::VictoryChoice | Phase::VictoryResult, action) => self.advance_victory(action, events)?,
            (Phase::Main, Action::UseStadium) => self.start_stadium_zone(events)?,
            (Phase::MotionTargets | Phase::MotionReplacement, action) => self.advance_motion(action, events)?,
            (Phase::WarpEnergyChoice, Action::ChooseWarpBench { bench }) if bench < self.players[side].bench.len() => {
                let pokemon = self.players[side].switch_active(bench, self.turn)?;
                if self.pending_harmony == Some(Slot::Active) {
                    self.pending_harmony = Some(Slot::Bench { index: self.players[side].bench.len() - 1 });
                }
                events.push(Event::Switched { side, pokemon });
                self.phase = Phase::Main;
            }
            (Phase::ArrangeSide | Phase::ArrangePeek | Phase::ArrangeMode | Phase::ArrangeOrder | Phase::ArrangeTop, action) => self.advance_arrange(action, events)?,
            (Phase::TransferSelect | Phase::TransferTarget, action) => self.advance_transfer(action, events)?,
            (Phase::CounterMoveSource | Phase::CounterMoveTarget, action) => self.advance_counter_move(action, events)?,
            (Phase::NanuTarget | Phase::NanuReplacement, action) => self.advance_nanu(action, events)?,
            (Phase::DualEnergyOwn | Phase::DualEnergyOpponent, action) => self.advance_dual_energy(action, events)?,
            (Phase::OptionalStadium, action) => self.advance_optional_stadium(action, events)?,
            (Phase::PrizePeekChoice | Phase::PrizePeekConfirm, action) => self.advance_prize_peek(action, events)?,
            (Phase::AttackPrize, action) => self.advance_attack_prize(action, events)?,
            (Phase::GladionPrize, action) => self.advance_gladion(action, events)?,
            (Phase::CyrusBench, action) => self.advance_cyrus(action, events)?,
            (Phase::DefenderAttackLock, action) => self.advance_defender_attack_lock(action, events)?,
            (Phase::AttackDrawToHand, action) => self.advance_attack_draw(action, events)?,
            (Phase::ShadySource | Phase::ShadyTarget, action) => self.advance_shady(action, events)?,
            (Phase::RevivalEnergy, action) => self.advance_revival(action, events)?,
            (Phase::TrumbeakTop, action) => self.advance_trumbeak(action, events)?,
            (Phase::AttackTarget, action) => self.advance_attack_target(action, events)?,
            (Phase::AttackHand | Phase::AttackHandReveal | Phase::AttackHandShuffle, action) => self.advance_attack_hand(action, events)?,
            (Phase::AttackCost | Phase::AttackCostTarget, action) => self.advance_attack_cost(action, events)?,
            (Phase::DamageTargets, action) => self.advance_damage_targets(action, events)?,
            (Phase::CounterPlacement, action) => self.advance_counters(action, events)?,
            (Phase::AttackSwitch, action) => self.resolve_attack_switch(action, events)?,
            (Phase::AbilityMillPeek | Phase::AbilityMillEnergy | Phase::AbilityMillTarget, action) => self.advance_mill_ability(action, events)?,
            (Phase::LegacyTarget, action) => {
                if action != Action::CancelTrainer && !self.legacy_target.as_ref().is_some_and(|choices| choices.contains(&action)) {
                    return Err("invalid pending legacy target".into());
                }
                self.legacy_target = None;
                self.phase = Phase::Main;
                if action != Action::CancelTrainer {
                    events.extend(self.advance(side, action)?);
                }
            }
            (Phase::BrushEnergy | Phase::BrushReplacement, action) => self.advance_brush(action, events)?,
            (Phase::KnockoutEnergy | Phase::KnockoutEnergyTarget, action) => self.advance_knockout_energy(action, events)?,
            (Phase::HealingTarget | Phase::HealingCondition, action) => self.advance_healing(action, events)?,
            (Phase::SpellCounters, Action::PlaceSpellCounter { target }) => self.place_spell_counter(target, events)?,
            (Phase::RecoverDiscard, Action::SelectDiscard { indices }) => {
                self.finish_recovery(indices, events)?
            }
            (Phase::RecoverDiscard, Action::CancelRecovery) => {
                self.pending_trainer = None;
                self.phase = Phase::Main;
            }
            (Phase::SearchDeck, Action::SearchBasic { index }) => {
                self.finish_search(index, events)?
            }
            (Phase::ChooseFirst, Action::ChooseFirst { wants_first }) => {
                let first = if wants_first { side } else { 1 - side };
                self.resolve_seeded_opening(first, events)?;
            }
            (Phase::Mulligan { available }, Action::MulliganDraw { count })
                if count <= available =>
            {
                if count > 0 {
                    self.draw(side, count, events);
                }
                self.acting = 0;
                self.phase = Phase::Setup;
            }
            (Phase::Setup, Action::Lead { uid }) if self.players[side].active.is_none() => {
                self.place_basic(uid, Slot::Active, events)?;
            }
            (Phase::Setup | Phase::Main, Action::Bench { uid })
                if self.players[side].active.is_some()
                    && self.players[side].bench.len() < self.bench_limit(side) =>
            {
                let target = Slot::Bench {
                    index: self.players[side].bench.len(),
                };
                self.place_basic(uid, target, events)?;
                if phase == Phase::Main {
                    self.queue_zone_trigger(target, AbilityTrigger::Bench);
                }
            }
            (Phase::Setup, Action::Ready) if self.players[side].active.is_some() => {
                if side == 0 {
                    self.acting = 1;
                } else {
                    for player in &mut self.players {
                        player.prizes = player.deck.drain(..PRIZE_COUNT).map(Some).collect();
                        player.reset_prize_identity();
                    }
                    let side = self.first_side;
                    self.begin_turn(side);
                    self.draw(side, 1, events);
                }
            }
            (Phase::Main, Action::AttachTool { uid, target }) => {
                let charm = self.rules.card_names.get(&uid).is_some_and(|name| name.contains("妖精坠饰"));
                self.attach_tool(uid, target, events)?;
                if charm { self.queue_zone_trigger(target, AbilityTrigger::Charm); }
            }
            (Phase::Main, Action::UseDiscardAbility { index }) => self.start_revival(index, events)?,
            (Phase::Main, Action::UseHandAbility { index }) => self.start_hand_ability_card(index, events)?,
            (Phase::Main, Action::PlayStadium { uid }) => self.play_stadium(uid, events)?,
            (Phase::Main, Action::Evolve { uid, target }) if self.can_evolve(&uid, target) => {
                if self.evolve_from_hand(uid, target, events)? {
                    self.return_to_main = true;
                    self.check_knockouts(events);
                } else {
                    self.queue_zone_trigger(target, AbilityTrigger::Evolve);
                }
            }
            (
                Phase::Main,
                Action::RareCandy {
                    item,
                    evolution,
                    target,
                },
            ) if self.can_rare_candy(&item, &evolution, target) => {
                let trainer = self.players[side].take_hand(&item)?;
                let knocked_out = self.evolve_from_hand(evolution, target, events)?;
                self.players[side].discard_card(trainer);
                events.push(Event::TrainerPlayed { side, uid: item });
                if knocked_out {
                    self.return_to_main = true;
                    self.check_knockouts(events);
                } else {
                    self.queue_zone_trigger(target, AbilityTrigger::Evolve);
                }
            }
            (Phase::Main, Action::DrawSupporter { uid }) if self.can_play_supporter(&uid) => {
                let player = &mut self.players[side];
                let card = player.take_hand(&uid)?;
                player.discard_card(card);
                self.supporter_used = true;
                let count = self.rules.draw_supporters[&uid];
                events.push(Event::Supporter { side, uid });
                self.draw(side, count, events);
            }
            (Phase::AttackPayment, Action::PayAttackEnergy { indices }) => {
                self.resolve_attack_payment(indices, events)?
            }
            (Phase::AttackPayment, Action::CancelAttack) => {
                if !self.legal_actions()?.contains(&Action::CancelAttack) { return Err("attack payment cannot be cancelled after a committed check".into()); }
                self.attack_payment = None;
                self.phase = Phase::Main;
            }
            (Phase::AttackHealBench, Action::HealAttackBench { indices }) => {
                self.resolve_attack_heal(indices, events)?;
            }
            (Phase::AttackHealBench, Action::CancelAttack) => {
                if !self.legal_actions()?.contains(&Action::CancelAttack) { return Err("attack healing cannot be cancelled after a committed check".into()); }
                self.attack_heal = None;
                self.phase = Phase::Main;
            }
            (Phase::TrainerPeek, Action::ConfirmTrainerPeek) => {
                if !self
                    .pending_trainer
                    .as_ref()
                    .and_then(|uid| self.rules.trainers.get(uid))
                    .is_some_and(|trainer| matches!(trainer, Trainer::IngoEmmet))
                {
                    return Err("trainer peek is absent".into());
                }
                self.phase = Phase::TrainerMode;
            }
            (Phase::TrainerMode, Action::ChooseTrainerMode { mode }) => {
                let uid = self
                    .pending_trainer
                    .as_ref()
                    .ok_or("trainer choice is absent")?
                    .clone();
                match self.rules.trainers.get(&uid) {
                    Some(Trainer::IngoEmmet) if mode <= 1 => {
                        let player = &mut self.players[side];
                        let card = player.take_hand(&uid)?;
                        let hand = std::mem::take(&mut player.hand);
                player.discard_cards(hand);
                        let count = player.deck.len().min(5);
                        if mode == 0 {
                            lifecycle::draw_cards(player, side, count, events);
                        } else {
                            for _ in 0..count {
                                player
                                    .hand
                                    .push(player.deck.pop_back().expect("card counted"));
                            }
                            if count > 0 {
                                events.push(Event::Draw { side, count });
                            }
                        }
                        player.discard_card(card);
                        self.supporter_used = true;
                        self.pending_trainer = None;
                        self.phase = Phase::Main;
                        events.push(Event::TrainerPlayed { side, uid });
                    }
                    Some(Trainer::EnergyRecycle) => {
                        self.start_recovery_mode(uid, mode, zone::CardKind::BasicEnergy)?;
                        self.pending_trainer = None;
                    }
                    Some(Trainer::RescueStretcher) => {
                        self.start_recovery_mode(uid, mode, zone::CardKind::Pokemon)?;
                        self.pending_trainer = None;
                    }
                    Some(Trainer::TateLiza) if mode == 0 => {
                        let player = &mut self.players[side];
                        let card = player.take_hand(&uid)?;
                        player.deck.extend(player.hand.drain(..));
                        self.random.shuffle(&mut player.deck);
                        self.draw(side, 5, events);
                        self.players[side].discard_card(card);
                        self.supporter_used = true;
                        self.pending_trainer = None;
                        self.phase = Phase::Main;
                        events.push(Event::TrainerPlayed { side, uid });
                    }
                    Some(Trainer::TateLiza)
                        if mode == 1 && !self.players[side].bench.is_empty() =>
                    {
                        self.phase = Phase::TrainerSwitch;
                    }
                    _ => return Err("trainer mode is unavailable".into()),
                }
            }
            (Phase::TrainerMode, Action::CancelTrainer)
                if self
                    .pending_trainer
                    .as_ref()
                    .and_then(|uid| self.rules.trainers.get(uid))
                    .is_some_and(|trainer| matches!(trainer, Trainer::RescueStretcher)) =>
            {
                self.pending_trainer = None;
                self.phase = Phase::Main;
            }
            (Phase::TrainerSwitch, Action::ChooseTrainerBench { bench }) => {
                let uid = self
                    .pending_trainer
                    .as_ref()
                    .ok_or("trainer switch is absent")?
                    .clone();
                if !matches!(self.rules.trainers.get(&uid), Some(Trainer::TateLiza))
                    || bench >= self.players[side].bench.len()
                {
                    return Err("trainer switch target is unavailable".into());
                }
                let player = &mut self.players[side];
                let card = player.take_hand(&uid)?;
                let pokemon = player.switch_active(bench, self.turn)?;
                player.discard_card(card);
                self.supporter_used = true;
                self.pending_trainer = None;
                self.phase = Phase::Main;
                events.push(Event::TrainerPlayed { side, uid });
                events.push(Event::Switched { side, pokemon });
            }
            (Phase::TrainerTv, Action::ChooseTvDiscard { source, index }) => {
                self.finish_tv(source, index, events)?;
            }
            (Phase::TrainerOpponentHand, Action::ChooseOpponentHand { index }) => {
                self.finish_mars((index != usize::MAX).then_some(index), events)?;
            }
            (Phase::TrainerFieldSwitch, action) => self.advance_field_switch(action, events)?,
            (Phase::BenchLimitCleanup, action) => self.advance_bench_limit(action, events)?,
            (Phase::HarmonyChoice, action) => self.advance_harmony(action, events)?,
            (Phase::MagicCounterRemove | Phase::MagicCounterPlace, action) => self.advance_magic_counters(action, events)?,
            (Phase::EnergyBombSelect | Phase::EnergyBombTarget, action) => self.advance_energy_bomb(action, events)?,
            (Phase::CullingBench, action) => self.advance_culling(action, events)?,
            (Phase::TrainerAttachments | Phase::TrainerAttachmentCost, action) => {
                self.advance_attachments(action, events)?
            }
            (Phase::PairMode | Phase::PairPartner | Phase::PairTarget | Phase::PairCondition, action) => {
                self.advance_pair(action, events)?
            }
            (Phase::BeastPrize, Action::ChooseBeastPrize { slot }) => {
                self.finish_beast_ball(slot, events)?
            }
            (Phase::EnergyEvolutionChoice, Action::ChooseEnergyEvolution { use_ability }) => {
                self.choose_energy_evolution(use_ability)?
            }
            (Phase::BenchAbilityChoice, Action::ChooseBenchAbility { use_ability }) => {
                self.choose_bench_ability(use_ability, events)?
            }
            (
                Phase::ZoneCost
                | Phase::ZoneSelect
                | Phase::ZoneTarget
                | Phase::ZoneOrder
                | Phase::ZoneSwitch,
                action,
            ) => self.advance_zone(action, events)?,
            (Phase::Main, Action::PlayTrainer { uid, target })
                if self.rules.zone_trainers.contains_key(&uid) =>
            {
                self.start_zone(uid, target, events)?;
            }
            (Phase::Main, Action::PlayTrainer { uid, target }) => {
                self.play_trainer(uid, target, events)?;
            }
            (
                Phase::Main,
                Action::MoveEnergy {
                    item,
                    source,
                    index,
                    target,
                },
            ) => {
                self.move_energy(item, source, index, target, events)?;
            }
            (Phase::Main, Action::ActivateAbility { source, index }) => {
                self.start_ability(source, index, events)?;
            }
            (Phase::Main, Action::Retreat { bench, energy }) => {
                self.retreat(bench, energy, events)?;
            }
            (Phase::Main, Action::End) => self.complete_turn(events),
            _ => return Err(format!("action is unavailable during {phase:?}")),
        }
        Ok(())
    }

    fn resolve_seeded_opening(
        &mut self,
        first: usize,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let mut random = self.random.clone();
        let mut players = self.players.clone();
        for player in &mut players {
            deal_hand(player);
        }
        let mut bonuses = [0; 2];
        for _ in 0..MAX_MULLIGANS {
            let redraw = players
                .each_ref()
                .map(|player| !player.hand.iter().any(|uid| self.rules.is_basic(uid)));
            if redraw == [false; 2] {
                self.players = players;
                self.random = random;
                self.first_side = first;
                if let Some(beneficiary) = bonuses.iter().position(|&count| count > 0) {
                    self.acting = beneficiary;
                    self.phase = Phase::Mulligan {
                        available: bonuses[beneficiary],
                    };
                } else {
                    self.acting = 0;
                    self.phase = Phase::Setup;
                }
                events.extend((0..2).map(|side| Event::Draw {
                    side,
                    count: OPENING_HAND,
                }));
                return Ok(());
            }
            for (side, player) in players.iter_mut().enumerate() {
                if redraw[side] {
                    player.deck.extend(player.hand.drain(..));
                    random.shuffle(&mut player.deck);
                    deal_hand(player);
                    if !redraw[1 - side] {
                        bonuses[1 - side] += 1;
                    }
                }
            }
        }
        Err("opening did not produce a Basic Pokémon within the mulligan limit".into())
    }

    pub(super) fn place_basic(
        &mut self,
        uid: String,
        target: Slot,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        if !self.rules.is_basic(&uid) && !(self.phase == Phase::Setup && self.can_setup_card(&uid, self.acting)) {
            return Err("only a Basic Pokémon can be placed".into());
        }
        let player = &mut self.players[self.acting];
        let card = player.take_hand(&uid)?;
        let pokemon = Pokemon {
            uid: card,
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
        };
        match target {
            Slot::Active => player.active = Some(pokemon),
            Slot::Bench { .. } => player.bench.push(pokemon),
        }
        events.push(Event::Placed {
            side: self.acting,
            pokemon: uid,
            target,
        });
        Ok(())
    }

    fn can_setup_card(&self, uid: &str, side: usize) -> bool {
        self.rules.is_basic(uid) || side != self.first_side
            && self.rules.pokemon.get(uid).is_some_and(|rule| matches!(rule.passive, Some(passive::Passive::VoltageStart)))
    }

    pub(super) fn can_heal(&self, trainer: Trainer, target: Slot) -> bool {
        let Trainer::Heal {
            supporter,
            max_remaining,
            energy,
            ..
        } = trainer
        else {
            return false;
        };
        if supporter && !self.supporter_available() {
            return false;
        }
        self.players[self.acting]
            .slot(target)
            .is_some_and(|pokemon| {
                pokemon.damage > 0 && pokemon.can_heal(self.turn)
                    && max_remaining.is_none_or(|max| {
                        self.rules.hp(pokemon).saturating_sub(pokemon.damage) <= max
                    })
                    && energy.is_none_or(|required| {
                        pokemon.energy.iter().any(|uid| {
                            self.supplies_type(pokemon, self.acting, uid, required)
                        })
                    })
            })
    }

    pub(super) fn supporter_available(&self) -> bool {
        self.players[self.acting].virtual_trainer.is_some() || self.turn > 1 && !self.supporter_used
    }

    fn can_play_supporter(&self, uid: &str) -> bool {
        self.supporter_available() && self.rules.draw_supporters.contains_key(uid)
    }

    fn can_play_tv(&self) -> bool {
        let player = &self.players[self.acting];
        !player.deck.is_empty() || player.hand.len() > usize::from(player.virtual_trainer.is_none())
    }

    fn can_play_lana(&self) -> bool {
        self.side_field(self.acting).any(|pokemon| {
            pokemon.damage > 0 && pokemon.can_heal(self.turn)
                && pokemon.energy.iter().any(|uid| {
                    self.supplies_type(pokemon, self.acting, uid, Element::W)
                })
        })
    }

    fn can_recover_pokemon(&self) -> bool {
        self.players[self.acting]
            .discard
            .iter()
            .any(|uid| self.rules.is_pokemon(uid))
    }

    fn can_play_mars(&self) -> bool {
        !self.players[self.acting].deck.is_empty() || !self.players[1 - self.acting].hand.is_empty()
    }

    fn finish_mars(&mut self, index: Option<usize>, events: &mut Vec<Event>) -> Result<(), String> {
        let uid = self
            .pending_trainer
            .as_ref()
            .ok_or("Mars is not pending")?
            .clone();
        let side = self.acting;
        if !matches!(self.rules.trainers.get(&uid), Some(Trainer::Mars))
            || index.is_some_and(|index| index >= self.players[1 - side].hand.len())
            || index.is_none() && !self.players[1 - side].hand.is_empty() && self.players[side].virtual_trainer.is_none()
        {
            return Err("Mars choice is unavailable".into());
        }
        let trainer = self.players[side].take_hand(&uid)?;
        self.draw(side, 2, events);
        if let Some(index) = index {
            let opponent = &mut self.players[1 - side];
            let discarded = opponent.remove_hand(index);
            opponent.discard_card(discarded);
        }
        self.players[side].discard_card(trainer);
        self.supporter_used = true;
        self.pending_trainer = None;
        self.phase = Phase::Main;
        events.push(Event::TrainerPlayed { side, uid });
        Ok(())
    }

    fn tv_view(&self) -> Result<Option<TvView>, String> {
        if self.phase != Phase::TrainerTv {
            return Ok(None);
        }
        let uid = self
            .pending_trainer
            .as_ref()
            .ok_or("TV reporter is not pending")?;
        let player = &self.players[self.acting];
        let trainer_index = if player.virtual_trainer.as_deref() == Some(uid) { usize::MAX }
            else { player.hand_index(uid).ok_or("TV reporter is absent")? };
        Ok(Some(TvView {
            hand: player.hand.clone(),
            top: player.deck.iter().take(3).cloned().collect(),
            trainer_index,
        }))
    }

    pub(super) fn tv_actions(&self, actions: &mut Vec<Action>) -> Result<(), String> {
        let view = self.tv_view()?.ok_or("TV reporter is not pending")?;
        actions.extend(
            (0..view.hand.len())
                .filter(|&index| index != view.trainer_index)
                .map(|index| Action::ChooseTvDiscard {
                    source: TvSource::Hand,
                    index,
                }),
        );
        actions.extend((0..view.top.len()).map(|index| Action::ChooseTvDiscard {
            source: TvSource::DeckTop,
            index,
        }));
        Ok(())
    }

    fn finish_tv(
        &mut self,
        source: TvSource,
        index: usize,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let mut legal = Vec::new();
        self.tv_actions(&mut legal)?;
        if !legal.contains(&Action::ChooseTvDiscard { source, index }) {
            return Err("TV reporter discard is unavailable".into());
        }
        let uid = self
            .pending_trainer
            .as_ref()
            .ok_or("TV reporter is not pending")?
            .clone();
        let player = &mut self.players[self.acting];
        let virtual_trainer = player.virtual_trainer.as_deref() == Some(&uid);
        let trainer_index = if virtual_trainer { usize::MAX }
            else { player.hand_index(&uid).ok_or("TV reporter is absent")? };
        let old_hand_size = player.hand.len();
        let trainer = player.take_hand(&uid)?;
        draw_cards(player, self.acting, 3, events);
        let selected = match source {
            TvSource::Hand => index - usize::from(index > trainer_index),
            TvSource::DeckTop => old_hand_size - usize::from(!virtual_trainer) + index,
        };
        let discarded = player.remove_hand(selected);
        player.discard_card(discarded);
        player.discard_card(trainer);
        self.supporter_used = true;
        self.pending_trainer = None;
        self.phase = Phase::Main;
        events.push(Event::TrainerPlayed {
            side: self.acting,
            uid,
        });
        Ok(())
    }

    fn can_conditional_draw(&self, rule: ConditionalDraw) -> bool {
        let player = &self.players[self.acting];
        !player.deck.is_empty()
            && (!matches!(rule, ConditionalDraw::Blaine) || player.hand.len() == usize::from(player.virtual_trainer.is_none()))
    }

    fn can_play_bonnie(&self) -> bool {
        self.stadium.as_ref().is_some_and(|card| self.players[self.acting].virtual_trainer.is_some() || !self.rules.prism_stars.contains(&card.uid))
    }

    fn can_play_lusamine(&self) -> bool {
        self.players[1 - self.acting].prizes.iter().flatten().count() == 3
    }

    pub(super) fn search_choices(&self) -> Vec<SearchChoice> {
        if self.phase != Phase::SearchDeck {
            return Vec::new();
        }
        self.players[self.acting]
            .deck
            .iter()
            .enumerate()
            .filter(|(_, uid)| self.rules.is_basic(uid))
            .map(|(index, uid)| SearchChoice {
                index,
                uid: uid.clone(),
            })
            .collect()
    }

    fn finish_search(
        &mut self,
        index: Option<usize>,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let side = self.acting;
        let uid = self
            .pending_trainer
            .as_ref()
            .ok_or("no deck search is pending")?;
        let player = &mut self.players[side];
        if let Some(index) = index
            && !player
                .deck
                .get(index)
                .is_some_and(|uid| self.rules.is_basic(uid))
        {
            return Err("deck search target must be a Basic Pokémon".into());
        }
        let card = player.take_hand(uid)?;
        if let Some(index) = index {
            let pokemon = player
                .deck
                .remove(index)
                .expect("confirmed deck index was validated");
            let target = Slot::Bench {
                index: player.bench.len(),
            };
            player.bench.push(Pokemon {
                uid: pokemon.clone(),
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
            events.push(Event::Placed {
                side,
                pokemon,
                target,
            });
        }
        self.random.shuffle(&mut player.deck);
        events.push(Event::TrainerPlayed {
            side,
            uid: card.clone(),
        });
        player.discard_card(card);
        self.phase = Phase::Main;
        self.pending_trainer = None;
        Ok(())
    }

    pub(super) fn play_trainer(
        &mut self,
        uid: String,
        target: Option<Slot>,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let side = self.acting;
        let trainer = *self.rules.trainers.get(&uid).ok_or("unsupported trainer")?;
        if matches!(trainer, Trainer::MoveCounters) { return self.start_counter_move(uid, target); }
        if matches!(trainer, Trainer::Nanu) { return self.start_nanu(uid, target); }
        if matches!(trainer, Trainer::Gladion) { return self.start_gladion(uid, target); }
        if matches!(trainer, Trainer::Cyrus) { return self.start_cyrus(uid, target); }
        if let Trainer::Transfer { rule } = trainer { return self.start_transfer_trainer(uid, target, rule); }
        if matches!(trainer, Trainer::Fossil) { return self.play_fossil(uid, target, events); }
        if let Trainer::Healing { rule, supporter } = trainer { return self.start_healing_trainer(uid, target, rule, supporter, events); }
        if let Trainer::Motion { rule, supporter } = trainer { return self.start_motion_trainer(uid, target, rule, supporter, events); }
        if let Trainer::Arrange { rule, supporter } = trainer { return self.start_arrange_trainer(uid, target, rule, supporter); }
        if let Trainer::Hand { rule, supporter } = trainer { return self.start_hand_trainer(uid, target, rule, supporter); }
        if matches!(trainer, Trainer::RainbowBrush) {
            return self.start_brush(uid, target);
        }
        if matches!(trainer, Trainer::EnergySwitch | Trainer::MultiSwitch) {
            return Err("Energy movement requires a source Energy and a different target".into());
        }
        if matches!(trainer, Trainer::IngoEmmet) {
            if target.is_some()
                || !self.players[side].has_trainer(&uid)
                || !self.supporter_available()
                || self.players[side].deck.is_empty()
            {
                return Err("Ingo & Emmet cannot be started".into());
            }
            self.pending_trainer = Some(uid);
            self.phase = Phase::TrainerPeek;
            return Ok(());
        }
        if matches!(trainer, Trainer::BeastBall) {
            if target.is_some()
                || !self.players[side].has_trainer(&uid)
                || !self.can_play_beast_ball()
            {
                return Err("Beast Ball cannot be started".into());
            }
            self.pending_trainer = Some(uid);
            self.phase = Phase::BeastPrize;
            return Ok(());
        }
        if matches!(trainer, Trainer::EnergyRecycle) {
            if target.is_some()
                || !self.players[side].has_trainer(&uid)
                || !self.can_recover(recovery::RecoveryFilter::BasicEnergy)
            {
                return Err("Energy Recycler cannot be started".into());
            }
            self.pending_trainer = Some(uid);
            self.phase = Phase::TrainerMode;
            return Ok(());
        }
        if matches!(trainer, Trainer::RescueStretcher) {
            if target.is_some()
                || !self.players[side].has_trainer(&uid)
                || !self.can_recover_pokemon()
            {
                return Err("Rescue Stretcher cannot be started".into());
            }
            self.pending_trainer = Some(uid);
            self.phase = Phase::TrainerMode;
            return Ok(());
        }
        if matches!(trainer, Trainer::TateLiza) {
            if target.is_some()
                || !self.players[side].has_trainer(&uid)
                || !self.supporter_available()
            {
                return Err("Tate & Liza cannot be started".into());
            }
            self.pending_trainer = Some(uid);
            self.phase = Phase::TrainerMode;
            return Ok(());
        }
        if matches!(trainer, Trainer::TvReporter) {
            if target.is_some()
                || !self.players[side].has_trainer(&uid)
                || !self.supporter_available()
                || !self.can_play_tv()
            {
                return Err("TV reporter cannot be started".into());
            }
            self.pending_trainer = Some(uid);
            self.phase = Phase::TrainerTv;
            return Ok(());
        }
        if matches!(trainer, Trainer::Mars) {
            if target.is_some()
                || !self.players[side].has_trainer(&uid)
                || !self.supporter_available()
                || !self.can_play_mars()
            {
                return Err("Mars cannot be started".into());
            }
            self.pending_trainer = Some(uid);
            if self.players[1 - side].hand.is_empty() {
                self.finish_mars(None, events)?;
            } else {
                self.phase = Phase::TrainerOpponentHand;
            }
            return Ok(());
        }
        if let Trainer::FieldSwitch { rule } = trainer {
            return self.start_field_switch(uid, target, rule, events);
        }
        if let Trainer::DiscardAttachments { rule } = trainer {
            return self.start_attachments(uid, target, rule, events);
        }
        if matches!(trainer, Trainer::CustomCatcher | Trainer::MixedHerb) {
            return self.start_pair(uid, target);
        }
        if let Trainer::RecoverDiscard { filter, count, .. } = trainer {
            if target.is_some()
                || count == 0
                || !self.can_recover(filter)
                || !self.players[side].has_trainer(&uid)
            {
                return Err("discard recovery cannot be started".into());
            }
            self.pending_trainer = Some(uid);
            self.phase = Phase::RecoverDiscard;
            return Ok(());
        }
        if matches!(trainer, Trainer::SearchBasicToBench) {
            let player = &self.players[side];
            if target.is_some() || player.bench.len() >= self.bench_limit(side) || !player.hand.contains(&uid)
            {
                return Err("deck search cannot be started".into());
            }
            self.pending_trainer = Some(uid);
            self.phase = Phase::SearchDeck;
            return Ok(());
        }
        match trainer {
            Trainer::Heal { .. } if target.is_some_and(|target| self.can_heal(trainer, target)) => {
            }
            Trainer::Heal { .. } => return Err("target has no damage to heal".into()),
            Trainer::Lillie if self.players[side].hand.len() > self.lillie_limit() => {
                return Err("hand already meets the supporter's draw limit".into());
            }
            Trainer::ConditionalDraw { rule } if !self.can_conditional_draw(rule) => {
                return Err("conditional draw supporter is unavailable".into());
            }
            Trainer::Lana if !self.can_play_lana() => {
                return Err("Lana requires a damaged Pokémon with Water Energy".into());
            }
            Trainer::Kahili if self.players[side].deck.is_empty() => {
                return Err("Kahili requires cards in the deck".into());
            }
            Trainer::Bonnie if !self.can_play_bonnie() => {
                return Err("Bonnie requires a Stadium affected by Supporters".into());
            }
            Trainer::Lusamine if !self.can_play_lusamine() => {
                return Err("Lusamine requires the opponent to have three prizes".into());
            }
            Trainer::RotomDex
                if target.is_none() && self.players[side].prizes.iter().any(Option::is_some) => {}
            Trainer::RotomDex => return Err("Rotom Dex requires remaining prizes".into()),
            _ if target.is_none() && self.supporter_available() => {}
            _ => return Err("supporter is unavailable or has an unexpected target".into()),
        }
        let card = self.players[side].take_hand(&uid)?;
        events.push(Event::TrainerPlayed { side, uid: uid.clone() });
        let mut return_card_to_hand = false;
        match trainer {
            Trainer::MoveCounters | Trainer::Transfer { .. } | Trainer::Fossil | Trainer::Healing { .. } => unreachable!("healing trainers are dispatched before generic resolution"),
            Trainer::Nanu => unreachable!("Nanu resolves through its selection"),
            Trainer::Gladion => unreachable!("Gladion resolves through its prize selection"),
            Trainer::Cyrus => unreachable!("Cyrus resolves through the opponent's selection"),
            Trainer::SearchBasicToBench
            | Trainer::RainbowBrush
            | Trainer::RecoverDiscard { .. }
            | Trainer::EnergyRecycle
            | Trainer::RescueStretcher
            | Trainer::TateLiza
            | Trainer::TvReporter
            | Trainer::Mars
            | Trainer::FieldSwitch { .. }
            | Trainer::DiscardAttachments { .. }
            | Trainer::CustomCatcher
            | Trainer::MixedHerb
            | Trainer::Motion { .. }
            | Trainer::Arrange { .. }
            | Trainer::Hand { .. }
            | Trainer::BeastBall
            | Trainer::IngoEmmet
            | Trainer::EnergySwitch
            | Trainer::MultiSwitch => {
                unreachable!("card selection resolves separately")
            }
            Trainer::Lillie => {
                let count = self
                    .lillie_limit()
                    .saturating_sub(self.players[side].hand.len());
                self.draw(side, count, events);
                self.supporter_used = true;
            }
            Trainer::Heal {
                amount,
                coin_heal,
                discard_energy,
                supporter,
                ..
            } => {
                let amount = coin_heal.map_or(amount, |(count, per_heads)| {
                    ((0..count).filter(|_| conditions::flip(&mut self.random, side, events)).count().min(u16::MAX as usize) as u16).saturating_mul(per_heads)
                });
                let player = &mut self.players[side];
                let target = target.expect("healing target was validated");
                let pokemon = player.slot_mut(target)?;
                let actual = pokemon.heal(amount, self.turn);
                let discarded = if discard_energy {
                    std::mem::take(&mut pokemon.energy)
                } else {
                    Vec::new()
                };
                player.discard_cards(discarded);
                events.push(Event::Healed {
                    side,
                    target,
                    amount: actual,
                });
                if supporter {
                    self.supporter_used = true;
                }
            }
            Trainer::ShuffleDraw {
                count,
                by_prizes,
                both,
            } => {
                for recipient in [side, 1 - side].into_iter().take(if both { 2 } else { 1 }) {
                    let player = &mut self.players[recipient];
                    let draw = if by_prizes {
                        player.prizes.iter().flatten().count()
                    } else {
                        count.unwrap_or(player.hand.len())
                    };
                    player.deck.extend(player.hand.drain(..));
                    self.random.shuffle(&mut player.deck);
                    self.draw(recipient, draw, events);
                }
                self.supporter_used = true;
            }
            Trainer::DiscardDraw { count } => {
                let player = &mut self.players[side];
                let hand = std::mem::take(&mut player.hand);
                player.discard_cards(hand);
                self.draw(side, count, events);
                self.supporter_used = true;
            }
            Trainer::Ilima => {
                for recipient in [side, 1 - side] {
                    let player = &mut self.players[recipient];
                    player.deck.extend(player.hand.drain(..));
                    self.random.shuffle(&mut player.deck);
                    let count = if conditions::flip(&mut self.random, recipient, events) { 6 } else { 3 };
                    self.draw(recipient, count, events);
                }
                self.supporter_used = true;
            }
            Trainer::Hala => {
                let count = if self.gx_used[side] { 7 } else { 4 };
                let player = &mut self.players[side];
                player.deck.extend(player.hand.drain(..));
                self.random.shuffle(&mut player.deck);
                self.draw(side, count, events);
                self.supporter_used = true;
            }
            Trainer::Kukui => {
                self.draw(side, 2, events);
                self.supporter_attack_bonus = 20;
                self.supporter_used = true;
            }
            Trainer::Breeder => {
                self.draw(side, 2, events);
                if let Some(active) = self.players[side].active.as_mut() {
                    let amount = active.heal(20, self.turn);
                    if amount > 0 {
                        events.push(Event::Healed {
                            side,
                            target: Slot::Active,
                            amount,
                        });
                    }
                }
                self.supporter_used = true;
            }
            Trainer::Lana => {
                let targets: Vec<_> = player_slots(&self.players[side])
                    .filter(|&target| {
                        let pokemon = self.players[side].slot(target).expect("field slot exists");
                        pokemon.energy.iter().any(|uid| {
                            self.supplies_type(pokemon, side, uid, Element::W)
                        })
                    })
                    .collect();
                for target in targets {
                    let pokemon = self.players[side].slot_mut(target)?;
                    let amount = pokemon.heal(50, self.turn);
                    if amount > 0 {
                        events.push(Event::Healed {
                            side,
                            target,
                            amount,
                        });
                    }
                }
                self.supporter_used = true;
            }
            Trainer::Kahili => {
                self.draw(side, 2, events);
                return_card_to_hand = conditions::flip(&mut self.random, side, events);
                self.supporter_used = true;
            }
            Trainer::Bonnie => {
                let stadium = self.stadium.take().expect("Bonnie requires a stadium");
                self.players[stadium.owner].discard_card(stadium.uid);
                self.bonnie_active = true;
                self.supporter_used = true;
            }
            Trainer::Lusamine => {
                self.lusamine_protection[side] = Some(self.turn + 1);
                self.supporter_used = true;
            }
            Trainer::RotomDex => {
                let player = &mut self.players[side];
                let count = player.prize_order.len();
                player
                    .deck
                    .extend(player.prize_order.drain(..).map(|(_, uid)| uid));
                self.random.shuffle(&mut player.deck);
                player.prizes = player.deck.drain(..count).map(Some).collect();
                player.reset_prize_identity();
                player.prize_face_up.fill(player.reveal_future_prizes);
            }
            Trainer::ConditionalDraw { rule } => {
                let count = match rule {
                    ConditionalDraw::Blaine => {
                        self.side_field(side)
                            .filter(|slot| self.rules.element(slot) == Element::R)
                            .count()
                            * 2
                    }
                    ConditionalDraw::Oak => {
                        let own = self.players[side].active.as_ref().expect("active Pokémon");
                        let opponent = self.players[1 - side].active.as_ref();
                        if opponent.is_some_and(|other| {
                            self.rules.element(own) == self.rules.element(other)
                        }) {
                            4
                        } else {
                            2
                        }
                    }
                    ConditionalDraw::Whitney => {
                        1 + 2 * self.players[side]
                            .discard
                            .iter()
                            .filter(|other| self.rules.same_name(&uid, other))
                            .count()
                    }
                    ConditionalDraw::Copycat => {
                        let count = self.players[1 - side].hand.len();
                        let player = &mut self.players[side];
                        player.deck.extend(player.hand.drain(..));
                        self.random.shuffle(&mut player.deck);
                        count
                    }
                    ConditionalDraw::LookersBottom => {
                        let player = &mut self.players[side];
                        let count = player.deck.len().min(3);
                        for _ in 0..count {
                            player
                                .hand
                                .push(player.deck.pop_back().expect("card counted"));
                        }
                        if count > 0 {
                            events.push(Event::Draw { side, count });
                        }
                        0
                    }
                };
                self.draw(side, count, events);
                self.supporter_used = true;
            }
        }
        if return_card_to_hand && !card.starts_with(supporter_copy::VIRTUAL_CARD_PREFIX) {
            self.players[side].hand.push(card);
        } else {
            self.players[side].discard_card(card);
        }
        if matches!(trainer, Trainer::Bonnie) && self.refresh_tool_suppression() {
            self.return_to_main = true;
            self.check_knockouts(events);
        }
        Ok(())
    }

    fn move_energy(
        &mut self,
        item: String,
        source: Slot,
        index: usize,
        target: Slot,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let side = self.acting;
        let player = &self.players[side];
        let energy = player
            .slot(source)
            .and_then(|pokemon| pokemon.energy.get(index));
        let valid_rule = match self.rules.trainers.get(&item) {
            Some(Trainer::EnergySwitch) => {
                energy.is_some_and(|uid| self.rules.basic_energy.contains_key(uid))
            }
            Some(Trainer::MultiSwitch) => {
                matches!(source, Slot::Bench { .. }) && target == Slot::Active && energy.is_some()
            }
            _ => false,
        };
        if !valid_rule
            || !player.hand.contains(&item)
            || source == target
            || player.slot(target).is_none()
        {
            return Err("Energy movement requires a legal Energy and a different Pokémon".into());
        }
        let player = &mut self.players[side];
        let card = player.take_hand(&item)?;
        let uid = player.slot_mut(source)?.energy.remove(index);
        player.slot_mut(target)?.energy.push(uid.clone());
        player.discard_card(card);
        events.push(Event::EnergyMoved {
            side,
            uid,
            source,
            target,
        });
        events.push(Event::TrainerPlayed { side, uid: item });
        Ok(())
    }

    fn lillie_limit(&self) -> usize {
        if self.turn <= 2 { 8 } else { 6 }
    }

    fn can_evolve(&self, uid: &str, target: Slot) -> bool {
        let Ok(rule) = self.rules.pokemon(uid) else {
            return false;
        };
        let own = &self.players[self.acting];
        let pokemon = match target {
            Slot::Active => own.active.as_ref(),
            Slot::Bench { index } => own.bench.get(index),
        };
        pokemon.is_some_and(|pokemon| {
            let early = self.turn == 2
                && matches!(
                    self.rules.passive(pokemon),
                    Some(passive::Passive::FirstTurnEvolution)
                );
            (early || self.turn > 2 && pokemon.played_turn < self.turn)
                && pokemon.evolved_turn < self.turn
                && rule.evolves_from.contains(&pokemon.uid)
        })
    }

    fn can_rare_candy(&self, item: &str, evolution: &str, target: Slot) -> bool {
        let player = &self.players[self.acting];
        if self.turn <= 2
            || !self.rules.rare_candy_items.iter().any(|uid| uid == item)
            || !player.hand.iter().any(|uid| uid == item)
            || !player.hand.iter().any(|uid| uid == evolution)
        {
            return false;
        }
        let Some(slot) = player.slot(target) else {
            return false;
        };
        let Some(rule) = self.rules.pokemon.get(evolution) else {
            return false;
        };
        rule.evolution_stage == 2
            && self.rules.is_field_basic(&slot.uid)
            && slot.underneath.is_empty()
            && slot.played_turn < self.turn
            && rule.evolves_from.iter().any(|parent| {
                self.rules
                    .pokemon
                    .get(parent)
                    .is_some_and(|stage_one| stage_one.evolves_from.contains(&slot.uid))
            })
    }

    fn evolve_from_hand(
        &mut self,
        uid: String,
        target: Slot,
        events: &mut Vec<Event>,
    ) -> Result<bool, String> {
        let side = self.acting;
        let stadium = self.stadium_rule();
        let player = &mut self.players[side];
        let card = player.take_hand(&uid)?;
        let pokemon = player.slot_mut(target)?;
        pokemon
            .underneath
            .push(std::mem::replace(&mut pokemon.uid, card));
        pokemon.evolved_turn = self.turn;
        pokemon.ability_used_turn = None;
        if stadium != Some(equipment::Stadium::Sea) {
            pokemon.clear_in_play_effects();
        } else {
            pokemon.guards.clear();
            pokemon.turn_markers.clear();
            pokemon.attack_lock = None;
            pokemon.retreat_lock = None;
            pokemon.confusion_ready = None;
        }
        if stadium == Some(equipment::Stadium::PoTown) {
            pokemon.damage = pokemon.damage.saturating_add(30);
        }
        let knocked_out = pokemon.damage >= self.rules.hp(pokemon);
        events.push(Event::Evolved {
            side,
            pokemon: uid,
            target,
        });
        Ok(knocked_out)
    }

    fn retreat(
        &mut self,
        bench: usize,
        energy: Vec<usize>,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let active = self.players[self.acting]
            .active
            .as_ref()
            .ok_or("active slot is empty")?;
        let cost = self.effective_retreat(active, self.acting);
        let allow_status = self.can_retreat_with_status(active);
        let units = energy.iter().map(|&index| {
            let uid = active.energy.get(index).ok_or("invalid retreat Energy index")?;
            self.energy_supply(uid, Some(active), self.acting).map(|(_, count)| usize::from(count))
        }).sum::<Result<usize, String>>()?;
        let own = &mut self.players[self.acting];
        let active = own.active.as_mut().ok_or("active slot is empty")?;
        let selected: BTreeSet<_> = energy.iter().copied().collect();
        if self.retreated
            || !allow_status
            || bench >= own.bench.len()
            || selected.len() != energy.len()
            || selected
                .last()
                .is_some_and(|&index| index >= active.energy.len())
        {
            return Err("invalid retreat payment or destination".into());
        }
        if units < cost {
            return Err("retreat energy cost is unpaid".into());
        }
        let returned = self.rules.active_tools(active).any(|tool| matches!(tool, equipment::Tool::DashPouch));
        let cards: Vec<_> = energy
            .into_iter()
            .map(|index| active.energy[index].clone())
            .collect();
        for index in selected.into_iter().rev() {
            active.energy.remove(index);
        }
        if returned { own.hand.extend(cards); }
        else { own.discard_cards(cards); }
        let pokemon = own.switch_active(bench, self.turn)?;
        self.retreated = true;
        events.push(Event::Retreated {
            side: self.acting,
            pokemon,
        });
        Ok(())
    }

    fn draw(&mut self, side: usize, count: usize, events: &mut Vec<Event>) {
        draw_cards(&mut self.players[side], side, count, events);
    }
}

pub(super) fn draw_cards(player: &mut Player, side: usize, count: usize, events: &mut Vec<Event>) {
    let count = count.min(player.deck.len());
    player.hand.extend(player.deck.drain(..count));
    if count > 0 {
        events.push(Event::Draw { side, count });
    }
}

impl Rules {
    pub(super) fn supports(&self, card: &str) -> bool {
        self.pokemon.contains_key(card)
            || self.is_energy(card)
            || self.trainers.contains_key(card)
            || self.zone_trainers.contains_key(card)
            || self.tools.contains_key(card)
            || self.stadiums.contains_key(card)
            || self.switch_items.iter().any(|uid| uid == card)
            || self.rare_candy_items.iter().any(|uid| uid == card)
            || self.draw_supporters.contains_key(card)
    }

    pub(super) fn is_pokemon(&self, card: &str) -> bool {
        self.pokemon.get(card).is_some_and(|rule| !rule.field_item)
    }

    pub(super) fn is_basic(&self, card: &str) -> bool {
        self.is_pokemon(card) && self.is_field_basic(card)
    }

    pub(super) fn is_field_basic(&self, card: &str) -> bool {
        self.pokemon
            .get(card)
            .is_some_and(|rule| rule.evolves_from.is_empty())
    }
}

fn validate_field(player: &Player, rules: &Rules) -> Result<(), String> {
    if player.active.is_none()
        || player.bench.len() > BENCH_LIMIT
        || player.prizes.len() > PRIZE_COUNT
        || !player.prizes.iter().any(Option::is_some)
    {
        return Err("initial field or prizes are invalid".into());
    }
    for pokemon in player.active.iter().chain(&player.bench) {
        rules.pokemon(&pokemon.uid)?;
        for uid in &pokemon.energy {
            if !rules.is_energy(uid) { return Err("unknown attached Energy".into()); }
        }
        if pokemon.tool_ids().any(|uid| !rules.tools.contains_key(uid)) || pokemon.tool.is_none() && !pokemon.extra_tools.is_empty()
        {
            return Err("unknown attached tool".into());
        }
        for uid in &pokemon.underneath {
            rules.pokemon(uid)?;
        }
    }
    Ok(())
}

fn opening_deck(deck: VecDeque<String>, rules: &Rules) -> Result<Player, String> {
    if deck.len() != DECK_SIZE {
        return Err("each ordered opening deck must contain 60 cards".into());
    }
    let mut counts = BTreeMap::<&str, usize>::new();
    for uid in &deck {
        if !rules.supports(uid) {
            return Err(format!("unsupported card {uid}"));
        }
        if !rules.basic_energy.contains_key(uid) {
            let name = rules.card_names.get(uid).unwrap_or(uid);
            let copies = counts.entry(name).or_default();
            *copies += 1;
            let maximum = if rules.prism_stars.contains(uid) || rules.pokemon.get(uid).is_some_and(|rule| rule.prism_star) { 1 } else { 4 };
            if *copies > maximum { return Err(format!("more than {maximum} copies of {name}")); }
        }
    }
    if !deck.iter().any(|uid| rules.is_basic(uid)) {
        return Err("each deck must include a Basic Pokémon".into());
    }
    Ok(Player {
        prism_stars: Default::default(),
        active: None,
        bench: Vec::new(),
        hand: Vec::new(),
        preferred_hand: None,
        virtual_trainer: None,
        virtual_trainer_taken: false,
        deck,
        prizes: Vec::new(),
        prize_order: Vec::new(),
        prize_ids: Vec::new(),
        prize_face_up: Vec::new(),
        reveal_future_prizes: false,
        discard: Vec::new(),
        lost: Vec::new(),
    })
}

fn deal_hand(player: &mut Player) {
    player.hand.extend(player.deck.drain(..OPENING_HAND));
}

fn initial_hand(deck: VecDeque<String>, rules: &Rules) -> Result<Player, String> {
    let mut player = opening_deck(deck, rules)?;
    deal_hand(&mut player);
    if !player.hand.iter().any(|uid| rules.is_basic(uid)) {
        return Err("ordered opening needs a Basic in hand".into());
    }
    Ok(player)
}

fn unique_hand(player: &Player) -> impl Iterator<Item = &String> {
    let mut seen = BTreeSet::new();
    player.hand.iter().filter(move |uid| seen.insert(*uid))
}

pub(super) fn player_slots(player: &Player) -> impl Iterator<Item = Slot> {
    std::iter::once(Slot::Active).chain((0..player.bench.len()).map(|index| Slot::Bench { index }))
}

/// For basic energy, equivalent cards are interchangeable. Emit one payment per set of card UIDs.
fn retreat_payments(
    pokemon: &Pokemon,
    cost: usize,
    battle: &Battle,
    owner: usize,
) -> Result<Vec<Vec<usize>>, String> {
    fn collect(
        sorted: &[(&str, usize, usize)],
        remaining: usize,
        selected: &mut Vec<(usize, usize)>,
        cost: usize,
        result: &mut Vec<Vec<usize>>,
    ) {
        if remaining == 0 {
            let paid: usize = selected.iter().map(|&(_, units)| units).sum();
            if selected.iter().all(|&(_, units)| paid - units < cost) {
                let mut payment: Vec<_> = selected.iter().map(|&(index, _)| index).collect();
                payment.sort_unstable();
                result.push(payment);
            }
            return;
        }
        if sorted.iter().map(|entry| entry.2).sum::<usize>() < remaining {
            return;
        }
        let mut previous = None;
        for (index, &(uid, original, units)) in sorted.iter().enumerate() {
            if previous == Some(uid) {
                continue;
            }
            previous = Some(uid);
            selected.push((original, units));
            collect(
                &sorted[index + 1..],
                remaining.saturating_sub(units),
                selected,
                cost,
                result,
            );
            selected.pop();
        }
    }
    let mut sorted = pokemon.energy
        .iter()
        .enumerate()
        .map(|(index, uid)| {
            let (_, count) = battle.energy_supply(uid, Some(pokemon), owner)?;
            Ok((uid.as_str(), index, usize::from(count)))
        })
        .collect::<Result<Vec<_>, String>>()?;
    sorted.sort_unstable();
    let mut result = Vec::new();
    collect(&sorted, cost, &mut Vec::new(), cost, &mut result);
    Ok(result)
}
