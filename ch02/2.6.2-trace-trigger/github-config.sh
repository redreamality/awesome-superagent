#!/usr/bin/env bash
# 2.6.2 step (1): show the GitHub Source's configuration and its four "receive everything" switches. Read only.
set -euo pipefail
. "$(dirname "$0")/../../scripts/lib.sh"
need curl jq

# The book's two lines, with the address taken from SUPERAGENT_API:
#   api=http://127.0.0.1:3082/orchestrator/api
#   curl -s -H 'x-orchestrator-request: 1' $api/settings | jq '.sources[] | select(.id == "github") | .value.config'
config=$(api_get settings | jq '.sources[] | select(.id == "github") | .value.config')
[ -n "$config" ] || die "no GitHub Source in the settings"
echo "$config"
echo "switches: $(jq -c '{observeIssues, observePulls, observeComments, observeCi}' <<<"$config")"
