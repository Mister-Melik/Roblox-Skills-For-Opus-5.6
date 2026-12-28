"""Roblox Fieldkit. Offline discovery, checks, project installation and ZIP builds."""

import argparse
import hashlib
import json
import os
import re
import runpy
import shutil
import stat
import sys
import tempfile
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

ROOT = Path(__file__).resolve().parent
COMMON = ("LICENSE", "NOTICE.md", "INSTALL.md", "VERSION")
FULL = COMMON + ("toolkit.py", ".claude-plugin/plugin.json", "WORKFLOWS.md")
# Review every new path before it enters an installation or ZIP.
FILES = {
    "art": [
        "assets/relay.pipe",
        "assets/gate.pipe",
        "scripts/audit_glb.py",
        "references/relay.md",
        "references/motion.md",
        "references/surfaces.md",
    ],
    "audio": ["scripts/wavcheck.py"],
    "camera": ["assets/Framing.luau"],
    "character": ["scripts/audit_motion.py", "references/contact.md", "references/animation.md"],
    "combat": ["assets/Strike.luau", "assets/HitWindow.luau", "references/wire.md"],
    "commerce": ["assets/Receipt.luau"],
    "data": ["assets/Inventory.luau", "assets/ShopStore.luau", "assets/Lease.luau", "references/storage.md"],
    "design": ["references/critique.md"],
    "director": ["scripts/route.py", "references/index.json"],
    "economy": ["assets/Pace.luau", "assets/Yields.luau"],
    "effects": ["assets/Burst.luau", "assets/Cues.luau"],
    "luau": ["assets/Lifetime.luau", "assets/Queue.luau"],
    "network": ["assets/Gate.luau", "assets/Snapshot.luau", "references/review.md"],
    "npc": ["assets/Brain.luau", "assets/Dispatch.luau"],
    "physics": ["assets/Flight.luau", "assets/Suspension.luau"],
    "playtest": ["assets/review.json", "references/capture.md", "scripts/review.py"],
    "profile": ["scripts/frames.py"],
    "quests": ["assets/Dialogue.luau", "assets/Craft.luau"],
    "release": ["assets/release.md", "references/operations.md"],
    "rounds": ["assets/Round.luau"],
    "social": ["assets/Deal.luau"],
    "studio": ["assets/slice.md", "references/investigate.md", "scripts/doctor.py", "scripts/owners.py"],
    "ui": ["assets/Grid.luau", "assets/Targets.luau", "references/matrix.md"],
    "world": ["assets/Maze.luau", "assets/Routes.luau", "references/district.md", "references/terrain.md"],
}
SKILLS = {"rbxkit-" + key: ["SKILL.md", *values] for key, values in FILES.items()}
AGENTS = {"claude": ".claude", "codex": ".agents", "portable": ".fieldkit"}


def check(condition, reason):
    if not condition:
        raise ValueError(reason)


def linked(path):
    try:
        attrs = getattr(path.lstat(), "st_file_attributes", 0)
    except FileNotFoundError:
        return False
    return path.is_symlink() or bool(attrs & stat.FILE_ATTRIBUTE_REPARSE_POINT)


def source(rel):
    path = ROOT
    for part in Path(rel).parts:
        path = path / part
        check(not linked(path), f"Linked source refused: {path}")
    check(path.is_file() and path.resolve().is_relative_to(ROOT), f"Missing or invalid file: {rel}")
    return path


def validate():
    for path in FULL:
        source(path)
    version = source("VERSION").read_text().strip()
    plugin = json.loads(source(".claude-plugin/plugin.json").read_text(encoding="utf-8"))
    check(re.fullmatch(r"\d+\.\d+\.\d+", version) and plugin["version"] == version, "Version mismatch")
    check(plugin.get("skills") == "./skills/", "Unexpected plugin path")
    folders = {p.name for p in (ROOT / "skills").iterdir() if p.is_dir()}
    check(folders == SKILLS.keys(), f"Skill inventory differs: {folders ^ SKILLS.keys()}")
    topics = json.loads(source("skills/rbxkit-director/references/index.json").read_text(encoding="utf-8"))[
        "topics"
    ]
    check(set(topics) == set(FILES) - {"director"}, "Routing index differs from inventory")
    descriptions = {}
    for name, files in SKILLS.items():
        base = Path("skills") / name
        inventory = {
            p.relative_to(ROOT / base).as_posix()
            for p in (ROOT / base).rglob("*")
            if p.is_file() and "__pycache__" not in p.parts
        }
        check(inventory == set(files), f"Resource inventory differs: {name} {inventory ^ set(files)}")
        body = source(base / "SKILL.md").read_text(encoding="utf-8")
        # Project convention is the two-field subset of YAML with a JSON-quoted description.
        match = re.fullmatch(r'---\nname: ([a-z0-9-]+)\ndescription: ("[^\n]+")\n---\n(.+)', body, re.S)
        check(match and match[1] == name and len(name) <= 64, f"Invalid frontmatter: {name}")
        description = json.loads(match[2])
        check(1 <= len(description) <= 1024 and description not in descriptions.values(), name)
        descriptions[name] = description
        for rel in files:
            text = source(base / rel).read_text(encoding="utf-8")
            check(text.strip(), f"Empty file: {rel}")
            if rel != "SKILL.md":
                check(f"]({rel})" in body, f"Unreachable resource: {name}/{rel}")
            if rel.endswith(".py"):
                compile(text, rel, "exec")
            if rel.endswith(".md"):
                for dest in re.findall(r"\]\(([^)]+)\)", text):
                    if not dest.startswith("https://"):
                        check((Path(rel).parent / dest).as_posix() in files, f"Broken link: {dest}")
                for neighbor in re.findall(r"\brbxkit-[a-z-]+", text):
                    check(neighbor in SKILLS, f"Unknown companion: {neighbor}")
    return version, descriptions


def destination(name, rel, lean):
    if lean and name != "rbxkit-director":
        return Path("rbxkit-director") / "library" / name / ("GUIDE.md" if rel == "SKILL.md" else rel)
    return Path(name) / rel


def install(project, agent, names, dry_run, lean=False):
    root = project.resolve(strict=True)
    check(root.is_dir(), "Project must be an existing directory")
    base = root / AGENTS[agent] / "skills"
    for folder in (base.parent, base):
        check(not linked(folder) and (not folder.exists() or folder.is_dir()), f"Unsafe path: {folder}")
    check(not (lean and names), "Use --lean or --skill separately")
    chosen = ["rbxkit-director"] if lean else list(dict.fromkeys(names or SKILLS))
    for name in chosen:
        check(name in SKILLS, f"Unknown skill: {name}")
        check(not os.path.lexists(base / name), f"Already exists: {base / name}")
    for name in chosen:
        print(("Would install " if dry_run else "Installing ") + str(base / name))
    if dry_run:
        return
    base.mkdir(exist_ok=True, parents=True)
    # Stage first. Each rename exposes one complete folder. No replacement or deletion of prior installs.
    with tempfile.TemporaryDirectory(dir=base, prefix=".fieldkit-") as temp:
        for name in SKILLS if lean else chosen:
            for rel in SKILLS[name]:
                dest = Path(temp) / destination(name, rel, lean)
                dest.parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(source(Path("skills") / name / rel), dest)
        for name in chosen:
            check(not os.path.lexists(base / name), f"Already exists: {base / name}")
            (Path(temp) / name).rename(base / name)


def pack(output, version):
    output.mkdir(parents=True, exist_ok=True)
    folder = output / f"roblox-fieldkit-{version}"
    folder.mkdir()  # An existing release is never overwritten.
    hashes = []
    for label, names in [
        ("roblox-fieldkit", SKILLS),
        ("roblox-fieldkit-lean", SKILLS),
        *((n, [n]) for n in SKILLS),
    ]:
        paths = {path: path for path in (FULL if label == "roblox-fieldkit" else COMMON)}
        for name in names:
            for rel in SKILLS[name]:
                entry = destination(name, rel, label == "roblox-fieldkit-lean")
                paths["skills/" + entry.as_posix()] = f"skills/{name}/{rel}"
        target = folder / f"{label}-{version}.zip"
        with ZipFile(target, "x") as bundle:
            for rel in sorted(paths):
                info = ZipInfo(rel, (2020, 1, 1, 0, 0, 0))
                info.create_system = 3
                info.external_attr = 0o100644 << 16
                data = source(paths[rel]).read_bytes().replace(b"\r\n", b"\n")
                bundle.writestr(info, data, compress_type=ZIP_DEFLATED, compresslevel=9)
        with ZipFile(target) as bundle:
            check(bundle.testzip() is None and sorted(paths) == bundle.namelist(), target.name)
        hashes.append(f"{hashlib.sha256(target.read_bytes()).hexdigest()}  {target.name}")
    (folder / "SHA256SUMS").write_text("\n".join(hashes) + "\n", encoding="ascii", newline="\n")
    return folder


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("list")
    commands.add_parser("check")
    deploy = commands.add_parser("install")
    scope = deploy.add_mutually_exclusive_group(required=True)
    scope.add_argument("--project", type=Path)
    scope.add_argument("--user", action="store_true", help="Install under the current user's home")
    deploy.add_argument(
        "--lean", action="store_true", help="One discoverable skill with a private reference library"
    )
    deploy.add_argument("--agent", required=True, choices=AGENTS)
    deploy.add_argument("--skill", action="append", choices=SKILLS)
    deploy.add_argument("--dry-run", action="store_true")
    build = commands.add_parser("pack")
    build.add_argument("--output", type=Path, default=ROOT / "dist")
    helpers = {
        "route": "director/scripts/route.py",
        "review": "playtest/scripts/review.py",
        "map": "studio/scripts/owners.py",
        "doctor": "studio/scripts/doctor.py",
    }
    for command in helpers:
        commands.add_parser(command, add_help=False, help=f"Run {command} --help for options")
    if len(sys.argv) >= 2 and sys.argv[1] in helpers:
        if hasattr(sys.stdout, "reconfigure"):
            sys.stdout.reconfigure(encoding="utf-8")
        helper = source("skills/rbxkit-" + helpers[sys.argv[1]])
        runpy.run_path(str(helper))["main"](sys.argv[2:])
        return
    args = parser.parse_args()
    try:
        version, descriptions = validate()
        if args.command == "list":
            for name, text in descriptions.items():
                print(f"{name}  {text}")
        elif args.command == "install":
            install(
                Path.home() if args.user else args.project, args.agent, args.skill, args.dry_run, args.lean
            )
        elif args.command == "pack":
            print(pack(args.output, version))
        else:
            print(f"Fieldkit {version} | {len(descriptions)} skills | OK")
    except (OSError, KeyError, ValueError, SyntaxError) as exc:
        parser.error(str(exc))


if __name__ == "__main__":
    main()
