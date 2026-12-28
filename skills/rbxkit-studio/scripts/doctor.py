"""Read Rojo project mappings and check local tooling without executing a project or a binary."""

import argparse
import json
import os
import shutil
import stat
import sys
from pathlib import Path


def linked(path):
    return path.is_symlink() or bool(
        getattr(path.lstat(), "st_file_attributes", 0) & stat.FILE_ATTRIBUTE_REPARSE_POINT
    )


def inspect_source(root, value):
    if isinstance(value, dict):
        optional = set(value) == {"optional"}
        if not optional:
            return "unknown mapping"
        value = value["optional"]
    else:
        optional = False
    if not isinstance(value, str) or not value.strip():
        return "invalid path"
    rel = Path(value)
    if rel.anchor or ".." in rel.parts:
        return "external, review manually"
    current = root
    for part in rel.parts:
        current = current / part
        if not os.path.lexists(current):
            return "optional missing" if optional else "missing"
        if linked(current):
            return "linked, review manually"
    return "directory" if current.is_dir() else "file"


def inspect(project):
    if linked(project) or not project.is_file():
        raise ValueError("expected a regular project file")
    data = json.loads(project.read_text(encoding="utf-8-sig"))
    if not isinstance(data, dict) or not isinstance(data.get("tree"), dict):
        raise ValueError("expected a Rojo tree")
    rows = []

    def visit(node, path):
        if not isinstance(node, dict):
            raise ValueError("invalid instance at " + path)
        if "$path" in node:
            status = inspect_source(project.parent, node["$path"])
            rows.append({"instance": path, "source": node["$path"], "status": status})
        for key, child in node.items():
            if not key.startswith("$"):
                visit(child, path + "/" + key)

    visit(data["tree"], "game")
    return rows


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("project", type=Path, help="Project directory or explicit .project.json")
    args = parser.parse_args(argv)
    try:
        target = args.project
        if target.is_dir():
            files = sorted(target.glob("*.project.json"))
            if len(files) != 1:
                parser.error("supply one explicit .project.json when the root has zero or multiple mappings")
            target = files[0]
        rows = inspect(target)
        tools = {
            name: shutil.which(name) is not None
            for name in ("rojo", "lune", "luau-lsp", "stylua", "selene", "wally", "blender", "sculta")
        }
        print(json.dumps({"project": target.name, "mappings": rows, "on_path": tools}, indent=2))
        if any(row["status"] not in ("file", "directory", "optional missing") for row in rows):
            sys.exit(1)
    except (ValueError, OSError, RecursionError) as exc:
        parser.error(str(exc))


if __name__ == "__main__":
    main()
