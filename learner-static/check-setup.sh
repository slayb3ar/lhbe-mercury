#!/usr/bin/env bash
# Check the two required tools. No watcher is needed.
set -uo pipefail
ok=1
for tool in ghc cabal; do
  if command -v "$tool" >/dev/null 2>&1; then
    printf '%-10s %s\n' "$tool" "$("$tool" --version 2>&1 | head -1)"
  else
    printf '%-10s MISSING (see README.md#1-set-up-once)\n' "$tool"
    ok=0
  fi
done
if [ "$ok" = 1 ]; then
  echo "Required tools found. Compare versions with README.md."
  echo "Next: run ./run.sh Set00.A_Values and follow README.md."
else
  echo "Install the missing tools using README.md, then run this check again."
  exit 1
fi
