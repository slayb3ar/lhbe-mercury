#!/usr/bin/env python3
"""Run in a freshly generated disposable workspace via check.py."""
import json
import re
from pathlib import Path
import subprocess
import unittest
from unittest.mock import patch
import verify

ROOT = verify.ROOT


class HarnessTests(unittest.TestCase):
    def test_incomplete_and_missing_results(self):
        for output in ("", "RESULT: 0/1 passed", "  [x] a\nRESULT: 1/2 passed",
                       "  [x] a\nRESULT: 0/1 passed", "  [x] a\nRESULT: 1/1 passed\nRESULT: 1/1 passed"):
            with self.subTest(output=output), self.assertRaises(ValueError):
                verify.parse(output)

    def test_process_exit_and_timeout(self):
        with patch("verify.subprocess.run", return_value=subprocess.CompletedProcess([], 1, "  [x] a\nRESULT: 1/1 passed")):
            with self.assertRaises(ValueError):
                verify.run(ROOT, "fake.hs")
        with patch("verify.subprocess.run", side_effect=subprocess.TimeoutExpired("ghc", 45)):
            with self.assertRaises(subprocess.TimeoutExpired):
                verify.run(ROOT, "fake.hs")

    def test_wrong_triple_rejected(self):
        rel = "Set00/B_Functions.hs"
        path = ROOT / "learner/src" / rel
        original = path.read_text()
        self.assertIn("triple = todo", original)
        try:
            path.write_text(original.replace("triple = todo", "triple _ = 0"))
            expected = json.loads((ROOT / "tools/starter-expectations.json").read_text())[rel]["checks"]
            with self.assertRaises(ValueError):
                verify.verify("starters", rel, expected)
        finally:
            path.write_text(original)

    def test_real_nontermination_is_bounded(self):
        path = ROOT / "learner/src/Set00/B_Functions.hs"
        original = path.read_text()
        try:
            path.write_text(original.replace("triple = todo", "triple n = triple (n + 1)"))
            with self.assertRaises(subprocess.TimeoutExpired):
                verify.run(ROOT / "learner/src", "Set00/B_Functions.hs", timeout=1)
        finally:
            path.write_text(original)

    def test_original_semantic_defects_rejected(self):
        mutations = [
            ("Set06/E_ParsingRoundTrip.hs", "  | a == minBound && b == -1 = Nothing\n  | otherwise = Just (a `div` b)", "  = Just (a `div` b)"),
            ("Set08/B_ParseDontValidate.hs", 'let n = read s :: Integer\n      in if n <= 150\n           then maybe (Left "age out of range") Right (parseAge (fromInteger n))\n           else Left "age out of range"', 'maybe (Left "age out of range") Right (parseAge (read s))'),
            ("Set04/C_InstancesDeriving.hs", 'sign ++ show (magnitude `div` 100) ++ "." ++ pad (magnitude `mod` 100)', 'show (cents `div` 100) ++ "." ++ pad (cents `mod` 100)'),
            ("Set08/C_ModelingTheRealWorld.hs", "percent (read ds)", "percent (toInteger (read ds :: Int))"),
        ]
        for rel, old, new in mutations:
            path = ROOT / "solutions" / rel
            original = path.read_text()
            self.assertIn(old, original)
            try:
                path.write_text(original.replace(old, new))
                rows = verify.run(ROOT / "solutions", rel)
                self.assertTrue(any(r[0] == "!" for r in rows), rel)
            finally:
                path.write_text(original)

    def test_hoogle_plausible_wrong_candidates_rejected(self):
        path = ROOT / "solutions/Set01/C_Hoogle.hs"
        original = path.read_text()
        mutations = [
            ("exA = maximum", "exA xs = max 0 (maximum xs)", "a (negative)"),
            ("exC = take", "exC = drop", "c"),
            ("exD = filter", "exD = takeWhile", "d"),
            ("exF = sort", "exF = nub . sort", "f (duplicates)"),
            ("exG = words", "exG = lines", "g"),
            ("exH = isDigit", "exH = isNumber", "h (non-ASCII digit)"),
            ("exJ xs = zip [0 ..] xs", "exJ xs = zip [1 ..] xs", "j"),
            ("exK = fromMaybe", "exK _ mx = fromMaybe 0 mx", "k (nonzero default)"),
            ("exL = unwords", "exL = unlines", "l (singleton)"),
        ]
        try:
            for old, new, label in mutations:
                with self.subTest(candidate=new):
                    self.assertIn(old, original)
                    path.write_text(original.replace(old, new))
                    rows = verify.run(ROOT / "solutions", "Set01/C_Hoogle.hs")
                    self.assertTrue(any(r[0] == "!" and r[1] == label for r in rows), rows)
        finally:
            path.write_text(original)

    def test_ambiguity_versus_defaulting(self):
        scratch = ROOT.parent / (ROOT.name + "-Ambiguity.hs")
        try:
            for expression, success in [("show (read s + 1)", True), ("show (read s)", False)]:
                scratch.write_text("module Ambiguity where\nf :: String -> String\nf s = " + expression + "\n")
                result = subprocess.run(["ghc", "-fno-code", "-fforce-recomp", str(scratch)], capture_output=True, timeout=30)
                self.assertEqual(result.returncode == 0, success)
        finally:
            scratch.unlink(missing_ok=True)

    def test_actual_runner_selection_reload_switch(self):
        result = subprocess.run(
            ["bash", "./run.sh", "Set00.A_Values"],
            input="main\n:r\nmain\n:load src/Set00/B_Functions.hs\nmain\n:quit\n",
            cwd=ROOT / "learner", text=True, stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT, timeout=90,
        )
        self.assertEqual(result.returncode, 0, result.stdout)
        self.assertEqual(result.stdout.count("RESULT: 0/14 passed, 14 not done yet"), 2, result.stdout)
        self.assertEqual(result.stdout.count("RESULT: 0/28 passed, 28 not done yet"), 1, result.stdout)
        self.assertNotIn("Failed,", result.stdout)
        for name in ("../solutions", "Missing", "Set00.A_Values;main"):
            invalid = subprocess.run(["bash", "./run.sh", name], cwd=ROOT / "learner", capture_output=True, timeout=5)
            self.assertEqual(invalid.returncode, 2)

    def test_learner_package_separation(self):
        learner = ROOT / "learner"
        self.assertFalse((learner / "solutions").exists())
        self.assertFalse((learner / "docs").exists())
        for path in learner.rglob("*.hs"):
            text = path.read_text()
            self.assertNotIn("-- SOLUTION-BEGIN", text)
            self.assertNotIn("-- MENTOR:", text)
        whole = (learner / "src/Set02/A_WholePrograms.hs").read_text()
        self.assertNotIn("`seq` True", whole)
        self.assertIn("-- MANUAL i:", whole)
        self.assertIn("-- MANUAL j:", whole)

    def test_prerequisites_are_taught_in_place(self):
        learner = ROOT / "learner"
        readme = (learner / "README.md").read_text()
        self.assertNotIn("## Bridge:", readme)
        self.assertNotIn("countItems", readme)
        self.assertNotIn("newtype", readme)
        maybe = (learner / "src/Set02/E_Maybe.hs").read_text()
        self.assertLess(maybe.index("countItems ::"), maybe.index("safeHead ::"))
        monoid = (learner / "src/Set06/C_SemigroupMonoid.hs").read_text()
        self.assertLess(monoid.index("ticketNumber ::"), monoid.index("newtype Money"))

    def test_learner_documentation_workflow(self):
        learner = ROOT / "learner"
        readme = (learner / "README.md").read_text()
        self.assertIn("Saving alone does not reload or run checks", readme)
        self.assertIn("## When you finish a file", readme)
        self.assertIn("same GHCi session", readme)
        self.assertIn(":load src/Set01/B_TypedHoles.hs", readme)
        self.assertIn("There is no submit command or automatic upload", readme)
        self.assertIn("Update this file by hand", (learner / "PROGRESS.md").read_text())
        self.assertEqual({p.name for p in learner.rglob("*.md")}, {"README.md", "PROGRESS.md"})
        self.assertNotIn("| Day |", readme)
        for retired in ("SETUP.md", "ORIENTATION.md", "REQUIRED_PATH.md", "LEARNER_GUIDE.md"):
            self.assertNotIn(retired, readme)
        self.assertIn("## 1. Set up once", readme)
        self.assertIn("## Exercise order", readme)
        for path in learner.glob("*.md"):
            for target in re.findall(r"\]\(([^)]+)\)", path.read_text()):
                if not target.startswith(("https://", "http://", "#")):
                    self.assertTrue((path.parent / target.split("#")[0]).is_file(), (path, target))
        setup = subprocess.run(["bash", "./check-setup.sh"], cwd=learner,
                               text=True, capture_output=True, timeout=10)
        self.assertEqual(setup.returncode, 0, setup.stdout + setup.stderr)
        self.assertIn("./run.sh Set00.A_Values", setup.stdout)
        self.assertFalse((learner / "run-fallback.sh").exists())
        self.assertNotIn("run-fallback.sh", readme)
        self.assertIn("ghciwatch", (learner / "run-watch.sh").read_text())
        self.assertNotIn("ghciwatch", setup.stdout)
        self.assertIn("README.md", setup.stdout)
        self.assertNotIn("ORIENTATION.md", setup.stdout)
        self.assertNotIn("SETUP.md", setup.stdout)

    def test_given_examples_and_decimal_boundaries(self):
        expressions = [
            ("Set02.E_Maybe", 'countItems ([] :: [Bool]) == 0 && countItems [True, False] == 2'),
            ("Set06.C_SemigroupMonoid", 'ticketNumber (TicketId 7) == 7'),
            ("Lhbe.Parse", 'decimalInt (show (toInteger (maxBound :: Int) + 1)) == Nothing && decimalInt (show (maxBound :: Int)) == Just maxBound && decimalInt "" == Nothing && decimalInt "-1" == Nothing'),
            ("Set06.B_AmbiguousTypes", 'not (looksLikeInt (show (toInteger (maxBound :: Int) + 1)))'),
            ("Set10.C_DesignStacks", 'runParser number (show (toInteger (maxBound :: Int) + 1)) == Nothing'),
        ]
        for module, expression in expressions:
            result = subprocess.run(["ghc", "-XGHC2021", "-isolutions", "-e", expression,
                                     "solutions/" + module.replace(".", "/") + ".hs"],
                                    cwd=ROOT, capture_output=True, text=True, timeout=30)
            self.assertEqual((result.returncode, result.stdout.strip()), (0, "True"), result.stderr)


if __name__ == "__main__":
    unittest.main()
