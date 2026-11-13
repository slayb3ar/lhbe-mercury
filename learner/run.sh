#!/usr/bin/env bash
# Select one exercise without loading every exposed library module.
set -euo pipefail
cd "$(dirname "$0")"
module=${1:-Set00.A_Values}
[[ "$module" =~ ^Set[0-9][0-9]\.[A-Za-z0-9_]+$ ]] || { echo "Expected SetNN.Module_Name" >&2; exit 2; }
file="src/${module//.//}.hs"
[[ -f "$file" ]] || { echo "No such exercise: $module" >&2; exit 2; }
# Passing the file as another Cabal/GHC target duplicates an exposed module.
# Disable Cabal's initial :load, then select it through a startup script.
startup_dir="$HOME/scratch/lhbe/ghci"
mkdir -p "$startup_dir"
startup=$(mktemp "$startup_dir/select.XXXXXX")
trap 'rm -f "$startup"' EXIT
printf ':load %s\n' "$file" > "$startup"
cabal repl lib:lhbe --repl-no-load --repl-options="-ignore-dot-ghci" --repl-options="-ghci-script=$startup"
