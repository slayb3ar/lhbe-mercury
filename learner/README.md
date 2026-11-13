# Learn Haskell by Exercises

Work through the modules in order. Each module is a Haskell file under
`src/`. Read the short intro at the top, study the worked example, then
replace each `todo` with your own answer. The test at the bottom of the
file checks selected behaviour; a mentor also reviews the requested technique
and manual tasks. Extension checks may remain unfinished.

Use the learner-only package supplied by your mentor. Reference answers and
mentor material are distributed separately, not alongside this workspace.
Initialize your own private Git repository if you want progress history.

**Do not run `tools/build.py` in your learning checkout.** It deletes and
rebuilds this directory, erasing your answers and resetting your progress.

## Start

1. Follow `SETUP.md`, then `ORIENTATION.md` with your mentor.
2. Run `./run-fallback.sh Set01.A_TypeSignatures` and keep it visible.
3. Follow `REQUIRED_PATH.md`; take Set 0 first only if placement assigns it.

## Rules

- **Do the exercises in order.** If one is hard, break it into pieces. Don't
  skip it.
- **Track three gates** in `PROGRESS.md`: automated required checks, requested
  task/code review, and mentor mastery. A green test does not prove all three.
- **Don't edit** `Lhbe/Check.hs`, or the `main` and `-- $> main` lines at the
  bottom of each module.
- **Write down confusion.** Add a comment like `-- ? why does this work?` in
  your code. Those notes are the most useful thing you can bring to a call.

## When you are stuck: go down this list, in order

1. Read the compiler output. All of it. Not just "red".
2. Use a typed hole (`_`) to ask GHC the type of the missing piece.
3. Use Hoogle (https://hoogle.haskell.org), searching by type.
4. Ask an LLM or search the web for a _why_ question, never to get the answer.
5. Message your mentor, after trying 1-4.

Read `LEARNER_GUIDE.md` for habits that make the biggest difference.

## Reading the test output

```
  [x] a            passed
  [ ] b            not done yet
  [!] c: expected 4, but got 5
RESULT: 1/3 passed, 1 not done yet
```
