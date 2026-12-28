"""Local PCM fixture tests and frame sequence regressions. No audio device or network needed."""

import json
import runpy
import subprocess
import sys
import unittest
import wave
from pathlib import Path
from tempfile import TemporaryDirectory

SKILLS = Path(__file__).resolve().parents[1] / "skills"
WAV = SKILLS / "rbxkit-audio/scripts/wavcheck.py"
inspect = runpy.run_path(str(WAV))["inspect"]
summarize = runpy.run_path(str(SKILLS / "rbxkit-profile/scripts/frames.py"))["summarize"]


class Experience(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.path = Path(tmp.name) / "sample.wav"
        self.csv = Path(tmp.name) / "sample.csv"

    def write_wav(self, width, channels, values):
        with wave.open(str(self.path), "wb") as audio:
            audio.setparams((channels, width, 8000, 0, "NONE", "not compressed"))
            audio.writeframes(
                b"".join(
                    (v + (128 if width == 1 else 0)).to_bytes(width, "little", signed=width != 1)
                    for v in values
                )
            )

    def test_widths_and_offsets(self):
        for width in range(1, 5):
            with self.subTest(width=width):
                scale = 1 << (width * 8 - 1)
                self.write_wav(width, 1, [0] * 8192 + [-scale // 2, scale // 2] + [0] * 8)
                report = inspect(self.path)
                channel = report["channels"][0]
                self.assertAlmostEqual(channel["peak_dbfs"], -6.0206, places=4)
                self.assertEqual(channel["dc"], 0)
                self.assertEqual(channel["rail_samples"], 0)
                self.assertEqual(channel["loop_step"], 0)
                self.assertEqual(report["leading_ms"], 1024)
                self.assertEqual(report["trailing_ms"], 1)
                self.assertEqual(report["mono_retained_ratio"], 1)
                self.assertIsNone(inspect(self.path, -3)["leading_ms"])

    def test_silence_cli(self):
        self.write_wav(1, 1, [0] * 32)
        raw = subprocess.check_output([sys.executable, "-I", str(WAV), str(self.path)], text=True)
        report = json.loads(raw)
        self.assertIsNone(report["mono_rms_dbfs"])
        self.assertIsNone(report["mono_retained_ratio"])
        self.assertIsNone(report["leading_ms"])
        self.assertIsNone(report["channels"][0]["peak_dbfs"])

    def test_mono_cancellation(self):
        self.write_wav(3, 2, [4096, -4096, -4096, 4096])
        report = inspect(self.path)
        self.assertEqual(report["mono_retained_ratio"], 0)
        self.assertIsNone(report["mono_rms_dbfs"])
        self.assertTrue(all(c["loop_step"] > 0 for c in report["channels"]))

    def test_rails_dc(self):
        self.write_wav(2, 2, [-32768, 16384, 32767, 16384])
        a, b = inspect(self.path)["channels"]
        self.assertEqual(a["rail_samples"], 2)
        self.assertEqual(a["peak_dbfs"], 0)
        self.assertEqual(b["dc"], 0.5)

    def test_bad_pcm(self):
        for threshold in (float("nan"), -161, 1):
            with self.assertRaises(ValueError):
                inspect(self.path, threshold)
        self.write_wav(1, 3, [0] * 12)
        with self.assertRaises(ValueError):
            inspect(self.path)
        self.write_wav(2, 1, [1, 2, 3])
        self.path.write_bytes(self.path.read_bytes()[:-2])
        with self.assertRaises(ValueError):
            inspect(self.path)
        result = subprocess.run([sys.executable, "-I", str(WAV), str(self.path)], capture_output=True)
        self.assertEqual(result.returncode, 2)
        self.assertIn(b"truncated", result.stderr)

    def test_audio_limits(self):
        self.write_wav(2, 2, [0, 0] * 8 + [9000, -9000])
        cmd = [sys.executable, "-I", str(WAV), str(self.path), "--max-leading-ms", "1"]
        result = subprocess.run(cmd, capture_output=True)
        self.assertEqual(result.returncode, 0)
        self.assertFalse(json.loads(result.stdout)["violations"])
        failure = subprocess.run([*cmd, "--min-mono-ratio", "0.5"], capture_output=True)
        self.assertEqual(failure.returncode, 1)
        self.assertEqual(json.loads(failure.stdout)["violations"], ["mono_retained_ratio"])
        self.write_wav(2, 1, [0])
        silence = subprocess.run(cmd, capture_output=True)
        self.assertEqual(silence.returncode, 1)
        self.assertEqual(json.loads(silence.stdout)["violations"], ["leading_ms"])
        bad = subprocess.run([*cmd, "--min-mono-ratio", "NaN"], capture_output=True)
        self.assertEqual(bad.returncode, 2)

    def test_frame_limits(self):
        self.csv.write_text("frame_ms\n50\n5\n50\n50\n")
        script = SKILLS / "rbxkit-profile/scripts/frames.py"
        cmd = [sys.executable, "-I", str(script), str(self.csv), "--budget", "20", "--max-p95", "50"]
        result = subprocess.run([*cmd, "--max-stall", "100"], capture_output=True)
        self.assertEqual(result.returncode, 0)
        self.assertFalse(json.loads(result.stdout)["violations"])
        failure = subprocess.run([*cmd, "--max-stall", "99"], capture_output=True)
        self.assertEqual(failure.returncode, 1)
        self.assertEqual(json.loads(failure.stdout)["violations"], ["longest_miss_ms"])
        bad = subprocess.run([*cmd, "--max-stall", "-1"], capture_output=True)
        self.assertEqual(bad.returncode, 2)

    def test_hitch_location_and_ties(self):
        self.csv.write_text("frame_ms\n10\n12\n17\n10\n29\n")
        report = summarize(self.csv, 10)
        self.assertEqual(report["duration_ms"], 78)
        self.assertEqual(report["total_excess_ms"], 28)
        self.assertEqual(report["longest_miss_ms"], 29)
        self.assertEqual(report["streak_frames"], 2)
        self.assertEqual(report["streak_start"], 2)
        self.assertEqual(report["worst_frame"], 5)
        clean = summarize(self.csv, 29)
        self.assertEqual(clean["longest_miss_ms"], 0)
        self.assertIsNone(clean["streak_start"])

    def test_same_distribution_different_stalls(self):
        self.csv.write_text("frame_ms\n5\n50\n5\n50\n")
        a = summarize(self.csv, 16)
        self.csv.write_text("frame_ms\n5\n5\n50\n50\n")
        b = summarize(self.csv, 16)
        self.assertEqual(a["p95"], b["p95"])
        self.assertEqual(a["longest_miss_ms"] * 2, b["longest_miss_ms"])


if __name__ == "__main__":
    unittest.main(verbosity=2)
