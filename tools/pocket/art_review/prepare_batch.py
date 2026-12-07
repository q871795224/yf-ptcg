"""Prepare comparison tiles from an unregistered full-art candidate manifest."""
import argparse
import json
import shutil
from pathlib import Path


ROOT = Path(__file__).resolve().parents[3]


def image(identifier, label, path, batch):
    return {"id": identifier, "label": label, "path": str(path.relative_to(batch))}


def prepare(batch, title):
    pending = json.loads((batch / "pending-artwork.json").read_text())
    a_cards = json.loads((ROOT / "game/gallery.json").read_text())
    b_cards = json.loads((ROOT / "game/launch-b.json").read_text())["gallery"]
    by_id = {c["id"]: c for c in a_cards + b_cards}
    a_ids = {c["id"] for c in a_cards}
    originals = batch / "review-originals"
    originals.mkdir(exist_ok=True)
    entries = []
    for key, candidate in pending.items():
        refs = []
        printing_labels = []
        for printing in candidate["printing_ids"]:
            card = by_id[printing]
            tag = f'{card["uid"]} {card["rarity"]}'
            printing_labels.append(tag)
            if original := card.get("full_print"):
                source = ROOT / "game" / original.removeprefix("res://")
                extension = source.suffix
            else:
                source = ROOT / "game/print_art" / f"b-collection-{printing}.bin"
                extension = ".webp"
            path = originals / (printing + extension)
            shutil.copyfile(source, path)
            refs.append(image(f"original-{printing}", "简中原卡 · " + tag, path, batch))
        source_key = key.removeprefix("b-full-")
        model_input = batch / "sources" / (source_key + ".png")
        if model_input.is_file():
            label = "日文高清参考" if "pokemon-card.com" in candidate["reference_url"] else "模型输入参考"
            refs.append(image("model-input", label, model_input, batch))
        output = (ROOT / ".local" / candidate["source_file"]).resolve(strict=True)
        group = "A 标全图" if candidate["printing_ids"][0] in a_ids else "B 标全图训练家"
        entries.append({
            "id": key,
            "name": candidate["name"],
            "note": " · ".join(printing_labels),
            "group": group,
            "refs": refs,
            "variants": [image("candidate", candidate["model"].split(" (")[0] + " 候选", output, batch)],
        })
    entries.sort(key=lambda card: (card["group"], card["id"] != "sm1-12", card["id"]))
    with (batch / "catalog.json").open("x") as file:
        file.write(json.dumps({"title": title, "cards": entries}, ensure_ascii=False, indent=2) + "\n")
    print(f"{len(entries)} illustrations, {sum(len(c['printing_ids']) for c in pending.values())} prints")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--batch", type=Path, required=True)
    parser.add_argument("--title", default="卡图审阅")
    args = parser.parse_args()
    batch = args.batch.resolve(strict=True)
    if not batch.is_relative_to(ROOT / ".local/work"):
        parser.error("Review batches must be under .local/work")
    if (batch / "catalog.json").exists():
        parser.error("Catalog already exists; update it directly to preserve any curated choices")
    prepare(batch, args.title)


if __name__ == "__main__":
    main()
