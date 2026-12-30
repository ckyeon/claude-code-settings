#!/usr/bin/env bash
# Copies the global instructions into ~/.claude of a cloud session's VM.
# cloud/environment-setup.sh clones this repo there and runs this script.
# On your own machine use ./install.sh, which symlinks instead (ADR 0196).
#
# Usage: cloud/install.sh
# Exit: 0 when every file is in place, 1 otherwise.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="$HOME/.claude"
# knowledge-bases.md stays out: a cloud session has no knowledge base (ADR 0189).
FILES="CLAUDE.md rules/adr.md rules/korean-writing.md rules/status-file.md"

for f in $FILES; do
  if [ -L "$DEST/$f" ] || [ -L "$(dirname "$DEST/$f")" ]; then
    echo "ERROR: $DEST/$f is linked by ./install.sh. This script is for cloud sessions only." >&2
    exit 1
  fi
done

mkdir -p "$DEST/rules"
for f in $FILES; do
  cp "$ROOT/user/shared/$f" "$DEST/$f"
done
