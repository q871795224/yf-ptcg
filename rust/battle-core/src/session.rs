//! JSON command transport and replay checkpoints for the resident native battle.

use super::{
    Action, Battle, Event, Position, Rules,
    legacy::{LegacyAction, LegacySave},
};
use serde::{Deserialize, Serialize};

const CHECKPOINT_VERSION: u32 = 1;

#[derive(Default)]
pub struct Session {
    battle: Option<Battle>,
    journal: Option<Checkpoint>,
}

#[derive(Deserialize)]
#[serde(tag = "kind", rename_all = "snake_case", deny_unknown_fields)]
enum Command {
    Start { config: serde_json::Value },
    RestoreLegacy { rules: Box<Rules>, save: LegacySave },
    Act { side: usize, action: Action },
    ActLegacy { ordinal: usize, step: LegacyAction },
    Position,
    Checkpoint,
    Restore { checkpoint: Checkpoint },
}

#[derive(Clone, Deserialize, Serialize)]
#[serde(deny_unknown_fields)]
struct Checkpoint {
    version: u32,
    opening_command: String,
    actions: Vec<RecordedAction>,
}

#[derive(Clone, Deserialize, Serialize)]
#[serde(untagged)]
enum RecordedAction {
    Native { side: usize, action: Action },
    Legacy { ordinal: usize, step: LegacyAction },
}

#[derive(Serialize)]
#[serde(tag = "status", rename_all = "snake_case")]
enum Reply {
    Ok {
        position: Box<Position>,
        events: Vec<Event>,
    },
    Checkpoint {
        checkpoint: Checkpoint,
    },
    Error {
        message: String,
    },
}

impl Session {
    pub fn command(&mut self, input: &str) -> String {
        let reply = match self.execute(input) {
            Ok(reply) => reply,
            Err(message) => Reply::Error { message },
        };
        serde_json::to_string(&reply).expect("battle replies serialize")
    }

    fn execute(&mut self, input: &str) -> Result<Reply, String> {
        match parse_command(input)? {
            command @ (Command::Start { .. } | Command::RestoreLegacy { .. }) => {
                let battle = opening(command)?;
                self.install(
                    battle,
                    Checkpoint {
                        version: CHECKPOINT_VERSION,
                        opening_command: input.to_owned(),
                        actions: Vec::new(),
                    },
                )
            }
            Command::Act { side, action } => {
                let battle = self.battle.as_mut().ok_or("battle has not been started")?;
                let recorded = RecordedAction::Native {
                    side,
                    action: action.clone(),
                };
                let events = battle.advance(side, action)?;
                self.journal
                    .as_mut()
                    .expect("started battle has a journal")
                    .actions
                    .push(recorded);
                reply(battle, events)
            }
            Command::ActLegacy { ordinal, step } => {
                let mut battle = self.battle.as_ref().ok_or("battle has not been started")?.clone();
                let journal = self.journal.as_mut().expect("started battle has a journal");
                if ordinal != journal.actions.len() {
                    return Err(format!("expected action {}, got {ordinal}", journal.actions.len()));
                }
                battle.apply_legacy(ordinal, step.clone())?;
                let response = reply(&battle, Vec::new())?;
                journal.actions.push(RecordedAction::Legacy { ordinal, step });
                self.battle = Some(battle);
                Ok(response)
            }
            Command::Position => {
                let battle = self.battle.as_ref().ok_or("battle has not been started")?;
                reply(battle, Vec::new())
            }
            Command::Checkpoint => {
                let checkpoint = self.journal.as_ref().ok_or("battle has not been started")?;
                Ok(Reply::Checkpoint {
                    checkpoint: checkpoint.clone(),
                })
            }
            Command::Restore { checkpoint } => {
                if checkpoint.version != CHECKPOINT_VERSION {
                    return Err(format!(
                        "unsupported checkpoint version {}",
                        checkpoint.version
                    ));
                }
                let mut battle = opening(parse_command(&checkpoint.opening_command)?)?;
                for (index, step) in checkpoint.actions.iter().enumerate() {
                    let outcome = match step {
                        RecordedAction::Native { side, action } => {
                            battle.advance(*side, action.clone()).map(|_| ())
                        }
                        RecordedAction::Legacy { ordinal, step } if *ordinal == index => {
                            battle.apply_legacy(*ordinal, step.clone())
                        }
                        RecordedAction::Legacy { ordinal, .. } => {
                            Err(format!("expected action {index}, got {ordinal}"))
                        }
                    };
                    outcome.map_err(|error| format!("checkpoint action {index}: {error}"))?;
                }
                self.install(battle, checkpoint)
            }
        }
    }

    fn install(&mut self, battle: Battle, checkpoint: Checkpoint) -> Result<Reply, String> {
        let response = reply(&battle, Vec::new())?;
        self.battle = Some(battle);
        self.journal = Some(checkpoint);
        Ok(response)
    }
}

fn parse_command(input: &str) -> Result<Command, String> {
    serde_json::from_str(input).map_err(|error| error.to_string())
}

fn opening(command: Command) -> Result<Battle, String> {
    match command {
        Command::Start { config } => Battle::open_json(&config.to_string()),
        Command::RestoreLegacy { rules, save } => Battle::restore_legacy(*rules, save),
        _ => Err("checkpoint does not start with a battle opening".into()),
    }
}

fn reply(battle: &Battle, events: Vec<Event>) -> Result<Reply, String> {
    Ok(Reply::Ok {
        position: Box::new(battle.position()?),
        events,
    })
}
