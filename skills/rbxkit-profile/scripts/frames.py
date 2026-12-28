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
    # Scan in capture order before sorting. Equal percentiles can hide very different hitches.
    duration = excess = streak = longest = 0.0
    run = longest_count = first = 0
    worst_index = frames.index(max(frames)) + 1
    for i, ms in enumerate(frames, 1):
        duration += ms
        if ms > budget:
            streak += ms
            excess += ms - budget
            run += 1
            if streak > longest:
                longest, longest_count, first = streak, run, i - run + 1
        else:
            streak, run = 0.0, 0
    if not math.isfinite(duration):
        raise ValueError("capture duration overflow")
    frames.sort()
    n = len(frames)
    result = {f"p{p}": frames[math.ceil(p * n / 100) - 1] for p in (50, 95, 99)}
    result.update(n=n, worst=frames[-1], misses=sum(x > budget for x in frames), budget_ms=budget)
    result.update(
        duration_ms=duration,
        total_excess_ms=excess,
        worst_frame=worst_index,
        longest_miss_ms=longest,
        streak_frames=longest_count,
        streak_start=first or None,
    )
    return result


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("files", nargs="+", type=Path)
    parser.add_argument("--budget", type=float, required=True)
    parser.add_argument("--max-p95", type=float, help="fail above this p95 in milliseconds")
    parser.add_argument(
        "--max-stall", type=float, help="fail above this consecutive over-budget duration in ms"
    )
    args = parser.parse_args()
    for limit in (args.max_p95, args.max_stall):
        if limit is not None and not 0 <= limit < math.inf:
            parser.error("limits must be finite and nonnegative")
    failed = False
    try:
        for path in args.files:
            report = summarize(path, args.budget)
            violations = [
                metric
                for metric, cap in (("p95", args.max_p95), ("longest_miss_ms", args.max_stall))
                if cap is not None and report[metric] > cap
            ]
            failed |= bool(violations)
            print(json.dumps({"file": path.name, **report, "violations": violations}))
    except (OSError, ValueError) as exc:
        parser.error(str(exc))
    raise SystemExit(int(failed))
