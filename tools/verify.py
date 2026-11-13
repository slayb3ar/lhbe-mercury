#!/usr/bin/env python3
"""Strict generated-state verification; never run against learner progress."""
import argparse
import json
import re
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ROW = re.compile(r"^  \[([x !])\] (.*)$")
SUMMARY = re.compile(r"^RESULT: (\d+)/(\d+) passed(?:, (\d+) not done yet)?$")


def run(source, relative, timeout=45):
    result = subprocess.run(
        ["ghc", "-XGHC2021", "-e", "main", "-i" + str(source), str(source / relative)],
        text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=timeout,
    )
    if result.returncode:
        raise ValueError(f"compiler/process exit {result.returncode}\n{result.stdout}")
    return parse(result.stdout)


def parse(output):
    rows, summaries = [], []
    for line in output.splitlines():
        match = ROW.fullmatch(line)
        if match:
            status, detail = match.groups()
            if status == "!":
                label, diagnostic = detail.split(": ", 1)
                # Keep expected failure class/message, excluding compiler locations.
                diagnostic = re.sub(r"[^ ]*\.hs:\d+:\d+(?:-\d+)?:?", "<location>", diagnostic)
            else:
                label, diagnostic = detail.removesuffix("  (not done yet)"), ""
            rows.append([status, label, diagnostic])
        match = SUMMARY.fullmatch(line)
        if match:
            summaries.append(tuple(int(n or 0) for n in match.groups()))
    if len(summaries) != 1:
        raise ValueError("missing or multiple RESULT lines\n" + output)
    passed, total, undone = summaries[0]
    if not total or total != len(rows) or passed != sum(r[0] == "x" for r in rows) or undone != sum(r[0] == " " for r in rows):
        raise ValueError("incomplete/inconsistent RESULT\n" + output)
    return rows


def verify(kind, relative, expected):
    source = ROOT / ("solutions" if kind == "solutions" else "learner/src")
    rows = run(source, relative)
    if kind == "solutions":
        if any(r[0] != "x" for r in rows):
            raise ValueError("solution did not pass every check: " + repr([r for r in rows if r[0] != "x"]))
        if [row[1] for row in rows] != [row[1] for row in expected]:
            raise ValueError("solution/starter check labels or count differ")
    elif rows != expected:
        raise ValueError("starter differs from reviewed expectations\nexpected: " + repr(expected) + "\nactual: " + repr(rows))
    return len(rows)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--kind", choices=["solutions", "starters", "all"], default="all")
    parser.add_argument("--module", help="relative path, e.g. Set00/B_Functions.hs")
    args = parser.parse_args()
    manifest = json.loads((ROOT / "tools/starter-expectations.json").read_text())
    modules = sorted(str(p.relative_to(ROOT / "authoring")) for p in (ROOT / "authoring").glob("Set*/*.hs"))
    if set(modules) != set(manifest):
        raise SystemExit("expectation/module inventory mismatch")
    if args.module:
        if args.module not in modules:
            raise SystemExit("unknown module")
        modules = [args.module]
    failures, count = [], 0
    for kind in (["solutions", "starters"] if args.kind == "all" else [args.kind]):
        for module in modules:
            try:
                count += verify(kind, module, manifest[module]["checks"])
                print(f"ok {kind} {module}", flush=True)
            except (ValueError, subprocess.TimeoutExpired) as exc:
                failures.append(module)
                print(f"FAIL {kind} {module}: {exc}", flush=True)
    print(f"{count} checks accepted; {len(failures)} modules failed")
    return bool(failures)


if __name__ == "__main__":
    raise SystemExit(main())
