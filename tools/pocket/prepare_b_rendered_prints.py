"""Rebuild the verified English references and illustration windows for B prints."""
import hashlib
import json
import subprocess
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from tempfile import TemporaryDirectory


GAME = Path(__file__).resolve().parents[2] / "game"


def sha256(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def render(source, reference, artwork, crop):
    subprocess.run(["cwebp", "-quiet", "-preset", "text", "-q", "93", "-sharp_yuv",
                    str(source), "-o", str(reference)], check=True)
    subprocess.run(["cwebp", "-quiet", "-preset", "picture", "-q", "94", "-sharp_yuv",
                    "-crop", *map(str, crop), str(source), "-o", str(artwork)], check=True)


def rebuild(record):
    root = GAME / "print_art"
    reference = root / (record["asset"] + ".bin")
    artwork = root / (record["asset"] + "-art.bin")
    paths = [(reference, record["reference_sha256"]), (artwork, record["artwork_sha256"])]
    if all(path.is_file() and sha256(path) == digest for path, digest in paths):
        return
    with TemporaryDirectory(dir=root) as folder:
        stage = Path(folder)
        source = stage / "original.img"
        subprocess.run(["curl", "-fsSL", "--retry", "3", "--retry-all-errors", "--max-time", "30",
                        "-o", str(source), record["source"]], check=True)
        if sha256(source) != record["source_sha256"]:
            raise ValueError("English source image changed: " + record["asset"])
        render(source, stage / reference.name, stage / artwork.name, record["crop"])
        for path, digest in paths:
            if sha256(stage / path.name) != digest:
                raise ValueError("English card output differs from provenance: " + path.name)
        for path, _ in paths:
            (stage / path.name).replace(path)


def main():
    records = json.loads((GAME / "asset-provenance.json").read_text())["card_images"]["b_rendered_prints"]
    unique = {record["asset"]: record for record in records.values()}
    (GAME / "print_art").mkdir(exist_ok=True)
    with ThreadPoolExecutor(max_workers=8) as pool:
        list(pool.map(rebuild, unique.values()))
    print(f"{len(records)} B card numbers, {len(unique)} rendered artwork and reference pairs")


if __name__ == "__main__":
    main()
