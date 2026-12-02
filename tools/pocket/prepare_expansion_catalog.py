"""Index post-launch products and prepare the first expansion outside the game project."""

import argparse
import hashlib
import json
from pathlib import Path

from expansion_csm15_effects import ABILITIES, CARD_EFFECTS
from prepare_b_launch import PRINT_TEXT_CORRECTIONS, candidate_recipe, card_record
from prepare_full_launch_catalog import (
    BATTLE_FIELDS, DATASET_BASE, DATASET_SHA, ENERGY, PRODUCTS, ROOT, STAGE, normalize_texts,
)


FIRST_PRODUCT = "CSM1.5C"
OUTPUT = ROOT / "data/catalog/expansions"
OFFICIAL_RELEASE = {
    "CSMLC": "https://www.pokemon.cn/tcg/product/16363.html",
    "CSM1.5C": "https://www.pokemon.cn/tcg/product/16350.html",
    "CSMYC": "https://www.pokemon.cn/tcg/product/16348.html",
    "CSM2aC": "https://www.pokemon.cn/tcg/product/16344.html",
    "CSM2bC": "https://www.pokemon.cn/tcg/product/16344.html",
    "CSM2cC": "https://www.pokemon.cn/tcg/product/16344.html",
    "CSM2DC": "https://www.pokemon.cn/tcg/product/16344.html",
    "CSM2.5C": "https://www.pokemon.cn/tcg/product/16318.html",
    **{f"CSMP{variant}C": "https://www.pokemon.cn/tcg/product/16282.html" for variant in "abcdefghi"},
    "CS1aC": "https://www.pokemon.cn/tcg/product/16268.html",
    "CS1bC": "https://www.pokemon.cn/tcg/product/16268.html",
    "CS1DC": "https://www.pokemon.cn/tcg/product/16268.html",
    "CSAC": "https://www.pokemon.cn/tcg/product/16268.html",
    "CS1.5C": "https://www.pokemon.cn/tcg/product/16208.html",
    "CS2aC": "https://www.pokemon.cn/tcg/product/16174.html",
    "CS2bC": "https://www.pokemon.cn/tcg/product/16174.html",
    "CS2.5C": "https://www.pokemon.cn/tcg/product/16117.html",
    "CS2.1C": "https://www.pokemon.cn/tcg/event/16053.html",
    "CS3DC": "https://www.pokemon.cn/tcg/product/16063.html",
    "CS3aC": "https://www.pokemon.cn/tcg/product/16063.html",
    "CS3bC": "https://www.pokemon.cn/tcg/product/16063.html",
    "CSBC": "https://www.pokemon.cn/tcg/product/16063.html",
    "CSCC": "https://www.pokemon.cn/tcg/product/16063.html",
    "CS3.5C": "https://www.pokemon.cn/tcg/product/15992.html",
    "CS4aC": "https://www.pokemon.cn/tcg/product/15955.html",
    "CS4bC": "https://www.pokemon.cn/tcg/product/15955.html",
}
FIRST_PACK_PARENTS = {"海刺龙": "墨海马", "刺龙王GX": "海刺龙", "玛狃拉": "狃拉"}
SOURCE = {"url": DATASET_BASE + "ptcg_chs_infos.json", "sha256": DATASET_SHA}


def product_class(name):
    if name.startswith("补充包"):
        return "booster"
    if name.startswith("强化包"):
        return "enhancement"
    if "专题包" in name:
        return "specialty"
    if name.startswith(("宝石包", "收集啦151")) and "礼盒" not in name and "展示" not in name:
        return "collection"
    return "related"


def release_index(collections):
    dates = {}
    for item in collections:
        code = item["commodityCode"]
        if code in PRODUCTS or item["salesDate"] <= "2022-10-28":
            continue
        name = item["name"].strip()
        product = {
            "code": code, "name": name, "kind": product_class(name),
            "source_printings": len(item["cards"]),
        }
        if code in OFFICIAL_RELEASE:
            product["official"] = OFFICIAL_RELEASE[code]
        dates.setdefault(item["salesDate"], []).append(product)
    return {"source": SOURCE, "releases": [
        {"date": date, "products": sorted(items, key=lambda p: p["code"])}
        for date, items in sorted(dates.items())
    ]}


def fingerprint(details):
    rule_text = normalize_texts({key: details.get(key) for key in BATTLE_FIELDS})
    return hashlib.sha256(json.dumps(rule_text, ensure_ascii=False, sort_keys=True).encode()).hexdigest()[:20]


def prepare_first_pack(collections):
    launch = json.loads((ROOT / "data/catalog/launch-pool.json").read_text())
    index = json.loads((ROOT / "game/data.json").read_text())
    b_launch = json.loads((ROOT / "game/launch-b.json").read_text())
    playable = {
        card["set_code"] + "_" + card["card_index"]: card
        for card in index["cards"] + b_launch["cards"] if card.get("playable", True)
    }
    prints_by_id = {printing["id"]: printing for printing in launch["printings"]}
    known_prints = {
        prints_by_id[PRINT_TEXT_CORRECTIONS.get(p["id"], p["id"])]["source_rules_key"]: playable[p["uid"]]
        for p in launch["printings"] if p["uid"] in playable
    }
    known_effects = {**index["a_effects"], **b_launch["effects"]}
    known_abilities = {
        (a["name"], a["text"]): known_effects[card["effect_id"]]["ability"]
        for card in playable.values() for a in card["abilities"]
        if known_effects.get(card["effect_id"], {}).get("ability")
    }
    parents = {c["name"]: c["parent"] for c in launch["cards"] if c["parent"]}
    parents.update(FIRST_PACK_PARENTS)

    product = next(c for c in collections if c["commodityCode"] == FIRST_PRODUCT)
    assert product["salesDate"] == "2022-12-16"
    originals = sorted(product["cards"], key=lambda p: p["id"])
    effects_by_key = {
        fingerprint(p["details"]): CARD_EFFECTS[number]
        for p in originals
        if (number := p["details"]["collectionNumber"].split("/")[0]) in CARD_EFFECTS
    }
    abilities_by_key = {
        fingerprint(p["details"]): ABILITIES[number]
        for p in originals
        if (number := p["details"]["collectionNumber"].split("/")[0]) in ABILITIES
    }
    cards, printings, effects = {}, [], {}
    for p in originals:
        details = p["details"]
        number = details["collectionNumber"].split("/")[0]
        key = fingerprint(details)
        name = details["cardName"]
        stage = STAGE.get(details.get("evolveText"), "")
        old = known_prints.get(key)
        meta = {
            "product": FIRST_PRODUCT, "number": details["collectionNumber"], "name": name,
            "stage": stage, "parent": parents[name] if stage in ("Stage 1", "Stage 2") else "",
            "kind": details["cardTypeText"], "regulation_mark": details.get("regulationMarkText"),
            "subtype": details.get("evolveText") or details.get("trainerTypeText") or details.get("energyTypeText"),
            "energy_type": ENERGY.get(details.get("attribute"), "C"),
            "gx": name.endswith("GX"), "mark": details.get("regulationMarkText"),
        }
        identity = old["rule_identity"] if old else f"launch:{key}"
        eid = old["effect_id"] if old else f"expansion:{key}"
        uid = f"{FIRST_PRODUCT}_{number}"
        if key not in effects:
            if name.endswith("◇"):
                status = {"pending": ["棱镜之星"]}
            elif old:
                status = {"reuse": old["set_code"] + "_" + old["card_index"]}
            else:
                recipe = candidate_recipe(card_record(meta, details, identity, eid), effects_by_key.get(key),
                                          abilities_by_key.get(key, {}), known_abilities)
                status = {"pending": recipe["pending"]} if recipe["pending"] else {"recipe": recipe}
            effects[key] = status
        record = card_record(meta, details, identity, eid)
        if uid in cards:
            assert cards[uid] == record, f"Conflicting rules for {uid}"
        cards[uid] = record
        printings.append({
            "id": str(p["id"]), "uid": uid, "image": p["image"], "rarity": details["rarityText"],
            "source_rules_key": key,
        })
    assert len(cards) == 88 and len(printings) == 131
    return {
        "product": FIRST_PRODUCT, "date": product["salesDate"], "official": OFFICIAL_RELEASE[FIRST_PRODUCT],
        "source": SOURCE, "cards": dict(sorted(cards.items())), "printings": printings, "coverage": effects,
    }


def write(path, result, check):
    content = json.dumps(result, ensure_ascii=False, indent=2) + "\n"
    if check:
        assert path.read_text() == content, path
    else:
        path.write_text(content)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, required=True)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    content = args.source.read_bytes()
    assert hashlib.sha256(content).hexdigest() == DATASET_SHA, "Unexpected expansion source revision"
    collections = json.loads(content)["collections"]
    index = release_index(collections)
    first = prepare_first_pack(collections)
    write(OUTPUT / "releases.json", index, args.check)
    write(OUTPUT / f"{FIRST_PRODUCT}.json", first, args.check)
    coverage = first["coverage"].values()
    print(f"EXPANSION_CATALOG_PASS dates={len(index['releases'])} cards={len(first['cards'])} "
          f"printings={len(first['printings'])} new_recipes={sum('recipe' in c for c in coverage)} "
          f"reuses={sum('reuse' in c for c in coverage)} pending={sum('pending' in c for c in coverage)}")


if __name__ == "__main__":
    main()
