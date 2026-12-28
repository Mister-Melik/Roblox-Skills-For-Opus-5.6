"""Locate likely integration points in local Luau source without running it. Lexical hints only."""

import argparse
import json
import os
import re
import stat
from collections import Counter
from pathlib import Path

GROUPS = {
    "lifecycle": "PlayerAdded PlayerRemoving CharacterAdded CharacterRemoving BindToClose Destroying",
    "persistence": "GetDataStore GetOrderedDataStore UpdateAsync SetAsync IncrementAsync RemoveAsync StartSessionAsync EndSession",
    "commerce": "ProcessReceipt BindReceiptHandler UserOwnsGamePassAsync PromptProductPurchase",
    "network": "OnServerEvent OnServerInvoke OnClientEvent OnClientInvoke FireServer InvokeServer FireClient FireAllClients",
    "timing": "Heartbeat PreSimulation PostSimulation Stepped PreRender RenderStepped BindToRenderStep BindToSimulation",
    "physics": "SetNetworkOwner SetNetworkOwnershipAuto ApplyImpulse AssemblyLinearVelocity Raycast Spherecast",
    "input": "BindAction BindActionAtPriority InputBegan InputEnded InputBinding Activated Triggered",
    "presentation": "LoadAnimation GetMarkerReachedSignal CameraType CurrentCamera FieldOfView PlayLocalSound",
    "world": "ReadVoxels WriteVoxels FillBlock GetInstanceAddedSignal GetInstanceRemovedSignal RequestStreamAroundAsync",
}
TOKENS = {item: group for group, words in GROUPS.items() for item in words.split()}
IGNORE = {"packages", "serverpackages", "node_modules", "vendor", "dist", "build"}
START = re.compile(r"""--|\[(=*)\[|["'\x60]|[A-Za-z_][A-Za-z_0-9]*""")
LONG = re.compile(r"\[(=*)\[")
CAP = 2 * 1024 * 1024


def markers(text):
    # Scan once. Skip quoted strings, backtick strings and long comments including [=[...]=].
    pos, line = 0, 1
    while match := START.search(text, pos):
        token = match[0]
        end = match.end()
        if token == "--" or token.startswith("["):
            start = end if token == "--" else match.start()
            opening = LONG.match(text, start)
            if opening:
                close = "]" + opening[1] + "]"
                stop = text.find(close, opening.end())
                end = len(text) if stop < 0 else stop + len(close)
            else:
                stop = text.find("\n", end)
                end = len(text) if stop < 0 else stop
        elif token in ("'", '"', chr(96)):
            while end < len(text):
                ch = text[end]
                end += 1
                if ch == "\\":
                    end += 1
                elif ch == token:
                    break
        elif token in TOKENS:
            yield line + text.count("\n", pos, match.start()), token
        line += text.count("\n", pos, end)
        pos = end


def linked(path):
    return path.is_symlink() or bool(
        getattr(path.lstat(), "st_file_attributes", 0) & stat.FILE_ATTRIBUTE_REPARSE_POINT
    )


def scan(root, focus, limit):
    counts = Counter()
    skipped, hits = [], []
    total = 0

    def on_error(error):
        raise error

    for base, dirs, files in os.walk(root, onerror=on_error):
        base = Path(base)
        dirs[:] = sorted(
            d for d in dirs if not d.startswith(".") and d.lower() not in IGNORE and not linked(base / d)
        )
        for name in sorted(files):
            if name.startswith(".") or not name.lower().endswith((".lua", ".luau")):
                continue
            path = base / name
            rel = path.relative_to(root).as_posix()
            try:
                if linked(path) or not path.is_file() or path.stat().st_size > CAP:
                    skipped.append(rel)
                    continue
                text = path.read_text(encoding="utf-8-sig")
            except (OSError, UnicodeError):
                skipped.append(rel)
                continue
            total += 1
            for line, token in markers(text):
                group = TOKENS[token]
                if focus and group != focus:
                    continue
                counts[group] += 1
                if len(hits) < limit:
                    hits.append({"file": rel, "line": line, "marker": token})
    return {
        "scanned": total,
        "counts": counts,
        "hints": hits,
        "omitted": sum(counts.values()) - len(hits),
        "skipped_files": len(skipped),
    }


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folder", type=Path)
    parser.add_argument("--focus", choices=GROUPS)
    parser.add_argument("--limit", type=int, default=25)
    args = parser.parse_args(argv)
    if not 1 <= args.limit <= 500 or not args.folder.is_dir() or linked(args.folder):
        parser.error("expected a normal project directory and a limit from 1 to 500")
    try:
        print(json.dumps(scan(args.folder, args.focus, args.limit), indent=2))
    except OSError as exc:
        parser.error(str(exc))


if __name__ == "__main__":
    main()
