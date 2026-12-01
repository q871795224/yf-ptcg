"""Import metadata for the four launch products; this does not enable battle effects."""
import argparse
import csv
import hashlib
import json
from pathlib import Path
import unicodedata

ROOT = Path(__file__).resolve().parents[2]
DATASET_REV = "76c1f5214bcd766a6ae15ef2904fb0adeb4d5a94"
DATASET_BASE = f"https://raw.githubusercontent.com/duanxr/PTCG-CHS-Datasets/{DATASET_REV}/"
DATASET_SHA = "42d8c80eba57d10c1d9d73e5bc42bdfae73e88baded5866d3f48154f5d3614e0"
SPECIES_REV = "de6760be38b60a3024f1d9054330ff265f0dc619"
SPECIES_BASE = f"https://raw.githubusercontent.com/PokeAPI/pokeapi/{SPECIES_REV}/data/v2/csv/"
SPECIES_SHA = "e66e2eeb25fd3836b0ebab6bf87bbf01960aa3c0555e2bac495fa8393c5e0c45"
SPECIES_NAMES_SHA = "dccdc3dfaae50ab69802b97eeeb7418d5aadf00664366d0c91f73c02345850ce"
PRODUCTS = {"CSM1DC", "CSM1aC", "CSM1bC", "CSM1cC"}
ENERGY = dict(zip(map(str, range(1, 12)), "GRWLPFDMYNC"))
STAGE = {"基础": "Basic", "1阶进化": "Stage 1", "2阶进化": "Stage 2"}
BATTLE_FIELDS = ("cardName", "cardTypeText", "evolveText", "hp", "attribute", "weaknessType", "weaknessFormula", "resistanceType", "resistanceFormula", "retreatCost", "ruleText", "abilityItemList", "cardFeatureItemList", "energyTypeText", "trainerTypeText")


def nfkc(text):
    return unicodedata.normalize("NFKC", text)


def normalize_texts(value):
    if value is None:
        return ""
    if isinstance(value, str):
        if value in ("", "none"):
            return ""
        return value.replace("\\\\n", "\n").replace("\\n", "\n").strip()
    if isinstance(value, list):
        return [normalize_texts(item) for item in value] if value else ""
    if isinstance(value, dict):
        return {k: normalize_texts(v) for k, v in value.items()} if value else ""
    return value


def prepare(source, species_path, names_path):
    raw = source.read_bytes()
    assert hashlib.sha256(raw).hexdigest() == DATASET_SHA, "Unexpected source revision"
    assert hashlib.sha256(species_path.read_bytes()).hexdigest() == SPECIES_SHA, "Unexpected species revision"
    assert hashlib.sha256(names_path.read_bytes()).hexdigest() == SPECIES_NAMES_SHA, "Unexpected species names revision"
    dataset = json.loads(raw)
    species = {int(r["id"]): r for r in csv.DictReader(species_path.open())}
    name_to_id = {nfkc(r["name"]): int(r["pokemon_species_id"]) for r in csv.DictReader(names_path.open()) if r["local_language_id"] == "12"}
    id_to_name = {sid: name for name, sid in name_to_id.items()}
    products = [c for c in dataset["collections"] if c["commodityCode"] in PRODUCTS]
    assert len(products) == 4 and all(p["salesDate"] == "2022-10-28" for p in products)
    originals = [c for p in products for c in p["cards"]]
    assert len(originals) == 1332
    pokemon_names = {c["details"]["cardName"] for c in originals if c["details"]["cardTypeText"] == "宝可梦"}
    canonical_names = {nfkc(name): name for name in pokemon_names}
    parents = {}
    for original in originals:
        d = original["details"]
        name = d["cardName"]
        if d["cardTypeText"] != "宝可梦" or d.get("evolveText") == "基础":
            continue
        if name in ("头盖龙", "宝宝暴龙"):
            parents[name] = "谜之化石"
            continue
        plain = nfkc(name.removesuffix("GX").removesuffix("◇"))
        alola = plain.startswith("阿罗拉 ")
        if alola:
            plain = plain[4:]
        assert plain in name_to_id, name
        sid = name_to_id[plain]
        parent_id = species[sid]["evolves_from_species_id"]
        assert parent_id, name
        parent = id_to_name[int(parent_id)]
        if alola and "阿罗拉 " + parent in canonical_names:
            parent = "阿罗拉 " + parent
        assert parent in canonical_names, (name, parent)
        parents[name] = canonical_names[parent]
    cards = {}
    printings = []
    for original in originals:
        d = original["details"]
        code = d["commodityCode"]
        number = d["collectionNumber"].split("/")[0]
        uid = code + "_" + number
        fingerprint = normalize_texts({k: d.get(k) for k in BATTLE_FIELDS})
        rules_key = hashlib.sha256(json.dumps(fingerprint, ensure_ascii=False, sort_keys=True).encode()).hexdigest()[:20]
        item = {
            "uid": uid, "name": d["cardName"], "product": code, "number": d["collectionNumber"],
            "kind": d["cardTypeText"], "subtype": d.get("evolveText") or d.get("trainerTypeText") or d.get("energyTypeText"),
            "stage": STAGE.get(d.get("evolveText"), ""), "parent": parents.get(d["cardName"], ""),
            "energy_type": ENERGY.get(d.get("attribute"), "C"), "mark": d.get("regulationMarkText"),
            "gx": d["cardName"].endswith("GX"), "prism_star": d["cardName"].endswith("◇"),
        }
        if uid in cards:
            assert cards[uid] == item, f"Conflicting metadata for {uid}"
        cards[uid] = item
        printings.append({"id": str(original["id"]), "uid": uid, "rarity": d["rarityText"], "image": original["image"], "source_rules_key": rules_key})
    assert len(cards) == 972
    assert {c["mark"] for c in cards.values()} == {"A", "B", None}
    assert len({p["id"] for p in printings}) == len(printings)
    for item in cards.values():
        if item["stage"] != "Basic" and item["kind"] == "宝可梦":
            assert item["parent"], item["name"]
    parent_sources = {
        "method": "PokeAPI species-parent links and zh-Hans names, restricted to each card's printed evolution stage; Basic cards do not inherit baby-Pokemon prerequisites.",
        "species_csv": SPECIES_BASE + species_path.name,
        "species_csv_sha256": hashlib.sha256(species_path.read_bytes()).hexdigest(),
        "names_csv": SPECIES_BASE + names_path.name,
        "names_csv_sha256": hashlib.sha256(names_path.read_bytes()).hexdigest(),
        "overrides": [
            {"child": "头盖龙", "parent": "谜之化石", "basis": "Printed Chinese evolution box", "card_image": DATASET_BASE + next(c["image"] for c in originals if c["details"]["cardName"] == "头盖龙")},
            {"child": "宝宝暴龙", "parent": "谜之化石", "basis": "Printed Chinese evolution box", "card_image": DATASET_BASE + next(c["image"] for c in originals if c["details"]["cardName"] == "宝宝暴龙")},
        ],
        "normalizations": ["NFKC converts 多边兽２型 to 多边兽2型", "Regional forms retain 阿罗拉 prefix on the parent only where that form exists in this pool"],
    }
    return {"schema": 1, "status": "Complete source metadata for combination planning. B battle effects, art import and runtime registration are deferred.",
            "source": {"url": DATASET_BASE + "ptcg_chs_infos.json", "sha256": DATASET_SHA},
            "parent_sources": parent_sources,
            "products": [{"code": p["commodityCode"], "name": p["name"], "release_date": p["salesDate"]} for p in sorted(products, key=lambda p: p["commodityCode"])],
            "cards": [cards[k] for k in sorted(cards)], "printings": sorted(printings, key=lambda p: int(p["id"]))}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", required=True, type=Path)
    parser.add_argument("--species", required=True, type=Path)
    parser.add_argument("--species-names", required=True, type=Path)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    result = prepare(args.source, args.species, args.species_names)
    path = ROOT / "data/catalog/launch-pool.json"
    text = json.dumps(result, ensure_ascii=False, indent=2) + "\n"
    if args.check:
        assert path.read_text() == text, "Catalog metadata is stale"
    else:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)
    print(f"LAUNCH_METADATA_PASS cards={len(result['cards'])} printings={len(result['printings'])}")


if __name__ == "__main__":
    main()
