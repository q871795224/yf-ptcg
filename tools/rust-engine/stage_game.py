"""Generate the rules and native library for the full Godot game."""

import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess

from catalog import compile_catalog

ROOT = Path(__file__).resolve().parents[2]
TARGET = "aarch64-linux-android"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--project", type=Path, default=ROOT / "game")
    parser.add_argument("--ndk", type=Path, help="Also build the Android arm64 library")
    args = parser.parse_args()
    project = args.project.resolve(strict=True)
    if not (project / "project.godot").is_file():
        parser.error(f"Godot project missing: {project}")

    rules, excluded = compile_catalog()
    if excluded:
        parser.error(f"Unconverted launch cards: {', '.join(sorted(excluded))}")

    native_dir = project / "lib"
    native_dir.mkdir(exist_ok=True)
    target_dir = Path(os.environ.get("CARGO_TARGET_DIR", ROOT / "rust/target")).resolve()
    env = {**os.environ, "CARGO_TARGET_DIR": str(target_dir)}
    cargo = ["cargo", "build", "--locked", "--release", "-p", "ptcg-godot",
             "--manifest-path", ROOT / "rust/Cargo.toml"]
    subprocess.run(cargo, env=env, check=True)
    desktop = "libptcg_godot.dylib"
    shutil.copyfile(target_dir / "release" / desktop, native_dir / desktop)

    if args.ndk:
        toolchain, = (args.ndk / "toolchains/llvm/prebuilt").glob("darwin-*/bin")
        env["CARGO_TARGET_AARCH64_LINUX_ANDROID_LINKER"] = str(toolchain / f"{TARGET}24-clang")
        subprocess.run([*cargo, "--target", TARGET], env=env, check=True)
        android = "libptcg_godot.so"
        shutil.copyfile(target_dir / TARGET / "release" / android, native_dir / android)

    path = project / "native-battle-rules.json"
    path.write_text(json.dumps(rules, ensure_ascii=False, separators=(",", ":")) + "\n")
    shutil.copyfile(Path(__file__).with_name("probe") / "ptcg.gdextension", project / "ptcg.gdextension")


if __name__ == "__main__":
    main()
