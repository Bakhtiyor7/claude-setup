#!/bin/bash
# Symlinks global/ into ~/.claude on macOS, Linux, or WSL.
# Safe to re-run. Only touches the specific files/dirs below — leaves
# ~/.claude's runtime data (history.jsonl, cache/, projects/, etc.) alone.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE="$REPO_DIR/global"
TARGET="$HOME/.claude"
BACKUP="$HOME/.claude-backup-$(date +%Y%m%d%H%M%S)"
BACKED_UP=0

mkdir -p "$TARGET"
chmod +x "$SOURCE"/hooks/*.sh
chmod +x "$SOURCE"/statusline-command.sh

link() {
  local src="$1" dst="$2"
  if [ -L "$dst" ]; then
    rm "$dst"
  elif [ -e "$dst" ]; then
    mkdir -p "$BACKUP"
    mv "$dst" "$BACKUP/"
    BACKED_UP=1
    echo "Backed up existing $dst"
  fi
  ln -s "$src" "$dst"
  echo "Linked $dst -> $src"
}

link "$SOURCE/CLAUDE.md" "$TARGET/CLAUDE.md"
link "$SOURCE/settings.json" "$TARGET/settings.json"
link "$SOURCE/statusline-command.sh" "$TARGET/statusline-command.sh"
link "$SOURCE/hooks" "$TARGET/hooks"
link "$SOURCE/agents" "$TARGET/agents"
link "$SOURCE/commands" "$TARGET/commands"
link "$SOURCE/skills" "$TARGET/skills"

echo ""
echo "Done. ~/.claude/{CLAUDE.md,settings.json,statusline-command.sh,hooks,agents,commands,skills} now point into:"
echo "  $SOURCE"
if [ "$BACKED_UP" = "1" ]; then
  echo "Anything that existed there before is backed up at: $BACKUP"
fi
echo ""
echo "Next: run 'claude' in any project and try '/agents' or '/hooks' to confirm it loaded."
