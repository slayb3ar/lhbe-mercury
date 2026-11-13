# Setup

Run these commands in the folder containing this file. If you cloned the
whole course repository, first run `cd learner`.

## 1. Install the tools

You need **GHC 9.12.4** and **Cabal 3.16.1.0**.
If they are already installed, skip to step 2.

Install GHCup from https://www.haskell.org/ghcup/, then run in your terminal:

```sh
ghcup install ghc 9.12.4
ghcup set ghc 9.12.4
ghcup install cabal 3.16.1.0
ghcup set cabal 3.16.1.0
```

These are the course's tested tool versions. Installation on a fresh machine
has not yet been verified; ask your mentor if it fails.

## 2. Check them

```sh
./check-setup.sh
```

GHC and Cabal are required. You do **not** need ghciwatch.
The course uses `base` and `transformers`; Cabal handles dependencies.
If Cabal asks for a package index, run `cabal update` and retry.

## 3. Try the walkthrough

Continue to [ORIENTATION.md](ORIENTATION.md), then return to
[README.md](README.md) to start the exercises.

## Commands to keep handy

Run `./run-fallback.sh Set01.A_TypeSignatures` in your terminal to start GHCi.
Despite its name, this is the normal runner for now.

At the **GHCi prompt**:

| Command | What it does |
| --- | --- |
| `:r` | Reload after saving your file. |
| `main` | Run the current module's checks. |
| `:load src/Set01/B_TypedHoles.hs` | Switch to the next exercise file. |
| `:quit` | Leave GHCi. |

After a type error, fix the first error, save, then try `:r` again.
If GHCi loses the selected module, select it again with `:load`.

If an exercise hangs, try Ctrl-C. If that does not return to the prompt,
close the terminal session, fix the looping code, and restart the runner.
This interactive recovery has not yet been verified.

The optional `run.sh` watcher is experimental and unverified.
Use the runner above; do not rely on checks running automatically on save.
