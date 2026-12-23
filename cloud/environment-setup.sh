#!/bin/bash
# Paste this whole file into a cloud environment's "Setup script" field.
# Source: cloud/environment-setup.sh in github.com/ckyeon/claude-code-settings
src="$(mktemp -d)"
if ! { GIT_TERMINAL_PROMPT=0 git -c http.lowSpeedLimit=1000 -c http.lowSpeedTime=30 \
         clone -q --depth 1 https://github.com/ckyeon/claude-code-settings.git "$src" &&
       bash "$src/cloud/install.sh"; }; then
  mkdir -p "$HOME/.claude"
  cat > "$HOME/.claude/CLAUDE.md" <<'NOTICE'
The user's global instructions could not be installed in this cloud session.
Tell the user so in your first reply. To retry, they change any character of
the environment's setup script, which rebuilds the environment cache, and start
a new session.
NOTICE
fi
rm -rf "$src"
exit 0
