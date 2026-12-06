//! Deterministic battle state, transitions and replay for the supported card rules.

mod attachments;
mod ability_mill;
mod ability_draw;
mod attack_effects;
mod attack_cost;
mod attack_hand;
mod alternate_win;
mod beast_ball;
mod conditions;
mod counters;
mod damage_targets;
mod counter_move;
mod dual_energy_discard;
mod optional_stadium;
mod prize_peek;
mod attack_prize;
mod gladion;
mod cyrus;
mod bench_limit;
mod harmony;
mod magic_counters;
mod energy_bomb;
mod culling;
mod victory_star;
mod jirachi;
mod tool_limit;
mod life_vessel;
mod granted_attack;
mod copy_attack;
mod supporter_copy;
mod attack_draw;
mod shady;
mod revival;
mod hand_ability;
pub use conditions::Condition;
pub mod damage;
pub mod energy;
mod energy_transfer;
mod deck_arrange;
mod equipment;
mod formula;
mod field_motion;
mod fossil;
mod legacy;
mod ladder;
mod healing;
mod knockout_energy;
mod nanu;
mod lifecycle;
mod paired_trainer;
mod passive;
pub mod planner;
mod random;
mod rainbow_brush;
mod spell_tag;
mod special_energy;
mod recovery;
mod session;
mod trainer_switch;
mod turn_rules;
mod zone;
pub use lifecycle::{Battle, Position};
pub use ladder::ladder_json;
pub use session::Session;

use serde::{Deserialize, Serialize};
use std::{
    collections::{BTreeMap, VecDeque},
    sync::Arc,
};

#[derive(Clone, Copy, Debug, Deserialize, Eq, Ord, PartialEq, PartialOrd)]
enum Element {
    G,
    R,
    W,
    L,
    P,
    F,
    D,
    M,
    Y,
    N,
    C,
    #[serde(skip)]
    Any,
}

#[derive(Clone, Copy, Debug, Deserialize, PartialEq, Eq)]
enum Mechanic {
    Regular,
    EX,
    GX,
}

#[derive(Debug, Deserialize)]
#[serde(deny_unknown_fields)]
struct PokemonRule {
    #[serde(default)]
    field_item: bool,
    #[serde(default)]
    prism_star: bool,
    hp: u16,
    mechanic: Mechanic,
    element: Element,
    #[serde(default)]
    weakness: Option<Element>,
    #[serde(default)]
    resistance: Option<Element>,
    attacks: Vec<Attack>,
    #[serde(default)]
    evolves_from: Vec<String>,
    #[serde(default)]
    retreat: usize,
    #[serde(default)]
    evolution_stage: u8,
    #[serde(default)]
    ultra_beast: bool,
    #[serde(default)]
    passive: Option<passive::Passive>,
    #[serde(default)]
    ability: Option<Ability>,
}

#[derive(Clone, Debug, Deserialize)]
#[serde(tag = "kind", rename_all = "snake_case", deny_unknown_fields)]
enum Ability {
    ShadowHunt,
    LifeVessel,
    PrizeBench,
    Culling,
    EnergyBomb,
    MiniorHand,
    TrumbeakHand,
    Revival,
    DevolveOnEvolution,
    Shady,
    BenchShuffle,
    BurningEnergy,
    DiscardFossil,
    Healing { trigger: AbilityTrigger, once: bool, rule: healing::Rule },
    Status { trigger: AbilityTrigger, once: bool, statuses: Vec<Condition>, both: bool },
    Attachments { trigger: AbilityTrigger, once: bool, rule: attachments::Rule },
    Arrange { trigger: AbilityTrigger, once: bool, rule: deck_arrange::Rule },
    Transfer { trigger: AbilityTrigger, once: bool, rule: energy_transfer::Rule },
    StellarWish,
    EnergyEvolution,
    BenchSupporterSearch,
    Zone {
        trigger: AbilityTrigger,
        once: bool,
        rule: zone::ZoneRule,
    },
    MillAttach {
        trigger: AbilityTrigger,
        once: bool,
        count: usize,
        mode: ability_mill::Mode,
    },
    Counters { trigger: AbilityTrigger, once: bool, rule: counters::Rule },
    Hand { trigger: AbilityTrigger, once: bool, rule: attack_hand::Rule },
    FieldSwitch { trigger: AbilityTrigger, once: bool, rule: trainer_switch::Rule },
    Draw { trigger: AbilityTrigger, once: bool, mode: ability_draw::Mode, count: usize },
    UnownVictory { condition: alternate_win::Condition },
}

#[derive(Clone, Copy, Debug, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
enum AbilityTrigger { Normal, Active, Bench, Evolve, Charm, Promote }

impl PokemonRule {
    fn prize_count(&self) -> usize {
        match self.mechanic {
            Mechanic::Regular => 1,
            Mechanic::GX | Mechanic::EX => 2,
        }
    }
}

#[derive(Debug, Deserialize)]
#[serde(rename_all = "snake_case")]
enum TargetScope {
    Active,
    OpponentAny,
}

#[derive(Debug, Deserialize)]
#[serde(tag = "kind", rename_all = "snake_case", deny_unknown_fields)]
enum Damage {
    EnergyCoins { base: u16, per_heads: u16, element: Option<Element> },
    Formula {
        base: i64,
        per_unit: i64,
        metric: formula::Metric,
        maximum: Option<i64>,
    },
    Fixed {
        amount: u16,
    },
    EnergyCount {
        per_card: u16,
    },
    Coin {
        base: u16,
        per_heads: u16,
        count: u8,
    },
    CoinUntilTails {
        base: u16,
        per_heads: u16,
    },
    CoinTable {
        base: u16,
        bonuses: [u16; 4],
    },
    EnergyUnits {
        base: u16,
        per_unit: u16,
        include_defender: bool,
    },
}

#[derive(Debug, Deserialize)]
#[serde(deny_unknown_fields)]
struct Attack {
    #[serde(default)]
    name: String,
    #[serde(default)]
    requires_bench_types: Vec<Element>,
    #[serde(default)]
    allow_sleep: bool,
    #[serde(default)]
    allow_first_turn: bool,
    #[serde(default)]
    only_second_player_first_turn: bool,
    #[serde(default)]
    combined_prize_limit: Option<usize>,
    #[serde(default)]
    damage_condition: Option<attack_effects::DamageCondition>,
    cost: Vec<Element>,
    damage: Damage,
    #[serde(default)]
    coin_plan: Vec<victory_star::CoinGroup>,
    target: TargetScope,
    #[serde(default)]
    gx: bool,
    #[serde(default)]
    effects: Vec<AttackEffect>,
    #[serde(default)]
    ignore_weakness: bool,
    #[serde(default)]
    ignore_resistance: bool,
    #[serde(default)]
    ignore_defender_effects: bool,
    #[serde(default)]
    no_printed_damage: bool,
    #[serde(default)]
    fail_damage_on_tails: bool,
    #[serde(default)]
    spread: Option<attack_effects::Spread>,
    #[serde(default)]
    zone: Option<zone::ZoneRule>,
    #[serde(default)]
    payment_bonus: Option<attack_cost::Rule>,
}

#[derive(Debug, Deserialize)]
#[serde(tag = "kind", rename_all = "snake_case", deny_unknown_fields)]
enum AttackEffect {
    CopySupporter { discard_source: bool },
    CopyOpponentAttacks,
    CopyPreviousAttack,
    DoomDream,
    ExtraTurn,
    MagicCounters,
    OptionalDualEnergy,
    ChooseDefenderAttackLock,
    DelayedExtraPrizes { count: u16 },
    SwapActiveCounters,
    DevolveDefender,
    DrawToHand { count: usize },
    DarkSleep,
    RecycleBasicEnergy,
    HealOwnBench { amount: u16 },
    TransferFieldCounters { maximum: Option<u16> },
    SleepEnergyShuffle,
    ResetPrizes,
    RevealPrizes,
    PeekOpponentPrize,
    TakeOwnPrize,
    AddOpponentPrizes { count: usize },
    Healing { rule: healing::Rule },
    Eruption,
    CoinBranch { bonus: u16, heads: Option<Condition>, tails: Option<Condition>, recoil: u16 },
    Knockout { condition: attack_effects::KnockoutCondition },
    DiscardStadium,
    OptionalDiscardStadium,
    DiscardDefenderTool,
    DiscardActiveAttachments,
    ReturnSelfEnergy,
    TransferSelfCounters,
    DrawOpponent { count: usize },
    ToxicPoison { counters: u16 },
    ConditionalStatus { status: Condition, hand_size: Option<usize>, prizes: Option<usize> },
    Motion { rule: field_motion::Rule },
    Attachments { rule: attachments::Rule },
    CoinDiscardEnergy,
    Endure,
    Turn { rule: turn_rules::Rule, amount: u16 },
    Arrange { rule: deck_arrange::Rule },
    Transfer { rule: energy_transfer::Rule },
    Gust { opponent_chooses: bool, can_cancel: bool, #[serde(default)] both: bool,
        #[serde(default)] after_damage: u16, #[serde(default)] after_statuses: Vec<Condition> },
    DrainSelf,
    HealTeam { amount: u16, element: Option<Element> },
    HealTeamWithEnergy { element: Element },
    SelfSleep,
    SelfRecoilCounters,
    ClearDefenderConditions,
    MillSelf { count: usize, even_prizes: bool },
    MillAttachSelf { count: usize },
    ExtraPrizes { count: u16 },
    DiscardBothActiveEnergy,
    ShuffleHand { count: usize, opponent: bool },
    TeamDraw { name: Option<String> },
    CoinStatus { heads: Condition, tails: Condition },
    ClearSelfConditions,
    Hand { rule: attack_hand::Rule },
    Counters { rule: counters::Rule },
    SwitchSelf { optional: bool },
    DiscardHandDraw { count: usize },
    DiscardDefender,
    Draw {
        count: usize,
    },
    CoinDraw {
        count: usize,
    },
    HealSelf {
        amount: u16,
    },
    HealBench {
        count: usize,
    },
    Recoil {
        amount: u16,
    },
    RecoilOnTails {
        amount: u16,
    },
    ReduceDamage {
        amount: u16,
    },
    Protect {
        coin: bool,
        prevent_effects: bool,
        basic_only: bool,
        #[serde(default)]
        attacker_filter: Option<attack_effects::AttackerFilter>,
    },
    LockNextTurn,
    LockAllNextTurn,
    LockDefenderRetreat,
    MillOpponent {
        count: usize,
    },
    DiscardEnergy {
        rule: attack_effects::DiscardEnergy,
    },
    Condition {
        status: Condition,
        coin: bool,
    },
}

#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(tag = "kind", rename_all = "snake_case", deny_unknown_fields)]
enum Trainer {
    MoveCounters,
    Transfer { rule: energy_transfer::Rule },
    Fossil,
    Healing { rule: healing::Rule, supporter: bool },
    Motion { rule: field_motion::Rule, supporter: bool },
    Arrange { rule: deck_arrange::Rule, supporter: bool },
    Hand { rule: attack_hand::Rule, supporter: bool },
    RainbowBrush,
    SearchBasicToBench,
    Lillie,
    RecoverDiscard {
        filter: recovery::RecoveryFilter,
        count: u8,
        shuffle: bool,
        optional: bool,
    },
    Heal {
        #[serde(default)]
        coin_heal: Option<(usize, u16)>,
        amount: u16,
        discard_energy: bool,
        #[serde(default)]
        supporter: bool,
        #[serde(default)]
        max_remaining: Option<u16>,
        #[serde(default)]
        energy: Option<Element>,
    },
    ShuffleDraw {
        count: Option<usize>,
        by_prizes: bool,
        both: bool,
    },
    DiscardDraw {
        count: usize,
    },
    Hala,
    Ilima,
    Kukui,
    Breeder,
    Lana,
    Kahili,
    Bonnie,
    Nanu,
    Lusamine,
    Gladion,
    Cyrus,
    EnergySwitch,
    MultiSwitch,
    RotomDex,
    ConditionalDraw {
        rule: ConditionalDraw,
    },
    EnergyRecycle,
    RescueStretcher,
    TateLiza,
    TvReporter,
    Mars,
    FieldSwitch {
        rule: trainer_switch::Rule,
    },
    DiscardAttachments {
        rule: attachments::Rule,
    },
    CustomCatcher,
    MixedHerb,
    BeastBall,
    IngoEmmet,
}

#[derive(Clone, Copy, Debug, Deserialize)]
#[serde(rename_all = "snake_case")]
enum ConditionalDraw {
    Blaine,
    Oak,
    Whitney,
    Copycat,
    LookersBottom,
}

#[derive(Debug, Deserialize)]
#[serde(deny_unknown_fields)]
struct Rules {
    #[serde(default)]
    prism_stars: Vec<String>,
    pokemon: BTreeMap<String, PokemonRule>,
    basic_energy: BTreeMap<String, Element>,
    #[serde(default)]
    colorless_energy: BTreeMap<String, u8>,
    #[serde(default)]
    special_energy: BTreeMap<String, special_energy::Special>,
    switch_items: Vec<String>,
    #[serde(default)]
    rare_candy_items: Vec<String>,
    #[serde(default)]
    draw_supporters: BTreeMap<String, usize>,
    #[serde(default)]
    trainers: BTreeMap<String, Trainer>,
    #[serde(default)]
    card_names: BTreeMap<String, String>,
    #[serde(default)]
    card_effect_ids: BTreeMap<String, String>,
    #[serde(default)]
    catalog_order: Vec<String>,
    #[serde(default)]
    zone_trainers: BTreeMap<String, zone::ZoneRule>,
    #[serde(default)]
    card_kinds: BTreeMap<String, zone::CardKind>,
    #[serde(default)]
    tools: BTreeMap<String, equipment::Tool>,
    #[serde(default)]
    stadiums: BTreeMap<String, equipment::Stadium>,
}

impl Rules {
    fn pokemon(&self, uid: &str) -> Result<&PokemonRule, String> {
        self.pokemon
            .get(uid)
            .ok_or_else(|| format!("unsupported Pokémon {uid}"))
    }

    fn unattached_energy(&self, uid: &str) -> Result<(Element, u8), String> {
        if let Some(&element) = self.basic_energy.get(uid) {
            return Ok((element, 1));
        }
        if self.special_energy.contains_key(uid) { return Ok((Element::C, 1)); }
        self.colorless_energy
            .get(uid)
            .copied()
            .filter(|&count| count > 0)
            .map(|count| (Element::C, count))
            .ok_or_else(|| format!("unsupported energy {uid}"))
    }


}

#[derive(Clone, Debug, Deserialize, Serialize)]
#[serde(deny_unknown_fields)]
struct Pokemon {
    uid: String,
    damage: u16,
    energy: Vec<String>,
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    underneath: Vec<String>,
    #[serde(default, skip_serializing)]
    played_turn: u64,
    #[serde(default, skip_serializing)]
    entered_active_turn: Option<u64>,
    #[serde(default, skip_serializing)]
    evolved_turn: u64,
    #[serde(default, skip_serializing)]
    ability_used_turn: Option<u64>,
    #[serde(default, skip_serializing_if = "conditions::Conditions::is_empty")]
    conditions: conditions::Conditions,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    tool: Option<String>,
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    extra_tools: Vec<String>,
    // Derived from the shared Stadium, refreshed before commands and on Stadium changes.
    #[serde(skip)]
    tools_suppressed: bool,
    #[serde(skip)]
    abilities_suppressed: bool,
    #[serde(skip)]
    team_hp_bonus: u16,
    #[serde(default, skip_serializing)]
    guards: Vec<attack_effects::Guard>,
    #[serde(default, skip_serializing)]
    turn_markers: Vec<turn_rules::Marker>,
    #[serde(default, skip_serializing)]
    attack_lock: Option<(usize, u64, String)>,
    #[serde(default, skip_serializing)]
    retreat_lock: Option<u64>,
    #[serde(skip)]
    knocked_out_by_attack: bool,
    // Keep direct attack damage provenance through checkup for knockout Tools.
    #[serde(skip)]
    knocked_out_by_damage: bool,
    #[serde(skip)]
    confusion_ready: Option<(usize, u64)>,
}

#[derive(Clone, Debug, Deserialize)]
#[serde(deny_unknown_fields)]
struct Player {
    #[serde(skip)]
    prism_stars: Arc<std::collections::BTreeSet<String>>,
    active: Option<Pokemon>,
    bench: Vec<Pokemon>,
    hand: Vec<String>,
    #[serde(skip)]
    preferred_hand: Option<usize>,
    #[serde(skip)]
    virtual_trainer: Option<String>,
    #[serde(skip)]
    virtual_trainer_taken: bool,
    deck: VecDeque<String>,
    prizes: Vec<Option<String>>,
    #[serde(skip)]
    prize_order: Vec<(usize, String)>,
    #[serde(skip)]
    prize_ids: Vec<Option<usize>>,
    #[serde(skip)]
    prize_face_up: Vec<bool>,
    #[serde(skip)]
    reveal_future_prizes: bool,
    discard: Vec<String>,
    #[serde(default)]
    lost: Vec<String>,
}

impl Pokemon {
    fn tool_ids(&self) -> impl Iterator<Item = &String> {
        self.tool.iter().chain(&self.extra_tools)
    }

    fn add_tool(&mut self, uid: String) {
        if self.tool.is_none() { self.tool = Some(uid); } else { self.extra_tools.push(uid); }
    }

    fn remove_tool(&mut self, uid: &str) -> Option<String> {
        if self.tool.as_deref() == Some(uid) {
            let removed = self.tool.take();
            if !self.extra_tools.is_empty() { self.tool = Some(self.extra_tools.remove(0)); }
            removed
        } else {
            self.extra_tools.iter().position(|other| other == uid).map(|index| self.extra_tools.remove(index))
        }
    }

    fn take_tools(&mut self) -> Vec<String> {
        self.tool.take().into_iter().chain(std::mem::take(&mut self.extra_tools)).collect()
    }

    fn devolve(&mut self, preserve_conditions: bool) -> Option<String> {
        let previous = self.underneath.pop()?;
        let removed = std::mem::replace(&mut self.uid, previous);
        let conditions = self.conditions;
        self.clear_in_play_effects();
        if preserve_conditions { self.conditions = conditions; }
        self.ability_used_turn = None;
        Some(removed)
    }

    fn clear_in_play_effects(&mut self) {
        self.conditions = Default::default();
        self.guards.clear();
        self.turn_markers.clear();
        self.attack_lock = None;
        self.retreat_lock = None;
        self.confusion_ready = None;
    }

    fn attack_locked(&self, index: usize, turn: u64, name: &str) -> bool {
        self.attack_lock.as_ref().is_some_and(|(locked, until, locked_name)| {
            *until == turn && (*locked == usize::MAX || (!locked_name.is_empty() && locked_name == name)
                || (locked_name.is_empty() && *locked == index))
        }) || self.turn_markers.iter().any(|marker| marker.rule == turn_rules::Rule::ChosenAttackLock && marker.turn == turn && marker.attack == index)
    }
}

impl Player {
    fn discard_card(&mut self, uid: String) {
        if uid.starts_with(supporter_copy::VIRTUAL_CARD_PREFIX) { return; }
        if self.prism_stars.contains(&uid) { self.lost.push(uid); }
        else { self.discard.push(uid); }
    }

    fn discard_cards(&mut self, cards: impl IntoIterator<Item = String>) {
        for uid in cards { self.discard_card(uid); }
    }


    fn reset_prize_identity(&mut self) {
        self.prize_face_up = vec![false; self.prizes.len()];
        self.prize_ids = self
            .prizes
            .iter()
            .enumerate()
            .map(|(index, prize)| prize.as_ref().map(|_| index))
            .collect();
        self.prize_order = self
            .prizes
            .iter()
            .enumerate()
            .filter_map(|(index, prize)| prize.as_ref().map(|uid| (index, uid.clone())))
            .collect();
    }

    fn slot(&self, target: Slot) -> Option<&Pokemon> {
        match target {
            Slot::Active => self.active.as_ref(),
            Slot::Bench { index } => self.bench.get(index),
        }
    }

    fn slot_mut(&mut self, target: Slot) -> Result<&mut Pokemon, String> {
        match target {
            Slot::Active => self.active.as_mut(),
            Slot::Bench { index } => self.bench.get_mut(index),
        }
        .ok_or_else(|| "target slot is empty".into())
    }

    fn switch_active(&mut self, bench: usize, turn: u64) -> Result<String, String> {
        self.switch_active_with_placement(bench, turn, false)
    }

    fn switch_active_with_placement(&mut self, bench: usize, turn: u64, replace_incoming: bool) -> Result<String, String> {
        let active = self.active.as_mut().ok_or("active slot is empty")?;
        let incoming = self.bench.remove(bench);
        let mut outgoing = std::mem::replace(active, incoming);
        outgoing.clear_in_play_effects();
        if replace_incoming { self.bench.insert(bench, outgoing); } else { self.bench.push(outgoing); }
        active.entered_active_turn = Some(turn);
        Ok(active.uid.clone())
    }

    fn hand_index(&self, uid: &str) -> Option<usize> {
        if self.virtual_trainer.as_deref() == Some(uid) { return None; }
        self.preferred_hand.filter(|&index| self.hand.get(index).is_some_and(|card| card == uid))
            .or_else(|| self.hand.iter().position(|card| card == uid))
    }

    fn remove_hand(&mut self, index: usize) -> String {
        self.preferred_hand = match self.preferred_hand {
            Some(selected) if selected == index => None,
            Some(selected) if selected > index => Some(selected - 1),
            selected => selected,
        };
        self.hand.remove(index)
    }

    fn take_hand(&mut self, uid: &str) -> Result<String, String> {
        if self.virtual_trainer.as_deref() == Some(uid) {
            self.virtual_trainer = None;
            self.virtual_trainer_taken = true;
            return Ok(format!("{}{uid}", supporter_copy::VIRTUAL_CARD_PREFIX));
        }
        let index = self.hand_index(uid).ok_or_else(|| format!("{uid} is absent from hand"))?;
        Ok(self.remove_hand(index))
    }

    fn has_trainer(&self, uid: &str) -> bool {
        self.virtual_trainer.as_deref() == Some(uid) || self.hand.iter().any(|card| card == uid)
    }

}

#[derive(Clone, Copy, Debug, Deserialize, Serialize, PartialEq, Eq)]
#[serde(tag = "kind", rename_all = "snake_case", deny_unknown_fields)]
pub enum Slot {
    Active,
    Bench { index: usize },
}

#[derive(Clone, Copy, Debug, Serialize, PartialEq, Eq)]
#[serde(tag = "kind", rename_all = "snake_case")]
enum Phase {
    CopySupporterChoice,
    CopySupporterHealTarget,
    CopyAttackChoice,
    LifeVesselTarget,
    ToolLimitCleanup,
    JirachiPrize,
    VictoryChoice,
    VictoryResult,
    BenchLimitCleanup,
    HarmonyChoice,
    MagicCounterRemove,
    MagicCounterPlace,
    EnergyBombSelect,
    EnergyBombTarget,
    CullingBench,
    DamageTargets,
    CounterMoveSource,
    CounterMoveTarget,
    NanuTarget,
    NanuReplacement,
    DualEnergyOwn,
    DualEnergyOpponent,
    OptionalStadium,
    PrizePeekChoice,
    PrizePeekConfirm,
    AttackPrize,
    GladionPrize,
    CyrusBench,
    DefenderAttackLock,
    AttackDrawToHand,
    ShadySource,
    ShadyTarget,
    RevivalEnergy,
    TrumbeakTop,
    AttackHandShuffle,
    HealingTarget,
    HealingCondition,
    KnockoutEnergy,
    KnockoutEnergyTarget,
    MotionTargets,
    MotionReplacement,
    WarpEnergyChoice,
    ArrangeSide,
    ArrangePeek,
    ArrangeMode,
    ArrangeOrder,
    ArrangeTop,
    TransferSelect,
    TransferTarget,
    AttackTarget,
    AttackHand,
    AttackHandReveal,
    AttackCost,
    AttackCostTarget,
    CounterPlacement,
    AttackSwitch,
    AbilityMillPeek,
    AbilityMillEnergy,
    AbilityMillTarget,
    LegacyTarget,
    BrushEnergy,
    BrushReplacement,
    SpellCounters,
    AttackPayment,
    AttackHealBench,
    TrainerMode,
    TrainerPeek,
    TrainerSwitch,
    TrainerTv,
    TrainerOpponentHand,
    TrainerFieldSwitch,
    TrainerAttachments,
    TrainerAttachmentCost,
    PairMode,
    PairPartner,
    PairTarget,
    PairCondition,
    BeastPrize,
    EnergyEvolutionChoice,
    BenchAbilityChoice,
    ZoneCost,
    ZoneSelect,
    ZoneTarget,
    ZoneOrder,
    ZoneSwitch,
    SearchDeck,
    RecoverDiscard,
    ChooseFirst,
    Mulligan { available: usize },
    Setup,
    Main,
    TakePrize { remaining: usize },
    Promote,
    TurnComplete,
    Won { side: usize, reason: WinReason },
}

#[derive(Clone, Copy, Debug, Serialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
pub enum WinReason {
    Prizes,
    NoPokemon,
    DeckOut,
    Unown,
}

#[derive(Debug, Deserialize)]
#[serde(deny_unknown_fields)]
struct Initial {
    #[serde(default)]
    seed: i64,
    acting_side: usize,
    players: [Player; 2],
    #[serde(default)]
    turn: Option<u64>,
    #[serde(default)]
    first_side: Option<usize>,
    #[serde(default)]
    gx_used: [bool; 2],
    #[serde(default)]
    last_opponent_knockout: [Option<u64>; 2],
}

#[derive(Clone, Debug, Deserialize, Serialize, PartialEq, Eq)]
#[serde(tag = "kind", rename_all = "snake_case", deny_unknown_fields)]
pub enum Action {
    ChooseCopiedSupporter { index: Option<usize> },
    ChooseCopiedSupporterHeal { target: Slot },
    ChooseCopiedAttack { index: usize },
    GrantedAttack { index: usize, target: Slot },
    ChooseLifeVessel { target: Slot },
    CancelLifeVessel,
    KeepTool { index: usize },
    ChooseJirachiPrize { use_ability: bool },
    ChooseVictoryStar { reroll: bool },
    ConfirmVictoryStar,
    DiscardBenchForLimit { bench: usize },
    ChooseHarmonyEnergy { index: Option<usize> },
    SelectMagicCounter { target: Slot },
    UnselectMagicCounter { target: Slot },
    ConfirmMagicCounters,
    SelectBombEnergy { index: usize },
    UnselectBombEnergy { index: usize },
    ConfirmBombEnergy,
    AssignBombEnergy { target: Slot },
    CancelBomb,
    KeepCullingBench { indices: Vec<usize> },
    CancelCulling,
    DeclineDualEnergy,
    SelectDamageTarget { target: Slot },
    UnselectDamageTarget { target: Slot },
    ConfirmDamageTargets,
    ChooseCounterSource { source: Slot },
    ChooseCounterTarget { target: Slot },
    CancelCounterMove,
    ChooseNanuTarget { target: Slot },
    ChooseNanuReplacement { index: usize },
    ChooseDualEnergy { index: usize },
    ChooseOptionalStadium { discard: bool },
    ChoosePeekPrize { slot: usize },
    ConfirmPeekPrize,
    ChooseAttackPrize { slot: usize },
    ChooseGladionPrize { slot: usize },
    KeepCyrusBench { indices: Vec<usize> },
    ChooseDefenderAttackLock { index: usize },
    ChooseAttackDraw { draw: bool },
    ChooseShadySource { side: usize, target: Slot },
    ChooseShadyTarget { side: usize, target: Slot },
    CancelShady,
    UseDiscardAbility { index: usize },
    ChooseRevivalEnergy { index: usize },
    CancelRevival,
    UseHandAbility { index: usize },
    ChooseTrumbeakTop { banish: bool },
    ChooseHandShuffle { shuffle: bool },
    ChooseHealingTarget { target: Slot },
    ChooseHealingCondition { status: Condition },
    CancelHealing,
    SelectKnockoutEnergy { index: usize },
    UnselectKnockoutEnergy { index: usize },
    ConfirmKnockoutEnergy,
    ChooseKnockoutEnergyTarget { bench: usize },
    ChooseKnockoutEnergy { index: Option<usize> },
    UseStadium,
    SelectMotion { target: Slot },
    UnselectMotion { target: Slot },
    ConfirmMotion,
    CancelMotion,
    ChooseMotionReplacement { bench: usize },
    ChoosePairCondition { status: Condition },
    ChooseWarpBench { bench: usize },
    ChooseArrangeSide { side: usize },
    ChooseArrangeMode { order: bool },
    ChooseArrangeTop { index: usize },
    SelectArrange { index: usize },
    UnselectArrange { index: usize },
    ConfirmArrange,
    CancelArrange,
    SelectTransferEnergy { index: usize },
    UnselectTransferEnergy { index: usize },
    ConfirmTransferEnergy,
    AssignTransferEnergy { target: Slot },
    CancelTransfer,
    ChooseAttackTarget { target: Slot },
    SelectAttackHand { index: usize },
    UnselectAttackHand { index: usize },
    ConfirmAttackHand,
    SelectAttackCost { index: usize },
    UnselectAttackCost { index: usize },
    ConfirmAttackCost,
    ChooseCostDamageTarget { target: Slot },
    ChooseAttackCost { pay: bool },
    PlaceCounter { target: Slot },
    CancelCounters,
    ChooseAttackSwitch { bench: Option<usize> },
    ConfirmAbilityMill,
    ChooseAbilityMillEnergy { index: usize },
    ChooseAbilityMillTarget { target: Slot },
    ChooseBrushEnergy {
        source: Slot,
        index: usize,
    },
    ChooseBrushReplacement {
        index: Option<usize>,
    },
    PlaceSpellCounter {
        target: Slot,
    },
    ChooseTrainerMode {
        mode: u8,
    },
    ConfirmTrainerPeek,
    ChooseTrainerBench {
        bench: usize,
    },
    ChooseTvDiscard {
        source: TvSource,
        index: usize,
    },
    ChooseOpponentHand {
        index: usize,
    },
    ChooseSwitchBench {
        bench: usize,
    },
    CancelTrainer,
    SelectAttachment {
        index: usize,
    },
    UnselectAttachment {
        index: usize,
    },
    ConfirmAttachments,
    SelectTrainerCost {
        index: usize,
    },
    UnselectTrainerCost {
        index: usize,
    },
    ConfirmTrainerCost,
    ChoosePairCount {
        count: u8,
    },
    ChoosePairPartner {
        index: usize,
    },
    ChoosePairTarget {
        bench: usize,
    },
    ChooseBeastPrize {
        slot: Option<usize>,
    },
    ActivateAbility {
        source: Slot,
        index: usize,
    },
    ChooseEnergyEvolution {
        use_ability: bool,
    },
    ChooseBenchAbility {
        use_ability: bool,
    },
    RareCandy {
        item: String,
        evolution: String,
        target: Slot,
    },
    PayAttackEnergy {
        indices: Vec<usize>,
    },
    HealAttackBench {
        indices: Vec<usize>,
    },
    CancelAttack,
    AttachTool {
        uid: String,
        target: Slot,
    },
    PlayStadium {
        uid: String,
    },
    SelectZone {
        index: usize,
    },
    UnselectZone {
        index: usize,
    },
    ConfirmZone,
    AssignZone {
        target: Slot,
    },
    ChooseZoneSwitch {
        bench: Option<usize>,
    },
    CancelZone,
    SelectDiscard {
        indices: Vec<usize>,
    },
    CancelRecovery,
    SearchBasic {
        index: Option<usize>,
    },
    ChooseFirst {
        wants_first: bool,
    },
    MulliganDraw {
        count: usize,
    },
    Attach {
        uid: String,
        target: Slot,
    },
    Switch {
        item: String,
        bench: usize,
    },
    MoveEnergy {
        item: String,
        source: Slot,
        index: usize,
        target: Slot,
    },
    Attack {
        index: usize,
        target: Slot,
    },
    TakePrize {
        slot: usize,
    },
    Promote {
        bench: usize,
    },
    Lead {
        uid: String,
    },
    Bench {
        uid: String,
    },
    Ready,
    Evolve {
        uid: String,
        target: Slot,
    },
    PlayTrainer {
        uid: String,
        target: Option<Slot>,
    },
    DrawSupporter {
        uid: String,
    },
    Retreat {
        bench: usize,
        energy: Vec<usize>,
    },
    End,
}

#[derive(Clone, Copy, Debug, Deserialize, Serialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
pub enum TvSource {
    Hand,
    DeckTop,
}

#[derive(Debug, Serialize)]
#[serde(tag = "kind", rename_all = "snake_case")]
pub enum Event {
    StadiumUsed { side: usize, uid: String },
    Counters { side: usize, target: Slot, amount: u16 },
    StatusDamage {
        side: usize,
        amount: u16,
    },
    Coin {
        side: usize,
        heads: bool,
    },
    Placed {
        side: usize,
        pokemon: String,
        target: Slot,
    },
    Evolved {
        side: usize,
        pokemon: String,
        target: Slot,
    },
    TrainerPlayed {
        side: usize,
        uid: String,
    },
    AbilityUsed {
        side: usize,
        pokemon: String,
        index: usize,
    },
    Healed {
        side: usize,
        target: Slot,
        amount: u16,
    },
    Supporter {
        side: usize,
        uid: String,
    },
    Retreated {
        side: usize,
        pokemon: String,
    },
    Attached {
        side: usize,
        uid: String,
        pokemon: String,
    },
    Switched {
        side: usize,
        pokemon: String,
    },
    EnergyMoved {
        side: usize,
        uid: String,
        source: Slot,
        target: Slot,
    },
    Damage {
        side: usize,
        pokemon: String,
        amount: u16,
    },
    Knockout {
        side: usize,
        pokemon: String,
        prizes: usize,
    },
    Prize {
        side: usize,
        remaining: usize,
    },
    Draw {
        side: usize,
        count: usize,
    },
    Promoted {
        side: usize,
        pokemon: String,
    },
    Won {
        side: usize,
        reason: WinReason,
    },
}

#[derive(Debug, Serialize)]
pub struct Step {
    events: Vec<Event>,
    phase: Phase,
    board: [PlayerView; 2],
    legal_actions: Vec<Action>,
}

#[derive(Debug, Serialize)]
struct PlayerView {
    active: Option<Pokemon>,
    bench: Vec<Pokemon>,
    hand_count: usize,
    deck_count: usize,
    prizes_remaining: usize,
    discard: Vec<String>,
    #[serde(skip_serializing_if = "Vec::is_empty")]
    lost: Vec<String>,
}

impl From<&Player> for PlayerView {
    fn from(player: &Player) -> Self {
        Self {
            active: player.active.clone(),
            bench: player.bench.clone(),
            hand_count: player.hand.len(),
            deck_count: player.deck.len(),
            prizes_remaining: player.prizes.iter().filter(|card| card.is_some()).count(),
            discard: player.discard.clone(),
            lost: player.lost.clone(),
        }
    }
}

#[derive(Debug, Deserialize)]
#[serde(deny_unknown_fields)]
struct Replay {
    schema: u32,
    rules: Rules,
    initial: lifecycle::Start,
    actions: Vec<Action>,
}

impl Battle {
    fn apply(&mut self, action: Action) -> Result<Step, String> {
        let events = self.advance(self.actor().ok_or("battle has ended")?, action)?;
        Ok(Step {
            events,
            phase: self.phase,
            board: self.players.each_ref().map(PlayerView::from),
            legal_actions: self.legal_actions()?,
        })
    }

    /// Commit an action on behalf of the current decision owner.
    pub fn advance(&mut self, side: usize, action: Action) -> Result<Vec<Event>, String> {
        if self.actor() != Some(side) {
            return Err("action belongs to a different player or the battle has ended".into());
        }
        let action = self.prepare_supporter_copy_step(side, action)?;
        self.refresh_tool_suppression();
        self.refresh_ability_suppression();
        if self.action_blocked_by_turn_rule(&action) { return Err("card is blocked by a turn effect".into()); }
        let played_supporter = if self.phase == Phase::Main {
            action.hand_card().filter(|uid| self.rules.card_kinds.get(*uid) == Some(&zone::CardKind::Supporter))
                .and_then(|uid| self.rules.card_names.get(uid)).cloned()
        } else { None };
        let cancelling = matches!(action, Action::CancelLifeVessel | Action::CancelCounterMove | Action::CancelHealing | Action::CancelMotion | Action::CancelArrange | Action::CancelTransfer | Action::CancelCounters | Action::CancelTrainer | Action::CancelAttack | Action::CancelZone | Action::CancelRecovery | Action::CancelShady | Action::CancelRevival | Action::CancelBomb | Action::CancelCulling);
        if cancelling && (self.victory_committed || self.current_copied_attack.is_some() || self.copied_supporter.is_some()) {
            return Err("the attack choices have already been committed".into());
        }
        let mut events = Vec::new();
        match (self.phase, action) {
            (Phase::Main, Action::Attach { uid, target }) => {
                if self.attached && self.card_locks[self.acting][4] != Some(self.turn) {
                    return Err("energy already attached this turn".into());
                }
                if !self.rules.is_energy(&uid) { return Err("unsupported Energy card".into()); }
                let player = &mut self.players[self.acting];
                player.slot_mut(target)?;
                let card = player.take_hand(&uid)?;
                let pokemon = player.slot_mut(target)?;
                pokemon.energy.push(card);
                self.attached = true;
                events.push(Event::Attached {
                    side: self.acting,
                    uid: uid.clone(),
                    pokemon: pokemon.uid.clone(),
                });
                self.after_energy_from_hand(target, &uid, &mut events);
                if self.side_field(self.acting).any(|pokemon| matches!(self.rules.passive(pokemon), Some(passive::Passive::Harmonics))) {
                    self.pending_harmony = Some(target);
                }
                if self.pending_energy_evolution.is_some() {
                    self.phase = Phase::EnergyEvolutionChoice;
                }
                if self.ongoing && self.rules.special_energy.get(&uid) == Some(&special_energy::Special::Warp)
                    && target == Slot::Active && !self.players[self.acting].bench.is_empty() {
                    self.phase = Phase::WarpEnergyChoice;
                }
                if self.ongoing && self.side_field(self.acting).any(|pokemon| self.is_knocked_out(pokemon)) {
                    self.return_to_main = true;
                    if self.players[self.acting].slot(target).is_some_and(|pokemon| self.is_knocked_out(pokemon)) { self.pending_harmony = None; }
                    self.check_knockouts(&mut events);
                }
            }
            (Phase::Main, Action::Switch { item, bench }) => {
                let player = &mut self.players[self.acting];
                if !self.rules.switch_items.contains(&item) || bench >= player.bench.len() {
                    return Err("illegal switching item or bench slot".into());
                }
                let card = player.take_hand(&item)?;
                let pokemon = player.switch_active(bench, self.turn)?;
                player.discard_card(card);
                events.push(Event::Switched {
                    side: self.acting,
                    pokemon,
                });
            }
            (Phase::Main, Action::Attack { index, target }) => {
                self.begin_attack(index, target, &mut events)?
            }
            (Phase::Main, Action::GrantedAttack { index, target }) => {
                self.begin_granted_attack(index, target, &mut events)?
            }
            (Phase::TakePrize { remaining }, Action::TakePrize { slot }) => {
                let face_up = *self.players[side].prize_face_up.get(slot).ok_or("prize slot is absent")?;
                let bench_space = self.players[side].bench.len() < self.bench_limit(side);
                let player = &mut self.players[side];
                let prize_id = player
                    .prize_ids
                    .get(slot)
                    .copied()
                    .flatten()
                    .ok_or("prize slot is empty")?;
                let prize = player
                    .prizes
                    .get_mut(slot)
                    .and_then(Option::take)
                    .ok_or("prize slot is empty")?;
                if self.turn_prizes_taken[side].0 != self.turn { self.turn_prizes_taken[side] = (self.turn, 0); }
                self.turn_prizes_taken[side].1 = self.turn_prizes_taken[side].1.saturating_add(1);
                player.prize_ids[slot] = None;
                player.prize_face_up[slot] = false;
                let index = player
                    .prize_order
                    .iter()
                    .position(|(id, _)| *id == prize_id)
                    .expect("prize identity is in the original order");
                player.prize_order.remove(index);
                self.prizes_taken[side] += 1;
                let is_jirachi = self.ongoing && side == self.acting && !face_up
                    && self.rules.pokemon.get(&prize).is_some_and(|rule| matches!(rule.ability, Some(Ability::PrizeBench)))
                    && bench_space;
                player.hand.push(prize.clone());
                let left = player.prizes.iter().filter(|card| card.is_some()).count();
                events.push(Event::Prize {
                    side,
                    remaining: left,
                });
                if is_jirachi {
                    self.pending_jirachi = Some(jirachi::Pending { owner: side, uid: prize, remaining: remaining - 1 });
                    self.phase = Phase::JirachiPrize;
                } else { self.continue_prizes(side, remaining - 1, &mut events); }
            }
            (Phase::Promote, Action::Promote { bench }) => {
                let candidate = self.players[side]
                    .bench
                    .get(bench)
                    .ok_or("replacement bench slot is empty")?;
                if self.ongoing && self.is_knocked_out(candidate) {
                    return Err("a knocked out Pokémon cannot be promoted".into());
                }
                let player = &mut self.players[side];
                let mut pokemon = player.bench.remove(bench);
                pokemon.entered_active_turn = Some(self.turn);
                events.push(Event::Promoted {
                    side,
                    pokemon: pokemon.uid.clone(),
                });
                player.active = Some(pokemon);
                if self.ongoing {
                    self.check_knockouts(&mut events);
                } else {
                    self.finish_turn(&mut events);
                }
            }
            (phase, action) if self.ongoing => self.advance_turn(phase, action, &mut events)?,
            _ => return Err(format!("action is unavailable during {:?}", self.phase)),
        }
        self.finish_supporter_copy_step(&mut events)?;
        let hp_changed = self.refresh_ability_suppression();
        self.clear_protected_conditions();
        if self.ongoing && self.phase != Phase::ToolLimitCleanup && !matches!(self.phase, Phase::Won { .. } | Phase::TurnComplete)
            && self.start_tool_limit_cleanup(tool_limit::Resume::Phase(self.phase)) {
            return Ok(events);
        }
        if hp_changed && self.ongoing && self.phase == Phase::Main
            && self.players.iter().any(|player| player.active.iter().chain(&player.bench).any(|pokemon| self.is_knocked_out(pokemon)))
        {
            self.return_to_main = true;
            self.check_knockouts(&mut events);
        }
        if self.ongoing && self.phase == Phase::Main && events.iter().any(|event| match event {
            Event::Retreated { side, .. } | Event::Switched { side, .. } | Event::Promoted { side, .. } => *side == self.acting,
            _ => false,
        }) {
            self.queue_zone_trigger(Slot::Active, AbilityTrigger::Promote);
        }
        if self.ongoing && self.phase == Phase::Main && self.pending_harmony.is_some() { self.phase = Phase::HarmonyChoice; }
        if self.ongoing && self.phase != Phase::Setup && self.phase != Phase::BenchLimitCleanup
            && !matches!(self.phase, Phase::Won { .. } | Phase::TurnComplete)
        {
            self.start_bench_limit_cleanup(false);
        }
        if let Some(name) = played_supporter { self.supporter_name = Some(name); }
        if cancelling { self.pending_damage_targets = None; self.current_granted_attack = None; self.current_copied_attack = None; self.cancel_supporter_copy(); for player in &mut self.players { player.preferred_hand = None; } }
        Ok(events)
    }

    pub fn legal_actions(&self) -> Result<Vec<Action>, String> {
        let own = &self.players[self.acting];
        let mut actions = Vec::new();
        match self.phase {
            Phase::CopySupporterChoice | Phase::CopySupporterHealTarget => self.supporter_copy_actions(&mut actions),
            Phase::CopyAttackChoice => self.copy_attack_actions(&mut actions),
            Phase::LifeVesselTarget => self.life_vessel_actions(&mut actions),
            Phase::ToolLimitCleanup => self.tool_limit_actions(&mut actions),
            Phase::JirachiPrize => actions.extend([Action::ChooseJirachiPrize { use_ability: true }, Action::ChooseJirachiPrize { use_ability: false }]),
            Phase::VictoryChoice => actions.extend([Action::ChooseVictoryStar { reroll: false }, Action::ChooseVictoryStar { reroll: true }]),
            Phase::VictoryResult => actions.push(Action::ConfirmVictoryStar),
            Phase::BenchLimitCleanup => self.bench_limit_actions(&mut actions),
            Phase::HarmonyChoice => self.harmony_actions(&mut actions),
            Phase::MagicCounterRemove | Phase::MagicCounterPlace => self.magic_counter_actions(&mut actions),
            Phase::EnergyBombSelect | Phase::EnergyBombTarget => self.energy_bomb_actions(&mut actions),
            Phase::CullingBench => self.culling_actions(&mut actions),
            Phase::DamageTargets => self.damage_target_actions(&mut actions),
            Phase::MotionTargets | Phase::MotionReplacement => self.motion_actions(&mut actions),
            Phase::WarpEnergyChoice => actions.extend((0..own.bench.len()).map(|bench| Action::ChooseWarpBench { bench })),
            Phase::ArrangeSide | Phase::ArrangePeek | Phase::ArrangeMode | Phase::ArrangeOrder | Phase::ArrangeTop => self.arrange_actions(&mut actions),
            Phase::TransferSelect | Phase::TransferTarget => self.transfer_actions(&mut actions),
            Phase::CounterMoveSource | Phase::CounterMoveTarget => self.counter_move_actions(&mut actions),
            Phase::NanuTarget | Phase::NanuReplacement => self.nanu_actions(&mut actions),
            Phase::DualEnergyOwn | Phase::DualEnergyOpponent => self.dual_energy_actions(&mut actions),
            Phase::OptionalStadium => self.optional_stadium_actions(&mut actions),
            Phase::PrizePeekChoice | Phase::PrizePeekConfirm => self.prize_peek_actions(&mut actions),
            Phase::AttackPrize => self.attack_prize_actions(&mut actions),
            Phase::GladionPrize => self.gladion_actions(&mut actions),
            Phase::CyrusBench => self.cyrus_actions(&mut actions),
            Phase::DefenderAttackLock => self.defender_attack_lock_actions(&mut actions),
            Phase::AttackDrawToHand => self.attack_draw_actions(&mut actions),
            Phase::ShadySource | Phase::ShadyTarget => self.shady_actions(&mut actions),
            Phase::RevivalEnergy => self.revival_actions(&mut actions),
            Phase::TrumbeakTop => self.trumbeak_actions(&mut actions),
            Phase::AttackTarget => self.attack_target_actions(&mut actions),
            Phase::AttackHand | Phase::AttackHandReveal | Phase::AttackHandShuffle => self.attack_hand_actions(&mut actions),
            Phase::AttackCost | Phase::AttackCostTarget => self.attack_cost_actions(&mut actions),
            Phase::CounterPlacement => self.counter_actions(&mut actions),
            Phase::HealingTarget | Phase::HealingCondition => self.healing_actions(&mut actions),
            Phase::AttackSwitch => self.attack_switch_actions(&mut actions),
            Phase::AbilityMillPeek | Phase::AbilityMillEnergy | Phase::AbilityMillTarget => self.mill_ability_actions(&mut actions),
            Phase::LegacyTarget => {
                if let Some(pending) = &self.legacy_target {
                    actions.extend(pending.clone());
                    actions.push(Action::CancelTrainer);
                }
            }
            Phase::BrushEnergy | Phase::BrushReplacement => self.brush_actions(&mut actions),
            Phase::KnockoutEnergy | Phase::KnockoutEnergyTarget => self.knockout_energy_actions(&mut actions),
            Phase::SpellCounters => self.spell_counter_actions(&mut actions),
            Phase::AttackPayment => self.attack_payment_actions(&mut actions),
            Phase::AttackHealBench => self.attack_heal_actions(&mut actions),
            Phase::TrainerMode => {
                if let Some(trainer) = self
                    .pending_trainer
                    .as_ref()
                    .and_then(|uid| self.rules.trainers.get(uid))
                {
                    actions.push(Action::ChooseTrainerMode { mode: 0 });
                    if matches!(
                        trainer,
                        Trainer::EnergyRecycle | Trainer::RescueStretcher | Trainer::IngoEmmet
                    ) || !own.bench.is_empty()
                    {
                        actions.push(Action::ChooseTrainerMode { mode: 1 });
                    }
                    if matches!(trainer, Trainer::RescueStretcher) {
                        actions.push(Action::CancelTrainer);
                    }
                }
            }
            Phase::TrainerPeek => actions.push(Action::ConfirmTrainerPeek),
            Phase::TrainerSwitch => {
                actions
                    .extend((0..own.bench.len()).map(|bench| Action::ChooseTrainerBench { bench }));
            }
            Phase::TrainerTv => self.tv_actions(&mut actions)?,
            Phase::TrainerOpponentHand => {
                actions.extend(
                    (0..self.players[1 - self.acting].hand.len())
                        .map(|index| Action::ChooseOpponentHand { index }),
                );
            }
            Phase::TrainerFieldSwitch => self.field_switch_actions(&mut actions),
            Phase::TrainerAttachments | Phase::TrainerAttachmentCost => {
                self.attachment_actions(&mut actions)
            }
            Phase::PairMode | Phase::PairPartner | Phase::PairTarget | Phase::PairCondition => {
                self.pair_actions(&mut actions)
            }
            Phase::BeastPrize => self.beast_prize_actions(&mut actions),
            Phase::EnergyEvolutionChoice => actions.extend(
                [true, false].map(|use_ability| Action::ChooseEnergyEvolution { use_ability }),
            ),
            Phase::BenchAbilityChoice => actions.extend(
                [true, false].map(|use_ability| Action::ChooseBenchAbility { use_ability }),
            ),
            Phase::RecoverDiscard => self.recovery_actions(&mut actions)?,
            Phase::ZoneCost
            | Phase::ZoneSelect
            | Phase::ZoneTarget
            | Phase::ZoneOrder
            | Phase::ZoneSwitch => self.zone_actions(&mut actions),
            Phase::SearchDeck => {
                actions.extend(self.search_choices().into_iter().map(|choice| {
                    Action::SearchBasic {
                        index: Some(choice.index),
                    }
                }));
                actions.push(Action::SearchBasic { index: None });
            }
            Phase::ChooseFirst => {
                actions.extend([true, false].map(|wants_first| Action::ChooseFirst { wants_first }))
            }
            Phase::Mulligan { available } => {
                actions.extend((0..=available).map(|count| Action::MulliganDraw { count }))
            }
            Phase::Setup => self.setup_actions(&mut actions),
            Phase::Main => {
                let attacker = own.active.as_ref().ok_or("attacker slot is empty")?;
                for (index, uid) in own.hand.iter().enumerate() {
                    if own.hand[..index].contains(uid) {
                        continue;
                    }
                    if (!self.attached || self.card_locks[self.acting][4] == Some(self.turn)) && self.rules.is_energy(uid) {
                        actions.push(Action::Attach {
                            uid: uid.clone(),
                            target: Slot::Active,
                        });
                        for index in 0..own.bench.len() {
                            actions.push(Action::Attach {
                                uid: uid.clone(),
                                target: Slot::Bench { index },
                            });
                        }
                    }
                    if self.rules.switch_items.contains(uid) {
                        for bench in 0..own.bench.len() {
                            actions.push(Action::Switch {
                                item: uid.clone(),
                                bench,
                            });
                        }
                    }
                }
                for (index, attack) in self
                    .rules
                    .pokemon(&attacker.uid)?
                    .attacks
                    .iter()
                    .enumerate()
                {
                    if !self.attack_allowed(attack)
                        || attacker.attack_locked(index, self.turn, &attack.name)
                        || !self.can_pay_attack(attacker, attack)?
                    {
                        continue;
                    }
                    actions.extend(
                        self.attack_targets(attack)
                            .into_iter()
                            .map(|target| Action::Attack { index, target }),
                    );
                }
                self.granted_attack_actions(&mut actions)?;
                if self.ongoing {
                    self.turn_actions(&mut actions)?;
                }
            }
            Phase::TakePrize { .. } => {
                let actor = self.actor().expect("prize selection has an owner");
                for (slot, prize) in self.players[actor].prizes.iter().enumerate() {
                    if prize.is_some() {
                        actions.push(Action::TakePrize { slot });
                    }
                }
            }
            Phase::Promote => {
                let actor = self.actor().expect("promotion has an owner");
                actions.extend(
                    self.players[actor]
                        .bench
                        .iter()
                        .enumerate()
                        .filter(|(_, pokemon)| !self.ongoing || !self.is_knocked_out(pokemon))
                        .map(|(bench, _)| Action::Promote { bench }),
                );
            }
            Phase::TurnComplete | Phase::Won { .. } => {}
        }
        actions.retain(|action| !self.action_blocked_by_turn_rule(action));
        if self.victory_committed || self.current_copied_attack.is_some() || self.copied_supporter.is_some() {
            actions.retain(|action| !matches!(action, Action::CancelCounterMove | Action::CancelHealing | Action::CancelMotion | Action::CancelArrange | Action::CancelTransfer | Action::CancelCounters | Action::CancelTrainer | Action::CancelAttack | Action::CancelZone | Action::CancelRecovery | Action::CancelShady | Action::CancelRevival | Action::CancelBomb | Action::CancelCulling));
        }
        Ok(actions)
    }

    fn attack(
        &mut self,
        index: usize,
        target: Slot,
        selected_energy: &[usize],
        selected_heal: &[usize],
        selected_zone: Option<zone::ZoneInteraction>,
        paid: Option<attack_cost::Paid>,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        self.refresh_ability_suppression();
        self.victory_committed = false;
        // Tool removal is a before-damage effect: Weakness Policy, HP and defenses
        // must already reflect its absence when damage is calculated below.
        let rules = Arc::clone(&self.rules);
        let remove_tool = self.players[self.acting].active.as_ref().and_then(|attacker| {
            let attack = self.resolved_attack(&rules, index).ok()?;
            let defender = self.players[1 - self.acting].slot(target)?;
            Some(attack.effects.iter().any(|effect| matches!(effect, AttackEffect::DiscardDefenderTool))
                && !self.attack_effects_blocked(attacker, defender, target, 1 - self.acting))
        }).unwrap_or(false);
        if remove_tool {
            let enemy = &mut self.players[1 - self.acting];
            let tools = enemy.slot_mut(target)?.take_tools();
            enemy.discard_cards(tools);
        }
        let eruption = self.resolved_attack(&rules, index)
            .is_ok_and(|attack| attack.effects.iter().any(|effect| matches!(effect, AttackEffect::Eruption)));
        let mut eruption_bonus = 0u16;
        if eruption {
            for player in &mut self.players {
                if let Some(uid) = player.deck.pop_front() {
                    if self.rules.is_energy(&uid) { eruption_bonus += 60; }
                    player.discard_card(uid);
                }
            }
        }
        let deck_arrangement = self.pending_arrange.take();
        let magic_counters = self.pending_magic_counters.take();
        let energy_transfer = self.pending_transfer.take();
        let field_attachments = self.take_attack_attachments();
        let field_motion = self.pending_motion.take();
        let (selected_gust, gust_switch) = self.take_attack_gust();
        let chosen_defender_attacks = self.take_defender_attack_lock();
        let chosen_attack_draw = self.pending_attack_draw.take().is_some_and(|pending| pending.draw);
        let attacker = self.players[self.acting]
            .active
            .as_ref()
            .ok_or("attacker slot is empty")?;
        let attack = self.resolved_attack(&rules, index)?;
        let declared = self.declared_attack(&rules, index)?;
        let gust_after = attack.effects.iter().find_map(|effect| match effect {
            AttackEffect::Gust { after_damage, after_statuses, .. } => Some((*after_damage, after_statuses.clone())),
            _ => None,
        });
        if !self.attack_allowed(declared) {
            return Err("attack is unavailable this turn or GX has been spent".into());
        }
        if attacker.attack_locked(index, self.turn, &declared.name)
            || !self.attack_targets(attack).contains(&target)
        {
            return Err("attack is locked or target is unavailable".into());
        }
        let mut spread = if let Some(spread) = attack.spread {
            if spread.after_payment {
                let mut projected = attacker.clone();
                let discard = attack.effects.iter().find_map(|effect| match effect { AttackEffect::DiscardEnergy { rule } if !rule.opponent => Some(*rule), _ => None });
                let indices = if let Some(rule) = discard.filter(|rule| rule.units < 0) {
                    self.eligible_energy(attacker, rule)?.into_iter().map(|(index, _, _)| index).collect::<Vec<_>>()
                } else { selected_energy.to_vec() };
                let mut remove = indices; remove.sort_unstable();
                for index in remove.into_iter().rev() { projected.energy.remove(index); }
                self.plan_spread(&projected, spread, target)
            } else { self.plan_spread(attacker, spread, target) }
        } else { Vec::new() };
        if let Some((cost_target, damage)) = paid.and_then(|paid| paid.target_damage) {
            spread.extend(self.plan_cost_damage(attacker, cost_target, damage));
        }
        self.pending_damage_targets = None;
        let target = if attack.spread.is_some() {
            Slot::Active
        } else {
            target
        };
        let formula_damage = if let Damage::Formula {
            base,
            per_unit,
            metric,
            maximum,
        } = &attack.damage
        {
            let defender = self.players[1 - self.acting]
                .slot(target)
                .ok_or("target slot is empty")?;
            let units = self.measure(metric, defender)?;
            let result = base.saturating_add(per_unit.saturating_mul(units));
            Some(
                result
                    .min(maximum.unwrap_or(i64::from(u16::MAX)))
                    .clamp(0, i64::from(u16::MAX)) as u16,
            )
        } else {
            None
        };
        let condition_met = self.attack_damage_condition(attack.damage_condition, attacker, target);
        let projected = self.players[1 - self.acting]
            .slot(target)
            .ok_or("target slot is empty")?;
        let energy_units_damage = if let Damage::EnergyUnits { base, per_unit, include_defender } = attack.damage {
            let mut units = 0u16;
            for (owner, pokemon) in [(self.acting, attacker), (1 - self.acting, projected)].into_iter().take(if include_defender { 2 } else { 1 }) {
                for uid in &pokemon.energy { units = units.saturating_add(u16::from(self.energy_supply(uid, Some(pokemon), owner)?.1)); }
            }
            Some(base.saturating_add(per_unit.saturating_mul(units)))
        } else { None };
        let coin_energy_count = if let Damage::EnergyCoins { element, .. } = attack.damage {
            attacker.energy.iter().filter_map(|uid| self.energy_supply(uid, Some(attacker), self.acting).ok())
                .filter(|(kind, _)| element.is_none_or(|element| *kind == element || *kind == Element::Any))
                .map(|(_, units)| usize::from(units)).sum()
        } else { 0 };
        let discard_all = attack.effects.iter().find_map(|effect| match effect { AttackEffect::DiscardEnergy { rule } if rule.units < 0 => Some(*rule), _ => None })
            .map(|rule| self.eligible_energy(if rule.opponent { projected } else { attacker }, rule).map(|entries| entries.into_iter().map(|(index, _, _)| index).collect::<Vec<_>>()))
            .transpose()?.unwrap_or_default();
        let modifiers =
            self.attack_modifiers(attacker, projected, target, attack.ignore_defender_effects, 1 - self.acting);
        if paid.is_none() && !self.can_pay_attack(attacker, declared)? {
            return Err("attack energy cost is unpaid".into());
        }
        let guard = self.attack_guard(projected, attacker);
        let damage_blocked = !attack.ignore_defender_effects
            && (guard.prevent_damage
                || self.passive_blocks_damage(attacker, projected, target, 1 - self.acting)
                || self.rules.tool_blocks_damage(attacker, projected));
        let effects_blocked =
            self.attack_effects_blocked(attacker, projected, target, 1 - self.acting);
        let status_protection = [self.status_protected(self.acting, Slot::Active), self.status_protected(1 - self.acting, target)];
        let energy_heal_targets: Vec<_> = attack.effects.iter().find_map(|effect| match effect {
            AttackEffect::HealTeamWithEnergy { element } => Some(*element),
            _ => None,
        }).map(|element| lifecycle::player_slots(&self.players[self.acting]).filter(|&target| {
            let pokemon = self.players[self.acting].slot(target).expect("field slot exists");
            pokemon.energy.iter().any(|uid| self.supplies_type(pokemon, self.acting, uid, element))
        }).collect()).unwrap_or_default();
        let field_counters_blocked = self.opposing_counters_blocked(1 - self.acting, target);
        let counters = self.attack_counter_hits(attacker);
        self.pending_counters = None;
        let hand_effect = self.pending_hand.take();
        let both_bench_count = self.players[0].bench.len() + self.players[1].bench.len();
        let selected_switch = self.attack_switch.take().and_then(|pending| pending.chosen);
        let dual_energy = self.pending_dual_energy.take();
        let optional_stadium = self.pending_optional_stadium.take();
        self.pending_prize_peek = None;
        let attack_prize = self.pending_attack_prize.take();
        self.record_attack(index)?;
        let [own, enemy] = if self.acting == 0 {
            self.players.each_mut()
        } else {
            let [zero, one] = self.players.each_mut();
            [one, zero]
        };
        let attacker = own.active.as_ref().ok_or("attacker slot is empty")?;
        let attacker_element = self.rules.element(attacker);
        let ignores_affinity = matches!(self.rules.passive(attacker), Some(passive::Passive::IgnoreAffinity));
        if matches!(attack.target, TargetScope::Active) && !matches!(target, Slot::Active) {
            return Err("attack requires the opposing active Pokémon".into());
        }
        let defender = enemy.slot_mut(target)?;
        let defense = self.rules.pokemon(&defender.uid)?;
        if declared.gx {
            self.gx_used[self.acting] = true;
        }
        let mut coin = || {
            let (heads, fresh) = self.random.draw_coin();
            if fresh { events.push(Event::Coin { side: self.acting, heads }); }
            heads
        };
        let branch_coin = attack.effects.iter().any(|effect| matches!(effect, AttackEffect::CoinBranch { .. })).then(&mut coin);
        let status_coin = attack.effects.iter().any(|effect| matches!(effect, AttackEffect::CoinStatus { .. })).then(&mut coin);
        let recoil_on_tails = attack
            .effects
            .iter()
            .any(|effect| matches!(effect, AttackEffect::RecoilOnTails { .. }))
            && !coin();
        let damage_fails = !condition_met || attack.fail_damage_on_tails && !coin();
        let mut amount = match attack.damage {
            Damage::EnergyCoins { base, per_heads, .. } => base.saturating_add(per_heads.saturating_mul((0..coin_energy_count).filter(|_| coin()).count().min(u16::MAX as usize) as u16)),
            Damage::Formula { .. } => {
                formula_damage.expect("damage formula evaluated against the field")
            }
            Damage::Fixed { amount } => amount,
            Damage::EnergyCount { per_card } => {
                per_card.saturating_mul(u16::try_from(attacker.energy.len()).unwrap_or(u16::MAX))
            }
            Damage::Coin {
                base,
                per_heads,
                count,
            } => {
                let heads = (0..count).filter(|_| coin()).count() as u16;
                base.saturating_add(per_heads.saturating_mul(heads))
            }
            Damage::CoinUntilTails { base, per_heads } => {
                let mut amount = base;
                while coin() {
                    amount = amount.saturating_add(per_heads);
                }
                amount
            }
            Damage::CoinTable { base, bonuses } => {
                let heads = (0..3).filter(|_| coin()).count();
                base.saturating_add(bonuses[heads])
            }
            Damage::EnergyUnits { .. } => energy_units_damage.expect("Energy unit formula evaluated before damage"),
        };
        let branch_bonus = if branch_coin == Some(true) { attack.effects.iter().find_map(|effect| match effect { AttackEffect::CoinBranch { bonus, .. } => Some(*bonus), _ => None }).unwrap_or(0) } else { 0 };
        amount = amount.saturating_add(eruption_bonus).saturating_add(branch_bonus).saturating_add(paid.map_or(0, |paid| paid.bonus))
            .saturating_add(attacker.attack_boost(self.turn, index)).saturating_add(modifiers.outgoing)
            .saturating_sub(attacker.outgoing_reduction(self.turn)).saturating_sub(modifiers.outgoing_reduction);
        if matches!(target, Slot::Active) {
            if !attack.ignore_weakness
                && !ignores_affinity
                && !modifiers.remove_weakness
                && defense.weakness == Some(attacker_element)
            {
                amount =
                    damage::weaken(i64::from(amount), 2, false).min(i64::from(u16::MAX)) as u16;
            }
            if !attack.ignore_resistance && !ignores_affinity && defense.resistance == Some(attacker_element) {
                amount = amount.saturating_sub(20);
            }
        }
        amount = amount.saturating_sub(modifiers.incoming).saturating_sub(
            if attack.ignore_defender_effects {
                0
            } else {
                guard.reduction
            },
        );
        if attack.no_printed_damage || damage_blocked || damage_fails {
            amount = 0;
        }
        if amount > 0 {
            events.push(Event::Damage {
                side: self.acting,
                pokemon: defender.uid.clone(),
                amount,
            });
        }
        let previous_damage = defender.damage;
        defender.damage = defender.damage.saturating_add(amount);
        self.rules.apply_attack_survival(defender, previous_damage, amount, self.turn);
        let knocked_out = defender.damage >= self.rules.hp(defender);
        defender.knocked_out_by_damage = amount > 0 && knocked_out;
        self.rules.react_to_attack_damage(defender, own.active.as_mut().expect("attacking Pokémon"),
            target == Slot::Active, amount, self.acting, status_protection[0], self.turn, events);
        if amount > 0
            && !status_protection[0]
            && target == Slot::Active
            && self.rules.active_tools(defender).any(|tool| matches!(tool, equipment::Tool::PoisonBarb))
        {
            own.active
                .as_mut()
                .expect("attacking Pokémon")
                .conditions
                .apply(Condition::Poisoned);
        }
        let mut lost_energy = Vec::new();
        let mut mill_count = 0usize;
        let mut discard_defender = false;
        let mut hand_shuffles = Vec::new();
        let mut opponent_draw = 0;
        let mut discard_stadium = false;
        let mut sleep_energy_shuffle = None;
        let mut reset_prizes = false;
        let mut add_opponent_prizes = 0usize;
        let mut devolved_card = None;
        for effect in &attack.effects {
            match *effect {
                AttackEffect::CopySupporter { .. } => {},
                AttackEffect::CopyOpponentAttacks | AttackEffect::CopyPreviousAttack => {},
                AttackEffect::DoomDream => {
                    if !status_protection[0] { own.active.as_mut().expect("attacker exists").conditions.apply(Condition::Asleep); }
                    if !effects_blocked {
                        defender.turn_markers.push(turn_rules::Marker { rule: turn_rules::Rule::DoomDream, amount: 0, turn: self.turn + 1, attack: index });
                    }
                },
                AttackEffect::DarkSleep => if !effects_blocked && !status_protection[1] {
                    defender.conditions.apply(Condition::Asleep); defender.conditions.double_sleep();
                },
                AttackEffect::RecycleBasicEnergy => {
                    let mut energies = Vec::new();
                    own.discard.retain(|uid| { if self.rules.basic_energy.contains_key(uid) { energies.push(uid.clone()); false } else { true } });
                    own.deck.extend(energies); self.random.shuffle(&mut own.deck);
                }
                AttackEffect::HealOwnBench { amount } => {
                    for (index, pokemon) in own.bench.iter_mut().enumerate() {
                        let healed = pokemon.heal(amount, self.turn);
                        if healed > 0 { events.push(Event::Healed { side: self.acting, target: Slot::Bench { index }, amount: healed }); }
                    }
                }
                AttackEffect::TransferFieldCounters { maximum } => if !effects_blocked && !field_counters_blocked {
                    let mut moved = 0u16;
                    for source in own.active.iter_mut().chain(&mut own.bench) {
                        let amount = maximum.map_or(source.damage, |max| max.min(source.damage));
                        source.damage -= amount;
                        moved = moved.saturating_add(amount);
                    }
                    defender.damage = defender.damage.saturating_add(moved);
                    if moved > 0 { defender.knocked_out_by_damage = false; events.push(Event::Counters { side: self.acting, target, amount: moved }); }
                },
                AttackEffect::SleepEnergyShuffle => if !effects_blocked && defender.conditions.has(Condition::Asleep) {
                    sleep_energy_shuffle = Some(std::mem::take(&mut defender.energy));
                },
                AttackEffect::ResetPrizes => reset_prizes = true,
                AttackEffect::RevealPrizes => {
                    own.reveal_future_prizes = true;
                    for (face_up, prize) in own.prize_face_up.iter_mut().zip(&own.prizes) {
                        *face_up = prize.is_some();
                    }
                }
                AttackEffect::PeekOpponentPrize => {},
                AttackEffect::TakeOwnPrize => if let Some(pending) = &attack_prize {
                    let slot = pending.slot.ok_or("attack prize was not selected")?;
                    let id = own.prize_ids[slot].take().ok_or("attack prize is absent")?;
                    let prize = own.prizes[slot].take().ok_or("attack prize is absent")?;
                    own.prize_face_up[slot] = false;
                    let position = own.prize_order.iter().position(|(entry, _)| *entry == id).ok_or("attack prize identity is absent")?;
                    own.prize_order.remove(position);
                    own.hand.push(prize);
                    if self.turn_prizes_taken[self.acting].0 != self.turn { self.turn_prizes_taken[self.acting] = (self.turn, 0); }
                    self.turn_prizes_taken[self.acting].1 = self.turn_prizes_taken[self.acting].1.saturating_add(1);
                    self.prizes_taken[self.acting] += 1;
                    events.push(Event::Prize { side: self.acting, remaining: own.prizes.iter().flatten().count() });
                },
                AttackEffect::AddOpponentPrizes { count } => add_opponent_prizes = add_opponent_prizes.saturating_add(count),
                AttackEffect::Healing { .. } => {},
                AttackEffect::Eruption => {},
                AttackEffect::CoinBranch { heads, tails, recoil, .. } => {
                    if !effects_blocked && !status_protection[1] {
                        if let Some(status) = if branch_coin == Some(true) { heads } else { tails } { defender.conditions.apply(status); }
                    }
                    if branch_coin == Some(false) && recoil > 0 {
                        let attacker = own.active.as_mut().expect("attacker exists"); attacker.damage = attacker.damage.saturating_add(recoil);
                        events.push(Event::StatusDamage { side: self.acting, amount: recoil });
                    }
                }
                AttackEffect::Knockout { condition } => {
                    if !effects_blocked && match condition {
                        attack_effects::KnockoutCondition::FourCounters => defender.damage == 40,
                        attack_effects::KnockoutCondition::Basic => self.rules.is_field_basic(&defender.uid),
                        attack_effects::KnockoutCondition::UltraBeast => self.rules.pokemon[&defender.uid].ultra_beast,
                    } {
                        defender.damage = self.rules.hp(defender);
                        defender.knocked_out_by_damage = false;
                    }
                }
                AttackEffect::DiscardStadium => discard_stadium = true,
                AttackEffect::OptionalDiscardStadium => discard_stadium = optional_stadium.as_ref().is_some_and(|pending| pending.discard),
                AttackEffect::DiscardDefenderTool => {},
                AttackEffect::DiscardActiveAttachments => {
                    let attacker = own.active.as_mut().expect("attacker exists");
                    let mut cards = std::mem::take(&mut attacker.energy); cards.extend(attacker.take_tools());
                    own.discard_cards(cards);
                    if !effects_blocked {
                        let mut cards = std::mem::take(&mut defender.energy); cards.extend(defender.take_tools());
                        lost_energy.push((1 - self.acting, cards));
                    }
                }
                AttackEffect::ReturnSelfEnergy => own.hand.append(&mut own.active.as_mut().expect("attacker exists").energy),
                AttackEffect::TransferSelfCounters => if !effects_blocked {
                    let attacker = own.active.as_mut().expect("attacker exists");
                    let amount = std::mem::take(&mut attacker.damage);
                    defender.damage = defender.damage.saturating_add(amount);
                    if amount > 0 { defender.knocked_out_by_damage = false; events.push(Event::Counters { side: self.acting, target, amount }); }
                },
                AttackEffect::DrawOpponent { count } => opponent_draw += count,
                AttackEffect::ToxicPoison { counters } => if !effects_blocked && !status_protection[1] {
                    defender.conditions.apply(Condition::Poisoned);
                    defender.conditions.add_poison_bonus(counters.saturating_sub(1).saturating_mul(10));
                },
                AttackEffect::ConditionalStatus { status, hand_size, prizes } => {
                    if !effects_blocked && !status_protection[1]
                        && hand_size.is_none_or(|count| own.hand.len() == count)
                        && prizes.is_none_or(|count| own.prizes.iter().flatten().count() == count)
                    { defender.conditions.apply(status); }
                }
                AttackEffect::Attachments { .. } | AttackEffect::Motion { .. } => {},
                AttackEffect::CoinDiscardEnergy => {
                    if !effects_blocked && !selected_energy.is_empty() {
                        lost_energy.push((1 - self.acting, attack_effects::discard_attached_energy(defender, selected_energy)));
                    }
                }
                AttackEffect::Endure => {
                    if conditions::flip(&mut self.random, self.acting, events) {
                        own.active.as_mut().expect("attacker exists").turn_markers.push(turn_rules::Marker {
                            rule: turn_rules::Rule::Endure, amount: 0, turn: self.turn + 1, attack: index });
                    }
                }
                AttackEffect::Turn { rule, amount } => {
                    use turn_rules::{Marker, Rule};
                    match rule {
                        Rule::ItemLock => self.card_locks[1 - self.acting][0] = Some(self.turn + 1),
                        Rule::SpecialEnergyLock => self.card_locks[1 - self.acting][1] = Some(self.turn + 1),
                        Rule::TrainerLock => self.card_locks[1 - self.acting][2] = Some(self.turn + 1),
                        Rule::AttackLock => self.card_locks[1 - self.acting][3] = Some(self.turn + 1),
                        Rule::UnlimitedAttach => self.card_locks[self.acting][4] = Some(self.turn + 2),
                        Rule::NoPrizes => own.active.as_mut().expect("attacker exists").turn_markers.push(Marker { rule, amount, turn: self.turn + 1, attack: index }),
                        Rule::Shell => own.active.as_mut().expect("attacker exists").turn_markers.push(Marker { rule, amount, turn: self.turn + 1, attack: index }),
                        Rule::Boost => own.active.as_mut().expect("attacker exists").turn_markers.push(Marker { rule, amount, turn: self.turn + 2, attack: index }),
                        _ if !effects_blocked => defender.turn_markers.push(Marker { rule, amount, turn: self.turn + 1, attack: index }),
                        _ => {},
                    }
                }
                AttackEffect::Arrange { .. } => {},
                AttackEffect::ChooseDefenderAttackLock => if !effects_blocked {
                    if let Some(indices) = &chosen_defender_attacks {
                        for &attack in indices {
                            defender.turn_markers.push(turn_rules::Marker { rule: turn_rules::Rule::ChosenAttackLock, amount: 0, turn: self.turn + 1, attack });
                        }
                    }
                },
                AttackEffect::Transfer { .. } => {},
                AttackEffect::Gust { .. } => {},
                AttackEffect::DrainSelf => {
                    let pokemon = own.active.as_mut().expect("attacker exists");
                    let healed = pokemon.heal(amount, self.turn);
                    if healed > 0 { events.push(Event::Healed { side: self.acting, target: Slot::Active, amount: healed }); }
                }
                AttackEffect::HealTeam { amount, element } => {
                    for target in lifecycle::player_slots(own).collect::<Vec<_>>() {
                        let pokemon = own.slot_mut(target)?;
                        if element.is_some_and(|element| self.rules.element(pokemon) != element) { continue; }
                        let healed = pokemon.heal(amount, self.turn);
                        if healed > 0 { events.push(Event::Healed { side: self.acting, target, amount: healed }); }
                    }
                }
                AttackEffect::HealTeamWithEnergy { .. } => {
                    for &target in &energy_heal_targets {
                        let pokemon = own.slot_mut(target)?;
                        let healed = pokemon.heal(u16::MAX, self.turn);
                        if healed > 0 { events.push(Event::Healed { side: self.acting, target, amount: healed }); }
                    }
                }
                AttackEffect::SelfSleep => if !status_protection[0] { own.active.as_mut().expect("attacker exists").conditions.apply(Condition::Asleep); },
                AttackEffect::SelfRecoilCounters => {
                    let pokemon = own.active.as_mut().expect("attacker exists");
                    let amount = pokemon.damage; pokemon.damage = pokemon.damage.saturating_add(amount);
                    events.push(Event::StatusDamage { side: self.acting, amount });
                }
                AttackEffect::ClearDefenderConditions => if !effects_blocked { defender.conditions.clear_all(); },
                AttackEffect::MillSelf { count, even_prizes } => {
                    if !even_prizes || matches!(own.prizes.iter().flatten().count(), 2 | 4 | 6) {
                        for _ in 0..count.min(own.deck.len()) { let card = own.deck.pop_front().expect("card counted"); own.discard_card(card); }
                    }
                }
                AttackEffect::MillAttachSelf { count } => {
                    for _ in 0..count.min(own.deck.len()) {
                        let card = own.deck.pop_front().expect("card counted");
                        if self.rules.is_energy(&card) {
                            own.active.as_mut().expect("attacker exists").energy.push(card);
                        } else {
                            own.discard_card(card);
                        }
                    }
                }
                AttackEffect::ExtraPrizes { count } => if !effects_blocked {
                    defender.turn_markers.push(turn_rules::Marker {
                        rule: turn_rules::Rule::ExtraPrizes, amount: count, turn: self.turn, attack: index,
                    });
                },
                AttackEffect::DelayedExtraPrizes { count } => if !effects_blocked {
                    defender.turn_markers.retain(|marker| marker.rule != turn_rules::Rule::DelayedExtraPrizes);
                    defender.turn_markers.push(turn_rules::Marker {
                        rule: turn_rules::Rule::DelayedExtraPrizes, amount: count, turn: self.turn + 2, attack: index,
                    });
                },
                AttackEffect::SwapActiveCounters => {
                    let attacker = own.active.as_mut().expect("attacker exists");
                    if let Some(&selected) = selected_energy.first() {
                        lost_energy.push((self.acting, vec![attacker.energy.remove(selected)]));
                        if !effects_blocked {
                            std::mem::swap(&mut attacker.damage, &mut defender.damage);
                        }
                    }
                },
                AttackEffect::DevolveDefender => if !effects_blocked {
                    devolved_card = defender.devolve(false);
                },
                AttackEffect::DiscardBothActiveEnergy | AttackEffect::OptionalDualEnergy => {
                    let pending = dual_energy.as_ref().ok_or("dual Energy choices are absent")?;
                    if let Some(index) = pending.own {
                        let attacker = own.active.as_mut().expect("attacker exists");
                        lost_energy.push((self.acting, vec![attacker.energy.remove(index)]));
                    }
                    if !effects_blocked {
                        if let Some(index) = pending.opponent {
                            lost_energy.push((1 - self.acting, vec![defender.energy.remove(index)]));
                        }
                    }
                }
                AttackEffect::ShuffleHand { count, opponent } => hand_shuffles.push((count, opponent)),
                AttackEffect::TeamDraw { ref name } => {
                    let count = if let Some(name) = name { own.active.iter().chain(&own.bench).filter(|pokemon| self.rules.card_names.get(&pokemon.uid) == Some(name)).count() }
                        else { own.deck.extend(own.hand.drain(..)); self.random.shuffle(&mut own.deck); both_bench_count };
                    lifecycle::draw_cards(own, self.acting, count, events);
                }
                AttackEffect::CoinStatus { heads, tails } => if !effects_blocked && !status_protection[1] { defender.conditions.apply(if status_coin == Some(true) { heads } else { tails }); },
                AttackEffect::ClearSelfConditions => own.active.as_mut().expect("attacker exists").conditions.clear_all(),
                AttackEffect::Hand { .. } => {},
                AttackEffect::Counters { .. } => {},
                AttackEffect::SwitchSelf { .. } => {},
                AttackEffect::DiscardHandDraw { count } => {
                    let hand = std::mem::take(&mut own.hand);
                own.discard_cards(hand);
                    lifecycle::draw_cards(own, self.acting, count, events);
                }
                AttackEffect::DiscardDefender => discard_defender = !effects_blocked,
                AttackEffect::Draw { count } => {
                    lifecycle::draw_cards(own, self.acting, count, events);
                }
                AttackEffect::DrawToHand { count } => if chosen_attack_draw {
                    let draw = count.saturating_sub(own.hand.len());
                    lifecycle::draw_cards(own, self.acting, draw, events);
                },
                AttackEffect::CoinDraw { count } => {
                    if conditions::flip(&mut self.random, self.acting, events) {
                        lifecycle::draw_cards(own, self.acting, count, events);
                    }
                }
                AttackEffect::HealSelf { amount } => {
                    let attacker = own
                        .active
                        .as_mut()
                        .expect("attacking Pokémon was validated");
                    let actual = attacker.heal(amount, self.turn);
                    if actual > 0 {
                        events.push(Event::Healed {
                            side: self.acting,
                            target: Slot::Active,
                            amount: actual,
                        });
                    }
                }
                AttackEffect::HealBench { .. } => {
                    for &index in selected_heal {
                        let pokemon = &mut own.bench[index];
                        let amount = pokemon.heal(u16::MAX, self.turn);
                        if amount > 0 {
                            events.push(Event::Healed {
                                side: self.acting,
                                target: Slot::Bench { index },
                                amount,
                            });
                        }
                    }
                }
                AttackEffect::Recoil { amount } => {
                    let attacker = own
                        .active
                        .as_mut()
                        .expect("attacking Pokémon was validated");
                    attacker.damage = attacker.damage.saturating_add(amount);
                    events.push(Event::StatusDamage {
                        side: self.acting,
                        amount,
                    });
                }
                AttackEffect::RecoilOnTails { amount } => {
                    if recoil_on_tails {
                        let attacker = own
                            .active
                            .as_mut()
                            .expect("attacking Pokémon was validated");
                        attacker.damage = attacker.damage.saturating_add(amount);
                        events.push(Event::StatusDamage {
                            side: self.acting,
                            amount,
                        });
                    }
                }
                AttackEffect::ReduceDamage { amount } => {
                    let attacker = own.active.as_mut().expect("attacker remains in play");
                    attacker.guards.push(attack_effects::Guard {
                        turn: self.turn + 1,
                        reduction: amount,
                        prevent_damage: false,
                        prevent_effects: false,
                        basic_only: false,
                        attacker_filter: None,
                    });
                }
                AttackEffect::Protect {
                    coin,
                    prevent_effects,
                    basic_only,
                    attacker_filter,
                } => {
                    if !coin || conditions::flip(&mut self.random, self.acting, events) {
                        let attacker = own.active.as_mut().expect("attacker remains in play");
                        attacker.guards.push(attack_effects::Guard {
                            turn: self.turn + 1,
                            reduction: 0,
                            prevent_damage: true,
                            prevent_effects,
                            basic_only,
                            attacker_filter,
                        });
                    }
                }
                AttackEffect::DiscardEnergy { rule } => {
                    let owner = if rule.opponent {
                        1 - self.acting
                    } else {
                        self.acting
                    };
                    if !rule.opponent || !effects_blocked {
                        let slot = if rule.opponent {
                            &mut *defender
                        } else {
                            own.active.as_mut().expect("attacker remains in play")
                        };
                        let indices = if rule.units < 0 { discard_all.clone() } else { selected_energy.to_vec() };
                        lost_energy.push((
                            owner,
                            attack_effects::discard_attached_energy(slot, &indices),
                        ));
                    }
                }
                AttackEffect::ExtraTurn => self.extra_turn = true,
                AttackEffect::MagicCounters => {},
                AttackEffect::LockNextTurn if self.current_copied_attack.is_none() => {
                    own.active
                        .as_mut()
                        .expect("attacker remains in play")
                        .attack_lock = Some((index, self.turn + 2, attack.name.clone()));
                }
                AttackEffect::LockNextTurn => {},
                AttackEffect::LockAllNextTurn => {
                    own.active
                        .as_mut()
                        .expect("attacker remains in play")
                        .attack_lock = Some((usize::MAX, self.turn + 2, String::new()));
                }
                AttackEffect::LockDefenderRetreat => {
                    if !effects_blocked {
                        defender.retreat_lock = Some(self.turn + 1);
                    }
                }
                AttackEffect::MillOpponent { count } => {
                    mill_count = mill_count.saturating_add(count);
                }
                AttackEffect::Condition { status, coin } => {
                    let applies = !coin || conditions::flip(&mut self.random, self.acting, events);
                    if applies && !effects_blocked && !status_protection[1] {
                        defender.conditions.apply(status);
                    }
                }
            }
        }
        if let Some(card) = devolved_card { enemy.hand.push(card); }
        for _ in 0..add_opponent_prizes.min(enemy.deck.len()) {
            let uid = enemy.deck.pop_front().expect("opponent deck card was counted");
            let id = enemy.prizes.len();
            enemy.prizes.push(Some(uid.clone()));
            enemy.prize_ids.push(Some(id));
            enemy.prize_face_up.push(enemy.reveal_future_prizes);
            enemy.prize_order.push((id, uid));
        }
        if let Some(cards) = sleep_energy_shuffle { enemy.deck.extend(cards); self.random.shuffle(&mut enemy.deck); }
        if reset_prizes {
            for player in [&mut *own, &mut *enemy] {
                player.deck.extend(player.prize_order.drain(..).map(|(_, uid)| uid));
                self.random.shuffle(&mut player.deck);
                let count = 3.min(player.deck.len());
                player.prizes = player.deck.drain(..count).map(Some).collect();
                player.reset_prize_identity();
            }
        }
        lifecycle::draw_cards(enemy, 1 - self.acting, opponent_draw, events);
        for (count, opponent) in hand_shuffles {
            let player = if opponent { &mut *enemy } else { &mut *own };
            player.deck.extend(player.hand.drain(..)); self.random.shuffle(&mut player.deck);
            lifecycle::draw_cards(player, if opponent { 1 - self.acting } else { self.acting }, count, events);
        }
        for (owner, cards) in lost_energy {
            let player = if owner == self.acting {
                &mut *own
            } else {
                &mut *enemy
            };
            player.discard_cards(cards);
        }
        for (target, amount) in counters {
            let pokemon = enemy.slot_mut(target)?;
            pokemon.damage = pokemon.damage.saturating_add(amount);
            events.push(Event::Counters { side: self.acting, target, amount });
        }
        for _ in 0..mill_count.min(enemy.deck.len()) {
            let card = enemy.deck.pop_front().expect("card counted");
            enemy.discard_card(card);
        }
        if let Some(pending) = hand_effect { attack_hand::apply(pending, &self.rules, enemy, &mut self.random, 1 - self.acting, events); }
        let gust_occurred = selected_gust.is_some() && !effects_blocked;
        if let Some(bench) = selected_gust.filter(|_| !effects_blocked) {
            let pokemon = enemy.switch_active(bench, self.turn)?;
            events.push(Event::Switched { side: 1 - self.acting, pokemon });
        }
        if let Some(bench) = selected_switch.or(gust_switch) {
            let pokemon = own.switch_active_with_placement(bench, self.turn, true)?;
            events.push(Event::Switched { side: self.acting, pokemon });
        }
        if discard_defender {
            let removed = enemy.active.take().ok_or("defender slot is empty")?;
            enemy.discard_cards(removed.underneath);
            enemy.discard_card(removed.uid);
            enemy.discard_cards(removed.energy);
            enemy.discard_cards(removed.tool.into_iter().chain(removed.extra_tools));
            if !self.ongoing {
                self.after_prizes(events);
                return Ok(());
            }
        }
        if self.ongoing {
            self.random.clear_planned();
            if gust_occurred {
                if let Some((after_damage, statuses)) = gust_after {
                    let attacker = self.players[self.acting].active.as_ref().expect("attacker remains in play");
                    let hits = self.plan_gust_damage(attacker, after_damage);
                    let defender = self.players[1 - self.acting].active.as_ref().expect("replacement remains in play");
                    let blocked = self.attack_effects_blocked(attacker, defender, Slot::Active, 1 - self.acting)
                        || self.status_protected(1 - self.acting, Slot::Active);
                    for hit in hits { self.settle_hit(hit, events); }
                    if !blocked {
                        let defender = self.players[1 - self.acting].active.as_mut().expect("replacement remains in play");
                        for status in statuses { defender.conditions.apply(status); }
                    }
                }
            }
            if let Some(pending) = deck_arrangement { self.apply_deck_arrangement(pending); }
            if let Some(pending) = energy_transfer { self.apply_energy_transfer(pending, events)?; }
            if let Some(pending) = field_attachments { self.apply_field_attachments(&pending, true)?; }
            if let Some(pending) = field_motion { self.apply_field_motion(&pending, true, events)?; }
            if let Some(pending) = magic_counters { self.apply_magic_counters(&pending, events)?; }
            for hit in spread {
                self.settle_hit(hit, events);
            }
            if discard_stadium {
                if let Some(stadium) = self.stadium.take() { self.players[stadium.owner].discard_card(stadium.uid); }
                self.refresh_tool_suppression();
            }
            if let Some(zone) = selected_zone {
                let switch_bench = zone.switch_bench();
                let draw_to_hand = zone.draw_to_hand();
                self.resolve_zone_cards(&zone, events)?;
                if let Some(size) = draw_to_hand {
                    let player = &mut self.players[self.acting];
                    let draw = size.saturating_sub(player.hand.len());
                    lifecycle::draw_cards(player, self.acting, draw, events);
                }
                if let Some(bench) = switch_bench {
                    let pokemon = self.players[self.acting].switch_active(bench, self.turn)?;
                    events.push(Event::Switched {
                        side: self.acting,
                        pokemon,
                    });
                }
            }
            let rules = &self.rules;
            for player in &mut self.players {
                for slot in player.active.iter_mut().chain(&mut player.bench) {
                    slot.knocked_out_by_attack = slot.damage >= rules.hp(slot);
                }
            }
            self.pending_energy_evolution = None;
            if !self.start_bench_limit_cleanup(true) { self.complete_turn(events); }
            return Ok(());
        }
        if !knocked_out {
            self.finish_turn(events);
            return Ok(());
        }
        let knockout = match target {
            Slot::Active => enemy.active.take().ok_or("knockout slot is empty")?,
            Slot::Bench { index } => enemy.bench.remove(index),
        };
        let prizes = defense.prize_count();
        events.push(Event::Knockout {
            side: 1 - self.acting,
            pokemon: knockout.uid.clone(),
            prizes,
        });
        enemy.discard_cards(knockout.underneath);
        enemy.discard_card(knockout.uid);
        enemy.discard_cards(knockout.energy);
        let available = own.prizes.iter().filter(|card| card.is_some()).count();
        self.phase = Phase::TakePrize {
            remaining: prizes.min(available),
        };
        Ok(())
    }

    fn after_prizes(&mut self, events: &mut Vec<Event>) {
        let enemy = &self.players[1 - self.acting];
        if enemy.active.is_some() {
            self.finish_turn(events);
        } else if enemy.bench.is_empty() {
            self.win(WinReason::NoPokemon, events);
        } else {
            self.phase = Phase::Promote;
        }
    }

    fn win(&mut self, reason: WinReason, events: &mut Vec<Event>) {
        self.win_for(self.acting, reason, events);
    }

    fn win_for(&mut self, side: usize, reason: WinReason, events: &mut Vec<Event>) {
        self.phase = Phase::Won { side, reason };
        events.push(Event::Won { side, reason });
    }

    fn finish_turn(&mut self, events: &mut Vec<Event>) {
        let side = if self.ongoing && std::mem::take(&mut self.extra_turn) { self.acting } else { 1 - self.acting };
        let player = &mut self.players[side];
        if let Some(card) = player.deck.pop_front() {
            player.hand.push(card);
            events.push(Event::Draw { side, count: 1 });
            if self.ongoing {
                self.begin_turn(side);
            } else {
                self.phase = Phase::TurnComplete;
            }
        } else {
            let winner = 1 - side;
            if self.ongoing {
                self.begin_turn(side);
            }
            self.win_for(winner, WinReason::DeckOut, events);
        }
    }
}

#[derive(Debug, Serialize)]
#[serde(tag = "status", rename_all = "snake_case")]
pub enum Response {
    Ok {
        initial_legal_actions: Vec<Action>,
        steps: Vec<Step>,
    },
    Error {
        message: String,
    },
}

/// Stable one-call contract used by both hosts. Unsupported input fails before a result is returned.
pub fn replay_json(input: &str) -> Response {
    let run = || -> Result<Response, String> {
        let replay: Replay = serde_json::from_str(input).map_err(|error| error.to_string())?;
        let mut battle = Battle::start(Arc::new(replay.rules), replay.initial, replay.schema)?;
        let initial_legal_actions = battle.legal_actions()?;
        let steps = replay
            .actions
            .into_iter()
            .enumerate()
            .map(|(index, action)| {
                battle
                    .apply(action)
                    .map_err(|error| format!("action {index}: {error}"))
            })
            .collect::<Result<Vec<_>, _>>()?;
        Ok(Response::Ok {
            initial_legal_actions,
            steps,
        })
    };
    match run() {
        Ok(response) => response,
        Err(message) => Response::Error { message },
    }
}
