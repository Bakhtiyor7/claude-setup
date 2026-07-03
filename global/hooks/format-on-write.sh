#!/bin/bash
# PostToolUse hook, matcher: Write|Edit|MultiEdit
# Deliberately conservative: only formats if the project already has a local
# prettier binary installed. Never runs `npx prettier` (which can silently
# download a package mid-session) and never touches files outside the repo.
# This is meant to be invisible latency, not a second linting pass.

INPUT=$(cat)
FILE_PATH=$(printf '%s' "$INPUT" | python3 -c "
import json, sys
try:
    print(json.load(sys.stdin).get('tool_input', {}).get('file_path', ''))
except Exception:
    print('')
" 2>/dev/null)

[ -z "$FILE_PATH" ] && exit 0
[ ! -f "$FILE_PATH" ] && exit 0

case "$FILE_PATH" in
  *.js|*.jsx|*.ts|*.tsx|*.mjs|*.cjs|*.json|*.css|*.scss|*.md|*.mdx)
    ;;
  *)
    exit 0
    ;;
esac

DIR=$(dirname "$FILE_PATH")
ROOT=$(cd "$DIR" 2>/dev/null && git rev-parse --show-toplevel 2>/dev/null)
[ -z "$ROOT" ] && ROOT="$DIR"

if [ -x "$ROOT/node_modules/.bin/prettier" ]; then
  "$ROOT/node_modules/.bin/prettier" --write "$FILE_PATH" >/dev/null 2>&1
fi

exit 0
