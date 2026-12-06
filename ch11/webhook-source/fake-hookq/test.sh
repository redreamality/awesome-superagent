#!/usr/bin/env bash
# Smoke test of the fake hookq against the contract of table 11-7. Needs node and jq.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
HOOKQ_HOME=$(mktemp -d)
export HOOKQ_HOME
trap 'rm -rf "$HOOKQ_HOME"' EXIT
hookq() { node "$here/hookq" "$@"; }
check() { if [ "$1" != "$2" ]; then echo "FAIL $3: got $1, want $2" >&2; exit 1; fi; echo "ok   $3"; }

check "$(hookq pull --after 0 --json | jq -c .)" '{"me":"agent","items":[],"next":0}' 'an empty queue'

hookq say --conversation ops --from alice --mention --text 'please fix the typo' > /dev/null
hookq say --conversation ops --from bob --thread m1 --text 'agreed' > /dev/null
page=$(hookq pull --after 0 --json)
check "$(jq -r '.next' <<<"$page")" 2 'pull moves next past the messages'
check "$(jq -c '.items[0] | {id, conversation, sender, mentions_me}' <<<"$page")" \
  '{"id":"m1","conversation":"ops","sender":{"id":"alice","bot":false},"mentions_me":true}' 'a pulled message has the contract fields'
check "$(jq -r '.items[1].thread' <<<"$page")" m1 'a reply names the message that started its thread'
check "$(hookq pull --after 2 --json | jq -c '.items')" '[]' 'pull after the cursor reads nothing new'

check "$(hookq reply --conversation ops --to m1 --key r1 --text 'Done' | jq -r .ok)" true 'reply succeeds'
check "$(hookq reply --conversation ops --to m1 --key r1 --text 'Done' | jq -r .duplicate)" true 'reply posts once per key'
check "$(hookq pull --after 2 --json | jq -c '.items | map({id, sender, thread})')" \
  '[{"id":"m3","sender":{"id":"agent","bot":true},"thread":"m1"}]' 'the reply is the agent'"'"'s own message in the thread'

thread=$(hookq thread --conversation ops --root m1 --json)
check "$(jq -c '[.items[].id]' <<<"$thread")" '["m1","m2","m3"]' 'thread lists the root and its replies, oldest first'
check "$(jq 'has("next")' <<<"$thread")" false 'the last thread page has no next'

hookq gone --conversation ops > /dev/null
if err=$(hookq reply --conversation ops --to m1 --key r2 --text 'again' 2>&1 >/dev/null); then
  echo "FAIL reply to a deleted conversation should fail" >&2; exit 1
fi
check "$(jq -r .error.code <<<"$err")" 410 'reply to a deleted conversation fails with 410 on standard error'
echo "fake hookq: all checks passed"
