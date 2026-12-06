#!/usr/bin/env bash
# 5.2: the Probe commands of the prototype's SETUP.md. Read only; run once in the prototype checkout.
# A "command not found" line is a finding, not an error: it names a prerequisite you still need (table 5-1).
# On Linux distributions without python3 on PATH, or on macOS without Xcode tools, that line says so.
cd "${SUPERAGENT_CHECKOUT:-.}" || exit 1
# >>> book 5.2#1 (P1138)
node -v; pnpm -v; git --version; tmux -V; python3 --version; gh --version | head -1; dsh --version
gh api user --jq .login
command -v lark-cli
grep -l -E 'id: dsh-superagent\b' "${DSH_HOME:-$HOME/.dsh}"/profiles/*/cordis.patch.yml 2>/dev/null
# <<< book
