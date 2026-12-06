use ptcg_battle_core::replay_json;
use serde_json::{Value, json};

const DIRECT: &str = include_str!("../../fixtures/switch-and-gx-knockout.json");
const BENCH: &str = include_str!("../../fixtures/bench-gx-knockout.json");
const REPLACE: &str = include_str!("../../fixtures/gx-knockout-and-promote.json");
const DECK_OUT: &str = include_str!("../../fixtures/deck-out.json");

fn replay(input: &str) -> Value {
    serde_json::to_value(replay_json(input)).unwrap()
}

#[test]
fn switched_attacker_collects_both_prizes_and_wins() {
    let r = replay(DIRECT);
    assert_eq!(r["status"], "ok");
    assert_eq!(r["steps"][0]["events"][0]["kind"], "switched");
    assert_eq!(r["steps"][1]["events"][0]["kind"], "attached");
    assert_eq!(r["steps"][2]["events"][0]["amount"], 30);
    assert_eq!(
        r["steps"][2]["phase"],
        json!({"kind":"take_prize","remaining":2})
    );
    assert_eq!(
        r["steps"][3]["phase"],
        json!({"kind":"take_prize","remaining":1})
    );
    assert_eq!(
        r["steps"][4]["phase"],
        json!({"kind":"won","side":0,"reason":"prizes"})
    );
    assert_eq!(r["steps"][4]["legal_actions"], json!([]));
}

#[test]
fn exhausted_deck_is_distinct_from_a_prize_win() {
    let r = replay(DECK_OUT);
    assert_eq!(
        r["steps"][0]["phase"],
        json!({"kind":"won","side":0,"reason":"deck_out"})
    );
}

#[test]
fn bench_damage_does_not_require_a_new_active_and_active_knockout_does() {
    let bench = replay(BENCH);
    assert_eq!(bench["steps"][0]["events"][0]["amount"], 20);
    assert_eq!(bench["steps"][0]["events"][1]["prizes"], 2);
    assert_eq!(bench["steps"][2]["phase"]["kind"], "turn_complete");
    let active = replay(REPLACE);
    assert_eq!(active["steps"][2]["phase"]["kind"], "promote");
    assert_eq!(active["steps"][3]["events"][0]["pokemon"], "CSM1DC_167");
    assert_eq!(active["steps"][3]["phase"]["kind"], "turn_complete");
}

#[test]
fn unpaid_attack_and_duplicate_prize_are_rejected() {
    let mut fixture: Value = serde_json::from_str(DIRECT).unwrap();
    fixture["actions"].as_array_mut().unwrap().remove(1);
    let r = replay(&fixture.to_string());
    assert_eq!(r["status"], "error");
    assert!(r["message"].as_str().unwrap().contains("unpaid"));

    let mut fixture: Value = serde_json::from_str(DIRECT).unwrap();
    fixture["actions"][4]["slot"] = json!(0);
    let r = replay(&fixture.to_string());
    assert_eq!(r["status"], "error");
    assert!(
        r["message"]
            .as_str()
            .unwrap()
            .contains("prize slot is empty")
    );
}

#[test]
fn protocol_does_not_accept_unknown_actions_or_schema() {
    let mut fixture: Value = serde_json::from_str(BENCH).unwrap();
    fixture["actions"][0]["kind"] = json!("roll_coin");
    assert_eq!(replay(&fixture.to_string())["status"], "error");
    fixture["schema"] = json!(3);
    fixture["actions"] = json!([]);
    assert_eq!(
        replay(&fixture.to_string()),
        json!({"status":"error","message":"unsupported replay schema 3"})
    );
}
