"""Import the reviewed A-pool artwork without changing originals or card identities.

Use --source with the Personal preview directory to import; --check verifies the
bundled files against the checked-in manifest without needing Personal history.
"""

import argparse
import csv
from hashlib import sha256
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MANIFEST = ROOT / "game/generated-art.json"


def digest(path):
    return sha256(path.read_bytes()).hexdigest()


def read_csv(path):
    with path.open(encoding="utf-8-sig", newline="") as stream:
        return list(csv.DictReader(stream))


def write_json(path, data):
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n")


def selected_sources(source, gallery):
    # Match the first twenty samples by their original Chinese file, never name.
    by_original = {}
    for card in gallery:
        if card.get("cn_original"):
            original = ROOT / "game" / card["cn_original"].removeprefix("res://")
            by_original.setdefault(digest(original), set()).add(card["artwork"])
    chosen = {}
    for folder in sorted((source / "batch-20").iterdir()):
        if not folder.is_dir():
            continue
        matches = by_original[digest(folder / "cn.png")]
        if len(matches) != 1:
            raise ValueError(f"Ambiguous sample original: {folder.name}")
        key = next(iter(matches))
        chosen[key] = (folder / "textless.png", "Personal image generation", "initial_sample")
    if len(chosen) != 20:
        raise ValueError("Expected twenty initial samples")
    # The original Wicke trial is explicitly the full-art sm3-147 printing.
    chosen["sm3-147"] = (source / "wicke-textless.png", "Personal image generation", "initial_sample")
    repair = json.loads((source / "repair-43/selection.json").read_text())
    decisions = json.loads((source / "review-studio/decisions.json").read_text())
    if set(decisions) != set(repair):
        raise ValueError("Every repaired artwork must have an explicit final choice")
    rows = read_csv(source / "remaining-113/status.csv")
    if len(rows) != 113:
        raise ValueError("Expected 113 subsequent artworks")
    for row in rows:
        key = row["构图编号"]
        if key in chosen:
            raise ValueError(f"Duplicate artwork: {key}")
        if key not in decisions:
            chosen[key] = (source / "remaining-113" / row["结果路径"], row["候选来源"], "thumbnail_review")
            continue
        decision = decisions[key]
        if decision == "prior":
            path = Path(repair[key]["path"])
            model = repair[key]["model"]
        elif decision.startswith(("flux3-", "flux2-full-", "flux2-painted-", "flux2-", "qwen-")):
            kind, number = decision.rsplit("-", 1)
            candidates = sorted((source / "repair-43" / kind / key).rglob("result.png"))
            path = candidates[int(number) - 1]
            model = {"flux3": "FLUX.3", "flux2-full": "FLUX.2 Klein 4B"}.get(kind, kind)
        else:
            raise ValueError(f"Unresolved final choice: {key} {decision}")
        chosen[key] = (path, model, "final_selection:" + decision)
    if len(chosen) != 134:
        raise ValueError("Expected 134 distinct artworks")
    return chosen


def verify():
    manifest = json.loads(MANIFEST.read_text())
    artworks = manifest["artworks"]
    gallery = json.loads((ROOT / "game/gallery.json").read_text())
    ids = {card["id"]: card for card in gallery}
    b_gallery = json.loads((ROOT / "game/launch-b.json").read_text())["gallery"]
    total_printings = 0
    for key, entry in artworks.items():
        target = ROOT / "game" / entry["resource"].removeprefix("res://")
        if target.parent != ROOT / "game/print_art" or digest(target) != entry["sha256"]:
            raise ValueError(f"Missing or changed bundled artwork: {key}")
        if target.read_bytes()[:4] != b"RIFF":
            raise ValueError(f"Expected WebP illustration: {key}")
        if key.startswith("b-full-"):
            actual = sorted(c["id"] for c in b_gallery if "b-full-" + c["uid"] == key)
        else:
            actual = sorted(c["id"] for c in gallery if c.get("artwork") == key)
            for ident in actual:
                if ids[ident]["reference"] != key:
                    raise ValueError(f"Artwork composition mismatch: {ident}")
        if not actual or actual != entry["printing_ids"]:
            raise ValueError(f"Changed printing mapping: {key}")
        total_printings += len(actual)
    provenance = json.loads((ROOT / "game/asset-provenance.json").read_text())
    record = provenance["card_images"]["generated_illustrations"]
    if record["manifest_sha256"] != digest(MANIFEST) or record["artworks"] != len(artworks):
        raise ValueError("Generated artwork provenance is stale")
    print(f"GENERATED_ART_PASS artworks={len(artworks)} printings={total_printings}")


def import_art(source):
    from PIL import Image

    gallery = json.loads((ROOT / "game/gallery.json").read_text())
    sources = selected_sources(source, gallery)
    originals = {row["构图参考编号"]: row for row in read_csv(source / "remaining-artwork.csv")}
    entries = {}
    for key, (path, model, review) in sorted(sources.items()):
        path = path.resolve()
        if not path.is_relative_to(source.resolve()):
            raise ValueError(f"Source outside preview directory: {key}")
        prints = [c for c in gallery if c.get("artwork") == key]
        if not prints:
            raise ValueError(f"Unmapped artwork: {key}")
        target = ROOT / "game/print_art" / (key + "-generated-art.bin")
        with Image.open(path) as image:
            image = image.convert("RGB")
            image.save(target, format="WEBP", lossless=True, method=6)
            width, height = image.size
        reference = originals.get(key, {})
        entries[key] = {
            "name": prints[0]["name"], "asset_key": key + "-generated",
            "resource": "res://print_art/" + target.name,
            "sha256": digest(target), "width": width, "height": height,
            "source_file": path.relative_to(source.resolve()).as_posix(),
            "source_sha256": digest(path), "model": model, "review": review,
            "reference_url": reference.get("英文参考网址", f"https://images.pokemontcg.io/{key.replace('-', '/')}_hires.png"),
            "printing_ids": sorted(c["id"] for c in prints),
            "conversion": "Lossless WebP; original composition and dimensions preserved",
        }
    write_json(MANIFEST, {"version": 1, "date": "2026-12-02", "artworks": entries})
    provenance_path = ROOT / "game/asset-provenance.json"
    provenance = json.loads(provenance_path.read_text())
    printings = sum(len(entry["printing_ids"]) for entry in entries.values())
    provenance["card_images"]["derived_layout"] = (
        f"{len(entries)} generated full-composition illustrations supply native Chinese templates for {printings} matching printings. "
        "Other GX prints retain their complete Simplified Chinese composition. Original Chinese and English references remain separately available."
    )
    provenance["card_images"]["generated_illustrations"] = {
        "manifest": "generated-art.json", "manifest_sha256": digest(MANIFEST),
        "artworks": len(entries), "source": "Personal image generation and local FLUX candidates; repaired artworks selected by maintainer, other candidates retained",
        "rights": "Derived Pokémon card imagery; excluded from Apache code license",
    }
    write_json(provenance_path, provenance)
    verify()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--source", type=Path)
    mode.add_argument("--check", action="store_true")
    args = parser.parse_args()
    if args.check:
        verify()
    else:
        import_art(args.source)


if __name__ == "__main__":
    main()
