#!/usr/bin/env bash
# 12.4.6 steps (3)-(4): make sure no directory of the Ticket is left in the execution root, then retry the Ticket.
# Usage: retry-ticket.sh <ticket id> [--work-root <dir> --name <short name>] [--apply]
#   With --work-root and --name it refuses to retry while <dir>/<short name> exists (move it away first).
set -euo pipefail
. "$(dirname "$0")/../../scripts/lib.sh"
need curl
parse_apply "$@"
id=${ARGS[0]:?usage: retry-ticket.sh <ticket id> [--work-root <dir> --name <short name>] [--apply]}
root="" name=""
set -- "${ARGS[@]:1}"
while [ $# -gt 0 ]; do
  case $1 in
    --work-root) root=${2:?}; shift 2 ;;
    --name) name=${2:?}; shift 2 ;;
    *) die "unknown argument $1" ;;
  esac
done
if [ -n "$root" ] && [ -n "$name" ]; then
  if [ -e "$root/$name" ]; then
    die "$root/$name exists; move it away before retrying (step 3)"
  fi
  echo "no $root/$name left over"
fi
api_send POST "tickets/$id/retry"
