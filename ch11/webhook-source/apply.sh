#!/usr/bin/env bash
# Add the webhook Source of Chapter 11 to a prototype checkout, then optionally run its checks.
#
# Usage: ch11/webhook-source/apply.sh <prototype checkout> [--check]
#   Copies src/sources/webhook.ts and tests/webhook.spec.ts into the checkout and applies prototype.patch:
#   the KV entry (11.5.6), the build entry, the export and the bundle insert (11.6.1), the plugin order the
#   bundle test expects, and the two rows 007 Architecture needs for tests/docs.spec.ts.
#   With --check it then runs `pnpm install` and `pnpm check` (11.6.2).
# Run scripts/fetch-prototype.sh first to get a checkout at the pinned commit.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
checkout=${1:?usage: apply.sh <prototype checkout> [--check]}
[ -f "$checkout/src/sources/kind.ts" ] || { echo "$checkout is not a dsh-superagent checkout" >&2; exit 1; }

if git -C "$checkout" apply --reverse --check "$here/prototype.patch" 2>/dev/null; then
  echo "prototype.patch is already applied"
else
  git -C "$checkout" apply "$here/prototype.patch"
  echo "applied prototype.patch"
fi
cp "$here/src/sources/webhook.ts" "$checkout/src/sources/webhook.ts"
cp "$here/tests/webhook.spec.ts" "$checkout/tests/webhook.spec.ts"
mkdir -p "$checkout/tests/fixtures"
cp "$here/fake-hookq/hookq" "$checkout/tests/fixtures/hookq"
chmod +x "$checkout/tests/fixtures/hookq"
echo "copied src/sources/webhook.ts, tests/webhook.spec.ts and the fake hookq (tests/fixtures/hookq)"

if [ "${2:-}" = "--check" ]; then
  cd "$checkout"
  pnpm install --frozen-lockfile
  pnpm check
fi
