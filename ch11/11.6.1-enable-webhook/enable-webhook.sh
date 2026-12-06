#!/usr/bin/env bash
# 11.6.1 box, steps (1)-(3): enable the webhook Source in the superagent profile, rebuild, restart, and check status.
# Run in the prototype checkout the profile links to, after ch11/webhook-source/apply.sh has added the Source there.
set -euo pipefail
. "$(dirname "$0")/../../scripts/lib.sh"
need pnpm
status=$(service_script)
[ -f "$SUPERAGENT_CHECKOUT/src/sources/webhook.ts" ] || die "no src/sources/webhook.ts in $SUPERAGENT_CHECKOUT; run ch11/webhook-source/apply.sh on it first"
command -v hookq > /dev/null || echo "warning: hookq is not on PATH; the Source will report pollFailures (install-fake-hookq.sh installs a stand-in)" >&2

profile="${DSH_HOME:-$HOME/.dsh}/profiles/superagent/cordis.patch.yml"
[ -f "$profile" ] || die "no $profile"
if grep -q '^- id: dsh-superagent-webhook' "$profile"; then
  echo "the webhook Source is already enabled in $profile"
else
  cp "$profile" "$profile.bak"
  printf '%s\n' '- id: dsh-superagent-webhook' '  disabled: false' >> "$profile"
  echo "added the webhook entry to $profile (backup: $profile.bak)"
fi

(cd "$SUPERAGENT_CHECKOUT" && pnpm build)
"$status" restart || true
echo "waiting two polling intervals (60 s) ..."
sleep 60
set +e
"$status" status
code=$?
echo "exit=$code"
exit "$code"
