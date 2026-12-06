#!/usr/bin/env bash
# Exercise 9-3: one status line from GET state: load.running / load.maxWorkers, load.queued and paused.
# Exit 0 when nothing needs you; 1, with the reason after "->", when the panel deserves a look.
set -uo pipefail
. "$(dirname "$0")/../../scripts/lib.sh"
need curl jq
if ! state=$(api_get state 2>/dev/null); then
  echo "superagent: no answer from $SUPERAGENT_API -> open the panel: the service is down or not answering"
  exit 1
fi
jq -r '
  .load as $l
  | ([ if .paused then "paused" else empty end,
       if $l.queued > 0 and $l.running >= $l.maxWorkers then "\($l.queued) queued, all slots busy" else empty end,
       if $l.queued > 0 and $l.running < $l.maxWorkers then "\($l.queued) queued with free slots" else empty end,
       ((.health // {}) | to_entries | map(select(.value.state == "error") | .key) | if length > 0 then "error: \(join(", "))" else empty end)
     ]) as $why
  | "superagent: \($l.running)/\($l.maxWorkers) running, \($l.queued) queued\(if .paused then ", PAUSED" else "" end)"
    + (if ($why | length) > 0 then "  -> open the panel: \($why | join("; "))" else "" end)
' <<<"$state"
jq -e '
  .load as $l
  | (.paused or $l.queued > 0 or ((.health // {}) | to_entries | any(.value.state == "error"))) | not
' > /dev/null <<<"$state"
