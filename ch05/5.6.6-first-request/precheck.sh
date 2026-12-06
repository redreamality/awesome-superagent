#!/usr/bin/env bash
# 5.6.6 prerequisites: the service reports exit 0, and your GitHub login is on the GitHub allowed list. Read only.
# Usage: precheck.sh <your GitHub login>      (run in the prototype checkout, or set SUPERAGENT_CHECKOUT)
set -uo pipefail
. "$(dirname "$0")/../../scripts/lib.sh"
need curl jq
login=${1:?usage: precheck.sh <your GitHub login>}

status=$(service_script)
"$status" status > /dev/null
code=$?
echo "scripts/dsh-superagent status: exit $code"
[ "$code" = 0 ] || echo "  not 0 yet: finish 5.6.1-5.6.5 first (ch12/12.1.5-read-status/explain-status.sh $code explains it)"

allowed=$(api_get settings | jq -r '.blocks.policy.value.sources.github.allowed[]?.id')
if grep -qix -- "$login" <<<"$allowed"; then
  echo "$login is on the GitHub allowed list"
else
  echo "$login is not on the GitHub allowed list; add it under Settings > Eval > On each Source > GitHub"
  code=1
fi
exit "$code"
