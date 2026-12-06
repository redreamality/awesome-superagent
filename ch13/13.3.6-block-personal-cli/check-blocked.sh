#!/usr/bin/env bash
# 13.3.6 steps (2)-(3): check that a blocked command has its shim and fails the way the book shows. Read only.
# Usage: check-blocked.sh <stateDir> <personal-cli>
set -uo pipefail
state_dir=${1:?usage: check-blocked.sh <stateDir> <personal-cli>}
cli=${2:?usage: check-blocked.sh <stateDir> <personal-cli>}
shims="$state_dir/worker-bin"
[ -d "$shims" ] || { echo "no $shims; is $state_dir the stateDir of the running service?" >&2; exit 2; }
ls "$shims"
[ -e "$shims/$cli" ] || { echo "no shim for $cli in $shims: add it under Settings > Execution > Blocked commands and save" >&2; exit 1; }
output=$(PATH="$shims:$PATH" "$cli" --version 2>&1)
code=$?
echo "$output"
echo "$code"
if [ "$code" = 1 ] && grep -q "is blocked in this installation" <<<"$output"; then
  echo "ok: $cli is blocked for Executor Sessions"
else
  echo "unexpected: the book expects '$cli is blocked in this installation; use gh, which acts as <agent-login>.' and 1" >&2
  exit 1
fi
