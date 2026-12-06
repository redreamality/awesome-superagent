#!/usr/bin/env bash
# 5.4.1: the five install commands of the prototype's deployment guide, run once on a device without a superagent profile.
# Usage (from the prototype checkout of chapter 1): install.sh [--apply]
#   Without --apply it only prints what it would run. It stops if the profile already exists, because the fourth
#   command would replace the whole profile and delete its cordis.patch.yml.
# The book's block is in README.md; here `git clone <this repository>` is skipped when the current directory is
# already the checkout, and the version comes from upstream.lock.
set -euo pipefail
. "$(dirname "$0")/../../scripts/lib.sh"
parse_apply "$@"
root=$(cd "$(dirname "$0")/../.." && pwd)
dsh_version=$(sed -n 's/^DSH_VERSION=//p' "$root/upstream.lock")
profile_dir="${DSH_HOME:-$HOME/.dsh}/profiles/superagent"

[ -e "$profile_dir" ] && die "$profile_dir exists; the install block is for a device without a superagent profile (see 13.5 to upgrade)"
need npm pnpm git
if [ -f package.json ] && grep -q '"name": "dsh-superagent"' package.json; then
  checkout=$PWD
else
  checkout=$PWD/dsh-superagent
fi

run() {
  if [ "$APPLY" = 1 ]; then echo "+ $*"; "$@"; else echo "would run: $*"; fi
}
run npm install -g "@deepseek-ai/dsh@$dsh_version"
if [ "$checkout" != "$PWD" ]; then
  run "$root/scripts/fetch-prototype.sh" "$checkout"
fi
if [ "$APPLY" = 1 ]; then cd "$checkout"; fi
run pnpm install
run pnpm build
if [ "$APPLY" = 1 ]; then
  echo "+ dsh superagent --from-default-profile web --dump-config > /dev/null"
  dsh superagent --from-default-profile web --dump-config > /dev/null
else
  echo "would run: dsh superagent --from-default-profile web --dump-config > /dev/null"
fi
run dsh plugin --profile superagent add "link:$checkout"
[ "$APPLY" = 1 ] || echo "(nothing was run; add --apply to install)"
