# Shared helpers for the chapter scripts. Source it: . "$(dirname "$0")/../../scripts/lib.sh" (path depends on depth).
#
# Environment:
#   SUPERAGENT_API   management API base (default http://127.0.0.1:3082/orchestrator/api, the book's default port)
#   SUPERAGENT_CHECKOUT  prototype checkout, for scripts that run scripts/dsh-superagent (default: current directory)
# shellcheck shell=bash

SUPERAGENT_API=${SUPERAGENT_API:-http://127.0.0.1:3082/orchestrator/api}
SUPERAGENT_CHECKOUT=${SUPERAGENT_CHECKOUT:-$PWD}

die() { echo "error: $*" >&2; exit 1; }

# need <command>... : stop with a clear message when a required program is missing.
need() {
  local cmd
  for cmd in "$@"; do
    command -v "$cmd" > /dev/null 2>&1 || die "$cmd is not installed (see the book's section 5.1.2 and appendix A.1.2)"
  done
}

# api_get <path> : GET a management API route with the header every request needs (book 9.7, appendix A.5.1).
api_get() {
  curl -fsS -H 'x-orchestrator-request: 1' "$SUPERAGENT_API/$1"
}

# api_send <METHOD> <path> <json body> : a writing request. Prints it unless APPLY=1 (set by --apply).
api_send() {
  local method=$1 path=$2 body=${3:-}
  if [ "${APPLY:-0}" != 1 ]; then
    echo "dry run: $method $SUPERAGENT_API/$path"
    if [ -n "$body" ]; then printf '%s\n' "$body" | jq . 2>/dev/null || printf '%s\n' "$body"; fi
    echo "(nothing was sent; run again with --apply to send it)"
    return 0
  fi
  if [ -n "$body" ]; then
    curl -fsS -X "$method" -H 'x-orchestrator-request: 1' -H 'content-type: application/json' "$SUPERAGENT_API/$path" -d "$body"
  else
    curl -fsS -X "$method" -H 'x-orchestrator-request: 1' "$SUPERAGENT_API/$path"
  fi
  echo
}

# parse_apply "$@" : sets APPLY=1 when --apply is among the arguments; leaves the rest in ARGS.
parse_apply() {
  APPLY=0
  ARGS=()
  local arg
  for arg in "$@"; do
    if [ "$arg" = --apply ]; then APPLY=1; else ARGS+=("$arg"); fi
  done
  export APPLY
}

# service_script : path of the prototype's service script, checked.
service_script() {
  local s="$SUPERAGENT_CHECKOUT/scripts/dsh-superagent"
  [ -x "$s" ] || die "no scripts/dsh-superagent in $SUPERAGENT_CHECKOUT; run this from the prototype checkout or set SUPERAGENT_CHECKOUT"
  echo "$s"
}
