#!/usr/bin/env python3
"""Generate learner/ (stubs) and solutions/ from authoring/.

Authoring files are ordinary Haskell modules with a few markers:

  -- SOLUTION-BEGIN                 solution lines (removed from learner copy)
  -- SOLUTION-END                   auto-stub: `<name> = todo`, where <name> comes
                                    from the type signature just above BEGIN
  -- SOLUTION-BEGIN stub: <text>    learner copy gets <text> instead ("\\n" = newline)
  -- SOLUTION-BEGIN stub: none      learner copy gets nothing
  -- MENTOR: <text>                 kept in solutions/, stripped from learner/,
                                    collected into docs/MENTOR_NOTES.md

Run: uv run tools/check.py for safe isolated verification.
Regenerate only in a disposable author copy: uv run tools/build.py --force.
"""
import argparse
import re
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
AUTH = ROOT / "authoring"
LEARNER = ROOT / "learner"
SOL = ROOT / "solutions"
STATIC = ROOT / "learner-static"
DOCS = ROOT / "docs"

BEGIN = re.compile(r"^\s*-- SOLUTION-BEGIN(?:\s+stub:\s*(.*?))?\s*$")
END = re.compile(r"^\s*-- SOLUTION-END\s*$")
SIG = re.compile(r"^([a-z_][A-Za-z0-9_']*)\s*::")
MENTOR = re.compile(r"^\s*-- MENTOR:\s?(.*)$")
CHECKBOX = re.compile(r"^-- - \[ \] \*\*([A-Za-z0-9]+)\*\*")
CHECKCALL = re.compile(r"\b(check|checkWith|checkApprox|checkIO|hasType)\b")

errors = []


def err(path, lineno, msg):
    errors.append(f"{path.relative_to(ROOT)}:{lineno}: {msg}")


def process(path):
    """Return (learner_text, solution_text, mentor_notes, exercise_ids)."""
    lines = path.read_text().splitlines()
    learner, solution, notes, ids = [], [], [], []
    in_sol = False
    stub = None
    sig_line = ""
    prev_code = ""
    for n, line in enumerate(lines, 1):
        if in_sol:
            if END.match(line):
                in_sol = False
                if stub is None:
                    m = SIG.match(sig_line)
                    if not m:
                        err(path, n, "auto-stub needs a type signature directly above SOLUTION-BEGIN")
                    else:
                        learner.append(f"{m.group(1)} = todo")
                elif stub.strip() != "none":
                    learner.extend(stub.replace("\\n", "\n").split("\n"))
            else:
                solution.append(line)
            continue
        b = BEGIN.match(line)
        if b:
            in_sol = True
            stub = b.group(1)
            sig_line = prev_code
            continue
        if END.match(line):
            err(path, n, "SOLUTION-END without SOLUTION-BEGIN")
            continue
        m = MENTOR.match(line)
        if m:
            notes.append(m.group(1))
            solution.append(line)
            continue
        learner.append(line)
        solution.append(line)
        c = CHECKBOX.match(line)
        if c:
            ids.append(c.group(1))
        if line.strip() and not line.lstrip().startswith("--"):
            prev_code = line
    if in_sol:
        err(path, len(lines), "unterminated SOLUTION-BEGIN")
    return "\n".join(learner) + "\n", "\n".join(solution) + "\n", notes, ids


def lint(path, text, ids):
    if "-- $> main" not in text:
        err(path, 1, "missing eval comment `-- $> main`")
    if not re.search(r"^main\s*::\s*IO \(\)", text, re.M):
        err(path, 1, "missing `main :: IO ()`")
    checked = set()
    for line in text.splitlines():
        if CHECKCALL.search(line):
            for m in re.finditer(r'"([A-Za-z0-9]+)"', line):
                checked.add(m.group(1))
    for i in ids:
        if i not in checked:
            err(path, 1, f"exercise {i!r} has a checkbox but no check")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--force", action="store_true", help="DELETE generated trees; only in disposable maintainer copies")
    args = parser.parse_args()
    if not args.force and any(d.exists() for d in (LEARNER, SOL)):
        parser.error("Refusing to overwrite learner/ or solutions/. Preserve work; use an isolated copy and --force.")
    for d in (LEARNER, SOL):
        if d.exists():
            shutil.rmtree(d)
    shutil.copytree(STATIC, LEARNER)
    modules = []
    mentor_md = ["# Mentor notes (generated from `-- MENTOR:` comments)\n",
                 "Do not edit by hand. Regenerate only in an isolated author copy with `uv run tools/build.py --force`.\n"]
    progress = ["# Progress\n", "Update this file by hand: change `[ ]` to `[x]`. Running checks does not tick boxes or save progress here. Do not regenerate it while learning.\n", "For each required module: tick Checks after its required checks pass; Task reviewed after checking the requested technique and manual tasks; Explained to mentor after demonstrating understanding. Extensions may stay unfinished. See README.md#exercise-order.\n", "| Module | Checks | Task reviewed | Explained to mentor |\n| --- | --- | --- | --- |"]
    for path in sorted(AUTH.rglob("*.hs")):
        rel = path.relative_to(AUTH)
        mod = ".".join(rel.with_suffix("").parts)
        learner_text, solution_text, notes, ids = process(path)
        is_exercise = rel.parts[0] != "Lhbe"
        if is_exercise:
            lint(path, learner_text, ids)
        for base, text in ((LEARNER / "src", learner_text), (SOL, solution_text)):
            out = base / rel
            out.parent.mkdir(parents=True, exist_ok=True)
            out.write_text(text)
        modules.append(mod)
        if is_exercise:
            mentor_md.append(f"\n## {mod}\n")
            mentor_md.extend(f"- {n}" for n in notes) if notes else mentor_md.append("- (no notes yet)")
            progress.append(f"| `{mod}` | [ ] | [ ] | [ ] |")
    cabal = [
        "cabal-version: 2.4",
        "name:          lhbe",
        "version:       0.1.0.0",
        "synopsis:      Learn Haskell by Exercises",
        "build-type:    Simple",
        "tested-with:   GHC ==9.12.4",
        "",
        "library",
        "  hs-source-dirs:   src",
        "  default-language: GHC2021",
        "  build-depends:    base >=4.16 && <5, transformers",
        "  exposed-modules:",
    ] + [f"    {m}" for m in modules] + [""]
    (LEARNER / "lhbe.cabal").write_text("\n".join(cabal))
    (LEARNER / "PROGRESS.md").write_text("\n".join(progress) + "\n")
    DOCS.mkdir(exist_ok=True)
    (DOCS / "MENTOR_NOTES.md").write_text("\n".join(mentor_md) + "\n")
    if errors:
        print("BUILD FAILED:")
        print("\n".join("  " + e for e in errors))
        sys.exit(1)
    n_ex = sum(1 for _ in progress if _.startswith("| `"))
    print(f"ok: {len(modules)} modules ({n_ex} exercise modules) -> learner/, solutions/")


if __name__ == "__main__":
    main()
