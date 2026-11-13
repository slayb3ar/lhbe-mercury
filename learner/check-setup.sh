#!/usr/bin/env bash
# Run this once. Prints what is installed and what is missing.
ok=1
for tool in ghc cabal ghciwatch; do
  if command -v "$tool" >/dev/null 2>&1; then
    printf '%-10s %s\n' "$tool" "$("$tool" --version 2>&1 | head -1)"
  else
    printf '%-10s MISSING (see SETUP.md)\n' "$tool"
    [ "$tool" = ghciwatch ] || ok=0
  fi
done
[ "$ok" = 1 ] && echo "Required tools found. Next: ./run.sh" || echo "Install the missing required tools first."
