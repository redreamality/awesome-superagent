#!/usr/bin/env bash
# 6.2.6: turn the GitHub Source's observeIssues switch on (or off with --off) through the management API.
# Usage: set-observe-issues.sh [--off] [--apply]
# PUT settings/source:github saves the whole block and missing keys take their defaults, so this reads the block,
# changes the one switch and writes it back with the revision it read; a 409 means someone saved in between: run again.
set -euo pipefail
. "$(dirname "$0")/../../scripts/lib.sh"
need curl jq
parse_apply "$@"
value=true
[ "${ARGS[0]:-}" = --off ] && value=false

src=$(api_get settings | jq '.sources[] | select(.id == "github")')
[ -n "$src" ] || die "no GitHub Source in the settings"
echo "observeIssues now: $(jq '.value.config.observeIssues' <<<"$src")"
body=$(jq -c --argjson on "$value" '{value: (.value | .config.observeIssues = $on), revision: .revision}' <<<"$src")
api_send PUT settings/source:github "$body"
