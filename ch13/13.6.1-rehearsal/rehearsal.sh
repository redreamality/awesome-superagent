#!/usr/bin/env bash
# 13.6.1: set up a rehearsal that shares nothing with production: its own DSH_HOME, profile, checkout and state,
# with a copy of a production backup whose master-id is removed.
# Usage: rehearsal.sh --home <rehearsal DSH_HOME> --profile <name> --checkout <rehearsal checkout>
#                     --state-dir <rehearsal stateDir> --backup <production backup file>
set -euo pipefail
. "$(dirname "$0")/../../scripts/lib.sh"
root=$(cd "$(dirname "$0")/../.." && pwd)
home="" profile="" checkout="" state_dir="" backup=""
while [ $# -gt 0 ]; do
  case $1 in
    --home) home=${2:?}; shift 2 ;;
    --profile) profile=${2:?}; shift 2 ;;
    --checkout) checkout=${2:?}; shift 2 ;;
    --state-dir) state_dir=${2:?}; shift 2 ;;
    --backup) backup=${2:?}; shift 2 ;;
    *) die "unknown argument $1" ;;
  esac
done
for v in home profile checkout state_dir backup; do [ -n "${!v}" ] || die "--${v//_/-} is required"; done
need dsh git pnpm sqlite3
[ "$profile" != superagent ] || die "use a profile name other than superagent"
prod_home=${DSH_HOME:-$HOME/.dsh}
mkdir -p "$home"
home=$(cd "$home" && pwd)
[ "$home" != "$(cd "$prod_home" 2>/dev/null && pwd)" ] || die "--home must not be the production DSH_HOME ($prod_home)"
prod_state=$(sed -n 's/^[[:space:]]*stateDir:[[:space:]]*//p' "$prod_home/profiles/superagent/cordis.patch.yml" 2>/dev/null | head -1)
mkdir -p "$state_dir"
state_dir=$(cd "$state_dir" && pwd)
[ "$state_dir" != "$prod_state" ] || die "--state-dir is the production stateDir ($prod_state)"
[ -f "$backup" ] || die "no backup file $backup"

[ -d "$checkout/.git" ] || "$root/scripts/fetch-prototype.sh" "$checkout"
(cd "$checkout" && pnpm install && pnpm build)
DSH_HOME=$home dsh "$profile" --from-default-profile web --dump-config > /dev/null
DSH_HOME=$home dsh plugin --profile "$profile" add "link:$checkout"
ls "$home/profiles/$profile"

cp "$backup" "$state_dir/orchestrator.sqlite"
sqlite3 "$state_dir/orchestrator.sqlite" "DELETE FROM kv WHERE key = 'master-id'"
left=$(sqlite3 "$state_dir/orchestrator.sqlite" "SELECT count(*) FROM kv WHERE key = 'master-id'")
[ "$left" = 0 ] || die "master-id is still in the rehearsal database"
echo "rehearsal ready: DSH_HOME=$home, profile $profile, stateDir $state_dir (master-id removed)"
echo "next: write $home/profiles/$profile/cordis.patch.yml with this stateDir and another port, then start it"
