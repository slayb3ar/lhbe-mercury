# Learn Haskell by Exercises

An exercise-driven, mentor-supported Haskell onboarding curriculum for
experienced programmers new to Haskell. Inspired by Mercury's published
[LHbE principles](https://mercury.com/blog/learn-haskell-in-two-weeks), not
their original exercises; not affiliated with Mercury.

## Status

45 language exercise modules are authored. Reference corrections and strict
starter/solution verification have been implemented. The proposed ten-business-day
path is **not validated**: no learner pilot has established that outcome.
The four backend modules are **blocked**, not optional for backend graduation:
we need the actual repository and its development conventions.
Watcher acceptance and clean-machine installation remain open release gates.
See docs/VERIFICATION.md and docs/ROLLOUT.md for evidence and limitations.

## Learners

Use the **learner-only package** supplied by your mentor. Follow SETUP.md,
ORIENTATION.md, then REQUIRED_PATH.md inside it. Preserve your own repository
and progress history; do not run the curriculum generator on learner work.

This repository is the author/mentor source, not the learner distribution.
Template-cloning this whole repository exposes solutions and mentor material.

## Authors

- authoring/ is the exercise source of truth.
- learner-static/ supplies learner documentation and runners.
- learner/, solutions/ and docs/MENTOR_NOTES.md are generated.
- solutions/ and all mentor documents stay out of published learner packages.

Safe provider-neutral automation:
```sh
uv run tools/check.py
```
It creates a disposable directory under ~/scratch/lhbe-program/automated-checks/,
generates twice, checks determinism and overwrite refusal, verifies solutions
and exact reviewed starter expectations, and runs harness regressions.
It does not regenerate this checkout or erase learner answers.

Only in a disposable author checkout, after preserving any progress:
```sh
uv run tools/build.py --force
./tools/verify.sh
```
The generator refuses existing output directories without --force.
The verifier checks untouched starters, not learners' partially completed work.
See docs/AUTHORING_GUIDE.md for expectation-review rules.

Publish only a freshly generated learner/ directory. Never publish authoring/,
solutions/, tools/starter-expectations.json, or docs/ alongside it.
Do not publish a workspace containing learner answers or test mutations.

## Program documents

- docs/CURRICULUM.md: existing curriculum, with required-path overlay.
- learner-static/REQUIRED_PATH.md: proposed ten-day budget and extensions.
- docs/MASTERY_PROBES.md and docs/MENTOR_GUIDE.md: mentor assessment.
- docs/DOMAIN_MODULES.md: blocked integration work.
- docs/PLACEMENT_TEST.md and docs/ROLLOUT.md: placement and pilot protocol.
