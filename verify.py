"""Exercise the source edition offline. External commands are independently installed."""
import argparse
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parent
PY = sys.executable


def run(*args, capture=False, expected=0):
    print("+", *(str(arg) for arg in args), flush=True)
    result = subprocess.run(args, cwd=ROOT, text=True, capture_output=capture, timeout=120)
    if result.returncode != expected:
        if capture:
            print(result.stdout, result.stderr)
        raise SystemExit(f"Unexpected exit {result.returncode} for {args[0]}")
    return result.stdout


def paired():
    for case in ("spend", "patrol"):
        for arm in ("control", "assisted"):
            target = f"runs/{case}/{arm}/{case.title()}"
            run("lune", "run", f"benchmarks/check-{case}", "./" + target)
            # Raw submissions are evidence. Report type errors separately from runtime behavior.
            path = "benchmarks/" + target + ".luau"
            result = subprocess.run(["luau-lsp", "analyze", "--platform=standard", path],
                                    cwd=ROOT, capture_output=True, text=True, timeout=60)
            report = result.stdout + result.stderr
            errors = report.count("TypeError:")
            print(f"{case} {arm} | analyzer exit {result.returncode} | {errors} type errors")
            if result.returncode:
                print(report)
                if (case, arm) != ("spend", "control") or errors != 3 or not all(f"({i}," in report for i in (26, 27, 28)):
                    raise SystemExit("Unexpected analyzer failure in the historical benchmark")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--claude", action="store_true", help="Validate local plugin, no model call")
    parser.add_argument("--rojo", action="store_true", help="Build demo in a temporary folder")
    parser.add_argument("--blender", help="Blender executable. Also needs sculta on PATH")
    parser.add_argument("--pairs", action="store_true", help="Run reviewed historical submissions")
    args = parser.parse_args()
    run(PY, "-I", "toolkit.py", "check")
    run(PY, "-I", "tests/test_tools.py")
    run("stylua", "--syntax", "Luau", "--check", "skills", "demo", "tests",
        "benchmarks/check-patrol.luau", "benchmarks/check-spend.luau")
    run("luau-lsp", "analyze", "--platform=standard", "skills")
    for suite in sorted((ROOT / "tests").glob("*.luau")):
        run("lune", "run", "tests/" + suite.stem)
    if args.pairs:
        paired()
    if args.claude:
        report = json.loads(run("claude", "plugin", "validate", ".", "--strict", "--json", capture=True))
        actual = report["provides"]["skills"]
        expected = ["roblox-fieldkit:" + p.parent.name for p in (ROOT / "skills").glob("*/SKILL.md")]
        if not report["success"] or sorted(actual) != sorted(expected):
            raise SystemExit("Claude plugin inventory mismatch")
        print("Claude Code discovered", len(actual), "skills")
    with TemporaryDirectory(prefix="fieldkit-") as tmp:
        if args.rojo:
            run("rojo", "build", "demo.project.json", "-o", str(Path(tmp) / "SignalYard.rbxl"))
        if args.blender:
            glb = str(Path(tmp) / "relay.glb")
            run("sculta", "eval", "--strict", "--scene", "--critique", "--profile", "visual",
                "--out", glb, "skills/rbxkit-art/assets/relay.pipe")
            audit = [args.blender, "--background", "--factory-startup", "--disable-autoexec",
                     "--python-exit-code", "1", "--python", "skills/rbxkit-art/scripts/audit_glb.py",
                     "--", glb, "--meshes", "3", "--height", "1.44", "--triangles"]
            run(*audit, "300")
            # Check the negative result by message as well as exit code.
            failure = subprocess.run([*audit, "100"], cwd=ROOT, text=True, capture_output=True, timeout=120)
            if failure.returncode != 1 or "geometry budget or count mismatch" not in failure.stdout + failure.stderr:
                raise SystemExit("Expected Blender geometry budget rejection")
            print("Blender rejected the low budget")
    print("All selected verification gates passed.")


if __name__ == "__main__":
    main()
