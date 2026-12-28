"""Validate a local playtest record. This checks consistency, never artistic quality or permission."""

import argparse
import hashlib
import json
import math
import sys
from pathlib import Path

CHANNELS = ("gameplay", "recovery", "visual", "audio", "multiplayer", "performance", "persistence")


def require(condition, why):
    if not condition:
        raise ValueError(why)


def label(value):
    return isinstance(value, str) and value.strip().lower() not in ("", "todo", "n/a", "tbd", "unknown")


def fingerprint(root, name, channel):
    require(label(name), f"missing {channel} file")
    relative = Path(name)
    require(not relative.anchor, "expected relative evidence path")
    path = (root / relative).resolve(strict=True)
    require(path.is_relative_to(root) and path.is_file() and path.stat().st_size, f"invalid evidence {name}")
    digest = hashlib.sha256()
    with path.open("rb") as src:
        header = src.read(16)
        if channel == "visual":
            require(header.startswith((b"\x89PNG\r\n\x1a\n", b"\xff\xd8\xff")), "expected PNG or JPEG")
        if channel == "audio":
            require(header[:4] == b"RIFF" and header[8:12] == b"WAVE", "expected WAV")
        digest.update(header)
        for chunk in iter(lambda: src.read(65536), b""):
            digest.update(chunk)
    return digest.hexdigest()


def review(path, target, build, channels):
    data = json.loads(path.read_text(encoding="utf-8-sig"))
    require(isinstance(data, dict), "expected JSON object")
    for key in ("target", "build", "baseline", "route", "device"):
        require(label(data.get(key)), "missing " + key)
    require((data["target"], data["build"]) == (target, build), "wrong target or build")
    require(build != data["baseline"], "same baseline and candidate")
    root = path.resolve().parent
    seen, hashes, findings = set(), [], []
    for check in data["checks"]:
        channel = check["channel"]
        require(channel in CHANNELS and channel not in seen, "invalid or repeated channel")
        seen.add(channel)
        require(label(check["observed"]), "missing observation for " + channel)
        if check["result"] != "pass":
            findings.append(channel)
        pair = [fingerprint(root, check[k], channel) for k in ("before", "after")]
        if pair[0] == pair[1]:
            require(label(check.get("unchanged_reason")), "same evidence twice for " + channel)
        hashes.append({"channel": channel, "before": pair[0], "after": pair[1]})
    missing = {"gameplay", "recovery", "visual", *channels} - seen
    require(not missing, "missing channels " + ", ".join(sorted(missing)))
    metrics = data["metrics"]
    require(isinstance(metrics, list) and metrics, "expected at least one metric")
    names = set()
    for metric in metrics:
        name = metric["name"]
        require(label(name) and name not in names, "invalid or repeated metric")
        names.add(name)
        limits = [key for key in ("at_most", "at_least") if key in metric]
        require(len(limits) == 1, "choose one bound per metric")
        bound = limits[0]
        for key in ("before", "after", bound):
            value = metric[key]
            require(type(value) in (float, int) and math.isfinite(value), "invalid metric " + name)
        if metric["after"] > metric[bound] if bound == "at_most" else metric["after"] < metric[bound]:
            findings.append(name)
    return {
        "target": target,
        "build": build,
        "files": hashes,
        "failed": findings,
        "omitted": sorted(set(CHANNELS) - seen),
    }


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("record", type=Path)
    parser.add_argument("--target", required=True)
    parser.add_argument("--build", required=True)
    parser.add_argument("--require", action="append", choices=CHANNELS, default=[])
    args = parser.parse_args(argv)
    try:
        result = review(args.record, args.target, args.build, args.require)
    except (OSError, ValueError, TypeError, KeyError, RuntimeError, OverflowError) as exc:
        parser.error(str(exc))
    print(json.dumps(result, indent=2))
    if result["failed"]:
        sys.exit(1)


if __name__ == "__main__":
    main()
