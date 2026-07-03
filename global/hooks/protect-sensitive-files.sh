#!/bin/bash
# PreToolUse hook, matcher: Read|Edit|Write
# This duplicates the `deny` rules in settings.json on purpose. File-tool deny
# rules have had enforcement bugs in some Claude Code releases, so this hook
# is a deterministic backstop that doesn't rely on the permission layer.

INPUT=$(cat)
TARGET=$(printf '%s' "$INPUT" | python3 -c "
import json, sys
try:
    d = json.load(sys.stdin)
    ti = d.get('tool_input', {})
    print(ti.get('file_path') or ti.get('command') or '')
except Exception:
    print('')
" 2>/dev/null)

[ -z "$TARGET" ] && exit 0

PATTERNS=(
  '\.env($|\.[^.]+$)'
  '/secrets/'
  '\.pem$'
  'id_rsa'
  'credentials\.json$'
  '/\.ssh/'
  '\.pfx$'
  '\.p12$'
)

for p in "${PATTERNS[@]}"; do
  if echo "$TARGET" | grep -qiE "$p" 2>/dev/null; then
    echo "Blocked: '$TARGET' looks like a secret/credential file. Ask the user directly for any value you need instead of reading the file." >&2
    exit 2
  fi
done

exit 0
