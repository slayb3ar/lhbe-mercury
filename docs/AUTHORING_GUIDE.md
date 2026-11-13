# Authoring guide

How to write and maintain exercises. Read this before touching `authoring/`.

## Layout

```
authoring/        SOURCE OF TRUTH. One Haskell file per module, with markers.
tools/build.py    Generates learner/ and solutions/ and docs/MENTOR_NOTES.md.
tools/verify.sh   Compiles and tests generated output (needs GHC).
learner-static/   Files copied into learner/ (README, setup, scripts).
learner/          GENERATED. This is what learners get (stubs, no solutions).
solutions/        GENERATED. Reference answers, authors/mentors only.
```

When maintaining the curriculum, edit `authoring/` rather than generated
files. Run `uv run tools/check.py` for isolated verification without changing
this checkout. In a disposable checkout only, regenerate with
`uv run tools/build.py --force`. Publish only freshly generated learner/;
never share the full author template as the learner distribution.

**Warning:** the generator deletes and rebuilds `learner/` and `solutions/`.
Learners should not run it in a checkout containing their exercise answers:
it erases those answers and resets `learner/PROGRESS.md`.

## Module template

Every module has, in this order:

1. A short intro (**under 200 words**), as a Haddock-style comment above
   `module`. Precise language, no long prose.
2. `import Lhbe.Check` plus anything else needed.
3. A **worked example** (done for the learner, with comments explaining the
   target).
4. Roughly **10 to 30 ordered exercises** (a, b, c...). Start nearly
   identical to the worked example, then add one twist at a time. Cover
   sticking points and subtle cases.
5. Each exercise has a progress marker comment, `-- - [ ] **a** text`, a
   type signature, and the answer marked as a solution.
6. `-- MENTOR:` lines: points the mentor must make sure the learner met,
   plus traps, prompts and "ask, don't tell" questions.
7. A locked `main :: IO ()` using the helpers in `Lhbe.Check`, then
   `-- $> main` as the last line.

## Markers

```haskell
-- - [ ] **a** Describe the task.
exA :: Int -> Int
-- SOLUTION-BEGIN
exA x = x + 1
-- SOLUTION-END
```

- Learner copy: `exA = todo`. Solution copy: the solution text.
- `-- SOLUTION-BEGIN stub: <text>` uses `<text>` in the learner copy
  (`\n` for a new line). `stub: none` leaves nothing. Use these when the
  learner copy is not `name = todo`.
- `-- MENTOR: <text>` appears only in `solutions/` and `MENTOR_NOTES.md`.

`build.py` also lints: every module needs `main` and `-- $> main`, and every
checkbox letter must appear in a check.

## Testing helpers (`Lhbe.Check`)

| Helper | Use |
| --- | --- |
| `check label expected actual` | Equality. |
| `checkApprox label expected actual` | `Double`, ignoring tiny rounding. |
| `checkWith label predicate actual` | Any condition on the result. |
| `checkIO label expected action` | Run an `IO` action and compare its result. Capture output in an `IORef` instead of testing `putStrLn`. |
| `hasType label "Int -> Bool" x` | Type-level test: the learner's type must be exactly this. A still-polymorphic value is a compile-time ambiguity error. |

Good tests catch the plausible wrong answers, not just the right one: test
the edge cases, include an input that distinguishes similar functions (such as
`take` vs `drop`), and use type-level tests where several answers typecheck
but only some are valid.

## Principles to hold to

- **Active practice, minimal prose.** If you're about to write a paragraph,
  write an exercise instead.
- **One twist at a time.** Each exercise adds one new idea to the last one.
- **Real problems.** Prefer examples from our own domain so the pain of a
  bad design feels real. Toy examples invite "nobody would write it this way".
- **Linear path.** Use REQUIRED_PATH.md; extensions are mentor-assigned,
  not hidden requirements. Supply prerequisites before independent discovery.
- **Progress is visible.** Checkbox or typed hole per task.
- **Let learners build the abstraction.** Show many concrete examples; don't
  hand them an analogy.

## Authoring workflow

1. Draft the module in `authoring/`.
2. `uv run tools/check.py` (GHC, uv required). Review generated diffs in the
   disposable workspace. Regenerate maintained outputs only after preserving
   progress; use --force solely in that disposable copy.
3. Have someone who doesn't know the topic work through it while a mentor
   watches. Record where they got stuck. Fix every place they got stuck for
   the wrong reason, and add the missing intermediate exercise if the jump
   was too big.
4. Add or refine `-- MENTOR:` notes from what you saw.
5. Record the pilot in `docs/ROLLOUT.md` and mark the module reviewed in
   `docs/CURRICULUM.md`.

## Acceptance checklist

Compilation has been checked on GHC 9.12.4; no learner pilot is complete.
See VERIFICATION.md. Retain these manual compiler/setup acceptance checks:

1. `uv run tools/check.py`. Every solution must pass; untouched starters must
   match their reviewed expectations, including intentional mistakes.
2. In `learner/`, run `cabal repl lib:lhbe` and check all modules load.
3. Run `./run.sh` and confirm that saving a file prints test results (that is,
   the `-- $> main` evaluation works) and that `--clear` behaves.
4. **`Set01.A_TypeSignatures`** uses `-fdefer-type-errors` so that an
   ambiguous type becomes a runtime test failure. Confirm: remove a signature in
   the solution copy, and the module should still load with a warning and
   show `[!]`. If it doesn't, drop the pragma (the module becomes
   all-or-nothing).
5. **`Set01.B_TypedHoles`** uses `-fdefer-typed-holes`. Confirm a hole shows a
   warning with "Found hole" and valid fits, and that tests still run.
6. **`Set00.D_ReadingErrors`**: type every snippet into GHCi on the GHC version
   you're using, and confirm the answers still hold.
7. Confirm `String` is shown as `[Char]` in `:t "abc" ++ "def"` and
   in `typeOf`, as the exercises assume.
8. Compile with `-Wall` once, to see if any warnings point to mistakes.
9. Work through `docs/KNOWN_RISKS.md`: constructs the authors were least sure of.

## Starter expectation review and CI

tools/starter-expectations.json lists every check status, label and expected
failure diagnostic, not a broad exception allowlist. Review changes against
authoring source on GHC 9.12.4. Untouched TODO, deliberate wrong starters,
deferred errors and unexpected failures are distinct; no arbitrary [!] is
acceptable. See VERIFICATION.md for the reviewed exceptional modules.
Do not generate this baseline from a learner workspace.

Use -- MANUAL <id>: for tasks whose behaviour/technique is not automatically
assessed, with explicit observation criteria in MENTOR notes. Do not add seq
checks to make these appear complete. Maintain the mandatory probe table.

The provider-neutral CI entrypoint is uv run tools/check.py. Actual provider
wiring is blocked until that provider is confirmed. Add no guessed workflow.
Run in the documented compiler environment; fixture mutations stay in scratch
workspaces and never in the learner package.

## Adding a module

1. Create `authoring/SetNN/X_Name.hs` following the template.
2. Build; `exposed-modules` in the cabal file updates itself.
3. Update `docs/CURRICULUM.md`.
