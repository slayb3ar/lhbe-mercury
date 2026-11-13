# Setup

You need GHC (the compiler), cabal (the build tool) and, ideally,
ghciwatch (reloads and runs tests when you save).

## 1. GHC and cabal

Install GHCup from https://www.haskell.org/ghcup/ and follow its prompts.
Then:

```
ghcup install ghc recommended
ghcup set ghc recommended
ghcup install cabal recommended
```

(`ghcup tui` does the same with a menu.) This project needs GHC 9.2 or newer,
because it uses the GHC2021 language edition.

## 2. ghciwatch

Follow the install page at https://mercurytechnologies.github.io/ghciwatch/install.html
Note: ghciwatch is in maintenance mode, but it works and is what this
program is built around. If you can't install it, use `./run-fallback.sh`
and type `:r` then `main` after each save.

## 3. Check it

```
./check-setup.sh
./run.sh
```

The first run builds nothing heavy (the project depends only on `base`), but
`cabal` may download its package index once.

## 4. Window layout (this matters)

Put your editor and the `./run.sh` terminal side by side so you can see test
output the moment you save. If you ever have to switch windows to see
results, your feedback loop is too slow.

## Troubleshooting

- `cabal: command not found`: restart your terminal after installing GHCup.
- Nothing prints on save: make sure you saved inside `src/`, and that
  `./run.sh` is still running.
- Module fails to load: read the first error. Fix that one first; the rest
  often disappear.
