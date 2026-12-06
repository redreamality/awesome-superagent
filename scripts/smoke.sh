#!/usr/bin/env bash
# Smoke test of the chapter scripts: the API scripts against scripts/mock-api.mjs, the others on temporary files.
# Needs node, jq, git and curl. Run from anywhere: scripts/smoke.sh
# It checks what each script prints and, for the writing ones, the exact request it sends with --apply
# (and that it sends nothing without --apply). The real service is never touched.
set -uo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
port=${MOCK_PORT:-3099}
export MOCK_LOG="$tmp/writes.jsonl" SUPERAGENT_API="http://127.0.0.1:$port/orchestrator/api"
node "$root/scripts/mock-api.mjs" "$port" > "$tmp/mock.out" 2>&1 &
mock=$!
trap 'kill $mock 2>/dev/null; rm -rf "$tmp"' EXIT
for _ in $(seq 50); do curl -fs -H 'x-orchestrator-request: 1' "$SUPERAGENT_API/state" > /dev/null 2>&1 && break; sleep 0.1; done

failed=0
ok() { echo "ok   $1"; }
no() { echo "FAIL $1"; [ -n "${2:-}" ] && sed 's/^/     /' <<<"$2"; failed=$((failed + 1)); }
# expect <label> <want regex> <command...> : the output matches
expect() { local label=$1 want=$2; shift 2; local out; out=$("$@" 2>&1); if grep -Eq -- "$want" <<<"$out"; then ok "$label"; else no "$label" "$out"; fi; }
writes() { [ -f "$MOCK_LOG" ] && wc -l < "$MOCK_LOG" | tr -d ' ' || echo 0; }
# last_write <jq filter> : evaluate a jq test on the newest recorded write
last_write() { tail -1 "$MOCK_LOG" | jq -e "$1" > /dev/null; }

# --- read-only API scripts ---
expect 'ch02 github-config.sh shows the four switches' '"observeIssues":false' "$root/ch02/2.6.2-trace-trigger/github-config.sh"
expect 'ch06 filtered.sh lists the filtered Feishu Trigger and its reason' 'feishu:om_sample.*chat_not_listened' "$root/ch06/6.6.3-filtered-message/filtered.sh"
expect 'ch10 default-changed.sh names the changed part' 'runtime/policy' "$root/ch10/10.6.3-upgrade-defaults/default-changed.sh"
expect 'ch12 health.sh lists each entry with its state' 'feishu +error' "$root/ch12/health.sh"
expect 'ch12 load.sh prints the load' '"maxWorkers": 3' "$root/ch12/load.sh"
expect 'solution 9-3 status-line.sh flags a full queue and an error' 'running, 2 queued.*open the panel: 2 queued, all slots busy; error: feishu' "$root/solutions/ch09-status-line/status-line.sh"
"$root/solutions/ch09-status-line/status-line.sh" > /dev/null; [ $? = 1 ] && ok 'solution 9-3 exits 1 when the panel needs a look' || no 'solution 9-3 exit code'

# --- writing API scripts: nothing without --apply, the exact request with it ---
before=$(writes)
"$root/ch06/6.2.6-observe-issues/set-observe-issues.sh" > "$tmp/out" 2>&1
[ "$(writes)" = "$before" ] && grep -q 'dry run: PUT .*settings/source:github' "$tmp/out" && ok 'ch06 set-observe-issues.sh sends nothing without --apply' || no 'ch06 dry run' "$(cat "$tmp/out")"
"$root/ch06/6.2.6-observe-issues/set-observe-issues.sh" --apply > "$tmp/out" 2>&1
last_write '.path == "settings/source:github" and .body.revision == 4 and .body.value.config.observeIssues == true and .body.value.config.repository == "acme/widgets"' \
  && ok 'ch06 set-observe-issues.sh --apply changes only observeIssues, with the revision it read' || no 'ch06 apply' "$(cat "$tmp/out")"
"$root/ch06/6.2.6-observe-issues/set-observe-issues.sh" --off --apply > /dev/null 2>&1
last_write '.body.revision == 5 and .body.value.config.observeIssues == false' && ok 'ch06 set-observe-issues.sh --off reads the new revision' || no 'ch06 --off'

sed -e 's/oc_…/oc_sample/' -e 's/"…"/"Ops"/' "$root/ch06/6.3-feishu/source-feishu.json" > "$tmp/feishu.json"
"$root/ch06/6.3-feishu/save-feishu-source.sh" "$tmp/feishu.json" --apply > "$tmp/out" 2>&1
last_write '.path == "settings/source:feishu" and .body.revision == 1 and .body.value.config.chats[0].chatId == "oc_sample"' \
  && ok 'ch06 save-feishu-source.sh wraps the block with its revision' || no 'ch06 feishu' "$(cat "$tmp/out")"
expect 'ch06 save-feishu-source.sh refuses the book example with its … placeholders' 'placeholders' "$root/ch06/6.3-feishu/save-feishu-source.sh" "$root/ch06/6.3-feishu/source-feishu.json" --apply

sed 's/<operator-login>/octocat/' "$root/ch07/policy/fragments/doc-links.json" > "$tmp/doc-links.json"
"$root/ch07/policy/merge-policy.sh" "$tmp/doc-links.json" --apply > "$tmp/out" 2>&1
last_write '.path == "settings/policy" and .body.revision == 2 and ([.body.value.rules[].id] == ["copy","visual","doc-links"]) and .body.value.sources.github.allowed == [{"id":"octocat"}]' \
  && ok 'ch07 merge-policy.sh appends the rule and keeps the rest of the block' || no 'ch07 merge' "$(cat "$tmp/out")"
sed 's/<operator-login>/octocat/' "$root/ch07/policy/fragments/bots.json" > "$tmp/bots.json"
"$root/ch07/policy/merge-policy.sh" "$tmp/bots.json" --apply > "$tmp/out" 2>&1
last_write '.body.revision == 3 and ([.body.value.rules[].id] == ["copy","visual","doc-links"]) and .body.value.sources.github.bots == [{"id":"dependabot[bot]"}]' \
  && ok 'ch07 merge-policy.sh merges sources deeply and keeps earlier rules' || no 'ch07 merge bots' "$(cat "$tmp/out")"
expect 'ch07 merge-policy.sh refuses the <operator-login> placeholder' 'placeholder' "$root/ch07/policy/merge-policy.sh" "$root/ch07/policy/fragments/bots.json" --apply

"$root/ch10/10.4.3-identities-skill/save-skill.sh" "$root/ch10/10.4.3-identities-skill/identities.md" --apply > "$tmp/out" 2>&1
last_write '.path == "prompts" and .body.baseRevision == 7 and (.body.config.skills.identities | startswith("Which GitHub account"))' \
  && ok 'ch10 save-skill.sh saves skills.identities with baseRevision' || no 'ch10 save-skill' "$(cat "$tmp/out")"

before=$(writes)
"$root/ch12/12.4.6-retry-prepare/retry-ticket.sh" t42 > /dev/null 2>&1
[ "$(writes)" = "$before" ] && ok 'ch12 retry-ticket.sh sends nothing without --apply' || no 'ch12 retry dry run'
mkdir -p "$tmp/work/fix-typo"
expect 'ch12 retry-ticket.sh refuses while the Ticket directory is left over' 'move it away' "$root/ch12/12.4.6-retry-prepare/retry-ticket.sh" t42 --work-root "$tmp/work" --name fix-typo --apply
"$root/ch12/12.4.6-retry-prepare/retry-ticket.sh" t42 --work-root "$tmp/work" --name other --apply > /dev/null 2>&1
last_write '.method == "POST" and .path == "tickets/t42/retry"' && ok 'ch12 retry-ticket.sh --apply posts the retry' || no 'ch12 retry'

# --- scripts that work on files ---
git init -q "$tmp/widgets"
out=$("$root/ch08/8.2.5-worktree/prepare-command.sh" "$tmp/widgets")
if grep -q "git -C $tmp/widgets fetch --no-tags" <<<"$out" && grep -q 'worktree add -b "agent/$DSH_SUPERAGENT_NAME"' <<<"$out" && [ "$(wc -l <<<"$out")" = 2 ]; then
  ok 'ch08 prepare-command.sh prints the two lines with the clone filled in'
else no 'ch08 prepare-command.sh' "$out"; fi
out=$("$root/ch13/13.4-hourly-check/hourly-prompt.sh" /srv/dsh-superagent 2>/dev/null)
grep -q 'run `scripts/dsh-superagent --profile superagent status` in /srv/dsh-superagent' <<<"$out" && ! grep -q '<checkout>' <<<"$out" \
  && ok 'ch13 hourly-prompt.sh fills in every <checkout>' || no 'ch13 hourly-prompt.sh' "$out"
expect 'ch12 explain-status.sh --code 3 explains setup' 'waiting for setup' "$root/ch12/12.1.5-read-status/explain-status.sh" --code 3

export DSH_HOME="$tmp/dsh"
mkdir -p "$DSH_HOME/profiles/superagent"
# shellcheck disable=SC2088  # a literal ~ is the point: the script must refuse it
expect 'ch05 write-profile.sh refuses a relative stateDir' 'absolute path' "$root/ch05/5.4-install/write-profile.sh" '~/state'
"$root/ch05/5.4-install/write-profile.sh" "$tmp/state" > "$tmp/out" 2>&1
grep -q "stateDir: $tmp/state" "$DSH_HOME/profiles/superagent/cordis.patch.yml" && ok 'ch05 write-profile.sh writes the absolute stateDir' || no 'ch05 write-profile.sh' "$(cat "$tmp/out")"
"$root/ch06/6.3-feishu/enable-feishu.sh" > "$tmp/out" 2>&1
grep -qx -- '- id: dsh-superagent-feishu' "$DSH_HOME/profiles/superagent/cordis.patch.yml" && grep -qx '  disabled: false' "$DSH_HOME/profiles/superagent/cordis.patch.yml" \
  && ok 'ch06 enable-feishu.sh uncomments the two Feishu lines' || no 'ch06 enable-feishu.sh' "$(cat "$tmp/out"; cat "$DSH_HOME/profiles/superagent/cordis.patch.yml")"
expect 'ch05 install.sh refuses when the profile exists' 'exists' "$root/ch05/5.4-install/install.sh"
unset DSH_HOME

bash "$root/ch11/webhook-source/fake-hookq/test.sh" > "$tmp/out" 2>&1 && ok 'ch11 fake hookq follows the contract of table 11-7' || no 'ch11 fake hookq' "$(cat "$tmp/out")"

echo
if [ "$failed" = 0 ]; then echo "smoke: all checks passed"; else echo "smoke: $failed check(s) failed"; exit 1; fi
