#!/usr/bin/env bash
# 4.5.5: build the prototype and run its checks, without deploying anything.
# Run from the prototype checkout, or set SUPERAGENT_CHECKOUT.
set -euo pipefail
. "$(dirname "$0")/../../scripts/lib.sh"
need node pnpm git python3
node -v; pnpm -v; git --version; python3 --version
cd "$SUPERAGENT_CHECKOUT"
[ -f package.json ] && grep -q '"name": "dsh-superagent"' package.json || die "$PWD is not the prototype checkout"

# >>> book 4.5.5#1 (P1042)
pnpm install
pnpm check
# <<< book

for f in index.js github-watch.js feishu-watch.js client.js; do
  [ -f "lib/$f" ] || die "lib/$f is missing after the build"
done
echo "pnpm check passed; lib/ has index.js, github-watch.js, feishu-watch.js and client.js"
