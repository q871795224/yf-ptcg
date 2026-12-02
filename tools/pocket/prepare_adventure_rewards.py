"""Compile the approved launch reward classification into Godot runtime data."""
import argparse
import json

from compare_launch_reward_scopes import ROOT, analyze


def build():
    launch = json.loads((ROOT / "data/catalog/launch-pool.json").read_text())
    audit = analyze(launch)
    recipes = audit["four_name_evolution_recipes"]
    themes = json.loads((ROOT / "data/rewards/supporter-effect-groups.json").read_text())
    return {
        "short_families": [family["names"] for family in audit["families_by_size"]["2"]],
        "families": [
            recipe["names"]
            for category in ("three_plus_helper", "direct_four", "large_families")
            for recipe in recipes[category]
        ],
        "parents": {
            card["name"]: card["parent"] for card in launch["cards"]
            if card["parent"]
        },
        "standalone": audit["standalone_non_gx_names"],
        "trainers": themes["eligible_trainer_names"],
        "themes": [
            {"title": group["title"], "core": group["core_candidates"], "related": group["related_candidates"]}
            for group in themes["groups"] if group["mode"] != "auxiliary_tag_only"
        ],
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    data = build()
    output = ROOT / "game/adventure-reward-rules.json"
    content = json.dumps(data, ensure_ascii=False, separators=(",", ":")) + "\n"
    if args.check:
        assert output.read_text() == content, "Regenerate adventure reward rules"
    else:
        output.write_text(content)
    print(f"ADVENTURE_REWARD_DATA_PASS short={len(data['short_families'])} "
          f"families={len(data['families'])} standalone={len(data['standalone'])} "
          f"themes={len(data['themes'])}")


if __name__ == "__main__":
    main()
