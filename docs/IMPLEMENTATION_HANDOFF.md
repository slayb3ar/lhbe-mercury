# Implementation handoff — 2026-11-13

## Location and safety

Changes are in `/Users/khebert/Code/PERSONAL/lhbe`, on the existing `master`
branch, uncommitted and not pushed. The checkout was clean before work.
Backup: `/Users/khebert/scratch/lhbe/rollout-readiness/before/`.
Generation ran only in isolated scratch copies, never in the original learning
workspace or this target checkout. Generated output was copied back only after
confirming the target learner sources matched pristine generation. Existing
`dist-newstyle` was not copied into deliverable sources.

The original learner work remains byte-for-byte unchanged at
`/Users/khebert/scratch/cowork/lhbe-program/learner/src/Set00/A_Values.hs`:
SHA-256 `3438ffb77f47b881bf0a758fd40f3fa98dfed9b20554c9b911e4d2e6673ef9a3`.
It is also backed up under
`/Users/khebert/scratch/lhbe-program/rollout-readiness/original/`.
The target's separate, untouched starter A_Values.hs remains unchanged:
SHA-256 `c872d0bb41267be6b1a43dd9034c53e2e2d2d7a3f5341c295efcced7a6f1925b`.
No completed learner answers were migrated into the published starter material.

## Changed files and rationale

Exercise source changes (all under `authoring/`):

- `Set06/E_ParsingRoundTrip.hs`: explicit unrepresentable-Int division failure,
  zero/sign/boundary checks; clarify bounded digit parsing.
- `Set08/B_ParseDontValidate.hs`, `Set08/C_ModelingTheRealWorld.hs`: Integer
  parsing before age/percentage/amount validation and oversized-input regressions.
- `Set04/C_InstancesDeriving.hs`: signed magnitude money formatting including
  minBound; label simplified financial domain.
- `Set02/C_InlineAnnotations.hs`, `Set06/B_AmbiguousTypes.hs`: correct ambiguity
  versus defaulting and checked Int representability.
- `Set02/A_WholePrograms.hs`: remove non-behavioural seq passes; mark i/j manual
  with exact observed-output criteria in mentor notes.
- `Set01/B_TypedHoles.hs`, `Set02/D_DoBasics.hs`, `Set05/C_DollarAndDot.hs`,
  `Set07/B_NonStrict.hs`, `Set10/B_ReaderTStateT.hs`: correct claims about function
  order, IO consumption, type inhabitants, bounded Int ranges and external effects.
- `Lhbe/Parse.hs`: given bounds-checked decimal helper. Audit/fixes in
  `Set02/E_Maybe.hs`, `Set09/A_Monad.hs`, `Set09/B_DoDesugaring.hs`,
  `Set10/A_MaybeTExceptT.hs`, `Set10/C_DesignStacks.hs` remove additional wrapping
  digit-to-Int parsers. The three-digit Set06 percent parser is already bounded.
  Raw-read annotation exercises are not advertised as validated input parsers.

Feedback and author tooling:

- `tools/build.py`: default overwrite refusal, three-gate generated progress,
  tested compiler metadata, include given helper.
- `tools/verify.sh`, new `tools/verify.py`, `tools/starter-expectations.json`:
  exact starter states/diagnostics, solution completeness, process status,
  bounded execution and strict summary validation.
- New `tools/check.py`, `tools/test_harness.py`: isolated generation/lint,
  determinism, optional checked-in-output drift checks, safety and regressions.
- `learner-static/run-fallback.sh`: selected module through Cabal --repl-no-load
  and a startup :load; validates module names and cleans its startup file.
  Actual Cabal testing caught and fixed both duplicate-target loading and Cabal
  overriding the selected module. A real interaction regression protects this.
- `learner-static/SETUP.md`, `README.md`, `LEARNER_GUIDE.md`, `cabal.project`:
  explicit workflow, tested dependency constraints, three assessment gates,
  learner-only distribution and honest watcher/setup limitations.
- New `learner-static/ORIENTATION.md`, `REQUIRED_PATH.md`: prerequisite bridges,
  retrieval, one required path, extension rules and unvalidated daily budget.

Program documents:

- Root `README.md`, `docs/AUTHORING_GUIDE.md`, `CURRICULUM.md`, `MENTOR_GUIDE.md`,
  `PLACEMENT_TEST.md`, `ROLLOUT.md`, `DOMAIN_MODULES.md`, `KNOWN_RISKS.md`:
  remove stale status/sharing claims; define placement, assessment, rollout,
  blocked integrations and pilot measurements.
- New `docs/MASTERY_PROBES.md`, `VERIFICATION.md`, this handoff: mandatory
  per-module probes, dated evidence, limitations and review trail.
- `learner/`, `solutions/`, `docs/MENTOR_NOTES.md` are regenerated derivatives,
  not independently authored changes. New Parse.hs appears in both generated
  trees. Solutions and mentor notes must not accompany a learner-only release.

## Verification commands and results

From `/Users/khebert/Code/PERSONAL/lhbe`:

- `uv run tools/check.py --check-generated`: PASS. Repeated deterministic
  generation/lint, checked-in generated-output equality, overwrite refusal,
  45 solution modules / 1,318 passing checks, 45 starter modules / 1,318 exact
  expected outcomes (not 1,318 completed exercises), and 9 harness tests.
- `printf ':quit\n' | (cd learner && cabal repl lib:lhbe --repl-options=-ignore-dot-ghci)`:
  all 47 modules load (45 exercises plus two helpers).
- Harness invokes the actual fallback runner, checks selected-module main,
  reload/main, switching/main and invalid-module rejection.
- `git diff --check`: PASS.
- Verified GHC 9.12.4, cabal-install 3.16.1.0, base 4.21.2.0,
  transformers 0.6.3.0 on macOS arm64. Dependency constraints recorded in
  learner-static/cabal.project; other configurations are not accepted yet.

Logs: `/Users/khebert/scratch/lhbe/rollout-readiness/`.
Earlier failed diagnostic runs are retained; final accepted runs are
`final.log` and `cabal-all.log`.

## Regression coverage

Original division overflow, money formatting, age wrapping and percentage
wrapping are deliberately reintroduced in disposable solutions and must fail.
The generated starter `triple = todo` is replaced by `triple _ = 0` and must
be rejected. Missing/inconsistent/duplicate results, unsuccessful subprocesses,
timeout propagation, real nontermination, module inventory, source ambiguity,
decimal boundaries, fallback interaction and learner/mentor separation are
checked. A real looping exercise is interrupted by a one-second test timeout;
normal verifier execution uses 45 seconds per module. Fixture mutations are
restored and never published.

## Required path and assessment changes

Set 0 is separately assigned prerequisite work. Orientation precedes discovery;
list recursion/base-case and newtype/identifier bridges precede their uses.
All non-stretch tasks remain required except Set04.E and Set07.C, now
mentor-assigned extensions. A kind/partial-application demonstration precedes
Functor when Set07.C is not assigned. No curriculum module was deleted.

Checks, requested-task/code-review completion and mentor mastery are separate
progress gates. One mandatory unfamiliar mastery probe exists per module,
with deeper generated probes optional. Adaptive placement now observes tooling,
records, folds, applicatives and effects. Retrieval and short-delay retention
are explicitly measured. Day 9 density is an acknowledged pacing risk.

## Outstanding dependencies and unverified assumptions

Please supply the actual backend repository and local-development conventions:
bootstrap/run commands, libraries, routing/JSON/test/database/migration layout,
safe synthetic-data setup, and the actual CI provider. No substitute backend
was invented. Four integration modules, later feature revisits and the final
backend task remain blocked.

The documented ghciwatch install/save/type-error/hole/switch/hang workflow has
not run because ghciwatch is unavailable. Interactive Ctrl-C/restart recovery
has not been verified; automated nontermination is bounded. Clean-machine
installation, alternate platforms/toolchains and remote CI execution remain
unverified. There is no learner pilot, measured completion distribution,
independent backend performance or retention evidence.

## Implemented vs technically verified vs piloted

- **Implemented:** reference corrections, strict feedback/harness, selected-module
  fallback, prerequisite/assessment changes, proposed schedule and pilot protocol.
- **Technically verified:** the command results above, on the recorded environment.
  Passing tests are not an exhaustive semantic or instructional proof.
- **Blocked/open:** actual backend integration, CI-provider wiring, watcher and
  clean-install acceptance, complete program release gates.
- **Piloted:** none. The complete backend program is not yet pilot-ready, and
  ten-business-day readiness must not be asserted until measured by a pilot.
