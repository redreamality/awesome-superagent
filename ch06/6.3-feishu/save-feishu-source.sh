#!/usr/bin/env bash
# 6.4: save the source:feishu block through the management API, with the revision it currently has.
# Usage: save-feishu-source.sh <block.json> [--apply]     (copy source-feishu.json and fill in real values first)
set -euo pipefail
. "$(dirname "$0")/../../scripts/lib.sh"
need curl jq
parse_apply "$@"
file=${ARGS[0]:?usage: save-feishu-source.sh <block.json> [--apply]}
jq -e . "$file" > /dev/null || die "$file is not valid JSON"
if grep -q '…' "$file"; then die "$file still has the … placeholders of the book's example"; fi

revision=$(api_get settings | jq '.sources[] | select(.id == "feishu") | .revision')
[ -n "$revision" ] || die "no Feishu Source in the settings; is the plugin enabled in the profile (enable-feishu.sh)?"
body=$(jq -c --argjson revision "$revision" '{value: ., revision: $revision}' "$file")
api_send PUT settings/source:feishu "$body"
