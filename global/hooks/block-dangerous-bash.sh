#!/bin/bash
# PreToolUse hook, matcher: Bash
# Exit 2 blocks the command and feeds the stderr message back to Claude.
# Kept deliberately fast (no network, no heavy parsing) so it never adds
# noticeable latency to a Bash call.

INPUT=$(cat)
COMMAND=$(printf '%s' "$INPUT" | python3 -c "
import json, sys
try:
    print(json.load(sys.stdin).get('tool_input', {}).get('command', ''))
except Exception:
    print('')
" 2>/dev/null)

[ -z "$COMMAND" ] && exit 0

PATTERNS=(
  'rm -rf /'
  'rm -rf ~'
  'rm -rf \*'
  ':\(\)\{ :\|:& \};:'
  'DROP TABLE'
  'DROP DATABASE'
  'mkfs\.'
  'dd if=.*of=/dev/'
  '> */dev/sda'
  'chmod -R 777'
  'git push[^&|]*--force'
  'git push[^&|]* -f( |$)'
  'curl[^|&]*\| *sh'
  'curl[^|&]*\| *bash'
  'wget[^|&]*\| *sh'
  'sudo rm'
  ':(){ :|:& };:'
)

for p in "${PATTERNS[@]}"; do
  if echo "$COMMAND" | grep -qiE "$p" 2>/dev/null; then
    echo "Blocked: command matched a destructive pattern ('$p'). If this is genuinely intended, run it yourself in a terminal instead of through Claude Code." >&2
    exit 2
  fi
done

exit 0
