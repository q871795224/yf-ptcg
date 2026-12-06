use ptcg_battle_core::{Response, Session, ladder_json, replay_json};
use std::{
    env, fs,
    io::{self, BufRead, Read, Write},
    process::ExitCode,
};

fn input() -> io::Result<String> {
    let mut args = env::args_os().skip(1);
    match (args.next(), args.next()) {
        (Some(path), None) => fs::read_to_string(path),
        (None, None) => {
            let mut text = String::new();
            io::stdin().read_to_string(&mut text)?;
            Ok(text)
        }
        _ => Err(io::Error::new(
            io::ErrorKind::InvalidInput,
            "usage: ptcg-replay [fixture.json | --play | --ladder <schedule.json|->]",
        )),
    }
}

fn play() -> io::Result<()> {
    let mut session = Session::default();
    let mut output = io::stdout().lock();
    for command in io::stdin().lock().lines() {
        writeln!(output, "{}", session.command(&command?))?;
        output.flush()?;
    }
    Ok(())
}

fn main() -> ExitCode {
    if let [_, mode, path] = &env::args_os().collect::<Vec<_>>()[..]
        && mode == "--ladder"
    {
        let schedule = if path == "-" {
            let mut text = String::new();
            io::stdin().read_to_string(&mut text).map(|_| text)
        } else {
            fs::read_to_string(path)
        };
        return match schedule
            .map_err(|error| error.to_string())
            .and_then(|text| ladder_json(&text))
        {
            Ok(result) => {
                println!("{result}");
                ExitCode::SUCCESS
            }
            Err(error) => {
                eprintln!("{error}");
                ExitCode::FAILURE
            }
        };
    }
    if env::args_os().len() == 2 && env::args_os().nth(1).as_deref() == Some("--play".as_ref()) {
        return match play() {
            Ok(()) => ExitCode::SUCCESS,
            Err(error) => {
                eprintln!("{error}");
                ExitCode::FAILURE
            }
        };
    }
    let response = match input() {
        Ok(text) => replay_json(&text),
        Err(error) => Response::Error {
            message: error.to_string(),
        },
    };
    println!(
        "{}",
        serde_json::to_string(&response).expect("response serialization")
    );
    if matches!(response, Response::Ok { .. }) {
        ExitCode::SUCCESS
    } else {
        ExitCode::FAILURE
    }
}
