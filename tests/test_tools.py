"""Black-box tests of the installer, ZIPs and optional measurement tool."""

import hashlib
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
COUNT = len(list((ROOT / "skills").glob("*/SKILL.md")))
CLI = ROOT / "toolkit.py"
FRAMES = ROOT / "skills/rbxkit-profile/scripts/frames.py"


def run(*args, ok=True):
    result = subprocess.run([sys.executable, "-I", *args], text=True, capture_output=True, timeout=30)
    if (result.returncode == 0) != ok:
        raise AssertionError((args, result.stdout, result.stderr))
    return result.stdout


class Tests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory(prefix="fieldkit test ")
        self.addCleanup(tmp.cleanup)
        self.tmp = Path(tmp.name)

    def test_preview_and_conflict(self):
        install = [CLI, "install", "--agent", "claude", "--project", self.tmp]
        run(*install, "--dry-run")
        self.assertFalse((self.tmp / ".claude").exists())
        run(*install, "--skill", "rbxkit-ui")
        skills = self.tmp / ".claude/skills"
        entry = skills / "rbxkit-ui/SKILL.md"
        entry.write_text("preserve")
        run(*install, ok=False)
        self.assertEqual(entry.read_text(), "preserve")
        self.assertEqual(list(skills.iterdir()), [entry.parent])
        run(*install, "--skill", "../escape", ok=False)

    def test_linked_destination(self):
        target = self.tmp / "elsewhere"
        target.mkdir()
        try:
            (self.tmp / ".agents").symlink_to(target, target_is_directory=True)
        except OSError:
            if sys.platform != "win32":
                raise
            # Windows may require elevated privileges for symlinks. Test a directory junction.
            subprocess.run(
                ["cmd.exe", "/d", "/c", "mklink", "/J", str(self.tmp / ".agents"), str(target)],
                check=True,
                capture_output=True,
            )
        run(CLI, "install", "--agent", "codex", "--project", self.tmp, ok=False)
        self.assertEqual(list(target.iterdir()), [])

    def test_archive_reproducibility_and_install(self):
        results = []
        for build in ("one", "two"):
            out = self.tmp / build
            release = Path(run(CLI, "pack", "--output", out).strip())
            run(CLI, "pack", "--output", out, ok=False)
            results.append((release / "SHA256SUMS").read_bytes())
        self.assertEqual(results[0], results[1])
        self.assertEqual(len(list(release.glob("*.zip"))), COUNT + 2)
        published = ROOT / "downloads" / release.name
        self.assertEqual({p.name for p in published.iterdir()}, {p.name for p in release.iterdir()})
        for line in (published / "SHA256SUMS").read_text(encoding="ascii").splitlines():
            digest, filename = line.split("  ")
            self.assertEqual(hashlib.sha256((published / filename).read_bytes()).hexdigest(), digest)
        for archive in release.glob("*.zip"):
            with ZipFile(archive) as fresh, ZipFile(published / archive.name) as shipped:
                self.assertEqual(fresh.namelist(), shipped.namelist())
                for member in fresh.namelist():
                    self.assertEqual(fresh.read(member), shipped.read(member), member)
        for line in results[1].decode("ascii").splitlines():
            digest, name = line.split("  ")
            archive = release / name
            self.assertEqual(hashlib.sha256(archive.read_bytes()).hexdigest(), digest)
            with ZipFile(archive) as z:
                paths = z.namelist()
                self.assertIn("LICENSE", paths)
                self.assertFalse(any(".." in path or path.startswith("/") or "\\" in path for path in paths))
                entries = [p for p in paths if p.endswith("/SKILL.md")]
                if name.startswith("roblox-fieldkit-lean"):
                    self.assertEqual(entries, ["skills/rbxkit-director/SKILL.md"])
                    self.assertEqual(len([p for p in paths if p.endswith("/GUIDE.md")]), COUNT - 1)
                    z.extractall(self.tmp / "lean")
                elif name.startswith("roblox-fieldkit"):
                    self.assertEqual(len(entries), COUNT)
                    z.extractall(self.tmp / "bundle")
                else:
                    self.assertEqual(len(entries), 1)
                    self.assertTrue(name.startswith(entries[0].split("/")[1] + "-"))
                    self.assertNotIn("toolkit.py", paths)
        compact = self.tmp / "lean/skills/rbxkit-director"
        self.assertIn("audio", run(compact / "scripts/route.py", "sound mix", "--one"))
        extracted = self.tmp / "bundle/toolkit.py"
        run(extracted, "check")
        project = self.tmp / "compact user"
        project.mkdir()
        run(extracted, "install", "--project", project, "--agent", "claude", "--lean")
        installed = project / ".claude/skills/rbxkit-director"

        def content(folder):
            return {
                file.relative_to(folder): file.read_bytes() for file in folder.rglob("*") if file.is_file()
            }

        self.assertEqual(content(compact), content(installed))
        for agent, target in (("claude", ".claude"), ("codex", ".agents")):
            run(extracted, "install", "--project", self.tmp, "--agent", agent)
            dest = self.tmp / target / "skills"
            self.assertEqual(len(list(dest.glob("*/SKILL.md"))), COUNT)
            for src in (ROOT / "skills").rglob("*"):
                if src.is_file() and "__pycache__" not in src.parts:
                    self.assertEqual(
                        src.read_bytes().replace(b"\r\n", b"\n"),
                        (dest / src.relative_to(ROOT / "skills")).read_bytes(),
                    )

    def test_frame_summary(self):
        csv = self.tmp / "sample.csv"
        csv.write_text("frame_ms\n" + "".join(f"{i}\n" for i in range(100, 0, -1)))
        values = json.loads(run(FRAMES, csv, "--budget", "95"))
        self.assertEqual(
            [values[k] for k in ("n", "p50", "p95", "p99", "worst", "misses")], [100, 50, 95, 99, 100, 5]
        )
        for bad in ("0", "-1", "NaN", "inf", "bad", ""):
            csv.write_text(f"frame_ms\n{bad}\n")
            run(FRAMES, csv, "--budget", "16", ok=False)
        csv.write_text("fps\n60\n")
        run(FRAMES, csv, "--budget", "16", ok=False)


if __name__ == "__main__":
    unittest.main(verbosity=2)
