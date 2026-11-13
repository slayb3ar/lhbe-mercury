# Try the tools once

About 15–20 minutes. You do not need to solve an exercise yet.

## Open GHCi

In your terminal, from this folder:

```sh
./run-fallback.sh Set00.A_Values
```

You should get a `ghci>` prompt. The commands below go **there**, not in
your terminal shell.

## Ask about types

```text
:t length
:info Maybe
length "abc"
```

`:t` asks for a type. `:info` asks for a definition. The last line runs
an expression.

Now try `length True`. Read the expected and actual types in the error.
Then try `length "abc"` again. An error does not mean you must restart.

## Find a function

Open https://hoogle.haskell.org and search for `[a] -> Int`.
Find `length` and compare its type with GHCi's answer.

## Ask for a missing piece

Try:

```text
:set -fdefer-typed-holes
let probe xs = map _ xs
```

The `_` is a typed hole. Read the missing piece's type and any suggested
fits. You do not need to finish this temporary definition.

## Run checks

```text
:load src/Set00/A_Values.hs
main
:r
main
:quit
```

`:load` selects the file and clears your temporary definition. `main`
runs checks; `:r` reloads saved changes. Untouched exercises should report
that they are unfinished.

**Next: [start your first exercise](README.md#your-first-exercise).**
