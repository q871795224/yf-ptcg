//! Copies the rule engine's search state while preserving object identity within each branch.

use godot::classes::{Object, Script};
use godot::obj::InstanceId;
use godot::prelude::*;
use std::collections::HashMap;

#[derive(GodotClass)]
#[class(base = RefCounted, init)]
pub struct PtcgSearchState {
    base: Base<RefCounted>,
    settings: Option<CopySettings>,
}

struct CopySettings {
    card: Variant,
    slot: Variant,
    player: Variant,
    constructor: StringName,
    card_data: StringName,
    instance_id: StringName,
    owner_index: StringName,
    face_up: StringName,
    state_fields: Vec<StringName>,
    hidden: Variant,
    root_side: i64,
}

#[godot_api]
impl PtcgSearchState {
    #[func]
    fn configure(
        &mut self,
        card: Gd<Script>,
        slot: Gd<Script>,
        player: Gd<Script>,
        state_fields: Array<StringName>,
        hidden: Variant,
        root_side: i64,
    ) {
        self.settings = Some(CopySettings {
            card: card.to_variant(),
            slot: slot.to_variant(),
            player: player.to_variant(),
            constructor: StringName::from("new"),
            card_data: StringName::from("card_data"),
            instance_id: StringName::from("instance_id"),
            owner_index: StringName::from("owner_index"),
            face_up: StringName::from("face_up"),
            state_fields: state_fields.iter_shared().collect(),
            hidden,
            root_side,
        });
    }

    #[func]
    fn copy_state(
        &self,
        source: Gd<Object>,
        mut target: Gd<Object>,
        random_port: Variant,
        live: bool,
        sample: AnyArray,
    ) {
        let Some(settings) = &self.settings else {
            godot_error!("Search state factories were not configured");
            return;
        };
        let mut copy = StateCopy {
            settings,
            seen: HashMap::with_capacity(128),
        };
        let mut players = VarArray::new();
        for (side, player) in source
            .get("players")
            .to::<AnyArray>()
            .iter_shared()
            .enumerate()
        {
            let own = side as i64 == settings.root_side;
            let mut sampled = sample.iter_shared();
            let source_player = player.to::<Gd<Object>>();
            let target_player =
                copy.player(&source_player, side, &random_port, own, live, &mut sampled);
            players.push(&target_player.to_variant());
        }
        target
            .get("players")
            .call("assign", &[players.to_variant()]);
        target.set(
            "stadium_card",
            &copy.card(&source.get("stadium_card"), false),
        );

        for player in source.get("players").to::<AnyArray>().iter_shared() {
            let field = player.call("get_all_pokemon", &[]).to::<AnyArray>();
            for slot in field.iter_shared() {
                let mut cloned = copy.seen[&slot.object_id().unwrap()].to::<Gd<Object>>();
                cloned.set(
                    "effects",
                    &copy.value(&slot.to::<Gd<Object>>().get("effects")),
                );
            }
        }
        for name in &settings.state_fields {
            target.set(name, &copy.value(&source.get(name)));
        }
        target.set(
            "shared_turn_flags",
            &copy.value(&source.get("shared_turn_flags")),
        );
    }
}

struct StateCopy<'a> {
    settings: &'a CopySettings,
    seen: HashMap<InstanceId, Variant>,
}

impl StateCopy<'_> {
    fn player(
        &mut self,
        source: &Gd<Object>,
        side: usize,
        random_port: &Variant,
        own: bool,
        live: bool,
        sample: &mut impl Iterator<Item = Variant>,
    ) -> Gd<Object> {
        let mut player = self.create(&self.settings.player);
        player.set("player_index", &(side as i64).to_variant());
        player.set("random_event_port", random_port);
        player.set("shuffle_count", &source.get("shuffle_count"));
        player.set("active_pokemon", &self.slot(&source.get("active_pokemon")));

        let bench: VarArray = source
            .get("bench")
            .to::<AnyArray>()
            .iter_shared()
            .map(|slot| self.slot(&slot))
            .collect();
        player.get("bench").call("assign", &[bench.to_variant()]);

        // Deck and prize layout are visited before the live prize array so aliasing
        // preserves sampled identities. Empty prize slots consume no sample.
        for (zone, masked) in [
            ("hand", !own),
            ("deck", live),
            ("prize_layout", live),
            ("prizes", live),
            ("discard_pile", false),
            ("lost_zone", false),
        ] {
            let cards: VarArray = source
                .get(zone)
                .to::<AnyArray>()
                .iter_shared()
                .map(|card| {
                    let cloned = self.card(&card, masked);
                    if own
                        && live
                        && matches!(zone, "deck" | "prize_layout")
                        && !cloned.is_nil()
                        && let Some(data) = sample.next()
                    {
                        cloned
                            .to::<Gd<Object>>()
                            .set(&self.settings.card_data, &data);
                    }
                    cloned
                })
                .collect();
            player.get(zone).call("assign", &[cards.to_variant()]);
        }
        player
    }

    fn card(&mut self, card: &Variant, masked: bool) -> Variant {
        let Some(id) = card.object_id() else {
            return Variant::nil();
        };
        if let Some(cloned) = self.seen.get(&id) {
            return cloned.clone();
        }
        let card = card.to::<Gd<Object>>();
        let mut cloned = self.create(&self.settings.card);
        cloned.set(
            &self.settings.card_data,
            &if masked {
                self.settings.hidden.clone()
            } else {
                card.get(&self.settings.card_data)
            },
        );
        cloned.set(
            &self.settings.instance_id,
            &card.get(&self.settings.instance_id),
        );
        cloned.set(
            &self.settings.owner_index,
            &card.get(&self.settings.owner_index),
        );
        cloned.set(
            &self.settings.face_up,
            &(!masked && card.get(&self.settings.face_up).to::<bool>()).to_variant(),
        );
        let cloned = cloned.to_variant();
        self.seen.insert(id, cloned.clone());
        cloned
    }

    fn slot(&mut self, slot: &Variant) -> Variant {
        let Some(id) = slot.object_id() else {
            return Variant::nil();
        };
        let source = slot.to::<Gd<Object>>();
        let mut target = self.create(&self.settings.slot);
        for zone in ["pokemon_stack", "attached_energy", "attached_tools"] {
            let cards: VarArray = source
                .get(zone)
                .to::<AnyArray>()
                .iter_shared()
                .map(|card| self.card(&card, false))
                .collect();
            target.get(zone).call("assign", &[cards.to_variant()]);
        }
        for field in [
            "damage_counters",
            "turn_played",
            "turn_evolved",
            "top_card_order",
            "active_order",
        ] {
            target.set(field, &source.get(field));
        }
        target.set(
            "status_conditions",
            &source
                .get("status_conditions")
                .to::<AnyDictionary>()
                .duplicate_shallow()
                .to_variant(),
        );
        let target = target.to_variant();
        self.seen.insert(id, target.clone());
        target
    }

    fn value(&self, value: &Variant) -> Variant {
        match value.get_type() {
            VariantType::DICTIONARY => {
                let mut result = VarDictionary::new();
                for (key, item) in value.to::<AnyDictionary>().iter_shared() {
                    if matches!(
                        key.get_type(),
                        VariantType::STRING | VariantType::STRING_NAME
                    ) && key.stringify() == "_draw_effect_processor"
                    {
                        continue;
                    }
                    result.set(&self.value(&key), &self.value(&item));
                }
                result.to_variant()
            }
            VariantType::ARRAY => {
                let source = value.to::<AnyArray>();
                let items: VarArray = source.iter_shared().map(|item| self.value(&item)).collect();
                let copy = source.duplicate_shallow().to_variant();
                copy.call("assign", &[items.to_variant()]);
                copy
            }
            VariantType::OBJECT => {
                if let Some(copy) = value.object_id().and_then(|id| self.seen.get(&id)) {
                    copy.clone()
                } else if value.object_id().is_some() {
                    let script = value.call("get_script", &[]);
                    if script == self.settings.card || script == self.settings.slot {
                        return Variant::nil();
                    }
                    value.clone()
                } else {
                    Variant::nil()
                }
            }
            _ => value.clone(),
        }
    }

    fn create(&self, script: &Variant) -> Gd<Object> {
        script.call(&self.settings.constructor, &[]).to()
    }
}
