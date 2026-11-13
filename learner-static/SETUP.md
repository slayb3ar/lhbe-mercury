# Setup

Maintainer verification: GHC 9.12.4, cabal-install 3.16.1.0.
Other compiler versions are not yet supported by the starter expectations.
Dependencies are base and transformers (not just base); see lhbe.cabal.
The ten-business-day target is a pilot hypothesis, not a guarantee.

## Install

Install GHCup using https://www.haskell.org/ghcup/, then:
```sh
ghcup install ghc 9.12.4
ghcup set ghc 9.12.4
ghcup install cabal 3.16.1.0
ghcup set cabal 3.16.1.0
./check-setup.sh
```
These GHCup installation commands have not been tested on a clean machine.
Allow Cabal to initialize its index if requested; do not replace your source
tree or regenerate exercises to fix setup.

## Selected-module GHCi workflow (fallback)

From this learner directory:
```sh
./run-fallback.sh Set00.A_Values
```
The argument defaults to Set00.A_Values. At the GHCi prompt:
```text
main
:r
main
:load src/Set00/B_Functions.hs
main
:t triple
:quit
```
Save in your editor before :r. :load switches the selected module; typing
main after loading runs that module's checks. Not every manual learning task
is checked by main. Keep editor and terminal side by side.
After a failed reload, repair the first error, save, and :r again.
Use :load again if the prompt has lost the intended module context.

If an exercise hangs, press Ctrl-C. If the prompt does not return, terminate
the terminal session, repair the looping definition, and restart this command.
Do not keep waiting indefinitely. The maintainer verifier has a 45-second
per-module bound; interactive GHCi does not.

## Optional watcher — release gate still open

Install using https://mercurytechnologies.github.io/ghciwatch/install.html
and run ./run.sh. The actual installation and save-to-test workflow have
NOT been verified here: ghciwatch was unavailable. Prefer the selected-module
fallback until the maintainer completes the watcher acceptance matrix.

Watcher acceptance must cover initial load, save-triggered checks, type-error
recovery, typed holes, switching files, and interrupt/restart after a hang.
Do not interpret successful GHC-only verification as evidence for this loop.

## Troubleshooting

- Missing command: restart your shell after installation; inspect ghc --version
  and cabal --version.
- A check marked [!] may be intentional starter code. Read its instructions;
  do not dismiss a new [!] after your changes.
- A green test is only one of three progress gates; see ORIENTATION.md.
