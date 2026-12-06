#!/usr/bin/env bash
# 10.6.3: list the prompt parts you override whose built-in default changed in an upgrade. Read only.
# Exit 0 when there are none, 1 when some still need a decision in Settings > Prompts > Edit.
set -euo pipefail
. "$(dirname "$0")/../../scripts/lib.sh"
need curl jq
changed=$(api_get prompts | jq -r '.defaultChanged // [] | .[] | if type == "string" then . else (.key // .part // tostring) end')
if [ -z "$changed" ]; then
  echo "没有默认内容已更新的部件 (no part with a changed default)"
  exit 0
fi
echo "默认内容已更新的部件 (decide each in Settings > Prompts > Edit):"
sed 's/^/  /' <<<"$changed"
exit 1
