"""Run Rust/Godot replay parity and optionally build an isolated Android probe APK."""

import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
from tempfile import mkdtemp

from catalog import compile_catalog
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT / "tools" / name) for name in ("pocket", "release")]
from finalize_apk import finalize

PROBE = ROOT / "tools/rust-engine/probe"
WORK = ROOT / ".local/rust-engine"
PACKAGE = "org.yfptcg.rustprobe"
FIXTURES = sorted((ROOT / "rust/fixtures").glob("*.json"))
LIBRARY = "libptcg_godot"


def run(args, *, env=None):
    process = subprocess.run(
        [str(arg) for arg in args], cwd=ROOT, env=env, text=True,
        stdout=subprocess.PIPE, stderr=subprocess.STDOUT, check=False, timeout=1800,
    )
    if process.returncode:
        raise RuntimeError(f"{args[0]} exited {process.returncode}\n{process.stdout}")
    return process.stdout


def checked_godot(args, marker=None):
    log = run(args)
    if any(line.startswith(("ERROR:", "SCRIPT ERROR:")) for line in log.splitlines()):
        raise RuntimeError(log)
    if marker and marker not in log:
        raise RuntimeError(f"Missing {marker}\n{log}")
    return log


def build_cargo(target=None, linker=None, *, release=False):
    env = {**os.environ, "CARGO_BUILD_JOBS": "3"}
    command = ["cargo", "build", "--locked", "--manifest-path", ROOT / "rust/Cargo.toml"]
    if target:
        env["CARGO_TARGET_AARCH64_LINUX_ANDROID_LINKER"] = str(linker)
        command.extend(["--target", target, "--release", "-p", "ptcg-godot"])
    elif release:
        command.extend(["--release", "-p", "ptcg-godot"])
    else:
        command.append("--workspace")
    run(command, env=env)


def prepare_project(project):
    game = ROOT / "game"
    cache = game / ".godot/global_script_class_cache.cfg"
    ignored = [".godot", "print_art", "lib", "ptcg.gdextension", "ptcg.gdextension.uid"]
    if cache.is_file():
        ignored.append("assets")
    shutil.copytree(game, project, ignore=shutil.ignore_patterns(*ignored))
    if cache.is_file():
        (project / ".godot").mkdir()
        shutil.copyfile(cache, project / ".godot" / cache.name)
    else:
        checked_godot(["godot", "--headless", "--editor", "--path", project, "--import"])


def stage_desktop(project, profile):
    (project / "lib").mkdir(exist_ok=True)
    shutil.copyfile(PROBE / "ptcg.gdextension", project / "ptcg.gdextension")
    shutil.copyfile(ROOT / f"rust/target/{profile}/{LIBRARY}.dylib", project / f"lib/{LIBRARY}.dylib")
    (project / ".godot").mkdir(exist_ok=True)
    extension_list = project / ".godot/extension_list.cfg"
    extensions = extension_list.read_text().splitlines() if extension_list.is_file() else []
    if "res://ptcg.gdextension" not in extensions:
        extension_list.write_text("\n".join([*extensions, "res://ptcg.gdextension"]) + "\n")


def stage(common, reference):
    stage_desktop(common, "debug")
    fixture_dir = common / "fixtures"
    fixture_dir.mkdir(exist_ok=True)
    for path in FIXTURES:
        shutil.copyfile(path, fixture_dir / path.name)
    if reference:
        ordered_match = ROOT / "rust/battle-core/tests/data/ordered-match.json"
        fixture = json.loads(ordered_match.read_text())
        fixture["rules"], excluded = compile_catalog()
        used = {card for deck in fixture["initial"]["ordered_decks"] for card in deck}
        if missing := used.intersection(excluded):
            raise RuntimeError(f"Ordered match includes unsupported catalog entries: {sorted(missing)}")
        (fixture_dir / ordered_match.name).write_text(json.dumps(fixture, ensure_ascii=False) + "\n")
        sample_deck = json.loads((ROOT / "rust/battle-core/tests/data/zekrom-deck.json").read_text())
        if missing := set(sample_deck).intersection(excluded):
            raise RuntimeError(f"Zekrom sample deck includes unsupported cards: {sorted(missing)}")
        (fixture_dir / "zekrom-deck.json").write_text(json.dumps(sample_deck, ensure_ascii=False) + "\n")
        second_deck = json.loads((ROOT / "rust/battle-core/tests/data/dual-p-09-deck.json").read_text())
        if missing := set(second_deck).intersection(excluded):
            raise RuntimeError(f"Dual sample deck includes unsupported cards: {sorted(missing)}")
        (fixture_dir / "dual-p-09-deck.json").write_text(json.dumps(second_deck, ensure_ascii=False) + "\n")
        lucario_deck = json.loads((ROOT / "rust/battle-core/tests/data/lucario-gx-deck.json").read_text())
        if missing := set(lucario_deck).intersection(excluded):
            raise RuntimeError(f"Lucario GX sample deck includes unsupported cards: {sorted(missing)}")
        (fixture_dir / "lucario-gx-deck.json").write_text(json.dumps(lucario_deck, ensure_ascii=False) + "\n")
        colorless_deck = json.loads((ROOT / "rust/battle-core/tests/data/dual-c-09-deck.json").read_text())
        if missing := set(colorless_deck).intersection(excluded):
            raise RuntimeError(f"Colorless sample deck includes unsupported cards: {sorted(missing)}")
        (fixture_dir / "dual-c-09-deck.json").write_text(json.dumps(colorless_deck, ensure_ascii=False) + "\n")
        zygarde_deck = json.loads((ROOT / "rust/battle-core/tests/data/zygarde-deck.json").read_text())
        if missing := set(zygarde_deck).intersection(excluded):
            raise RuntimeError(f"Zygarde sample deck includes unsupported cards: {sorted(missing)}")
        (fixture_dir / "zygarde-deck.json").write_text(json.dumps(zygarde_deck, ensure_ascii=False) + "\n")
        shutil.copyfile(ROOT / "rust/battle-core/tests/data/sceptile-transfer-journal.json", fixture_dir / "sceptile-transfer-journal.json")
        for name in ("tapu-lele-gx", "necrozma-gx", "raichu", "dual-r-09", "drampa", "snorlax", "bewear-gx", "rayquaza-gx", "pheromosa", "shuckle", "dual-n-06", "dual-d-02", "dual-w-02", "alolan-exeggutor-gx", "tapu-bulu", "bewear", "decidueye", "silvally", "dragonite-gx", "xerneas-gx", "dual-p-01", "dual-c-06", "shenzhen-3", "shenzhen-1", "lurantis", "dual-d-01", "dual-n-02", "shanghai-7-2", "dual-r-03", "ho-oh", "magcargo", "tapu-fini", "dual-w-04", "gx-csm1ac_058", "scizor", "sceptile", "lapras-gx", "tapu-koko", "gx-csm1bc_086", "gx-csm1ac_041", "gx-csm1dc_143", "glaceon-gx", "wishiwashi", "yveltal", "gx-csm1cc_076", "leafeon", "dual-f-07", "electrode", "dual-y-09"):
            path = ROOT / f"rust/battle-core/tests/data/{name}-deck.json"
            sample = json.loads(path.read_text())
            if missing := set(sample).intersection(excluded):
                raise RuntimeError(f"{name} sample deck includes unsupported cards: {sorted(missing)}")
            (fixture_dir / path.name).write_text(json.dumps(sample, ensure_ascii=False) + "\n")
        for name in ("incineroar", "blaziken", "salazzle", "gx-csm1ac_081", "dual-c-02", "gx-csm1ac_076", "gx-csm1ac_086", "gx-csm1ac_093"):
            path = ROOT / f"rust/battle-core/tests/data/{name}-deck.json"
            sample = json.loads(path.read_text())
            if missing := set(sample).intersection(excluded):
                raise RuntimeError(f"{name} sample deck includes unsupported cards: {sorted(missing)}")
            (fixture_dir / path.name).write_text(json.dumps(sample, ensure_ascii=False) + "\n")
        tests = common / "tests"
        tests.mkdir(exist_ok=True)
        for name in ("standard_a_theme_check.gd", "rust_engine_parity_check.gd",
                     "rust_battle_lifecycle_check.gd", "ai_v2_check.gd"):
            shutil.copyfile(ROOT / "tools/pocket/tests" / name, tests / name)


def check_elf_and_apk(apk, tools, ndk_bin, temporary, jdk):
    run([tools / "zipalign", "-c", "-P", "16", "4", apk])
    java_env = {**os.environ, "JAVA_HOME": str(jdk), "PATH": str(jdk / "bin") + os.pathsep + os.environ["PATH"]}
    run([tools / "apksigner", "verify", "--verbose", apk], env=java_env)
    badging = run([tools / "aapt", "dump", "badging", apk])
    if f"package: name='{PACKAGE}'" not in badging:
        raise RuntimeError(f"Wrong package for the isolated APK:\n{badging}")
    with ZipFile(apk) as archive:
        native = sorted(n for n in archive.namelist() if n.startswith("lib/") and n.endswith(".so"))
        if f"lib/arm64-v8a/{LIBRARY}.so" not in native:
            raise RuntimeError(f"Missing Rust library in APK: {native}")
        if any(not name.startswith("lib/arm64-v8a/") for name in native):
            raise RuntimeError(f"Unexpected ABI in APK: {native}")
        if "assets/ptcg.gdextension" not in archive.namelist():
            raise RuntimeError("Missing .gdextension registration in the APK")
        alignment = {}
        for name in native:
            elf = temporary / Path(name).name
            elf.write_bytes(archive.read(name))
            headers = run([ndk_bin / "llvm-readelf", "-lW", elf])
            values = [int(line.split()[-1], 16) for line in headers.splitlines() if line.strip().startswith("LOAD ")]
            if not values or min(values) < 16384:
                raise RuntimeError(f"ELF segments in {name} are not 16 KiB aligned: {values}")
            alignment[name] = min(values)
            if Path(name).name == f"{LIBRARY}.so":
                symbols = run([ndk_bin / "llvm-readelf", "--dyn-syms", "-W", elf])
                if not re.search(r"\bgdext_rust_init\b", symbols):
                    raise RuntimeError("Rust library is missing its GDExtension entry symbol")
    return alignment


def android_probe(probe, args, work):
    ndk_bin = args.ndk / "toolchains/llvm/prebuilt/darwin-x86_64/bin"
    build_cargo("aarch64-linux-android", ndk_bin / "aarch64-linux-android24-clang")
    shutil.copyfile(ROOT / f"rust/target/aarch64-linux-android/release/{LIBRARY}.so",
                    probe / f"lib/{LIBRARY}.so")
    shutil.copyfile(ROOT / "game/assets/back.jpg", probe / "probe-icon.jpg")
    settings = probe / "project.godot"
    settings.write_text(settings.read_text().replace(
        "[application]\n", '[application]\nconfig/icon="res://probe-icon.jpg"\n', 1))
    preset = f"""[preset.0]
name="Android"
platform="Android"
runnable=true
export_filter="all_resources"
include_filter="fixtures/*.json,expected/*.json"
exclude_filter=""
export_path=""

[preset.0.options]
custom_template/release="{args.android_template}"
architectures/armeabi-v7a=false
architectures/arm64-v8a=true
architectures/x86=false
architectures/x86_64=false
version/code=1
version/name="0.1.0"
package/unique_name="{PACKAGE}"
package/name="PTCG Rust Engine Probe"
package/signed=false
"""
    (probe / "export_presets.cfg").write_text(preset)
    apk = work / "ptcg-rust-probe.apk"
    checked_godot([args.android_godot, "--headless", "--path", probe, "--editor", "--import"])
    checked_godot([args.android_godot, "--headless", "--path", probe, "--export-release", "Android", apk])
    key = work / "probe.keystore"
    # This key is generated for the isolated package and confined to .local.
    password = "android"
    env = {**os.environ, "PTCG_PROBE_STORE_PASS": password}
    run([args.jdk / "bin/keytool", "-genkeypair", "-noprompt", "-alias", "rustprobe",
         "-dname", "CN=PTCG Rust Probe", "-keyalg", "RSA", "-validity", "3650",
         "-keystore", key, "-storepass:env", "PTCG_PROBE_STORE_PASS",
         "-keypass:env", "PTCG_PROBE_STORE_PASS"], env=env)
    finalize(apk, PACKAGE, args.android_tools, args.jdk, key, "rustprobe", password=password)
    alignment = check_elf_and_apk(apk, args.android_tools, ndk_bin, work, args.jdk)
    return {"apk": str(apk), "native_elf_alignment": alignment, "android_runtime_tested": False}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", type=Path, default=Path(shutil.which("godot") or "godot"))
    parser.add_argument("--android-godot", type=Path,
                        default=ROOT / ".local/tools/godot-mac/Godot.app/Contents/MacOS/Godot")
    parser.add_argument("--ndk", type=lambda value: Path(value).resolve(), help="Build an arm64 Android APK with this NDK")
    parser.add_argument("--android-template", type=lambda value: Path(value).resolve(),
                        default=ROOT / ".local/tools/android-build/android_debug.apk")
    parser.add_argument("--android-tools", type=lambda value: Path(value).resolve(),
                        default=ROOT / ".local/tools/android-sdk/build-tools/35.0.0")
    parser.add_argument("--jdk", type=lambda value: Path(value).resolve(),
                        default=Path("/opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home"))
    parser.add_argument("--stage-desktop", type=Path,
                        help="Install the release Rust extension in an existing isolated macOS project")
    args = parser.parse_args()
    if args.stage_desktop:
        project = args.stage_desktop.resolve()
        if not (project / "project.godot").is_file() or project == (ROOT / "game").resolve():
            parser.error("--stage-desktop requires an isolated copy of the Godot project")
        build_cargo(release=True)
        stage_desktop(project, "release")
        return
    WORK.mkdir(parents=True, exist_ok=True)
    work = Path(mkdtemp(prefix="bridge-", dir=WORK))
    print(f"RUST_VERIFY_WORK {work}", flush=True)
    build_cargo()
    reference = work / "reference"
    prepare_project(reference)
    stage(reference, True)
    print(checked_godot([args.godot, "--headless", "--path", reference, "--script",
                         "res://tests/rust_engine_parity_check.gd"], "RUST_ENGINE_PARITY_PASS"), end="")
    lifecycle = checked_godot([args.godot, "--headless", "--path", reference, "--script",
                               "res://tests/rust_battle_lifecycle_check.gd"], "RUST_BATTLE_LIFECYCLE_PASS")
    print(lifecycle, end="")
    print(checked_godot([args.godot, "--headless", "--path", reference, "--script",
                         "res://tests/ai_v2_check.gd"], "AI_V2_CHECK_PASS"), end="")
    probe = work / "probe"
    shutil.copytree(PROBE, probe)
    stage(probe, False)
    expected = probe / "expected"
    expected.mkdir()
    for path in FIXTURES:
        response = run([ROOT / "rust/target/debug/ptcg-replay", path])
        (expected / path.name).write_text(response)
    print(checked_godot([args.godot, "--headless", "--path", probe], "RUST_ANDROID_PROBE_PASS"), end="")
    report = {"fixtures": [p.stem for p in FIXTURES], "godot_reference_steps_match": True,
              "godot_bridge_cli_matches": True, "ordered_full_battle_matches": True,
              "lifecycle_checks": [line for line in lifecycle.splitlines() if line.startswith("RUST_")]}
    if args.ndk:
        report.update(android_probe(probe, args, work))
    (work / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    print(f"RUST_VERIFY_PASS {work / 'report.json'}", flush=True)


if __name__ == "__main__":
    main()
