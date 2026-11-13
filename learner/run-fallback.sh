#!/usr/bin/env bash
# No ghciwatch? Use plain GHCi. After saving a file, type :r then main.
set -euo pipefail
cd "$(dirname "$0")"
exec cabal repl lib:lhbe
