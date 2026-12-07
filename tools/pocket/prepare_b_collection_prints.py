"""Bundle the existing Simplified Chinese prints for B cards with missing collection art."""
import hashlib
import json
import subprocess
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from tempfile import TemporaryDirectory


GAME = Path(__file__).resolve().parents[2] / "game"


def fetch_print(card, previous):
    card_id = card["id"]
    source = card["cn_url"]
    output = GAME / "print_art" / f"b-collection-{card_id}.bin"
    if previous and previous["source"] == source and output.is_file():
        if hashlib.sha256(output.read_bytes()).hexdigest() == previous["sha256"]:
            return card_id, previous
    with TemporaryDirectory(dir=output.parent) as stage:
        original = Path(stage) / "original.png"
        converted = Path(stage) / output.name
        subprocess.run(["curl", "-fsSL", "--retry", "3", "--retry-all-errors",
                        "--max-time", "30", "-o", str(original), source], check=True)
        subprocess.run(["cwebp", "-quiet", "-preset", "text", "-q", "90", "-sharp_yuv",
                        str(original), "-o", str(converted)], check=True)
        record = {"source": source, "sha256": hashlib.sha256(converted.read_bytes()).hexdigest()}
        if previous and record != previous:
            raise ValueError(f"Bundled Chinese print differs from provenance: {card_id}")
        converted.replace(output)
    return card_id, record


def main():
    cards = json.loads((GAME / "launch-b.json").read_text())["gallery"]
    cards = [c for c in cards if c["sub"] != "基本能量" and not (c.get("artwork") or c.get("full_print"))]
    path = GAME / "asset-provenance.json"
    provenance = json.loads(path.read_text())
    previous = provenance["card_images"].get("b_collection_prints", {})
    (GAME / "print_art").mkdir(exist_ok=True)
    with ThreadPoolExecutor(max_workers=12) as pool:
        records = dict(pool.map(lambda c: fetch_print(c, previous.get(c["id"])), cards))
    if records != previous:
        provenance["card_images"]["b_collection_prints"] = records
        path.write_text(json.dumps(provenance, ensure_ascii=False, indent=2) + "\n")
    print(f"{len(records)} B collection prints")


if __name__ == "__main__":
    main()
