# Maintainer guide

**Learning Haskell? Start at [learner/README.md](../learner/README.md).
You do not need any commands on this page.**

## Which files do I edit?

| Change | Edit this source | Generated result |
| --- | --- | --- |
| Exercise text, examples, solutions, checks | `authoring/` | `learner/src/` and `solutions/` |
| Learner docs and scripts | `learner-static/` | Matching files in `learner/` |
| Mentor notes for an exercise | `-- MENTOR:` comments in `authoring/` | `docs/MENTOR_NOTES.md` and `solutions/` |
| Curriculum, mentor guidance, rollout plans | The relevant file in `docs/` | None; edit directly |

Nothing regenerates on save, on commit, or when a learner runs `main`.
Generation also creates `learner/lhbe.cabal` and the initial
`learner/PROGRESS.md`. During learning, answers and progress belong to the
learner and must not be regenerated.

## Which command do I run?

Run commands from the repository root. You need uv, GHC 9.12.4 and
Cabal 3.16.1.0.

| When | Command | Does it change this checkout? |
| --- | --- | --- |
| After editing course sources | `uv run tools/check.py` | No. Generates and tests in a scratch copy. |
| Preparing updated generated files | `uv run tools/build.py --force` | **Yes. Deletes and recreates learner/ and solutions/; replaces mentor notes.** |
| Checking generated files match sources | `uv run tools/check.py --check-generated` | No. Reports drift, including learner answers. |
| Checking just a fresh generated exercise tree | `./tools/verify.sh` | No. Expects untouched starters, not learner progress. |

**Only run the generator in a disposable maintainer checkout with no learner
work.** A clean Git status does not prove that committed learner answers are
safe to erase. Keep learning and course maintenance in separate copies.

## Updating the course

1. Edit the source files from the table above.
2. Run `uv run tools/check.py`. It prints its scratch directory and results.
3. In your disposable maintainer checkout, run
   `uv run tools/build.py --force`.
4. Review the generated diff, then run
   `uv run tools/check.py --check-generated`.
5. Commit the sources and generated results together.

If starter checks changed, review `tools/starter-expectations.json` against
the source and actual output. Update it deliberately; never accept a learner's
answers or arbitrary failures as the new starter baseline.
See [VERIFICATION.md](VERIFICATION.md) for details and supported dependencies.

## Writing an exercise

Use a short introduction, worked example, ordered tasks, mentor prompts,
then `main :: IO ()` with checks and a final `-- $> main` comment.
Put prerequisite examples in the module that needs them, not in orientation.
Keep exercise order in `learner-static/README.md#exercise-order` up to date.
The learner package has only two Markdown files: README.md and PROGRESS.md.

```haskell
-- - [ ] **a** Describe the task.
exA :: Int -> Int
-- SOLUTION-BEGIN
exA x = x + 1
-- SOLUTION-END
```

The learner gets `exA = todo`; the solution gets the implementation.

- `-- SOLUTION-BEGIN stub: <text>` supplies a custom starter;
  `\n` inserts a newline. `stub: none` supplies no replacement.
- `-- MENTOR: <text>` stays out of the learner copy.
- `-- MANUAL <id>:` marks a manually assessed task. Give observation criteria
  in mentor notes instead of adding a misleading automated pass.

Every ordinary exercise checkbox must have a check. Test plausible wrong
answers and boundaries, not just the reference implementation.

| Helper | Use |
| --- | --- |
| `check label expected actual` | Equality |
| `checkApprox label expected actual` | Approximate Double equality |
| `checkWith label predicate actual` | A condition on the result |
| `checkIO label expected action` | Execute an action and check its result |
| `hasType label "Int -> Bool" x` | Compare the inferred type |

For IO output, use a recording function so tests observe behaviour.
For requested syntax, signatures, and explanations, use code review and
[MASTERY_PROBES.md](MASTERY_PROBES.md); passing behaviour tests is not enough.

## Sharing and rollout

Publish **only the freshly generated `learner/` folder**. Do not package
`authoring/`, `solutions/`, `docs/`, local build output, or learner answers.
Give mentors their materials separately.

The optional watcher remains unverified. Its install instructions are at
https://mercurytechnologies.github.io/ghciwatch/install.html; its command is
`cd learner && ./run-watch.sh`. The normal interactive runner is `./run.sh`.
Test the complete watcher workflow in
[ROLLOUT.md](ROLLOUT.md) before recommending it to learners.

Other maintainer references (not required learner reading):

- [CURRICULUM.md](CURRICULUM.md): full curriculum.
- [DOMAIN_MODULES.md](DOMAIN_MODULES.md): blocked backend work.
- [ROLLOUT.md](ROLLOUT.md): ten-day proposal, release gates and pilot tracking.
- [KNOWN_RISKS.md](KNOWN_RISKS.md): limitations.
