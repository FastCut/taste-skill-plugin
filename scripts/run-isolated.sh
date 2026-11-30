#!/usr/bin/env bash
# Runs one sync command so that a broken upstream cannot affect the others.
# On success its changes are staged. On failure everything it touched is put
# back to the last staged state, so a half-copied plugin is never committed
# and the syncs that already succeeded are kept; the command's exit code is
# passed on so the workflow step is marked as failed.
# Usage: scripts/run-isolated.sh <command> [args...]
set -uo pipefail

"$@"
status=$?

if [ "$status" -eq 0 ]; then
  git add -A
  exit 0
fi

echo "::error::Sync failed (exit $status), its changes were rolled back: $*"
git checkout -q -- .
git clean -fdq
exit "$status"
