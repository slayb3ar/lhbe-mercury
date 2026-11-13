# Rollout and ten-business-day pilot

Status: independent language improvements implemented; technical checks
recorded in VERIFICATION.md. Full program **not yet pilot-ready**: backend
integration, actual CI wiring, clean setup and watcher gates remain open.
No learner pilot or validated two-week outcome exists.

## Owners and release gates

Assign a named program owner, backend owner and primary/backup mentor before
recruiting 4–6 experienced programmers new to Haskell.

1. Language gate: isolated generation/lint, deterministic output, all solutions,
   exact starter expectations, harness mutations and compiler configuration.
2. Tooling gate: clean learner-only package; installation; GHCi selection,
   reload, check execution and error recovery. Complete the actual documented
   ghciwatch installation and all rows below, or explicitly approve a
   fallback-only pilot with the watcher disabled in its learner instructions.
3. Backend gate: inspect the actual repository and implement all four modules
   in DOMAIN_MODULES.md plus later feature revisits and safe synthetic fixtures.
4. Delivery gate: wire tools/check.py into the confirmed CI provider; verify
   the published package contains no solutions, mentor notes or fixture mutations.
5. Assessment gate: mentor calibration using MASTERY_PROBES.md; placement,
   required-path budget, final task and retention check assigned.
6. Only then run a complete pilot; a language-only rehearsal is not that pilot.

## Watcher acceptance record (all currently NOT RUN)

Use a disposable generated learner package, record exact version/install command,
OS, invocation, observed output, elapsed time and recovery actions for each:

| Case | Acceptance |
| --- | --- |
| Initial load | Correct exercise results appear without ambiguous main |
| Save | Changing one answer triggers new results for that file |
| Type error | Error visible; repair + save restores results |
| Typed hole | Found-hole type/fits visible; repair restores checks |
| Switch files | Distinct checks run for each newly selected exercise |
| Nontermination | Interrupt or terminate/restart returns to useful checking |
| Post-hang repair | A subsequent saved correction is checked successfully |

Set a 45-second observation limit for hangs; stop/restart instead of waiting.
Test the recovery mechanism, do not merely document Ctrl-C and assume it works.

## Ten-day proposal

Required/extension rules live in learner-static/README.md#exercise-order. Keep this
planning schedule here, out of the learner's getting-started instructions.
Set 0 is prerequisite work outside the clock.

Budget each day as 4h language tasks, 1.5h integration/practice and 30m mentor
time including retrieval. These are planning caps, not measured estimates.

| Day | Language work | Applied work / checkpoint |
| --- | --- | --- |
| 1 | Set 1 after orientation | Setup and independent type-error repair |
| 2 | Set 2 | First backend route (blocked pending repository) |
| 3 | Set 3 | Typed JSON handler (blocked) |
| 4 | Set 4 except E | Unit and integration tests (blocked) |
| 5 | Set 5 | Database model/migration (blocked) |
| 6 | Set 6 | Revisit feature with structured errors |
| 7 | Set 7 except C | Revisit feature with domain identifiers |
| 8 | Set 8 | Failure cases and validation boundaries |
| 9 | Sets 9 and 10 | Application effects; measure pacing closely |
| 10 | No new drills | Independent final backend change and requirement change |

Day 9 is a known overload risk. Record overrun rather than quietly cutting
required work. If needed, extend the schedule or explicitly revise the path.
Preserve Day 10 for the independent change.

Backend tasks and revisits cannot run until the actual repository and safe
development conventions are available. Do not replace them with an invented
stack or claim that language-only completion establishes backend readiness.

## Graduation rubric (mentor-only)

Provide an unfamiliar, safe backend task after practice, using the actual
repository. Prepare a requirement change the learner has not seen.

Score each dimension 0=unable, 1=needed substantial hints, 2=independent with
ordinary documentation/tool use: navigation, implementation, failure-case
tests, debugging, explanation, response to changed requirement.
Require 2 in every dimension, passing actual test commands and no safety issue.
Record documentation/tool/AI assistance and mentor interventions; have another
mentor review borderline decisions. A failed dimension gets targeted practice
and a different retry task. Exercise completion or attendance is not graduation.

## Pilot tracking template (one entry per learner/module)

- Pseudonymous learner ID, date, placement evidence, module and required labels.
- Active minutes (exclude breaks), elapsed days, setup-failure minutes/details.
- Sticking point, attempted tools, first failing input, resolution.
- Automated gate / requested-task gate / mastery gate, each with evidence/date.
- Mentor active minutes, hints/interventions, confidence before/after.
- Retrieval variation and unaided outcome, including failures.
- Independent final task dimension scores and requirement-change result.
- Short-delay retention: 3–5 business days later, an unfamiliar variation;
  repeat explanation/failure testing and record unaided outcome.

Keep identifying information and actual learner code out of published fixtures.
Capture failures and withdrawals, not just successful graduates.

## Decision after pilot

Report cohort size, starting skill, completion days, per-module median/range,
setup incidents, mentor time, independent scores and retention (including
missing observations). Inspect every overrun, especially Days 8–9.
Decide whether to revise prerequisites, extension allocation, schedule or support.
Only describe ten-day readiness as observed for the measured cohort, with
limitations; never turn this proposed schedule into a general guarantee.
