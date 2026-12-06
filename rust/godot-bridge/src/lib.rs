mod search_state;

use godot::prelude::*;
use ptcg_battle_core::{damage, energy, planner};

struct PtcgExtension;

#[gdextension]
unsafe impl ExtensionLibrary for PtcgExtension {}

#[derive(GodotClass)]
#[class(base = RefCounted, init)]
struct PtcgReplayBridge {
    base: Base<RefCounted>,
}

#[godot_api]
impl PtcgReplayBridge {
    #[func]
    fn replay_json(&self, input: GString) -> GString {
        let output = ptcg_battle_core::replay_json(&input.to_string());
        let encoded = serde_json::to_string(&output).expect("response serialization");
        GString::from(&encoded)
    }
}

#[derive(GodotClass)]
#[class(base = RefCounted, init)]
struct PtcgV21Planner {
    base: Base<RefCounted>,
}

#[godot_api]
impl PtcgV21Planner {
    #[func]
    fn choose(&self, host: Gd<RefCounted>, root: Variant, actions: Array<Variant>) -> i64 {
        let actions = actions.iter_shared().collect::<Vec<_>>();
        planner::choose(&mut GodotRules { host }, &root, &actions).map_or(-1, |index| index as i64)
    }
}

struct GodotRules {
    host: Gd<RefCounted>,
}

impl planner::Rules for GodotRules {
    type Position = Variant;
    type Action = Variant;

    fn turn(&mut self, position: &Variant) -> planner::Turn {
        match self
            .host
            .call("search_turn", std::slice::from_ref(position))
            .to::<i64>()
        {
            0 => planner::Turn::Finished,
            1 => planner::Turn::Blocked,
            _ => planner::Turn::Play,
        }
    }

    fn maximizing(&mut self, position: &Variant) -> bool {
        self.host
            .call("search_maximizing", std::slice::from_ref(position))
            .to::<bool>()
    }

    fn actions(&mut self, position: &Variant) -> Vec<Variant> {
        self.host
            .call("search_actions", std::slice::from_ref(position))
            .to::<Array<Variant>>()
            .iter_shared()
            .collect()
    }

    fn successor(&mut self, position: &Variant, action: &Variant) -> Option<Variant> {
        let child = self
            .host
            .call("search_successor", &[position.clone(), action.clone()]);
        (!child.is_nil()).then_some(child)
    }

    fn evaluate(&mut self, position: &Variant) -> f64 {
        self.host
            .call("evaluate", std::slice::from_ref(position))
            .to::<f64>()
    }

    fn dispose(&mut self, position: Variant) {
        let mut position = position.to::<Gd<RefCounted>>();
        position.call("dispose", &[]);
    }
}

#[derive(GodotClass)]
#[class(base = RefCounted, init)]
struct PtcgAttackEnergy {
    base: Base<RefCounted>,
}

#[godot_api]
impl PtcgAttackEnergy {
    #[func]
    fn can_pay(
        &self,
        cost: GString,
        types: Array<PackedStringArray>,
        counts: PackedInt64Array,
    ) -> bool {
        if types.len() != counts.len() {
            return false;
        }
        let cost = cost
            .to_string()
            .chars()
            .map(|c| c.to_string())
            .collect::<Vec<_>>();
        let mut pools = types
            .iter_shared()
            .zip(counts.as_slice())
            .map(|(types, &amount)| energy::EnergyPool {
                types: types.as_slice().iter().map(ToString::to_string).collect(),
                amount,
            })
            .collect::<Vec<_>>();
        energy::can_pay(&cost, &mut pools, &"C".to_owned(), &"ANY".to_owned())
    }
}

#[derive(GodotClass)]
#[class(base = RefCounted, init)]
struct PtcgDamageCalculator {
    base: Base<RefCounted>,
}

#[godot_api]
impl PtcgDamageCalculator {
    #[func]
    fn calculate(
        &self,
        printed: GString,
        attack_modifier: i64,
        attacker_modifier: i64,
        defender_modifier: i64,
        weakness: GString,
        resistance: GString,
    ) -> i64 {
        damage::calculate(
            &printed.to_string(),
            attack_modifier,
            attacker_modifier,
            defender_modifier,
            &weakness.to_string(),
            &resistance.to_string(),
        )
    }
}

/// One Godot-facing native battle. All command validation and mutation live in battle-core.
#[derive(GodotClass)]
#[class(base = RefCounted, init)]
struct PtcgBattle {
    base: Base<RefCounted>,
    session: ptcg_battle_core::Session,
}

#[godot_api]
impl PtcgBattle {
    #[func]
    fn command(&mut self, input: GString) -> GString {
        GString::from(&self.session.command(&input.to_string()))
    }
}
