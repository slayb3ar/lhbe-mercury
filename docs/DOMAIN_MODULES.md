# Codebase-specific modules — BLOCKED

Required input: backend repository URL/local checkout and permission to use it;
confirmed branch/revision, local bootstrap/run commands, compiler/dependency
configuration, routing/JSON/test/database/migration conventions, and a safe
synthetic-data environment. Also confirm the actual CI provider.
No backend stack, paths, libraries or commands have been assumed.

These modules are mandatory for the backend-readiness program. Language-only
progress can proceed, but cannot establish backend graduation or ten-day readiness.

Four modules in Mercury's outline are grounded in their own backend codebase.
They can only be written by someone who knows ours. Each is a **real task in a
real codebase** (or a sandbox that mirrors it), not a file in `authoring/`.
Without them learners finish the language material but never touch our code, so
write them before the first full cohort.

Use the same shape as every other module: a short intro, a worked example the
mentor does or the learner reads, then ordered tasks with a visible checklist
and an objective check (a test that passes, a PR that merges).

| Module | After set | The task | Fill in |
| --- | --- | --- | --- |
| F_FirstRoute | Set 2 | Add a new route to the backend | Which service, where routes live, how to run it locally, how to test the route |
| E_JsonHandler | Set 3 | Write a basic JSON handler (request in, response out, errors as data) | Which JSON library, example endpoint, how errors are returned |
| F_Tests | Set 4 | Write unit and integration tests | Test framework, where tests live, how to run them, a small feature to cover |
| D_DbModel | Set 5 | Add a database model | ORM or query library, migration process, a safe table to add |

## Template for each

```markdown
# <Module>

## Goal
One sentence: what the learner will have built.

## Before you start
Prerequisite sets, how to check out and run the sandbox.

## Worked example
The first step, done for the learner, with notes on what to look at.

## Tasks
- [ ] a. ...
- [ ] b. ...
(one twist per task; each ends with a command that proves it works)

## Check
The test or command that must pass, and what the PR must contain.

## Mentor must-cover
- Points the mentor must make sure the learner has seen.
```

## Completion contract once access is available

Prefer one evolving synthetic feature, selected with the backend owner.
Each module must include prerequisites, verified setup commands, a short
worked example, ordered tasks, objective checks, failure cases and mentor
probes. Route -> typed JSON handler -> unit/integration tests -> model/migration.
Record actual file paths and commands only after inspecting the repository.
Test malformed requests, missing resources, domain-invalid values and storage
failures as appropriate. Use only synthetic local data; never production access.

Revisit the same feature after Set 6 for structured errors, Set 8 for domain
identifiers/invariants and Sets 9–10 for application effects. Confirm the
actual transaction semantics rather than implying transformer order rolls
back external effects. Independently test migrations with the repository's
approved forward/backout procedure. The final unfamiliar task must not be
a copy of this feature.

## Advice

- Use a **sandbox app** that mirrors the real one (same libraries, same layout,
  no production data), so mistakes are cheap but the code looks real.
- Choose tasks with an unambiguous right answer, so tests can say "done".
- Pair the first run with a mentor who has done the task, and record where the
  learner got stuck.
- For the non-engineer track, make these modules optional or read-only
  (reading the route, running the test) rather than writing new code.
