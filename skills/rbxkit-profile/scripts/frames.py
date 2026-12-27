"""Summarize normalized frame times without averaging FPS."""
import argparse
import csv
import json
import math
from pathlib import Path


def summarize(path, budget):
    if not math.isfinite(budget) or budget <= 0:
        raise ValueError("budget must be finite and positive")
    frames = []
    with path.open(encoding="utf-8-sig", newline="") as source:
        rows = csv.DictReader(source)
        if (rows.fieldnames or []).count("frame_ms") != 1:
            raise ValueError("expected one frame_ms column")
        for i, row in enumerate(rows, 2):
            try:
                value = float(row["frame_ms"])
                if not math.isfinite(value) or value <= 0:
                    raise ValueError()
            except (TypeError, ValueError):
                raise ValueError(f"invalid frame on row {i}") from None
            frames.append(value)
    if not frames:
        raise ValueError("no frames")
    frames.sort()
    n = len(frames)
    result = {f"p{p}": frames[math.ceil(p * n / 100) - 1] for p in (50, 95, 99)}
    result.update(n=n, worst=frames[-1], misses=sum(x > budget for x in frames), budget_ms=budget)
    return result


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("files", nargs="+", type=Path)
    parser.add_argument("--budget", type=float, required=True)
    args = parser.parse_args()
    try:
        for path in args.files:
            print(json.dumps({"file": path.name, **summarize(path, args.budget)}))
    except (OSError, ValueError) as exc:
        parser.error(str(exc))
