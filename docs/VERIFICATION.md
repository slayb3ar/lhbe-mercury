# Verification evidence and remaining gates

Run date: 2026-11-13 (UTC). Supported verification environment: macOS arm64,
GHC 9.12.4, cabal-install 3.16.1.0. This is one environment, not a tested matrix.
Installed packages: base-4.21.2.0 and transformers-0.6.3.0, recorded with
ghc-pkg list base and ghc-pkg list transformers. Alternate compiler/dependency
combinations require acceptance.

## Automated entrypoint

uv run tools/check.py

Generation/lint; byte-for-byte repeated-generation comparison; default overwrite
refusal; all 45 solution modules; all 45 untouched starter modules; harness
regressions. Each compiler/evaluation subprocess has a 45-second bound.
A missing, duplicate, inconsistent or incomplete RESULT, wrong starter state,
process failure or timeout fails verification.

tools/starter-expectations.json is a reviewed check-by-check baseline on this
compiler, NOT permission to accept arbitrary [!]. Deliberate faults:
Set02.C c (wrong numeric rendering), h (read failure), i (Int overflow);
Set03.C j large/100 (incorrect guard order). Expected deferred type errors:
Set01.A a–k and Set04.E d/e/k (including listed variants).
Other unfinished outcomes must be TODO; already-given/type-only checks may pass.
Typed-hole starter changes must be exercised explicitly; merely enabling
deferred holes is not proof that diagnostics work.

When adding checks, inspect the source and compiler output and update the
manifest intentionally. There is no auto-accept/record flag. Do not replace the
manifest with output from a mutated or learner-completed workspace.

## Regression scope

- Original division overflow, money sign/magnitude, age wrapping and percentage
  wrapping are reintroduced in disposable generated solutions and must fail.
- Oversized amount validation, huge inputs and Int boundaries have exercise checks.
- Shared decimal parsing and parser-stack bounds receive direct checks.
- A scratch starter mutation triple _ = 0 must be rejected.
- Missing/incomplete/multiple summaries, nonzero process status and timeout
  propagation are tested.
- Source-module compilation distinguishes numeric defaulting from ambiguity.
- Generation determinism and refusal to overwrite are checked every run.

## Release gates NOT yet satisfied

- ghciwatch install/save/type-error/typed-hole/switch/hang acceptance matrix.
- Clean-machine GHCup/Cabal installation and network/dependency resolution.
- Actual CI-provider integration: no provider configuration is established yet.
  Wire the entrypoint above to the actual provider after confirmation.
- Actual backend modules, safe setup, integration tests and final task.
- Learner timings, mentor load, independent transfer and short-delay retention.

Passing these technical checks does not establish semantic completeness,
instructional mastery, backend readiness, or a ten-day outcome.
