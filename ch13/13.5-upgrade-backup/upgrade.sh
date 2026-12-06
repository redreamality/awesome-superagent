#!/usr/bin/env bash
# 13.5.1: upgrade the prototype checkout: back up, record the commit, pull, install, build, restart, check status.
# Usage: upgrade.sh --state-dir <stateDir> --backup <backup file> [--apply]
# Run in the prototype checkout (or set SUPERAGENT_CHECKOUT) when no executor is in the middle of a round of work.
set -euo pipefail
. "$(dirname "$0")/../../scripts/lib.sh"
here=$(cd "$(dirname "$0")" && pwd)
parse_apply "$@"
set -- "${ARGS[@]}"
state_dir="" backup=""
while [ $# -gt 0 ]; do
  case $1 in
    --state-dir) state_dir=${2:?}; shift 2 ;;
    --backup) backup=${2:?}; shift 2 ;;
    *) die "unknown argument $1" ;;
  esac
done
[ -n "$state_dir" ] && [ -n "$backup" ] || die "usage: upgrade.sh --state-dir <stateDir> --backup <backup file> [--apply]"
need git pnpm sqlite3
s=$(service_script)
cd "$SUPERAGENT_CHECKOUT"
old=$(git rev-parse HEAD)
echo "current commit: $old (keep it: rollback.sh needs it)"
if [ "$APPLY" != 1 ]; then
  echo "would run: $here/backup.sh $state_dir $backup"
  echo "would run: git pull && pnpm install && pnpm build"
  echo "would run: scripts/dsh-superagent restart; scripts/dsh-superagent status"
  echo "(nothing was run; add --apply to upgrade)"
  exit 0
fi
"$here/backup.sh" "$state_dir" "$backup"
echo "$old" > "$backup.commit"
git pull && pnpm install && pnpm build
"$s" restart || true
"$s" status
