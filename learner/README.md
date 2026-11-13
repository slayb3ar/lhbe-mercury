# Learn Haskell by Exercises

Work through the modules in order. Each module is a Haskell file under
`src/`. Read the short intro at the top, study the worked example, then
replace each `todo` with your own answer. The test at the bottom of the
file tells you right away whether you got it.

Create your own repository from the starter template first; see the root
`README.md` for instructions and Git progress tracking. Reference answers
are included in `../solutions/`; try the exercises before consulting them.

**Do not run `tools/build.py` in your learning checkout.** It deletes and
rebuilds this directory, erasing your answers and resetting your progress.

## Start

1. Follow `SETUP.md` once.
2. Run `./run.sh` and keep that window visible next to your editor.
3. Open `src/Set00/A_Values.hs` and begin. (Already know some Haskell? Ask
   your mentor about the placement test.)

## Rules

- **Do the exercises in order.** If one is hard, break it into pieces. Don't
  skip it.
- **Tick the box** (`- [x]`) in the comment when an exercise passes, and tick
  the module in `PROGRESS.md` when all its checks show `[x]`.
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
