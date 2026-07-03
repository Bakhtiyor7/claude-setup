#!/bin/bash
# Stop hook, runs async so it never blocks the session ending.

if command -v osascript >/dev/null 2>&1; then
  osascript -e 'display notification "Claude finished responding" with title "Claude Code"' 2>/dev/null
elif command -v notify-send >/dev/null 2>&1; then
  notify-send "Claude Code" "Claude finished responding" 2>/dev/null
elif command -v powershell.exe >/dev/null 2>&1; then
  # WSL: bounce it out to Windows
  powershell.exe -NoProfile -Command "[console]::beep(800,200)" >/dev/null 2>&1
else
  printf '\a'
fi

exit 0
