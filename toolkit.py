"""Roblox Fieldkit. Offline discovery, checks, project installation and ZIP builds."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import stat
import tempfile
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

ROOT = Path(__file__).resolve().parent
COMMON = ("LICENSE", "NOTICE.md", "INSTALL.md", "VERSION")
FULL = COMMON + ("toolkit.py", ".claude-plugin/plugin.json", "WORKFLOWS.md")
# Explicit release allowlist, including the two executable helpers.
FILES = {
    "art": ["assets/relay.pipe", "scripts/audit_glb.py", "references/relay.md", "references/motion.md"],
    "combat": ["assets/Strike.luau", "references/wire.md"],
    "data": ["assets/Inventory.luau", "assets/ShopStore.luau", "references/storage.md"],
    "economy": ["assets/Pace.luau"],
    "effects": ["assets/Burst.luau"],
    "luau": ["assets/Lifetime.luau"],
    "npc": ["assets/Brain.luau"],
    "profile": ["scripts/frames.py"],
    "release": ["assets/release.md"],
    "studio": ["assets/slice.md"],
    "ui": ["assets/Grid.luau", "references/matrix.md"],
    "world": ["assets/Maze.luau"],
}
SKILLS = {"rbxkit-" + key: ["SKILL.md", *values] for key, values in FILES.items()}
AGENTS = {"claude": ".claude", "codex": ".agents"}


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
    descriptions = {}
    for name, files in SKILLS.items():
        base = Path("skills") / name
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


def install(project, agent, names, dry_run):
    root = project.resolve(strict=True)
    check(root.is_dir(), "Project must be an existing directory")
    base = root / AGENTS[agent] / "skills"
    for folder in (base.parent, base):
        check(not linked(folder) and (not folder.exists() or folder.is_dir()), f"Unsafe path: {folder}")
    chosen = list(dict.fromkeys(names or SKILLS))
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
        for name in chosen:
            for rel in SKILLS[name]:
                dest = Path(temp) / name / rel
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
    for label, names in [("roblox-fieldkit", SKILLS), *((n, [n]) for n in SKILLS)]:
        paths = list(FULL if label == "roblox-fieldkit" else COMMON)
        paths.extend(f"skills/{name}/{rel}" for name in names for rel in SKILLS[name])
        target = folder / f"{label}-{version}.zip"
        with ZipFile(target, "x") as bundle:
            for rel in sorted(paths):
                info = ZipInfo(rel, (2020, 1, 1, 0, 0, 0))
                info.create_system = 3
                info.external_attr = 0o100644 << 16
                data = source(rel).read_bytes().replace(b"\r\n", b"\n")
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
    deploy.add_argument("--project", required=True, type=Path)
    deploy.add_argument("--agent", required=True, choices=AGENTS)
    deploy.add_argument("--skill", action="append", choices=SKILLS)
    deploy.add_argument("--dry-run", action="store_true")
    build = commands.add_parser("pack")
    build.add_argument("--output", type=Path, default=ROOT / "dist")
    args = parser.parse_args()
    try:
        version, descriptions = validate()
        if args.command == "list":
            for name, text in descriptions.items():
                print(f"{name}  {text}")
        elif args.command == "install":
            install(args.project, args.agent, args.skill, args.dry_run)
        elif args.command == "pack":
            print(pack(args.output, version))
        else:
            print(f"Fieldkit {version} | {len(descriptions)} skills | OK")
    except (OSError, KeyError, ValueError, SyntaxError) as exc:
        parser.error(str(exc))


if __name__ == "__main__":
    main()
