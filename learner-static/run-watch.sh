#!/usr/bin/env bash
# Start the exercise environment: loads every module, reloads on save,
# and runs the `-- $> main` test comment at the bottom of each module.
set -euo pipefail
cd "$(dirname "$0")"
exec ghciwatch --command "cabal repl lib:lhbe" --watch src --enable-eval --clear
