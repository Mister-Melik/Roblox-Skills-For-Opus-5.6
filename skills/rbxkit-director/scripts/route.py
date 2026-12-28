"""Route a Roblox task to at most two short guides. Offline, no model calls."""

import argparse
import json
import re
import sys
from pathlib import Path

BASE = Path(__file__).resolve().parents[1]
INDEX = json.loads((BASE / "references/index.json").read_text(encoding="utf-8"))


def rank(task):
    words = " " + re.sub(r"[^a-z0-9]+", " ", task.lower()).strip() + " "
    scores = {}
    for key, phrases in INDEX["topics"].items():
        hits = [p for p in phrases.split("|") if " " + p + " " in words]
        if hits:
            scores[key] = sum((p.count(" ") + 1) ** 2 for p in hits)
    return sorted(scores, key=lambda key: -scores[key])[:2] or ["studio"]


def locate(key):
    name = "rbxkit-" + key
    for path in (BASE / "library" / name / "GUIDE.md", BASE.parent / name / "SKILL.md"):
        if path.is_file():
            return path
    return None


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("task", nargs="?", default="")
    parser.add_argument(
        "--brief", action="store_true", help="Print a portable text brief with the guide bodies"
    )
    parser.add_argument("--one", action="store_true", help="Limit output to the first guide")
    args = parser.parse_args(argv)
    if not args.task.strip():
        parser.error("Provide a short task")
    if args.brief:
        print("Roblox task —", args.task)
        print(
            "Work in the authoritative source. Respect the requested scope. Reproduce first, "
            "verify the fix with a failure case and report evidence gaps. Inspect actual frames "
            "and listen before claiming visual or audio quality. No live writes without authorization."
        )
    for key in rank(args.task)[: 1 if args.one else 2]:
        path = locate(key)
        if path is None:
            print(f"Optional guide rbxkit-{key} is not installed.")
        elif args.brief:
            print(f"\n## rbxkit-{key} (resources relative to this guide in the Fieldkit library)")
            print(path.read_text(encoding="utf-8").split("---\n", 2)[-1].strip())
        else:
            print(path)


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    main()
