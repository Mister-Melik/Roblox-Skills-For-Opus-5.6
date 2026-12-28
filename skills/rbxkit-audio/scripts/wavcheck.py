"""Inspect one or more authorized, uncompressed PCM WAV exports. Standard library only."""

import argparse
import json
import math
import struct
import wave
from pathlib import Path


def db(amplitude):
    return 20 * math.log10(amplitude) if amplitude else None


def inspect(path, threshold_db=-50.0):
    if not -160 <= threshold_db <= 0:
        raise ValueError("threshold must be in [-160,0] dBFS")
    threshold = 10 ** (threshold_db / 20)
    with wave.open(str(path), "rb") as audio:
        channels, width, rate, count, codec, _ = audio.getparams()
        if channels not in (1, 2) or width not in (1, 2, 3, 4) or codec != "NONE":
            raise ValueError("expected mono or stereo 8, 16, 24 or 32-bit integer PCM")
        if not count or rate < 1:
            raise ValueError("empty audio or invalid sample rate")
        scale = 1 << (8 * width - 1)
        layout = struct.Struct("<" + {1: "B", 2: "h", 3: "3s", 4: "i"}[width] * channels)
        total, energy, rails, peak = ([0] * channels for _ in range(4))
        mono_energy = 0
        onset = tail = None
        read = 0
        first = last = None
        while read < count:
            blob = audio.readframes(min(count - read, 8192))
            if not blob or len(blob) % layout.size:
                raise ValueError("truncated frame data")
            for values in layout.iter_unpack(blob):
                if width == 1:
                    values = tuple(v - 128 for v in values)
                elif width == 3:
                    values = tuple(int.from_bytes(v, "little", signed=True) for v in values)
                if first is None:
                    first = values
                last = values
                for i, value in enumerate(values):
                    peak[i] = max(peak[i], abs(value))
                    energy[i] += value * value
                    total[i] += value
                    rails[i] += value == -scale or value == scale - 1
                    if abs(value) >= threshold * scale:
                        if onset is None:
                            onset = read
                        tail = read
                mono_energy += sum(values) ** 2
                read += 1
        if audio.readframes(1):
            raise ValueError("partial trailing frame")
    stereo_rms = math.sqrt(sum(energy) / (count * channels)) / scale
    mono_rms = math.sqrt(mono_energy / count) / (scale * channels)
    return {
        "rate_hz": rate,
        "bits": width * 8,
        "seconds": count / rate,
        "threshold_dbfs": threshold_db,
        "leading_ms": None if onset is None else 1000 * onset / rate,
        "trailing_ms": None if tail is None else 1000 * (count - tail - 1) / rate,
        "mono_rms_dbfs": db(mono_rms),
        "mono_retained_ratio": mono_rms / stereo_rms if stereo_rms else None,
        "channels": [
            {
                "peak_dbfs": db(peak[i] / scale),
                "rms_dbfs": db(math.sqrt(energy[i] / count) / scale),
                "rail_samples": rails[i],
                "dc": total[i] / (count * scale),
                "loop_step": abs(first[i] - last[i]) / scale,
            }
            for i in range(channels)
        ],
    }


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("files", type=Path, nargs="+")
    parser.add_argument("--threshold", type=float, default=-50, help="onset/tail threshold in dBFS")
    parser.add_argument("--max-leading-ms", type=float, help="fail on late or absent threshold crossing")
    parser.add_argument(
        "--min-mono-ratio", type=float, help="fail below this downmix retention or on silence"
    )
    args = parser.parse_args()
    if args.max_leading_ms is not None and not 0 <= args.max_leading_ms < math.inf:
        parser.error("onset limit must be finite and nonnegative")
    if args.min_mono_ratio is not None and not 0 <= args.min_mono_ratio <= 1:
        parser.error("mono retention limit must be in [0,1]")
    failed = False
    for file in args.files:
        try:
            report = inspect(file, args.threshold)
            onset, ratio = report["leading_ms"], report["mono_retained_ratio"]
            violations = []
            if args.max_leading_ms is not None and (onset is None or onset > args.max_leading_ms):
                violations.append("leading_ms")
            if args.min_mono_ratio is not None and (ratio is None or ratio < args.min_mono_ratio):
                violations.append("mono_retained_ratio")
            failed |= bool(violations)
            print(json.dumps({"file": file.name, **report, "violations": violations}, allow_nan=False))
        except (OSError, EOFError, wave.Error, ValueError, struct.error) as exc:
            parser.error(f"{file.name}: {exc or 'invalid WAV'}")
    raise SystemExit(int(failed))
