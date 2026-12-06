#!/usr/bin/env bash
# Chapter 7: merge a policy fragment into the whole policy block and save it with the revision it was read at.
# Usage: merge-policy.sh <fragment.json> [--apply]
#   rules merge by id (same id replaces, a new id is appended); everything else merges deeply; arrays are replaced whole.
#   Without --apply it prints the merged block and the request. A 409 means the block changed since it was read: run again.
#   Use --file <policy.json> instead of a fragment to save a whole block as it is (e.g. full-policy.json).
set -euo pipefail
. "$(dirname "$0")/../../scripts/lib.sh"
need curl jq
parse_apply "$@"
[ "${#ARGS[@]}" -ge 1 ] || die "usage: merge-policy.sh <fragment.json> [--apply] | --file <policy.json> [--apply]"

current=$(api_get settings | jq '.blocks.policy')
revision=$(jq '.revision' <<<"$current")
if [ "${ARGS[0]}" = --file ]; then
  value=$(jq . "${ARGS[1]:?--file needs a path}")
else
  fragment=$(jq . "${ARGS[0]}")
  value=$(jq -n --argjson base "$(jq '.value' <<<"$current")" --argjson add "$fragment" '
    ($base * ($add | del(.rules)))
    | .rules = (reduce ($add.rules // [])[] as $r ($base.rules // [];
        if any(.[]; .id == $r.id) then map(if .id == $r.id then $r else . end) else . + [$r] end))')
fi
if grep -q '<operator-login>' <<<"$value"; then
  die "the block still has the <operator-login> placeholder; put your GitHub login in the fragment"
fi
api_send PUT settings/policy "$(jq -c -n --argjson value "$value" --argjson revision "$revision" '{value: $value, revision: $revision}')"
