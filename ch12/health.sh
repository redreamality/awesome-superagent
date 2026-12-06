#!/usr/bin/env bash
# 12.1.4: the health entry of every part, as GET state reports it (what status reads). Read only.
# Prints one line per entry: name, state, detail. The book's two lines are:
#   api=http://127.0.0.1:3082/orchestrator/api
#   curl -s -H 'x-orchestrator-request: 1' $api/state | jq '.health'
set -euo pipefail
. "$(dirname "$0")/../scripts/lib.sh"
need curl jq
api_get state | jq -r '.health | to_entries[] | "\(.key)\t\(.value.state)\t\(.value.detail // "")"' | column -t -s $'\t'
