#!/usr/bin/env bash
# Run only in a disposable generated copy, never over learner progress.
set -euo pipefail
cd "$(dirname "$0")/.."
exec uv run tools/verify.py "$@"
