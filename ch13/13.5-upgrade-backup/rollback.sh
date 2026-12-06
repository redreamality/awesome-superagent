#!/usr/bin/env bash
# 13.5.2: roll back to the commit before an upgrade and restore the database from the backup made before it.
# Usage: rollback.sh --state-dir <stateDir> --backup <backup file> [--commit <old commit>] [--apply]
#   The commit defaults to <backup file>.commit, which upgrade.sh writes. This stops the service and replaces
#   orchestrator.sqlite (the current one is kept as orchestrator.sqlite.before-rollback), so it only prints the
#   steps unless you pass --apply. The prototype's documentation has no rollback steps: this follows the book's skeleton.
set -euo pipefail
. "$(dirname "$0")/../../scripts/lib.sh"
parse_apply "$@"
set -- "${ARGS[@]}"
state_dir="" backup="" commit=""
while [ $# -gt 0 ]; do
  case $1 in
    --state-dir) state_dir=${2:?}; shift 2 ;;
    --backup) backup=${2:?}; shift 2 ;;
    --commit) commit=${2:?}; shift 2 ;;
    *) die "unknown argument $1" ;;
  esac
done
[ -n "$state_dir" ] && [ -n "$backup" ] || die "usage: rollback.sh --state-dir <stateDir> --backup <backup file> [--commit <old commit>] [--apply]"
[ -n "$commit" ] || commit=$(cat "$backup.commit" 2>/dev/null) || die "no --commit and no $backup.commit"
[ -f "$backup" ] || die "no backup file $backup"
need git pnpm
s=$(service_script)
db="$state_dir/orchestrator.sqlite"
if [ "$APPLY" != 1 ]; then
  cat <<EOF
would run, in $SUPERAGENT_CHECKOUT:
  scripts/dsh-superagent stop
  git checkout $commit && pnpm install && pnpm build
  cp $db $db.before-rollback
  cp $backup $db
  rm -f $db-wal $db-shm
  scripts/dsh-superagent start
  scripts/dsh-superagent status
(nothing was run; add --apply to roll back)
EOF
  exit 0
fi
cd "$SUPERAGENT_CHECKOUT"
"$s" stop
git checkout "$commit" && pnpm install && pnpm build
cp "$db" "$db.before-rollback"
cp "$backup" "$db"
rm -f "$db-wal" "$db-shm"
"$s" start
"$s" status
