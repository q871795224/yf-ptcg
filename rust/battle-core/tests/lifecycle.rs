use ptcg_battle_core::Session;
use serde_json::{Value, json};

fn command(session: &mut Session, command: Value) -> Value {
    serde_json::from_str(&session.command(&command.to_string())).unwrap()
}

#[test]
fn the_first_player_can_use_only_attacks_with_the_printed_exception() {
    let ordered: Value = serde_json::from_str(include_str!("data/ordered-match.json")).unwrap();
    let mut rules = ordered["rules"].clone();
    rules["pokemon"]["CSM1DC_028"]["attacks"] = json!([
        {"cost": [], "damage": {"kind":"fixed", "amount": 10}, "target":"active"},
        {"cost": [], "damage": {"kind":"fixed", "amount": 10}, "target":"active", "allow_first_turn":true}
    ]);
    let player = |uid| json!({
        "active":{"uid":uid,"damage":0,"energy":[]}, "bench":[], "hand":[],
        "deck":["CSM1DC_FIR"], "prizes":["CSM1DC_FIR"], "discard":[]
    });
    let mut session = Session::default();
    let opened = command(&mut session, json!({"kind":"start", "config":{
        "schema":2, "rules":rules, "initial":{"acting_side":0, "first_side":0, "turn":1,
            "players":[player("CSM1DC_028"), player("CSM1DC_001")]}
    }}));
    let attack = |index| json!({"kind":"attack","index":index,"target":{"kind":"active"}});
    let legal = opened["position"]["legal_actions"].as_array().unwrap();
    assert!(!legal.contains(&attack(0)));
    assert!(legal.contains(&attack(1)));
    let outcome = command(&mut session, json!({"kind":"act", "side":0, "action":attack(1)}));
    assert_eq!(outcome["position"]["board"][1]["active"]["damage"], 20);
}

#[test]
fn an_ability_that_attaches_energy_from_hand_offers_energy_evolution() {
    let ordered: Value = serde_json::from_str(include_str!("data/ordered-match.json")).unwrap();
    let mut rules = ordered["rules"].clone();
    rules["pokemon"]["CSM1DC_028"]["ability"] = json!({"kind":"energy_evolution"});
    rules["pokemon"]["CSM1DC_001"]["ability"] = json!({
        "kind":"zone", "trigger":"normal", "once":true,
        "rule":{"supporter":false,"source":"hand","destination":"attach","limit":1,
            "filter":{"type":"R","card_type":["basic_energy"]},"field":"all"}
    });
    rules["card_kinds"] = json!({"CSM1DC_FIR":"basic_energy", "CSM1DC_029":"pokemon"});
    let slot = |uid| json!({"uid":uid,"damage":0,"energy":[]});
    let own = json!({"active":slot("CSM1DC_028"),"bench":[slot("CSM1DC_001")],
        "hand":["CSM1DC_FIR"],"deck":["CSM1DC_029"],"prizes":["CSM1DC_FIR"],"discard":[]});
    let enemy = json!({"active":slot("CSM1DC_001"),"bench":[],
        "hand":[],"deck":["CSM1DC_FIR"],"prizes":["CSM1DC_FIR"],"discard":[]});
    let mut session = Session::default();
    let opened = command(&mut session, json!({"kind":"start", "config":{
        "schema":2,"rules":rules,"initial":{"acting_side":0, "first_side":0, "turn":3,
            "players":[own,enemy]}
    }}));
    assert_eq!(opened["status"], "ok", "{opened}");
    let act = |action| json!({"kind":"act", "side":0, "action":action});
    for action in [
        json!({"kind":"activate_ability","source":{"kind":"bench","index":0},"index":0}),
        json!({"kind":"select_zone","index":0}),
        json!({"kind":"confirm_zone"}),
    ] {
        let result = command(&mut session, act(action));
        assert_eq!(result["status"], "ok", "{result}");
    }
    let attached = command(&mut session, act(json!({"kind":"assign_zone","target":{"kind":"active"}})));
    assert_eq!(attached["position"]["phase"]["kind"], "energy_evolution_choice", "{attached}");
    let accepted = command(&mut session, act(json!({"kind":"choose_energy_evolution","use_ability":true})));
    assert_eq!(accepted["position"]["zone"]["eligible"], json!([0]), "{accepted}");
}

#[test]
fn victory_star_replays_the_chosen_coin_group_without_extra_random_draws() {
    let ordered: Value = serde_json::from_str(include_str!("data/ordered-match.json")).unwrap();
    let mut rules = ordered["rules"].clone();
    rules["pokemon"]["CSM1DC_001"]["passive"] = json!({"kind":"victory_star"});
    rules["pokemon"]["CSM1DC_028"]["hp"] = json!(500);
    rules["pokemon"]["CSM1DC_028"]["attacks"][0] = json!({
        "cost":[], "damage":{"kind":"coin", "base":0, "per_heads":20, "count":2},
        "coin_plan":[{"kind":"fixed", "count":2}], "target":"active"
    });
    let player = |with_victini| json!({
        "active":{"uid":"CSM1DC_028", "damage":0, "energy":[]},
        "bench":if with_victini { vec![json!({"uid":"CSM1DC_001", "damage":0, "energy":[]})] } else { vec![] },
        "hand":[], "deck":["CSM1DC_FIR", "CSM1DC_FIR"], "prizes":["CSM1DC_FIR"], "discard":[]
    });
    let start = json!({"kind":"start", "config":{"schema":2, "rules":rules, "initial":{
        "seed":0, "acting_side":0, "first_side":0, "turn":3, "players":[player(true), player(false)]
    }}});
    let act = |action| json!({"kind":"act", "side":0, "action":action});
    for reroll in [false, true] {
        let mut session = Session::default();
        assert_eq!(command(&mut session, start.clone())["status"], "ok");
        let choice = command(&mut session, act(json!({"kind":"attack", "index":0, "target":{"kind":"active"}})));
        assert_eq!(choice["position"]["phase"]["kind"], "victory_choice", "{choice}");
        assert_eq!(choice["position"]["random_events"], 2);
        let checkpoint = command(&mut session, json!({"kind":"checkpoint"}));
        let mut restored = Session::default();
        assert_eq!(command(&mut restored, json!({"kind":"restore", "checkpoint":checkpoint["checkpoint"]}))["position"], choice["position"]);
        let selected = command(&mut session, act(json!({"kind":"choose_victory_star", "reroll":reroll})));
        assert_eq!(command(&mut restored, act(json!({"kind":"choose_victory_star", "reroll":reroll})))["position"], selected["position"]);
        let final_view = if reroll {
            assert_eq!(selected["position"]["phase"]["kind"], "victory_result");
            assert_eq!(selected["position"]["random_events"], 4);
            let results = selected["position"]["victory_coins"].as_array().unwrap().clone();
            let finished = command(&mut session, act(json!({"kind":"confirm_victory_star"})));
            assert_eq!(command(&mut restored, act(json!({"kind":"confirm_victory_star"})))["position"], finished["position"]);
            (finished, results, 4)
        } else {
            (selected, choice["position"]["victory_coins"].as_array().unwrap().clone(), 2)
        };
        assert_eq!(final_view.0["position"]["random_events"], final_view.2);
        assert_eq!(final_view.0["position"]["board"][1]["active"]["damage"],
                   json!(20 * final_view.1.iter().filter(|coin| **coin == json!(true)).count()));
    }
}

#[test]
fn counter_catcher_requires_more_prizes_and_restores_the_pending_choice() {
    let ordered: Value = serde_json::from_str(include_str!("data/ordered-match.json")).unwrap();
    let mut rules = ordered["rules"].clone();
    rules["trainers"] = json!({"catcher":{"kind":"field_switch", "rule":{
        "both":false, "opponent_chooses":false, "supporter":false, "prize_deficit":true
    }}});
    let slot = |uid| json!({"uid":uid, "damage":0, "energy":[]});
    let start = |own_prizes: usize, opponent_prizes: usize, bench: bool| {
        json!({
            "kind":"start", "config":{"schema":2, "rules":rules, "initial":{
                "acting_side":0,"first_side":0,"turn":5,"players":[
                    {"active":slot("CSM1DC_028"),"bench":[],"hand":["catcher"],
                     "deck":["CSM1DC_FIR"],"prizes":vec!["CSM1DC_FIR";own_prizes],"discard":[]},
                    {"active":slot("CSM1DC_028"),"bench":if bench {vec![slot("CSM1DC_001")]} else {vec![]},
                     "hand":[],"deck":["CSM1DC_FIR"],"prizes":vec!["CSM1DC_FIR";opponent_prizes],"discard":[]}
                ]}}
        })
    };
    let play = json!({"kind":"play_trainer","uid":"catcher","target":null});
    for (own, enemy, bench, allowed) in [
        (2, 1, true, true),
        (1, 1, true, false),
        (1, 2, true, false),
        (2, 1, false, false),
    ] {
        let mut session = Session::default();
        let result = command(&mut session, start(own, enemy, bench));
        assert_eq!(result["status"], "ok", "{result}");
        assert_eq!(
            result["position"]["legal_actions"]
                .as_array()
                .unwrap()
                .contains(&play),
            allowed
        );
    }
    let mut session = Session::default();
    command(&mut session, start(2, 1, true));
    let act = |action| json!({"kind":"act","side":0,"action":action});
    let pending = command(&mut session, act(play));
    assert_eq!(pending["position"]["phase"]["kind"], "trainer_field_switch");
    let saved = command(&mut session, json!({"kind":"checkpoint"}));
    let mut restored = Session::default();
    assert_eq!(
        command(
            &mut restored,
            json!({"kind":"restore","checkpoint":saved["checkpoint"]})
        )["position"],
        pending["position"]
    );
    let choice = act(json!({"kind":"choose_switch_bench","bench":0}));
    let result = command(&mut session, choice.clone());
    assert_eq!(
        command(&mut restored, choice)["position"],
        result["position"]
    );
    assert_eq!(
        result["position"]["board"][1]["active"]["uid"],
        "CSM1DC_001"
    );
    assert_eq!(
        result["position"]["board"][0]["discard"],
        json!(["catcher"])
    );
}

#[test]
fn memory_changes_only_silvally_gx_and_applies_weakness() {
    let ordered: Value = serde_json::from_str(include_str!("data/ordered-match.json")).unwrap();
    for (name, expected) in [("银伴战兽GX", 60), ("其他宝可梦", 30)] {
        let mut rules = ordered["rules"].clone();
        rules["card_names"] = json!({"CSM1DC_028":name});
        rules["tools"] = json!({"memory":{"kind":"memory", "element":"P"}});
        rules["pokemon"]["CSM1DC_028"]["attacks"][0] = json!({
            "cost":[], "damage":{"kind":"fixed", "amount":30}, "target":"active"
        });
        rules["pokemon"]["CSM1DC_001"]["weakness"] = json!("P");
        let player = |active: &str, hand: Vec<&str>| {
            json!({
                "active":{"uid":active, "damage":0, "energy":[]}, "bench":[], "hand":hand,
                "deck":["CSM1DC_FIR", "CSM1DC_FIR"], "prizes":["CSM1DC_FIR"], "discard":[]
            })
        };
        let mut session = Session::default();
        let started = command(
            &mut session,
            json!({"kind":"start", "config":{
                "schema":2, "rules":rules, "initial":{"acting_side":0,"first_side":0,"turn":3,
                    "players":[player("CSM1DC_028", vec!["memory"]), player("CSM1DC_001", vec![])]}
            }}),
        );
        assert_eq!(started["status"], "ok", "{started}");
        let attached = command(
            &mut session,
            json!({"kind":"act", "side":0, "action":{
                "kind":"attach_tool", "uid":"memory", "target":{"kind":"active"}
            }}),
        );
        assert_eq!(attached["status"], "ok", "{attached}");
        let attacked = command(
            &mut session,
            json!({"kind":"act", "side":0, "action":{
                "kind":"attack", "index":0, "target":{"kind":"active"}
            }}),
        );
        assert_eq!(attacked["status"], "ok", "{attacked}");
        assert_eq!(
            attacked["position"]["board"][1]["active"]["damage"],
            expected
        );
    }
}

#[test]
fn beast_ring_checks_prizes_and_attaches_only_to_one_ultra_beast() {
    let ordered: Value = serde_json::from_str(include_str!("data/ordered-match.json")).unwrap();
    let mut rules = ordered["rules"].clone();
    rules["pokemon"]["CSM1DC_001"]["ultra_beast"] = json!(true);
    rules["card_kinds"] = json!({"CSM1DC_FIR":"basic_energy", "CSM1DC_GRA":"basic_energy"});
    rules["zone_trainers"] = json!({"ring":{
        "supporter":false, "source":"deck", "destination":"attach", "limit":2,
        "field":"one_field", "target_ultra_beast":true, "opponent_prizes":[3,4],
        "filter":{"card_type":["basic_energy"]}
    }});
    let active = json!({"uid":"CSM1DC_028", "damage":0, "energy":[]});
    let beast = json!({"uid":"CSM1DC_001", "damage":0, "energy":[]});
    let start = |count: usize, has_beast: bool| {
        json!({"kind":"start", "config":{
            "schema":2, "rules":rules, "initial":{"acting_side":0, "first_side":0, "turn":3,
                "players":[
                    {"active":active, "bench":if has_beast { vec![beast.clone()] } else { vec![] },
                     "hand":["ring"], "deck":["CSM1DC_FIR", "CSM1DC_GRA"],
                     "prizes":["CSM1DC_FIR"], "discard":[]},
                    {"active":active, "bench":[], "hand":[], "deck":["CSM1DC_FIR"],
                     "prizes":vec!["CSM1DC_FIR"; count], "discard":[]}
                ]}
        }})
    };
    let play = json!({"kind":"play_trainer", "uid":"ring", "target":null});
    for (count, has_beast, allowed) in [
        (2, true, false),
        (3, true, true),
        (4, true, true),
        (5, true, false),
        (3, false, false),
    ] {
        let mut session = Session::default();
        let result = command(&mut session, start(count, has_beast));
        assert_eq!(result["status"], "ok", "{result}");
        assert_eq!(
            result["position"]["legal_actions"]
                .as_array()
                .unwrap()
                .contains(&play),
            allowed
        );
    }
    let mut session = Session::default();
    command(&mut session, start(3, true));
    let act = |action| json!({"kind":"act", "side":0, "action":action});
    let selected = command(&mut session, act(play));
    assert_eq!(selected["position"]["zone"]["eligible"], json!([0, 1]));
    command(&mut session, act(json!({"kind":"select_zone", "index":0})));
    command(&mut session, act(json!({"kind":"select_zone", "index":1})));
    let choose_target = command(&mut session, act(json!({"kind":"confirm_zone"})));
    assert_eq!(
        choose_target["position"]["legal_actions"],
        json!([
            {"kind":"assign_zone", "target":{"kind":"bench", "index":0}}
        ])
    );
    let result = command(
        &mut session,
        act(json!({"kind":"assign_zone", "target":{"kind":"bench", "index":0}})),
    );
    assert_eq!(
        result["position"]["board"][0]["bench"][0]["energy"],
        json!(["CSM1DC_FIR", "CSM1DC_GRA"])
    );
    assert_eq!(result["position"]["board"][0]["discard"], json!(["ring"]));
}

#[test]
fn beast_ball_swaps_a_hidden_prize_or_discards_and_shuffles() {
    let ordered: Value = serde_json::from_str(include_str!("data/ordered-match.json")).unwrap();
    let mut rules = ordered["rules"].clone();
    rules["pokemon"]["CSM1DC_001"]["ultra_beast"] = json!(true);
    rules["trainers"] = json!({"ball":{"kind":"beast_ball"}});
    let player = json!({
        "active":{"uid":"CSM1DC_028", "damage":0, "energy":[]}, "bench":[],
        "hand":["ball","ball"], "deck":["CSM1DC_FIR"],
        "prizes":["CSM1DC_FIR",null,"CSM1DC_001","CSM1DC_GRA"], "discard":[]
    });
    let opponent = json!({
        "active":{"uid":"CSM1DC_028", "damage":0, "energy":[]}, "bench":[],
        "hand":[], "deck":["CSM1DC_FIR"], "prizes":["CSM1DC_FIR"], "discard":[]
    });
    let config = json!({"schema":2,"rules":rules,"initial":{
        "acting_side":0,"first_side":0,"turn":3,"players":[player,opponent]
    }});
    let act = |action| json!({"kind":"act", "side":0, "action":action});
    let play = json!({"kind":"play_trainer", "uid":"ball", "target":null});
    for choice in [Some(2), None] {
        let mut session = Session::default();
        let start = command(&mut session, json!({"kind":"start", "config":config}));
        assert_eq!(start["status"], "ok", "{start}");
        assert!(start["position"].get("beast_ball").is_none());
        let pending = command(&mut session, act(play.clone()));
        assert_eq!(
            pending["position"]["beast_ball"]["slots"],
            json!(["CSM1DC_FIR", null, "CSM1DC_001", "CSM1DC_GRA"])
        );
        assert!(
            pending["position"]["legal_actions"]
                .as_array()
                .unwrap()
                .contains(&json!({"kind":"choose_beast_prize", "slot":2}))
        );
        let invalid = command(
            &mut session,
            act(json!({"kind":"choose_beast_prize", "slot":0})),
        );
        assert_eq!(invalid["status"], "error");
        assert_eq!(
            command(&mut session, json!({"kind":"position"}))["position"],
            pending["position"]
        );
        let saved = command(&mut session, json!({"kind":"checkpoint"}));
        let mut restored = Session::default();
        assert_eq!(
            command(
                &mut restored,
                json!({"kind":"restore", "checkpoint":saved["checkpoint"]})
            )["position"],
            pending["position"]
        );
        let choose = act(json!({"kind":"choose_beast_prize", "slot":choice}));
        let result = command(&mut session, choose.clone());
        assert_eq!(
            command(&mut restored, choose)["position"],
            result["position"]
        );
        assert_eq!(result["position"]["random_events"], 1);
        assert!(result["position"].get("beast_ball").is_none());
        assert_eq!(
            result["position"]["board"][0]["discard"],
            if choice.is_some() {
                json!([])
            } else {
                json!(["ball"])
            }
        );
        assert_eq!(
            result["position"]["board"][0]["hand_count"],
            if choice.is_some() { 2 } else { 1 }
        );
        let reopened = command(&mut session, act(play.clone()));
        let slots = reopened["position"]["beast_ball"]["slots"]
            .as_array()
            .unwrap();
        assert_eq!(slots[1], Value::Null);
        let mut actual: Vec<_> = slots.iter().filter_map(Value::as_str).collect();
        actual.sort_unstable();
        let mut expected = if choice.is_some() {
            vec!["CSM1DC_FIR", "CSM1DC_GRA", "ball"]
        } else {
            vec!["CSM1DC_FIR", "CSM1DC_GRA", "CSM1DC_001"]
        };
        expected.sort_unstable();
        assert_eq!(actual, expected);
    }
}

#[test]
fn attack_coin_recoil_and_spread_filter_follow_the_card_effects() {
    let ordered: Value = serde_json::from_str(include_str!("data/ordered-match.json")).unwrap();
    let mut rules = ordered["rules"].clone();
    rules["pokemon"]["CSM1DC_028"]["attacks"] = json!([
        {"cost":[], "damage":{"kind":"fixed","amount":30}, "target":"active",
         "effects":[{"kind":"recoil_on_tails","amount":50}]},
        {"cost":[], "damage":{"kind":"fixed","amount":0}, "target":"active",
         "no_printed_damage":true, "spread":{"scope":"opponent_field_all","amount":20,"target_with_energy":true}}
    ]);
    let slot = |uid: &str, energy: Vec<&str>| json!({"uid":uid,"damage":0,"energy":energy});
    let own = json!({"active":slot("CSM1DC_028",vec![]),"bench":[],"hand":[],
                     "deck":["CSM1DC_FIR"],"prizes":["CSM1DC_FIR"],"discard":[]});
    let enemy = json!({"active":slot("CSM1DC_001",vec![]),
        "bench":[slot("CSM1DC_028",vec!["CSM1DC_FIR"]),slot("CSM1DC_028",vec![])],
        "hand":[],"deck":["CSM1DC_FIR"],"prizes":["CSM1DC_FIR"],"discard":[]});
    let config = json!({"schema":2,"rules":rules,"initial":{
        "acting_side":0,"first_side":0,"turn":3,"players":[own,enemy]
    }});
    for index in 0..=1 {
        let mut session = Session::default();
        let started = command(&mut session, json!({"kind":"start","config":config}));
        assert_eq!(started["status"], "ok", "{started}");
        let result = command(
            &mut session,
            json!({"kind":"act","side":0,"action":{
                "kind":"attack","index":index,"target":{"kind":"active"}
            }}),
        );
        assert_eq!(result["status"], "ok", "{result}");
        if index == 0 {
            let coin = result["events"]
                .as_array()
                .unwrap()
                .iter()
                .find(|event| event["kind"] == "coin")
                .unwrap();
            let expected_recoil = if coin["heads"] == true { 0 } else { 50 };
            assert_eq!(
                result["position"]["board"][0]["active"]["damage"],
                expected_recoil
            );
            assert_eq!(result["position"]["board"][1]["active"]["damage"], 60);
            assert_eq!(result["position"]["random_events"], 1);
        } else {
            assert_eq!(result["position"]["board"][1]["active"]["damage"], 0);
            assert_eq!(result["position"]["board"][1]["bench"][0]["damage"], 20);
            assert_eq!(result["position"]["board"][1]["bench"][1]["damage"], 0);
        }
    }
}

#[test]
fn stellar_wish_looks_at_five_and_sleeps_once_per_turn() {
    let ordered: Value = serde_json::from_str(include_str!("data/ordered-match.json")).unwrap();
    let mut rules = ordered["rules"].clone();
    rules["pokemon"]["CSM1DC_028"]["ability"] = json!({"kind":"stellar_wish"});
    rules["trainers"] = json!({"item":{"kind":"lillie"}, "supporter":{"kind":"lillie"}});
    rules["card_kinds"] = json!({"item":"item", "supporter":"supporter",
        "CSM1DC_FIR":"basic_energy", "CSM1DC_GRA":"basic_energy"});
    let own = json!({"active":{"uid":"CSM1DC_028","damage":0,"energy":[]},
        "bench":[{"uid":"CSM1DC_001","damage":0,"energy":[]}],"hand":[],
        "deck":["CSM1DC_FIR","item","CSM1DC_GRA","supporter","CSM1DC_FIR","item"],
        "prizes":["CSM1DC_FIR"],"discard":[]});
    let enemy = json!({"active":{"uid":"CSM1DC_001","damage":0,"energy":[]},
        "bench":[],"hand":[],"deck":["CSM1DC_FIR"],"prizes":["CSM1DC_FIR"],"discard":[]});
    let config = json!({"schema":2,"rules":rules,"initial":{
        "acting_side":0,"first_side":0,"turn":3,"players":[own,enemy]
    }});
    let act = |action| json!({"kind":"act","side":0,"action":action});
    let ability = json!({"kind":"activate_ability","source":{"kind":"active"},"index":0});
    for select in [true, false] {
        let mut session = Session::default();
        let start = command(&mut session, json!({"kind":"start","config":config}));
        assert_eq!(start["status"], "ok", "{start}");
        assert!(
            start["position"]["legal_actions"]
                .as_array()
                .unwrap()
                .contains(&ability)
        );
        let look = command(&mut session, act(ability.clone()));
        assert_eq!(
            look["position"]["zone"]["cards"],
            json!([
                "CSM1DC_FIR",
                "item",
                "CSM1DC_GRA",
                "supporter",
                "CSM1DC_FIR"
            ])
        );
        assert_eq!(look["position"]["zone"]["eligible"], json!([1, 3]));
        assert_eq!(look["position"]["zone"]["min"], 0);
        assert_eq!(look["position"]["zone"]["max"], 1);
        if select {
            command(&mut session, act(json!({"kind":"select_zone","index":1})));
        }
        let saved = command(&mut session, json!({"kind":"checkpoint"}));
        let mut restored = Session::default();
        assert_eq!(
            command(
                &mut restored,
                json!({"kind":"restore","checkpoint":saved["checkpoint"]})
            )["status"],
            "ok"
        );
        let confirm = act(json!({"kind":"confirm_zone"}));
        let result = command(&mut session, confirm.clone());
        assert_eq!(
            command(&mut restored, confirm)["position"],
            result["position"]
        );
        assert_eq!(
            result["position"]["board"][0]["active"]["conditions"]["movement"],
            "asleep"
        );
        assert_eq!(
            result["position"]["board"][0]["hand_count"],
            usize::from(select)
        );
        assert_eq!(result["position"]["random_events"], 1);
        assert!(
            !result["position"]["legal_actions"]
                .as_array()
                .unwrap()
                .contains(&ability)
        );
        assert_eq!(
            command(&mut session, act(ability.clone()))["status"],
            "error"
        );
    }
}

#[test]
fn energy_evolution_triggers_on_basic_energy_and_respects_the_choice() {
    let ordered: Value = serde_json::from_str(include_str!("data/ordered-match.json")).unwrap();
    let mut rules = ordered["rules"].clone();
    rules["pokemon"]["CSM1DC_028"]["ability"] = json!({"kind":"energy_evolution"});
    rules["card_kinds"] = json!({"CSM1DC_029":"pokemon", "water_evolution":"pokemon"});
    let mut water_evolution = rules["pokemon"]["CSM1DC_029"].clone();
    water_evolution["element"] = json!("W");
    rules["pokemon"]["water_evolution"] = water_evolution;
    let own = json!({"active":{"uid":"CSM1DC_028","damage":10,"energy":[],"conditions":{"movement":"asleep"}},
        "bench":[],"hand":["CSM1DC_FIR"],"deck":["water_evolution","CSM1DC_029","CSM1DC_FIR"],
        "prizes":["CSM1DC_FIR"],"discard":[]});
    let enemy = json!({"active":{"uid":"CSM1DC_001","damage":0,"energy":[]},
        "bench":[],"hand":[],"deck":["CSM1DC_FIR"],"prizes":["CSM1DC_FIR"],"discard":[]});
    let config = json!({"schema":2,"rules":rules,"initial":{
        "acting_side":0,"first_side":0,"turn":1,"players":[own,enemy]
    }});
    let act = |action| json!({"kind":"act","side":0,"action":action});
    for accept in [true, false] {
        let mut session = Session::default();
        let start = command(&mut session, json!({"kind":"start","config":config}));
        assert_eq!(start["status"], "ok", "{start}");
        let attached = command(
            &mut session,
            act(json!({"kind":"attach","uid":"CSM1DC_FIR","target":{"kind":"active"}})),
        );
        assert_eq!(
            attached["position"]["phase"]["kind"],
            "energy_evolution_choice"
        );
        assert_eq!(
            attached["position"]["legal_actions"]
                .as_array()
                .unwrap()
                .len(),
            2
        );
        let chosen = command(
            &mut session,
            act(json!({"kind":"choose_energy_evolution","use_ability":accept})),
        );
        let result = if accept {
            assert_eq!(chosen["position"]["zone"]["eligible"], json!([1]));
            assert_eq!(chosen["position"]["zone"]["min"], 0);
            command(&mut session, act(json!({"kind":"select_zone","index":1})));
            command(&mut session, act(json!({"kind":"confirm_zone"})))
        } else {
            chosen
        };
        let active = &result["position"]["board"][0]["active"];
        assert_eq!(
            active["uid"],
            if accept { "CSM1DC_029" } else { "CSM1DC_028" }
        );
        assert_eq!(active["energy"], json!(["CSM1DC_FIR"]));
        if accept {
            assert_eq!(active["underneath"], json!(["CSM1DC_028"]));
            assert!(active.get("conditions").is_none());
            assert_eq!(result["position"]["random_events"], 1);
        } else {
            assert_eq!(active["conditions"]["movement"], "asleep");
            assert_eq!(result["position"]["random_events"], 0);
        }
    }
}

#[test]
fn active_miltank_heals_the_recipient_when_energy_is_attached_from_hand() {
    let ordered: Value = serde_json::from_str(include_str!("data/ordered-match.json")).unwrap();
    let mut rules = ordered["rules"].clone();
    rules["pokemon"]["CSM1DC_028"]["passive"] = json!({"kind":"energy_heal"});
    rules["colorless_energy"] = json!({"double":2});
    let slot = |uid: &str, damage: u16| json!({"uid":uid,"damage":damage,"energy":[]});
    let enemy = json!({"active":slot("CSM1DC_001",0),"bench":[],"hand":[],
        "deck":["CSM1DC_FIR"],"prizes":["CSM1DC_FIR"],"discard":[]});
    for active_source in [true, false] {
        let own = json!({"active":slot(if active_source {"CSM1DC_028"} else {"CSM1DC_001"},0),
            "bench":[slot(if active_source {"CSM1DC_029"} else {"CSM1DC_028"},80.min(if active_source {89} else {69}))],
            "hand":["double"],"deck":["CSM1DC_FIR"],"prizes":["CSM1DC_FIR"],"discard":[]});
        let mut session = Session::default();
        let start = command(
            &mut session,
            json!({"kind":"start","config":{
                "schema":2,"rules":rules,"initial":{"acting_side":0,"first_side":0,"turn":3,"players":[own,enemy]}
            }}),
        );
        assert_eq!(start["status"], "ok", "{start}");
        let result = command(
            &mut session,
            json!({"kind":"act","side":0,"action":{
                "kind":"attach","uid":"double","target":{"kind":"bench","index":0}
            }}),
        );
        assert_eq!(result["status"], "ok", "{result}");
        assert_eq!(
            result["position"]["board"][0]["bench"][0]["damage"],
            if active_source { 0 } else { 69 }
        );
    }
}

#[test]
fn ingo_emmet_reveals_top_then_discards_and_draws_from_chosen_end() {
    let ordered: Value = serde_json::from_str(include_str!("data/ordered-match.json")).unwrap();
    let mut rules = ordered["rules"].clone();
    rules["trainers"] = json!({"ingo":{"kind":"ingo_emmet"}});
    for uid in ["e0", "e1", "e2", "e3", "e4", "e5", "h1", "h2"] {
        rules["basic_energy"][uid] = json!("R");
    }
    let own = json!({"active":{"uid":"CSM1DC_028","damage":0,"energy":[]},"bench":[],
        "hand":["ingo","h1","h2"],"deck":["e0","e1","e2","e3","e4","e5"],
        "prizes":["e0"],"discard":[]});
    let enemy = json!({"active":{"uid":"CSM1DC_001","damage":0,"energy":[]},"bench":[],
        "hand":[],"deck":["e0"],"prizes":["e0"],"discard":[]});
    let config = json!({"schema":2,"rules":rules,"initial":{
        "acting_side":0,"first_side":0,"turn":3,"players":[own,enemy]
    }});
    let act = |action| json!({"kind":"act","side":0,"action":action});
    for mode in 0..=1 {
        let mut session = Session::default();
        let start = command(&mut session, json!({"kind":"start","config":config}));
        assert_eq!(start["status"], "ok", "{start}");
        let peek = command(
            &mut session,
            act(json!({"kind":"play_trainer","uid":"ingo","target":null})),
        );
        assert_eq!(peek["position"]["peek_top"], "e0");
        assert_eq!(
            peek["position"]["legal_actions"],
            json!([{"kind":"confirm_trainer_peek"}])
        );
        let choice = command(&mut session, act(json!({"kind":"confirm_trainer_peek"})));
        assert_eq!(choice["position"]["peek_top"], "e0");
        assert_eq!(
            choice["position"]["legal_actions"],
            json!([
                {"kind":"choose_trainer_mode","mode":0},{"kind":"choose_trainer_mode","mode":1}
            ])
        );
        let saved = command(&mut session, json!({"kind":"checkpoint"}));
        let mut restored = Session::default();
        assert_eq!(
            command(
                &mut restored,
                json!({"kind":"restore","checkpoint":saved["checkpoint"]})
            )["position"],
            choice["position"]
        );
        let selected = act(json!({"kind":"choose_trainer_mode","mode":mode}));
        let result = command(&mut session, selected.clone());
        assert_eq!(
            command(&mut restored, selected)["position"],
            result["position"]
        );
        assert_eq!(
            result["position"]["board"][0]["discard"],
            json!(["h1", "h2", "ingo"])
        );
        assert_eq!(result["position"]["board"][0]["hand_count"], 5);
        assert_eq!(result["position"]["board"][0]["deck_count"], 1);
        assert!(result["position"].get("peek_top").is_none());
        let actions = result["position"]["legal_actions"].as_array().unwrap();
        let attach = |uid| json!({"kind":"attach","uid":uid,"target":{"kind":"active"}});
        assert_eq!(actions.contains(&attach("e0")), mode == 0);
        assert_eq!(actions.contains(&attach("e5")), mode == 1);
    }
}

#[test]
fn call_for_family_can_switch_to_existing_or_new_bench_after_search() {
    let mut config = zone_attack_config(json!({
        "supporter":false,"source":"deck","destination":"bench","limit":3,
        "optional_switch":true,"filter":{"card_type":["pokemon"],"basic":true}
    }));
    config["rules"]["pokemon"]["CSM1DC_028"]["attacks"][0]["damage"] =
        json!({"kind":"fixed","amount":0});
    config["rules"]["pokemon"]["CSM1DC_028"]["attacks"][0]["no_printed_damage"] = json!(true);
    config["initial"]["players"][0]["bench"] = json!([{"uid":"CSM1DC_001","damage":0,"energy":[]}]);
    let act = |action| json!({"kind":"act","side":0,"action":action});
    for bench in [None, Some(0), Some(1), Some(2)] {
        let mut session = Session::default();
        let start = command(&mut session, json!({"kind":"start","config":config}));
        assert_eq!(start["status"], "ok", "{start}");
        let search = command(
            &mut session,
            act(json!({"kind":"attack","index":0,"target":{"kind":"active"}})),
        );
        assert_eq!(search["position"]["zone"]["eligible"], json!([0, 2]));
        command(&mut session, act(json!({"kind":"select_zone","index":0})));
        command(&mut session, act(json!({"kind":"select_zone","index":2})));
        let choose = command(&mut session, act(json!({"kind":"confirm_zone"})));
        assert_eq!(choose["position"]["phase"]["kind"], "zone_switch");
        assert_eq!(
            choose["position"]["legal_actions"],
            json!([
                {"kind":"choose_zone_switch","bench":null},{"kind":"choose_zone_switch","bench":0},
                {"kind":"choose_zone_switch","bench":1},{"kind":"choose_zone_switch","bench":2}
            ])
        );
        let saved = command(&mut session, json!({"kind":"checkpoint"}));
        let mut restored = Session::default();
        assert_eq!(
            command(
                &mut restored,
                json!({"kind":"restore","checkpoint":saved["checkpoint"]})
            )["position"],
            choose["position"]
        );
        let action = act(json!({"kind":"choose_zone_switch","bench":bench}));
        let result = command(&mut session, action.clone());
        assert_eq!(
            command(&mut restored, action)["position"],
            result["position"]
        );
        assert_eq!(result["position"]["actor"], 1);
        assert_eq!(
            result["position"]["board"][0]["bench"]
                .as_array()
                .unwrap()
                .len(),
            3
        );
        assert_eq!(
            result["position"]["board"][0]["active"]["uid"],
            if bench == Some(0) || bench == Some(1) {
                "CSM1DC_001"
            } else {
                "CSM1DC_028"
            }
        );
    }
    let mut session = Session::default();
    command(&mut session, json!({"kind":"start","config":config}));
    command(
        &mut session,
        act(json!({"kind":"attack","index":0,"target":{"kind":"active"}})),
    );
    let empty = command(&mut session, act(json!({"kind":"confirm_zone"})));
    assert_eq!(empty["position"]["actor"], 1);
    assert_eq!(empty["position"]["phase"]["kind"], "main");
}

#[test]
fn bench_ability_search_can_be_declined_or_recover_a_supporter() {
    let ordered: Value = serde_json::from_str(include_str!("data/ordered-match.json")).unwrap();
    let mut rules = ordered["rules"].clone();
    rules["pokemon"]["CSM1DC_028"]["ability"] = json!({"kind":"bench_supporter_search"});
    rules["trainers"] = json!({"supporter":{"kind":"lillie"}});
    rules["card_kinds"] = json!({"supporter":"supporter","CSM1DC_FIR":"basic_energy"});
    let own = json!({"active":{"uid":"CSM1DC_001","damage":0,"energy":[]},"bench":[],
        "hand":["CSM1DC_028"],"deck":["CSM1DC_FIR","supporter","CSM1DC_FIR"],
        "prizes":["CSM1DC_FIR"],"discard":[]});
    let enemy = json!({"active":{"uid":"CSM1DC_001","damage":0,"energy":[]},"bench":[],
        "hand":[],"deck":["CSM1DC_FIR"],"prizes":["CSM1DC_FIR"],"discard":[]});
    let config = json!({"schema":2,"rules":rules,"initial":{
        "acting_side":0,"first_side":0,"turn":3,"players":[own,enemy]
    }});
    let act = |action| json!({"kind":"act","side":0,"action":action});
    for accept in [true, false] {
        let mut session = Session::default();
        assert_eq!(
            command(&mut session, json!({"kind":"start","config":config}))["status"],
            "ok"
        );
        let benched = command(
            &mut session,
            act(json!({"kind":"bench","uid":"CSM1DC_028"})),
        );
        assert_eq!(benched["position"]["phase"]["kind"], "bench_ability_choice");
        let decision = command(
            &mut session,
            act(json!({"kind":"choose_bench_ability","use_ability":accept})),
        );
        let result = if accept {
            assert_eq!(decision["position"]["zone"]["eligible"], json!([1]));
            command(&mut session, act(json!({"kind":"select_zone","index":1})));
            command(&mut session, act(json!({"kind":"confirm_zone"})))
        } else {
            decision
        };
        assert_eq!(
            result["position"]["board"][0]["hand_count"],
            usize::from(accept)
        );
        assert_eq!(result["position"]["random_events"], usize::from(accept));
        assert_eq!(result["position"]["phase"]["kind"], "main");
    }
}

#[test]
fn gx_healing_selects_exactly_two_benched_pokemon_before_ending_turn() {
    let ordered: Value = serde_json::from_str(include_str!("data/ordered-match.json")).unwrap();
    let mut rules = ordered["rules"].clone();
    rules["pokemon"]["CSM1DC_028"]["attacks"][0] = json!({
        "cost":[],"damage":{"kind":"fixed","amount":0},"target":"active",
        "gx":true,"no_printed_damage":true,"effects":[{"kind":"heal_bench","count":2}]
    });
    let slot = |uid: &str, damage: u16| json!({"uid":uid,"damage":damage,"energy":[]});
    let own = json!({"active":slot("CSM1DC_028",0),"bench":[slot("CSM1DC_001",40),
        slot("CSM1DC_028",20),slot("CSM1DC_029",80)],"hand":[],"deck":["CSM1DC_FIR"],
        "prizes":["CSM1DC_FIR"],"discard":[]});
    let enemy = json!({"active":slot("CSM1DC_001",0),"bench":[],"hand":[],"deck":["CSM1DC_FIR"],
        "prizes":["CSM1DC_FIR"],"discard":[]});
    let config = json!({"schema":2,"rules":rules,"initial":{
        "acting_side":0,"first_side":0,"turn":3,"players":[own,enemy]
    }});
    let act = |action| json!({"kind":"act","side":0,"action":action});
    let mut session = Session::default();
    assert_eq!(
        command(&mut session, json!({"kind":"start","config":config}))["status"],
        "ok"
    );
    let choice = command(
        &mut session,
        act(json!({"kind":"attack","index":0,"target":{"kind":"active"}})),
    );
    assert_eq!(choice["position"]["phase"]["kind"], "attack_heal_bench");
    assert_eq!(choice["position"]["gx_used"][0], false);
    let saved = command(&mut session, json!({"kind":"checkpoint"}));
    let mut restored = Session::default();
    assert_eq!(
        command(
            &mut restored,
            json!({"kind":"restore","checkpoint":saved["checkpoint"]})
        )["position"],
        choice["position"]
    );
    let action = act(json!({"kind":"heal_attack_bench","indices":[0,2]}));
    let result = command(&mut session, action.clone());
    assert_eq!(
        command(&mut restored, action)["position"],
        result["position"]
    );
    assert_eq!(result["position"]["gx_used"][0], true);
    assert_eq!(result["position"]["board"][0]["bench"][0]["damage"], 0);
    assert_eq!(result["position"]["board"][0]["bench"][1]["damage"], 20);
    assert_eq!(result["position"]["board"][0]["bench"][2]["damage"], 0);
    assert_eq!(result["position"]["actor"], 1);
}

#[test]
fn deck_out_is_recorded_after_the_next_turn_starts() {
    let ordered: Value = serde_json::from_str(include_str!("data/ordered-match.json")).unwrap();
    let player = |deck: Vec<&str>| {
        json!({"active":{"uid":"CSM1DC_028","damage":0,"energy":[]},
        "bench":[],"hand":[],"deck":deck,"prizes":["CSM1DC_FIR"],"discard":[]})
    };
    let mut session = Session::default();
    let start = command(
        &mut session,
        json!({"kind":"start","config":{
            "schema":2,"rules":ordered["rules"],"initial":{"acting_side":0,"first_side":0,"turn":5,
                "players":[player(vec!["CSM1DC_FIR"]),player(vec![])]}
        }}),
    );
    assert_eq!(start["status"], "ok", "{start}");
    let result = command(
        &mut session,
        json!({"kind":"act","side":0,"action":{"kind":"end"}}),
    );
    assert_eq!(result["position"]["turn"], 6);
    assert_eq!(
        result["position"]["phase"],
        json!({"kind":"won","side":0,"reason":"deck_out"})
    );
}

#[test]
fn attack_attaching_energy_from_hand_ends_before_a_triggered_evolution_can_fire() {
    let mut config = zone_attack_config(json!({
        "supporter":false,"source":"hand","destination":"attach","limit":2,
        "field":"all","up_to":true,"filter":{"card_type":["basic_energy"]}
    }));
    config["rules"]["pokemon"]["CSM1DC_001"]["ability"] = json!({"kind":"energy_evolution"});
    config["initial"]["players"][0]["hand"] = json!(["CSM1DC_FIR"]);
    config["initial"]["players"][0]["bench"] = json!([{"uid":"CSM1DC_001","damage":0,"energy":[]}]);
    let act = |action| json!({"kind":"act","side":0,"action":action});
    let mut session = Session::default();
    let started = command(&mut session, json!({"kind":"start","config":config}));
    assert_eq!(started["status"], "ok", "{started}");
    command(
        &mut session,
        act(json!({"kind":"attack","index":0,"target":{"kind":"active"}})),
    );
    command(&mut session, act(json!({"kind":"select_zone","index":0})));
    command(&mut session, act(json!({"kind":"confirm_zone"})));
    let result = command(
        &mut session,
        act(json!({"kind":"assign_zone","target":{"kind":"bench","index":0}})),
    );
    assert_eq!(result["position"]["actor"], 1);
    assert_eq!(result["position"]["phase"]["kind"], "main");
    assert!(result["position"].get("energy_evolution_source").is_none());
    assert_eq!(
        result["position"]["board"][0]["bench"][0]["energy"],
        json!(["CSM1DC_FIR"])
    );
}

#[test]
fn native_match_progresses_from_opening_to_a_winner() {
    let mut configuration: Value =
        serde_json::from_str(include_str!("data/ordered-match.json")).unwrap();
    let actions = configuration
        .as_object_mut()
        .unwrap()
        .remove("actions")
        .unwrap();
    let mut session = Session::default();
    let mut result = command(&mut session, json!({"kind":"start","config":configuration}));
    assert_eq!(result["status"], "ok");
    assert_eq!(result["position"]["phase"]["kind"], "setup");
    for (index, action) in actions.as_array().unwrap().iter().enumerate() {
        let previous = result["position"].clone();
        let side = previous["actor"].as_u64().unwrap();
        assert!(
            previous["legal_actions"]
                .as_array()
                .unwrap()
                .contains(action),
            "{index}: {action}"
        );
        let wrong_owner = command(
            &mut session,
            json!({"kind":"act","side":1-side,"action":action}),
        );
        assert_eq!(wrong_owner["status"], "error");
        let unchanged = command(&mut session, json!({"kind":"position"}));
        assert_eq!(unchanged["position"], previous);
        result = command(
            &mut session,
            json!({"kind":"act","side":side,"action":action}),
        );
        assert_eq!(result["status"], "ok", "{index}: {result}");
        if index == 5 {
            assert_eq!(result["position"]["turn"], 1);
            assert_eq!(result["position"]["board"][0]["prizes_remaining"], 6);
            assert!(
                result["position"]["legal_actions"]
                    .as_array()
                    .unwrap()
                    .iter()
                    .all(|action| !matches!(
                        action["kind"].as_str(),
                        Some("attack" | "draw_supporter" | "evolve")
                    ))
            );
        }
        if index == 16 {
            assert_eq!(result["position"]["phase"]["kind"], "take_prize");
        }
        if index == 17 {
            assert_eq!(result["position"]["actor"], 1);
            assert_eq!(result["position"]["phase"]["kind"], "promote");
            let saved = command(&mut session, json!({"kind":"checkpoint"}));
            assert_eq!(saved["status"], "checkpoint");
            let mut resumed = Session::default();
            let restored = command(
                &mut resumed,
                json!({"kind":"restore","checkpoint":saved["checkpoint"]}),
            );
            assert_eq!(restored["position"], result["position"]);
            let mut corrupt = saved["checkpoint"].clone();
            corrupt["actions"]
                .as_array_mut()
                .unwrap()
                .push(json!({"side": 0, "action":{"kind":"end"}}));
            assert_eq!(
                command(&mut resumed, json!({"kind":"restore","checkpoint":corrupt}))["status"],
                "error"
            );
            assert_eq!(
                command(&mut resumed, json!({"kind":"position"}))["position"],
                result["position"]
            );
            session = resumed;
        }
    }
    assert_eq!(
        result["position"]["phase"],
        json!({"kind":"won","side":0,"reason":"no_pokemon"})
    );
    assert_eq!(result["position"]["actor"], Value::Null);
}

#[test]
fn simultaneous_status_knockouts_resolve_both_prizes_before_replacements() {
    let ordered: Value = serde_json::from_str(include_str!("data/ordered-match.json")).unwrap();
    let poisoned =
        json!({"uid":"CSM1DC_028","damage":60,"energy":[],"conditions":{"poisoned":true}});
    let reserve = json!({"uid":"CSM1DC_001","damage":0,"energy":[]});
    let player = json!({"active":poisoned,"bench":[reserve],"hand":[],"deck":["CSM1DC_GRA"],
                        "prizes":["CSM1DC_FIR","CSM1DC_FIR"],"discard":[]});
    let mut session = Session::default();
    let start = command(
        &mut session,
        json!({"kind":"start","config":{
            "schema":2, "rules":ordered["rules"],
            "initial":{"acting_side":0,"first_side":0,"turn":5,"players":[player,player]}
        }}),
    );
    assert_eq!(start["status"], "ok");

    for (side, action, next, phase) in [
        (0, json!({"kind":"end"}), 1, "take_prize"),
        (1, json!({"kind":"take_prize","slot":0}), 0, "take_prize"),
        (0, json!({"kind":"take_prize","slot":0}), 1, "promote"),
        (1, json!({"kind":"promote","bench":0}), 0, "promote"),
        (0, json!({"kind":"promote","bench":0}), 1, "main"),
    ] {
        let result = command(
            &mut session,
            json!({"kind":"act","side":side,"action":action}),
        );
        assert_eq!(result["status"], "ok", "{result}");
        assert_eq!(result["position"]["actor"], next);
        assert_eq!(result["position"]["phase"]["kind"], phase);
    }
}

fn zone_attack_config(zone: Value) -> Value {
    let ordered: Value = serde_json::from_str(include_str!("data/ordered-match.json")).unwrap();
    let mut rules = ordered["rules"].clone();
    rules["pokemon"]["CSM1DC_028"]["attacks"][0] = json!({
        "cost": [], "damage": {"kind":"fixed", "amount":10}, "target":"active", "zone":zone
    });
    rules["card_kinds"] = json!({
        "CSM1DC_028":"pokemon", "CSM1DC_001":"pokemon",
        "CSM1DC_FIR":"basic_energy", "CSM1DC_GRA":"basic_energy"
    });
    let slot = |uid: &str| json!({"uid":uid, "damage":0, "energy":[]});
    json!({"schema":2, "rules":rules, "initial":{
        "acting_side":0, "first_side":0, "turn":3,
        "players":[
            {"active":slot("CSM1DC_028"), "bench":[], "hand":[],
             "deck":["CSM1DC_001", "CSM1DC_FIR", "CSM1DC_028"],
             "prizes":["CSM1DC_FIR"], "discard":["CSM1DC_FIR"]},
            {"active":slot("CSM1DC_001"), "bench":[], "hand":[],
             "deck":["CSM1DC_GRA", "CSM1DC_GRA"],
             "prizes":["CSM1DC_GRA"], "discard":[]}
        ]
    }})
}

#[test]
fn attack_search_restores_its_choice_and_resolves_only_after_confirmation() {
    let config = zone_attack_config(json!({
        "supporter":false, "source":"deck", "destination":"hand", "limit":2,
        "filter":{"card_type":["pokemon"]}
    }));
    let mut session = Session::default();
    assert_eq!(
        command(&mut session, json!({"kind":"start", "config":config}))["status"],
        "ok"
    );
    let declared = command(
        &mut session,
        json!({"kind":"act", "side":0,
        "action":{"kind":"attack", "index":0, "target":{"kind":"active"}}}),
    );
    assert_eq!(declared["position"]["phase"]["kind"], "zone_select");
    assert_eq!(declared["position"]["zone"]["eligible"], json!([0, 2]));
    assert_eq!(declared["position"]["board"][1]["active"]["damage"], 0);
    let selected = command(
        &mut session,
        json!({"kind":"act", "side":0,
        "action":{"kind":"select_zone", "index":0}}),
    );
    assert_eq!(selected["position"]["zone"]["selected"], json!([0]));
    let rejected = command(
        &mut session,
        json!({"kind":"act", "side":0,
        "action":{"kind":"select_zone", "index":1}}),
    );
    assert_eq!(rejected["status"], "error");
    assert_eq!(
        command(&mut session, json!({"kind":"position"}))["position"],
        selected["position"]
    );
    let saved = command(&mut session, json!({"kind":"checkpoint"}));
    let mut restored = Session::default();
    assert_eq!(
        command(
            &mut restored,
            json!({"kind":"restore", "checkpoint":saved["checkpoint"]})
        )["position"],
        selected["position"]
    );
    let confirm = json!({"kind":"act", "side":0, "action":{"kind":"confirm_zone"}});
    let result = command(&mut session, confirm.clone());
    assert_eq!(
        command(&mut restored, confirm)["position"],
        result["position"]
    );
    assert_eq!(result["position"]["actor"], 1);
    assert_eq!(result["position"]["board"][0]["hand_count"], 1);
    assert_eq!(result["position"]["board"][1]["active"]["damage"], 20);
    assert_eq!(result["position"]["random_events"], 1);
}

#[test]
fn attack_without_a_legal_energy_recipient_still_deals_damage_and_finishes() {
    let config = zone_attack_config(json!({
        "supporter":false, "source":"discard", "destination":"attach", "limit":1,
        "field":"bench", "filter":{"card_type":["basic_energy"]}
    }));
    let mut session = Session::default();
    assert_eq!(
        command(&mut session, json!({"kind":"start", "config":config}))["status"],
        "ok"
    );
    let result = command(
        &mut session,
        json!({"kind":"act", "side":0,
        "action":{"kind":"attack", "index":0, "target":{"kind":"active"}}}),
    );
    assert_eq!(result["status"], "ok");
    assert_eq!(result["position"]["phase"]["kind"], "main");
    assert_eq!(result["position"]["actor"], 1);
    assert_eq!(result["position"]["board"][1]["active"]["damage"], 20);
    assert_eq!(
        result["position"]["board"][0]["discard"],
        json!(["CSM1DC_FIR"])
    );
}

#[test]
fn between_turns_poison_knockout_does_not_enable_opponent_turn_supporter() {
    let ordered: Value = serde_json::from_str(include_str!("data/ordered-match.json")).unwrap();
    let mut rules = ordered["rules"].clone();
    rules["pokemon"]["CSM1DC_028"]["element"] = json!("N");
    rules["card_kinds"] = json!({"CSM1DC_FIR":"basic_energy", "CSM1DC_298":"supporter"});
    rules["zone_trainers"] = json!({"CSM1DC_298":{
        "supporter":true, "source":"hand", "destination":"attach", "limit":2,
        "field":"one_field", "target_type":"N", "up_to":true,
        "requires_opponent_knockout":true, "filter":{"card_type":["basic_energy"]}
    }});
    let player = json!({
        "active":{"uid":"CSM1DC_001", "damage":60, "energy":[], "conditions":{"poisoned":true}},
        "bench":[{"uid":"CSM1DC_028", "damage":0, "energy":[]}],
        "hand":["CSM1DC_298", "CSM1DC_FIR"], "deck":["CSM1DC_FIR"],
        "prizes":["CSM1DC_FIR", "CSM1DC_FIR"], "discard":[]
    });
    let opponent = json!({
        "active":{"uid":"CSM1DC_001", "damage":0, "energy":[]}, "bench":[],
        "hand":[], "deck":["CSM1DC_FIR"], "prizes":["CSM1DC_FIR", "CSM1DC_FIR"], "discard":[]
    });
    let mut session = Session::default();
    assert_eq!(
        command(
            &mut session,
            json!({"kind":"start", "config":{
        "schema":2, "rules":rules, "initial":{"acting_side":1, "first_side":1, "turn":5,
        "players":[player,opponent]}}})
        )["status"],
        "ok"
    );
    for (side, action) in [
        (1, json!({"kind":"end"})),
        (1, json!({"kind":"take_prize", "slot":0})),
        (0, json!({"kind":"promote", "bench":0})),
    ] {
        assert_eq!(
            command(
                &mut session,
                json!({"kind":"act", "side":side, "action":action})
            )["status"],
            "ok"
        );
    }
    let before = command(&mut session, json!({"kind":"position"}))["position"].clone();
    let zinnia = json!({"kind":"play_trainer", "uid":"CSM1DC_298", "target":null});
    assert!(
        !before["legal_actions"]
            .as_array()
            .unwrap()
            .contains(&zinnia)
    );
    assert_eq!(
        command(
            &mut session,
            json!({"kind":"act", "side":0, "action":zinnia})
        )["status"],
        "error"
    );
    assert_eq!(
        command(&mut session, json!({"kind":"position"}))["position"],
        before
    );
}
