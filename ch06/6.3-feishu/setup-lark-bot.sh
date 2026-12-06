#!/usr/bin/env bash
# 6.3.2: give the bot its own lark-cli configuration, restrict it to the bot identity, and create the lark-bot wrapper.
# Usage: setup-lark-bot.sh <App ID>      (the App Secret is read from standard input: paste it when asked)
# The book's commands are in README.md; this runs them with the App ID you pass in place of <cli_…>.
set -euo pipefail
app_id=${1:?usage: setup-lark-bot.sh <App ID, cli_...>}
command -v lark-cli > /dev/null || { echo "lark-cli is not installed (appendix A.1.2)" >&2; exit 1; }
mkdir -p ~/.local/bin
echo "Paste the App Secret, then press Enter and Ctrl-D:"
LARKSUITE_CLI_CONFIG_DIR="$HOME/.lark-cli-dsh-superagent" lark-cli config init --app-id "$app_id" --app-secret-stdin
LARKSUITE_CLI_CONFIG_DIR="$HOME/.lark-cli-dsh-superagent" lark-cli config strict-mode bot --global
cat > ~/.local/bin/lark-bot <<'EOF'
#!/bin/sh
export LARKSUITE_CLI_CONFIG_DIR="$HOME/.lark-cli-dsh-superagent"
exec lark-cli "$@"
EOF
chmod +x ~/.local/bin/lark-bot
echo "lark-bot: $HOME/.local/bin/lark-bot (put this absolute path into the Feishu card, 6.3.3)"
