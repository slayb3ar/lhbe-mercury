# Codebase-specific modules (to write)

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

## Advice

- Use a **sandbox app** that mirrors the real one (same libraries, same layout,
  no production data), so mistakes are cheap but the code looks real.
- Choose tasks with an unambiguous right answer, so tests can say "done".
- Pair the first run with a mentor who has done the task, and record where the
  learner got stuck.
- For the non-engineer track, make these modules optional or read-only
  (reading the route, running the test) rather than writing new code.
