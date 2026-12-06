#!/usr/bin/env bash
# 12.1.5: run status, explain its exit code by table 12-1, and point at what to read next. Read only.
# Usage: explain-status.sh            (in the prototype checkout, or with SUPERAGENT_CHECKOUT)
#        explain-status.sh --code N   (explain an exit code without running status)
set -uo pipefail
. "$(dirname "$0")/../../scripts/lib.sh"

explain() {
  case $1 in
    0) echo "0: the service is running normally. Restart: not needed. Next: if something is still wrong, open the panel's overview." ;;
    1) echo "1: not running, several instances, not answering, or the runtime itself reports an error. Restart: may help."
       echo "   Next: run restart; if it exits 1 again, read the command output and the newest start log." ;;
    2) echo "2: running, but a part other than the runtime reports an error (a Source, or an allowed-list sync sync:<source id>)."
       echo "   Restart: no use. Next: fix each part named under errors; its entry clears itself once the part recovers." ;;
    3) echo "3: running and waiting for setup. Restart: no use. Next: supply what setup names, through the overview's links." ;;
    *) echo "$1: not an exit code of scripts/dsh-superagent status (0-3)"; return 1 ;;
  esac
}

if [ "${1:-}" = --code ]; then
  explain "${2:?--code needs a number}"
  exit
fi

status=$(service_script)
output=$("$status" status)
code=$?
echo "$output"
echo "exit=$code"
explain "$code"
if command -v jq > /dev/null && jq -e . > /dev/null 2>&1 <<<"$output"; then
  case $code in
    2) echo "errors:"; jq -r '.errors // {} | to_entries[] | select(.key != "runtime") | "  \(.key): \(.value)"' <<<"$output" ;;
    3) echo "setup:"; jq -r '.setup | "  \(.detail // .)"' <<<"$output" ;;
  esac
  if jq -e '.manually_stopped == true' > /dev/null 2>&1 <<<"$output"; then
    echo "manually_stopped: true (stopped on purpose; the hourly check leaves it stopped, see 13.4.3)"
  fi
fi
log=$(ls -t "$SUPERAGENT_CHECKOUT"/.artifacts/dsh-superagent-*.log 2>/dev/null | head -1)
[ -n "$log" ] && echo "newest start log: $log  (read it from the end upwards)"
exit "$code"
