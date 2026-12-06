#!/usr/bin/env bash
# 6.6.3 step (5): list the latest Triggers a Source filtered in the last 24 hours (at most 5). Read only.
# Usage: filtered.sh [source id]      (default: feishu)
# The book's command prints only the newest id:
#   curl -s -H 'x-orchestrator-request: 1' $api/sources | jq -r '.[] | select(.id == "feishu") | .filtered[0].id'
set -euo pipefail
. "$(dirname "$0")/../../scripts/lib.sh"
need curl jq
source_id=${1:-feishu}
api_get sources | jq -r --arg id "$source_id" '
  (.[] | select(.id == $id)) as $s
  | if $s == null then "no Source \($id)" | halt_error(1) else . end
  | "\($s.id): \($s.stats.filtered) filtered in 24 h",
    ($s.filtered[] | "\(.id)\t\(.at)\t\(.reason // "-")\t\(.preview)")'
