use super::*;
use lifecycle::{SeededOpening, Start};

const MAX_ACTIONS: usize = 1_000;

#[derive(Deserialize)]
#[serde(deny_unknown_fields)]
struct Schedule {
    rules: Rules,
    decks: BTreeMap<String, BTreeMap<String, usize>>,
    seeds: Vec<i64>,
}

#[derive(Serialize)]
struct Game<'a> {
    decks: [&'a str; 2],
    seed: i64,
    winner: usize,
    reason: WinReason,
    turns: u64,
    actions: usize,
}

#[derive(Default, Serialize)]
struct Standing {
    wins: usize,
    losses: usize,
}

#[derive(Serialize)]
struct Report<'a> {
    games: Vec<Game<'a>>,
    standings: BTreeMap<&'a str, Standing>,
}

/// Run a round robin with the native rules and the same policy on both seats.
pub fn ladder_json(input: &str) -> Result<String, String> {
    let schedule: Schedule = serde_json::from_str(input).map_err(|error| error.to_string())?;
    if schedule.decks.len() < 2 || schedule.seeds.is_empty() {
        return Err("the ladder requires two decks and at least one seed".into());
    }
    let rules = Arc::new(schedule.rules);
    let decks = schedule
        .decks
        .iter()
        .map(|(name, counts)| legacy::legacy_deck(&rules, counts).map(|deck| (name.as_str(), deck)))
        .collect::<Result<Vec<_>, _>>()?;
    let mut report = Report {
        games: Vec::new(),
        standings: decks
            .iter()
            .map(|(name, _)| (*name, Standing::default()))
            .collect(),
    };
    for (left, (first, first_deck)) in decks.iter().enumerate() {
        for (second, second_deck) in &decks[left + 1..] {
            for &seed in &schedule.seeds {
                for (names, opening) in [
                    ([*first, *second], [first_deck.clone(), second_deck.clone()]),
                    ([*second, *first], [second_deck.clone(), first_deck.clone()]),
                ] {
                    let game = play(Arc::clone(&rules), names, seed, opening).map_err(|error| {
                        format!("{} vs {}, seed {seed}: {error}", names[0], names[1])
                    })?;
                    report.standings.get_mut(names[game.winner]).unwrap().wins += 1;
                    report
                        .standings
                        .get_mut(names[1 - game.winner])
                        .unwrap()
                        .losses += 1;
                    report.games.push(game);
                }
            }
        }
    }
    serde_json::to_string(&report).map_err(|error| error.to_string())
}

fn play<'a>(
    rules: Arc<Rules>,
    decks: [&'a str; 2],
    seed: i64,
    opening: [VecDeque<String>; 2],
) -> Result<Game<'a>, String> {
    let initial = Start::Seeded(SeededOpening {
        seed,
        decks: opening,
    });
    let mut battle = Battle::start(rules, initial, 2)?;
    for actions in 0..=MAX_ACTIONS {
        if let Phase::Won { side, reason } = battle.phase {
            return Ok(Game {
                decks,
                seed,
                winner: side,
                reason,
                turns: battle.turn,
                actions,
            });
        }
        if actions == MAX_ACTIONS {
            break;
        }
        let side = battle.actor().ok_or("missing action owner")?;
        let mut legal = battle.legal_actions()?;
        legal.sort_by_cached_key(|action| std::cmp::Reverse(priority(&battle, side, action)));
        let action = legal.into_iter().next().ok_or("no legal action")?;
        let context = format!(
            "turn {}, {:?}, action {action:?}",
            battle.turn, battle.phase
        );
        battle
            .advance(side, action)
            .map_err(|error| format!("{context}: {error}"))?;
    }
    Err(format!(
        "exceeded {MAX_ACTIONS} actions on turn {}, {:?}",
        battle.turn, battle.phase
    ))
}

// A deterministic baseline based on the current decision and public field.
fn priority(battle: &Battle, side: usize, action: &Action) -> i32 {
    use Action::*;
    let own = &battle.players[side];
    match action {
        ChooseFirst { wants_first } => i32::from(*wants_first),
        MulliganDraw { count } => *count as i32,
        Ready | End => 0,
        RareCandy { .. } | Evolve { .. } => 90,
        Bench { .. } => {
            if own.bench.len() < 2 {
                85
            } else {
                -10
            }
        }
        Attach {
            target: Slot::Active,
            ..
        } => 80,
        Attach { .. } => 70,
        DrawSupporter { .. } if own.deck.len() > 6 => 65,
        AttachTool {
            target: Slot::Active,
            ..
        } => 60,
        Attack { index, .. } => {
            20 + own.active.as_ref().map_or(0, |active| {
                match &battle.rules.pokemon[&active.uid].attacks[*index].damage {
                    Damage::Fixed { amount } => i32::from(*amount) / 10,
                    Damage::Coin {
                        base,
                        per_heads,
                        count,
                    } => (i32::from(*base) + i32::from(*per_heads) * i32::from(*count) / 2) / 10,
                    _ => 3,
                }
            })
        }
        GrantedAttack { .. } => 20,
        ConfirmZone
        | ConfirmArrange
        | ConfirmTransferEnergy
        | ConfirmAttachments
        | ConfirmTrainerCost
        | ConfirmMagicCounters
        | ConfirmBombEnergy
        | ConfirmDamageTargets
        | ConfirmAttackHand
        | ConfirmAttackCost
        | ConfirmMotion
        | ConfirmKnockoutEnergy => 10,
        UnselectZone { .. }
        | UnselectArrange { .. }
        | UnselectTransferEnergy { .. }
        | UnselectAttachment { .. }
        | UnselectTrainerCost { .. }
        | UnselectMagicCounter { .. }
        | UnselectBombEnergy { .. }
        | UnselectDamageTarget { .. }
        | UnselectAttackHand { .. }
        | UnselectAttackCost { .. }
        | UnselectMotion { .. }
        | UnselectKnockoutEnergy { .. } => -10,
        _ if battle.phase == Phase::Main => -10,
        _ => 1,
    }
}
