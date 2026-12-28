"""Offline exercise of the public commands and the exact files an installed agent sees."""

import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CLI = ROOT / "toolkit.py"
SKILLS = {p.parent.name for p in (ROOT / "skills").glob("*/SKILL.md")}


class Workflows(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory(prefix="fieldkit workflow ")
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)

    def call(self, *args, script=CLI, expected=0, env=None):
        result = subprocess.run(
            [sys.executable, "-I", str(script), *args],
            cwd=self.root,
            capture_output=True,
            env=env,
            encoding="utf-8",
            timeout=30,
        )
        self.assertEqual(result.returncode, expected, result.stdout + result.stderr)
        return result.stdout

    def test_compact_library_and_user_install(self):
        # Never touch the caller's real user skills.
        env = dict(os.environ, HOME=str(self.root), USERPROFILE=str(self.root))
        self.call("install", "--agent", "claude", "--user", "--lean", "--dry-run", env=env)
        self.assertFalse((self.root / ".claude").exists())
        self.call("install", "--agent", "claude", "--user", "--lean", env=env)
        folder = self.root / ".claude/skills/rbxkit-director"
        self.assertEqual(list(self.root.rglob("SKILL.md")), [folder / "SKILL.md"])
        self.assertEqual({p.name for p in (folder / "library").iterdir()}, SKILLS - {folder.name})
        for name in SKILLS - {folder.name}:
            source = ROOT / "skills" / name
            for src in source.rglob("*"):
                if not src.is_file() or "__pycache__" in src.parts:
                    continue
                rel = "GUIDE.md" if src.name == "SKILL.md" else src.relative_to(source)
                self.assertEqual(src.read_bytes(), (folder / "library" / name / rel).read_bytes())
        script = folder / "scripts/route.py"
        guide = self.call("repair animation rig", "--one", script=script).strip()
        # A Windows temp directory can use an 8.3 alias while the router returns its canonical name.
        self.assertTrue(Path(guide).samefile(folder / "library/rbxkit-character/GUIDE.md"))
        self.assertIn("audit_motion.py", self.call("rig", "--brief", script=script))
        self.call("install", "--agent", "claude", "--user", "--lean", expected=2, env=env)
        self.assertFalse((self.root / ".claude/settings.json").exists())

    def test_portable_and_conflicts(self):
        self.call(
            "install",
            "--agent",
            "portable",
            "--project",
            ".",
            "--lean",
            "--skill",
            "rbxkit-world",
            expected=2,
        )
        self.call("install", "--agent", "portable", "--project", ".", "--lean")
        self.assertTrue((self.root / ".fieldkit/skills/rbxkit-director/SKILL.md").is_file())
        self.assertFalse((self.root / ".claude").exists())

    def test_no_games_or_templates(self):
        for entry in ROOT.rglob("*"):
            if any(p in (".venv", ".scratch", ".git", "dist") for p in entry.relative_to(ROOT).parts):
                continue
            self.assertNotIn(entry.suffix.lower(), (".rbxl", ".rbxlx"))
            self.assertFalse(entry.name.endswith(".project.json"))

    def test_routing(self):
        prompts = json.loads((ROOT / "benchmarks/routing.json").read_text(encoding="utf-8"))
        self.assertEqual(set(prompts), {s.removeprefix("rbxkit-") for s in SKILLS} - {"director"})
        for key, prompt in prompts.items():
            with self.subTest(key=key):
                lines = self.call("route", prompt).splitlines()
                self.assertTrue(1 <= len(lines) <= 2)
                self.assertIn("rbxkit-" + key, [Path(p).parent.name for p in lines])
                self.assertTrue(all(Path(p).is_file() for p in lines))
        brief = self.call("route", "data stores save failure", "--brief", "--one")
        self.assertNotIn(str(ROOT), brief)
        self.assertIn("UpdateAsync", brief)
        self.assertIn("rbxkit-studio", self.call("route", "unfamiliar requirement"))
        self.call("route", "", expected=2)

    def test_source_index(self):
        (self.root / "service.server.luau").write_text(
            "-- ignored UpdateAsync\n--[==[ SetAsync \n OnServerEvent ]==]\n"
            "local hidden = [=[UserOwnsGamePassAsync]=]\n"
            'local message = "input \\" BindToClose"\n'
            "local text = " + chr(96) + "PlayerAdded" + chr(96) + "\n"
            "store:UpdateAsync('do-not-print', f)\nremote.OnServerEvent:Connect(f)\n"
        )
        vendor = self.root / "Packages"
        vendor.mkdir()
        (vendor / "other.lua").write_text("store:SetAsync(k, v)")
        raw = self.call("map", ".", "--limit", "1")
        self.assertNotIn("do-not-print", raw)
        result = json.loads(raw)
        self.assertEqual(result["scanned"], 1)
        self.assertEqual(result["counts"], {"persistence": 1, "network": 1})
        self.assertEqual(result["omitted"], 1)
        self.assertEqual(result["hints"][0]["line"], 7)
        focus = json.loads(self.call("map", ".", "--focus", "network"))
        self.assertEqual(focus["hints"][0]["line"], 8)
        self.call("map", ".", "--limit", "0", expected=2)

    def test_project_inventory(self):
        file = self.root / "default.project.json"
        self.call("doctor", ".", expected=2)
        (self.root / "src").mkdir()
        file.write_text(
            json.dumps(
                {"tree": {"ServerScriptService": {"$path": "src"}, "ReplicatedStorage": {"$path": "Shared"}}}
            )
        )
        audit = json.loads(self.call("doctor", ".", expected=1))
        self.assertEqual([r["status"] for r in audit["mappings"]], ["directory", "missing"])
        (self.root / "Shared").mkdir()
        self.call("doctor", ".")
        second = self.root / "other.project.json"
        second.write_text(json.dumps({"tree": {"$path": "../Shared"}}))
        self.call("doctor", ".", expected=2)
        self.assertIn("external", self.call("doctor", str(second), expected=1))
        second.write_text("[]")
        self.call("doctor", str(second), expected=2)

    def test_playtest_evidence(self):
        source = ROOT / "skills/rbxkit-playtest/assets/review.json"
        record = json.loads(source.read_text(encoding="utf-8"))
        path = self.root / "review.json"

        def review(expected, *extra):
            path.write_text(json.dumps(record), encoding="utf-8")
            return self.call(
                "review", str(path), "--target", "local-demo", "--build", "rev2", *extra, expected=expected
            )

        review(2)
        for check in record["checks"]:
            check.update(observed="observed state transition", result="pass")
            for key in ("before", "after"):
                item = self.root / check[key]
                # Header fixtures only. The checker verifies provenance fields, never visual content.
                item.write_bytes(b"\x89PNG\r\n\x1a\n" + key.encode())
        metric = record["metrics"][0]
        metric.update(before=17, after=15)
        self.assertFalse(json.loads(review(0))["failed"])
        review(2, "--require", "multiplayer")
        metric.update(after=16)
        self.assertIn(metric["name"], json.loads(review(1))["failed"])
        metric.update(after=float("nan"))
        review(2)
        metric.update(after=13)
        first = record["checks"][0]
        first["result"] = "blocked"
        self.assertIn("visual", json.loads(review(1))["failed"])
        first.update(after=first["before"], result="pass")
        review(2)
        first["after"] = str(source)
        review(2)
        record["build"] = "wrong"
        review(2)


if __name__ == "__main__":
    unittest.main(verbosity=2)
