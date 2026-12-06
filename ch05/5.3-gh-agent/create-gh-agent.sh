#!/usr/bin/env bash
# 5.3 step (1): create the gh-agent wrapper, log in as the Agent account, and print its login.
# Interactive: `gh-agent auth login` asks you to sign in. Sign in as the Agent account, not as yourself.
set -e
# >>> book 5.3#1 (P1152)
mkdir -p ~/.local/bin
cat > ~/.local/bin/gh-agent <<'EOF'
#!/bin/sh
GH_CONFIG_DIR="$HOME/.config/gh-agent" exec gh "$@"
EOF
chmod +x ~/.local/bin/gh-agent
gh-agent auth login
gh-agent api user --jq .login
# <<< book
