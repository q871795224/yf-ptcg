"""Run an existing deck archive with the native Rust baseline policy."""

import argparse
import json
from pathlib import Path
import subprocess

from catalog import compile_catalog

ROOT = Path(__file__).resolve().parents[2]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path, help="JSON archive with a decks mapping")
    parser.add_argument("--deck", action="append", help="Include this deck name, repeat for each deck")
    parser.add_argument("--seed", action="append", type=int, help="Include this seed, repeat for each seed")
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    decks = json.loads(args.archive.read_text())["decks"]
    if args.deck:
        missing = set(args.deck) - decks.keys()
        if missing:
            parser.error(f"Unknown decks: {', '.join(sorted(missing))}")
        decks = {name: decks[name] for name in args.deck}
    rules, _ = compile_catalog()
    schedule = {"rules": rules, "decks": decks, "seeds": args.seed or [3, 21]}
    result = subprocess.run(
        ["cargo", "run", "--locked", "--release", "--manifest-path", ROOT / "rust/Cargo.toml",
         "-p", "ptcg-replay", "--", "--ladder", "-"],
        input=json.dumps(schedule), capture_output=True, text=True,
    )
    if result.returncode:
        parser.exit(result.returncode, result.stderr)
    report = json.loads(result.stdout)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n")
    print(f"{len(report['games'])} games, {len(report['standings'])} decks: {args.output}")


if __name__ == "__main__":
    main()
