#!/usr/bin/env bash
# 13.4.3 box, step (2): stop the service on purpose, check that a --respect-stop restart leaves it stopped,
# then start it again and check status. This STOPS AND STARTS THE SERVICE, so it only prints the commands
# unless you pass --apply. Run in the prototype checkout, or set SUPERAGENT_CHECKOUT.
set -uo pipefail
. "$(dirname "$0")/../../scripts/lib.sh"
parse_apply "$@"
s=$(service_script)
if [ "$APPLY" != 1 ]; then
  cat <<EOF
would run, in $SUPERAGENT_CHECKOUT:
  scripts/dsh-superagent stop
  scripts/dsh-superagent --profile superagent --respect-stop restart; echo \$?
  scripts/dsh-superagent start
  scripts/dsh-superagent status; echo \$?
(nothing was run; add --apply to stop and restart the service)
EOF
  exit 0
fi
fail=0
"$s" stop
out=$("$s" --profile superagent --respect-stop restart 2>&1); code=$?
echo "$out"; echo "$code"
if grep -q 'Intentional stop is active; automatic recovery skipped.' <<<"$out" && [ "$code" = 0 ]; then
  echo "ok: --respect-stop left the stopped service alone"
else
  echo "unexpected: the book expects 'Intentional stop is active; automatic recovery skipped.' and 0" >&2; fail=1
fi
"$s" start
"$s" status > /dev/null; code=$?
echo "status: $code"
[ "$code" = 0 ] || { echo "status is not 0 after start (ch12/12.1.5-read-status/explain-status.sh)" >&2; fail=1; }
exit "$fail"
