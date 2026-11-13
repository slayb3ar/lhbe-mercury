# Learn Haskell by Exercises

Start here. You will edit the files in `src/`, run their checks in GHCi,
and discuss your work with a mentor. This is the only guide you need.

## 1. Set up once

Run terminal commands from this folder (`cd learner` if you cloned the whole
repository). You need **GHC 9.12.4** and **Cabal 3.16.1.0**.
If you already have them, skip the installation commands.

Install [GHCup](https://www.haskell.org/ghcup/), then run:

```sh
ghcup install ghc 9.12.4
ghcup set ghc 9.12.4
ghcup install cabal 3.16.1.0
ghcup set cabal 3.16.1.0
```

Check your tools and open GHCi:

```sh
./check-setup.sh
./run.sh Set00.A_Values
```

Cabal handles course dependencies. If it asks for a package index, run
`cabal update` in
another terminal and retry. Fresh-machine installation is not yet verified.

## 2. Try the tools

These commands go at the **GHCi prompt**, not in your terminal shell:

```text
:t length
:info Maybe
length "abc"
```

`:t` asks for a type; `:info` shows a definition. Try `length True`, read
its type error, then try `length "abc"` again. Errors do not require a restart.
Search [Hoogle](https://hoogle.haskell.org) for `[a] -> Int` to find `length`.

Try a typed hole—a missing piece whose type GHC can show you:

```text
:set -fdefer-typed-holes
let probe xs = map _ xs
```

Read the hole's type and suggested fits. Then select the first exercise file;
`:load` also clears that temporary definition.

## 3. Work on exercises

If you already program, start Set 1. In the **same GHCi session**, type:

```text
:load src/Set01/A_TypeSignatures.hs
main
```

Open `src/Set01/A_TypeSignatures.hs` in your editor. Read its introduction,
worked example, and first task. Most tasks replace `todo`; this one asks you
to add type signatures. If basic programming is unfamiliar, start with
`src/Set00/A_Values.hs` instead (`:load` that file).

After each answer: **save in your editor**, then type in GHCi:

```text
:r
main
```

**Saving alone does not reload or run checks.**

- `[x]`: this check passed.
- `[ ]`: unfinished (`todo`).
- `[!]`: wrong answer or exception. Some tasks deliberately start broken;
  Set 1 A reports errors until you add signatures. Read the task instructions.

Leave `src/Lhbe/`, each module's `main`, and its `-- $> main` comment unchanged.

## When you finish a file

1. Save, reload with `:r`, and run `main`. Required checks should pass;
   optional extension checks may stay unfinished.
2. Review the requested technique and manual experiments with your mentor.
   Passing tests alone does not prove those tasks are complete.
3. Update [PROGRESS.md](PROGRESS.md) **by hand**: checks passed, task reviewed,
   and explained to mentor are separate boxes. Leave pending reviews unchecked.
4. Save your work; commit answers and progress in your own Git repository if
   you use one. There is no submit command or automatic upload.
5. Open the next file in your editor and select it in GHCi. After Set 1 A:

   ```text
   :load src/Set01/B_TypedHoles.hs
   main
   ```

Your answers and checkboxes never update automatically. Maintainers generate
the starting course files before sharing them. **Never run `tools/build.py`
or copy a fresh course over your answers**—that erases work and resets progress.

## Exercise order

Work through Sets 1–10 in order, files alphabetically within each set.
Take Set 0 first if needed. Unless your mentor assigns them, skip tasks marked
**Stretch**, `Set04/E_RedundantConstraints.hs`, and `Set07/C_Kinds.hs`.
Everything else is required, including requested techniques and manual tasks.

## If you get stuck

Read the first error, ask GHCi with `:t` or a typed hole, search Hoogle, then
ask your mentor with what you tried. Ask for help with setup rather than
spending an hour on it. Use LLMs for explanations or review, not finished answers.

After an error, fix the file, save, and try `:r` again. Use `:load` if you lose
the selected module. `:quit` exits GHCi. For a hang, try Ctrl-C; if needed,
close the session, fix the loop, and restart. Interactive hang recovery and
the optional `run-watch.sh` watcher are unverified; no watcher is required.

Each day, spend ten minutes recalling yesterday's ideas and trying a small
unfamiliar variation. Revisit it a few days later. Record questions in comments
and explain your reasoning to your mentor. If working alone, keep the mentor
box unchecked until someone reviews your work.

Backend exercises are not available yet, and completing the language exercises
does not establish backend readiness. There is no validated two-week promise.
