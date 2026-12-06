#!/usr/bin/env bash
# 10.4.3: save a team skill through the management API (GET prompts, set skills.<name>, PUT prompts with baseRevision).
# Usage: save-skill.sh <body.md> [--name <skill name>] [--apply]      (default name: identities)
# A 409 means the prompts changed since they were read: run again.
set -euo pipefail
. "$(dirname "$0")/../../scripts/lib.sh"
need curl jq
parse_apply "$@"
body_file=${ARGS[0]:?usage: save-skill.sh <body.md> [--name <skill name>] [--apply]}
name=identities
[ "${ARGS[1]:-}" = --name ] && name=${ARGS[2]:?--name needs a value}
[[ $name =~ ^[a-z][a-z0-9-]*$ ]] || die "a skill name uses lowercase letters, digits and hyphens, and starts with a letter"
[ -s "$body_file" ] || die "$body_file is empty or missing"

prompts=$(api_get prompts)
save=$(jq -c --arg name "$name" --rawfile text "$body_file" \
  '{config: (.current.config | .skills[$name] = $text), baseRevision: .current.revision}' <<<"$prompts")
api_send PUT prompts "$save"
