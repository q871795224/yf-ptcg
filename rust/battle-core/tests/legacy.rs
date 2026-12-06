use ptcg_battle_core::Session;
use serde_json::{Value, json};

fn command(session: &mut Session, value: Value) -> Value {
    serde_json::from_str(&session.command(&value.to_string())).unwrap()
}

#[test]
fn legacy_attack_targets_restore_and_invalid_choices_keep_the_installed_battle() {
    let mut fixture: Value = serde_json::from_str(include_str!("data/ordered-match.json")).unwrap();
    fixture.as_object_mut().unwrap().remove("actions");
    let mut session = Session::default();
    let before = command(&mut session, json!({"kind":"start", "config":fixture}));
    assert_eq!(before["status"], "ok", "{before}");

    let mut rules = fixture["rules"].clone();
    rules["pokemon"]["CSM1DC_028"]["attacks"][0] = json!({
        "cost":[], "damage":{"kind":"fixed", "amount":10}, "target":"opponent_any"
    });
    let pokemon = rules["pokemon"]["CSM1DC_028"].clone();
    let uids: Vec<_> = (0..15).map(|index| format!("basic{index:02}")).collect();
    let mut deck = Vec::new();
    let mut counts = serde_json::Map::new();
    for uid in &uids {
        rules["pokemon"][uid] = pokemon.clone();
        deck.extend(std::iter::repeat_n(uid.clone(), 4));
        counts.insert(uid.clone(), json!(4));
    }
    rules["catalog_order"] = json!(uids);
    // Obtain only the starting chooser from a separate seeded session.
    let mut seeded = Session::default();
    let opening = command(
        &mut seeded,
        json!({"kind":"start", "config":{
            "schema":2, "rules":rules, "initial":{"seed":0,
                "decks":[deck, deck]}
        }}),
    );
    assert_eq!(opening["status"], "ok", "{opening}");
    let chooser = opening["position"]["actor"].as_u64().unwrap();
    let save = json!({
        "seed":0, "deck":counts, "opponent":counts,
        "actions":[["first",chooser,1,0], ["lead",0,0,0], ["lead",1,0,0], ["ready",1,0,0],
            ["end",chooser,0,0], ["declare_attack",1-chooser,0,0]]
    });
    let pending = command(&mut session, json!({"kind":"restore_legacy", "rules":rules, "save":save}));
    assert_eq!(pending["status"], "ok", "{pending}");
    assert_eq!(pending["position"]["phase"]["kind"], "attack_target");
    let mut valid = save.clone();
    valid["actions"].as_array_mut().unwrap().push(json!(["effect_choice",1-chooser,6,0,[0]]));
    let resolved = command(&mut session, json!({"kind":"restore_legacy", "rules":rules, "save":valid}));
    assert_eq!(resolved["status"], "ok", "{resolved}");
    assert_eq!(resolved["position"]["board"][chooser as usize]["active"]["damage"], 10);
    assert_eq!(resolved["position"]["actor"], chooser);
    let mut invalid = save.clone();
    invalid["actions"].as_array_mut().unwrap().push(json!(["effect_choice",1-chooser,6,0,[99]]));
    let result = command(&mut session, json!({"kind":"restore_legacy", "rules":rules, "save":invalid}));
    assert_eq!(result["status"], "error", "{result}");
    assert!(result["message"].as_str().unwrap().contains("invalid legacy attack target"), "{result}");
    assert_eq!(command(&mut session, json!({"kind":"position"}))["position"], resolved["position"]);
    assert_eq!(before["status"], "ok");
}
