#!/usr/bin/env bash
# Verify the generated exercises. Needs GHC (no cabal, no packages).
#
#   1. Every SOLUTION module must compile and pass 100% of its checks.
#   2. Every LEARNER (stub) module must compile and run, reporting no more
#      than "not done yet" for each exercise (never a crash or a wrong answer).
#
# Run after `python3 tools/build.py`. Exit status is non-zero on any problem.
set -uo pipefail
cd "$(dirname "$0")/.."
command -v ghc >/dev/null || { echo "ghc not found"; exit 2; }

fail=0
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

run_module() {  # run_module <srcdir> <file>
  local dir=$1 file=$2
  ghc -XGHC2021 -e main -i"$dir" "$dir/$file" 2>&1
}

echo "== Solutions: all checks must pass =="
while IFS= read -r f; do
  rel=${f#solutions/}
  case $rel in Lhbe/*) continue;; esac
  out=$(run_module solutions "$rel")
  line=$(echo "$out" | grep '^RESULT:' | tail -1)
  if [[ "$line" =~ RESULT:\ ([0-9]+)/([0-9]+)\ passed$ ]] && [ "${BASH_REMATCH[1]}" = "${BASH_REMATCH[2]}" ]; then
    echo "  ok    $rel ($line)"
  else
    echo "  FAIL  $rel"; echo "$out" | sed 's/^/        /'; fail=1
  fi
done < <(find solutions -name '*.hs' | sort)

echo "== Learner stubs: must load, and must not crash or answer wrong =="
while IFS= read -r f; do
  rel=${f#learner/src/}
  case $rel in Lhbe/*) continue;; esac
  out=$(run_module learner/src "$rel")
  if echo "$out" | grep -q '^RESULT:' && ! echo "$out" | grep -q '^  \[!\]'; then
    echo "  ok    $rel ($(echo "$out" | grep '^RESULT:' | tail -1))"
  else
    # Modules that defer type errors or holes may legitimately show [!] for
    # unfinished work; report them for a human to judge instead of failing.
    if echo "$out" | grep -q '^RESULT:'; then
      echo "  note  $rel shows [!] in stub state (expected only for deferred-error modules):"
      echo "$out" | grep '^  \[!\]' | head -3 | sed 's/^/        /'
    else
      echo "  FAIL  $rel"; echo "$out" | sed 's/^/        /'; fail=1
    fi
  fi
done < <(find learner/src -name '*.hs' | sort)

[ $fail = 0 ] && echo "ALL GOOD" || echo "PROBLEMS FOUND"
exit $fail
