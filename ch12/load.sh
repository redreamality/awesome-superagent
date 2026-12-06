#!/usr/bin/env bash
# 12.4.4: executor load from GET state: running Executor Sessions, queued Tickets and the maxWorkers limit. Read only.
# The book's two lines are:
#   api=http://127.0.0.1:3082/orchestrator/api
#   curl -s -H 'x-orchestrator-request: 1' $api/state | jq '.load'
set -euo pipefail
. "$(dirname "$0")/../scripts/lib.sh"
need curl jq
api_get state | jq '.load'
