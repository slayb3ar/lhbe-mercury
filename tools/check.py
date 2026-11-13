#!/usr/bin/env python3
"""Provider-neutral CI entrypoint. Never regenerates the source checkout."""
import argparse
import hashlib
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parent.parent


def snapshot(root):
    return {str(p.relative_to(root)): hashlib.sha256(p.read_bytes()).hexdigest()
            for base in ("learner", "solutions", "docs/MENTOR_NOTES.md")
            for p in ([root / base] if (root / base).is_file() else (root / base).rglob("*"))
            if p.is_file() and "dist-newstyle" not in p.parts
            and "__pycache__" not in p.parts and p.suffix not in (".hi", ".o")}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check-generated", action="store_true", help="also reject checked-in output drift; not for learner-progress checkouts")
    args = parser.parse_args()
    scratch = Path.home() / "scratch/lhbe-program/automated-checks"
    scratch.mkdir(parents=True, exist_ok=True)
    work = Path(tempfile.mkdtemp(prefix="run-", dir=scratch))
    print(f"Disposable verification workspace: {work}", flush=True)
    for name in ("authoring", "learner-static", "tools"):
        shutil.copytree(ROOT / name, work / name, ignore=shutil.ignore_patterns("__pycache__"))
    def run(*args):
        subprocess.run(args, cwd=work, check=True, timeout=300)
    run(sys.executable, "tools/build.py")
    first = snapshot(work)
    run(sys.executable, "tools/build.py", "--force")
    assert first == snapshot(work), "nondeterministic generation"
    if args.check_generated:
        assert first == snapshot(ROOT), "checked-in generated output differs (or contains learner progress)"
    # Default invocation must refuse to destroy existing learner work.
    refused = subprocess.run([sys.executable, "tools/build.py"], cwd=work, capture_output=True)
    assert refused.returncode != 0 and first == snapshot(work), "overwrite guard failed"
    run(sys.executable, "tools/verify.py")
    run(sys.executable, "tools/test_harness.py")
    print("Generation, determinism, overwrite guard, solutions, starters, regressions: PASS", flush=True)


if __name__ == "__main__":
    main()
