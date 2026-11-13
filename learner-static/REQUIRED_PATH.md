# One required path

For experienced programmers new to Haskell. Set 0 is a separate prerequisite
path assigned by placement; it is not part of the ten-day budget.
Read ORIENTATION.md before starting, its list bridge before Set02.E, and its
identifier bridge before Set06.D (or before Set08 if D is not assigned).

Within each set, take modules in filename order, with these explicit
extensions: tasks labelled Stretch/Stretch: or Stretch (case-insensitive)
are mentor-assigned, not required. Set04.E_RedundantConstraints and
Set07.C_Kinds are extension modules. Before Set07.D, the mentor demonstrates
:kind Maybe and :kind Either, partial application of Either String, and why
Functor expects Type -> Type. Do not silently skip prerequisite gaps.

All other modules and their non-stretch tasks are required. Tests remain
available for extensions; they may remain unfinished. Keep extension outcomes
separate from required check labels in PROGRESS.md. Set02.A tasks i/j are
manual: run welcome and greetPrinter "Bo" and have their output observed.
Requested forms (no do, eta reduction, signatures, etc.) need code review.

## Proposed ten-business-day budget — unvalidated

Each day: 4h language tasks, 1.5h integration/practice, 30m mentor including
retrieval. These are planning caps, not measured completion estimates.
If a day exceeds its budget, record the overrun and adjust the program,
not the mastery standard. No required integration task is replaced by a toy.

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
| 9 | Sets 9 and 10 | Application effects; likely pacing pressure, measure closely |
| 10 | No new drills | Independent final backend change, review, requirement change |

Days 2–5 and later backend revisits cannot run until the actual repository
and its safe development conventions are available. Day 9's density is a
specific pilot risk; if it does not fit, extend the schedule or explicitly
revise the required path. Do not claim two-week readiness by skipping it.

Graduation requires an unfamiliar backend change: navigate the repository,
implement, test failure cases, debug, explain the design, then respond to a
new requirement independently. Attendance or green exercise checks alone
does not qualify. Your mentor supplies the task only after practice ends.
