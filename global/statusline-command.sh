#!/bin/bash
# Claude Code status line — two rows:
#
#   Line 1: agnoster-style powerline segments, muted 256-color palette
#     <path>  <branch [✗]>  <context %>
#
#   Line 2: dimmed plain-text telemetry
#     model · +N -N · Nk/NM tokens · $N.NN · 5h N%
#
# Never crashes or hangs: every field is guarded with jq `// default`
# fallbacks plus a shell-side re-check, and git status is cached per session
# (session_id, not $$) for 5s so this can run on every render cheaply.

ESC=$'\033'
RESET="${ESC}[0m"
BG_DEFAULT="${ESC}[49m"      # reset background to terminal default, keep fg

fg() { printf '%s[38;5;%sm' "$ESC" "$1"; }
bg() { printf '%s[48;5;%sm' "$ESC" "$1"; }

# Line 2 palette — dim, no background blocks.
FG_MODEL=$(fg 245)
FG_DIM=$(fg 240)
FG_ADD=$(fg 108)
FG_DEL=$(fg 167)

# Authoritative definition of the powerline right-arrow separator, built
# from its raw UTF-8 bytes (U+E0B0 = \xEE\x82\xB0) via ANSI-C quoting rather
# than a literal glyph in the source, and re-asserted here (overriding any
# earlier assignment above) so it is correct regardless of source encoding.
SEP=$'\xEE\x82\xB0'

input=$(cat)

# jq missing: still print something sane rather than a stack trace.
if ! command -v jq >/dev/null 2>&1; then
  printf '%s\n' "$(basename "$PWD")"
  printf '%sstatus line: jq not found%s\n' "$FG_DIM" "$RESET"
  exit 0
fi

# jget FILTER DEFAULT — jq value with an inline `// default` in the filter
# itself, plus a shell-side re-check in case jq emits "" or "null" anyway.
jget() {
  local filter="$1" fallback="$2" val
  val=$(printf '%s' "$input" | jq -r "$filter" 2>/dev/null)
  if [ -z "$val" ] || [ "$val" = "null" ]; then
    printf '%s' "$fallback"
  else
    printf '%s' "$val"
  fi
}

# toint VALUE — truncate a (possibly float/empty/garbage) string to a safe
# non-negative integer for use in shell arithmetic/comparisons.
toint() {
  local v
  v=$(printf '%s' "$1" | cut -d. -f1)
  case "$v" in
    ''|*[!0-9]*) printf '0' ;;
    *) printf '%s' "$v" ;;
  esac
}

# format_k N — compact "k"/"M" formatting for token counts (integer
# arithmetic only — no bc, no shell floats).
format_k() {
  local n="$1" whole tenths
  if [ "$n" -ge 1000000 ]; then
    whole=$(( n / 1000000 ))
    tenths=$(( (n % 1000000) / 100000 ))
    if [ "$tenths" -eq 0 ]; then
      printf '%sM' "$whole"
    else
      printf '%s.%sM' "$whole" "$tenths"
    fi
  elif [ "$n" -ge 1000 ]; then
    printf '%sk' "$(( n / 1000 ))"
  else
    printf '%s' "$n"
  fi
}

# shorten_path PATH — agnoster-style: "~" for $HOME, and if the (possibly
# tilde-collapsed) path has more than 2 components, show only the last 2.
# Uses `read -a` (not unquoted word-splitting) so path components containing
# glob characters can't trigger accidental pathname expansion.
shorten_path() {
  local p="$1"
  case "$p" in
    "$HOME") p="~" ;;
    "$HOME"/*) p="~${p#"$HOME"}" ;;
  esac
  local raw=() parts=() part
  IFS='/' read -r -a raw <<< "$p"
  for part in "${raw[@]}"; do
    [ -n "$part" ] && parts+=("$part")
  done
  local count=${#parts[@]}
  if [ "$count" -gt 2 ]; then
    printf '%s/%s' "${parts[count-2]}" "${parts[count-1]}"
  else
    printf '%s' "$p"
  fi
}

cwd=$(jget '.workspace.current_dir // .cwd // empty' "$PWD")
[ -z "$cwd" ] && cwd="$PWD"
session_id=$(jget '.session_id // empty' "nosession")

# ---------------------------------------------------------------------------
# Git status, cached per session for 5s (avoids shelling out to git on every
# render). Cache format: "<in_git>|<branch>|<dirty>"
# ---------------------------------------------------------------------------
cache_file="/tmp/statusline-git-cache-${session_id}"
now=$(date +%s 2>/dev/null || echo 0)

in_git=0
branch=""
dirty=0
cache_fresh=0

if [ -f "$cache_file" ]; then
  cache_mtime=$(stat -f %m "$cache_file" 2>/dev/null || stat -c %Y "$cache_file" 2>/dev/null || echo 0)
  if [ -n "$cache_mtime" ] && [ $((now - cache_mtime)) -lt 5 ] 2>/dev/null; then
    cache_fresh=1
  fi
fi

if [ "$cache_fresh" = "1" ]; then
  IFS='|' read -r in_git branch dirty < "$cache_file" 2>/dev/null
  in_git=${in_git:-0}
  dirty=${dirty:-0}
else
  if git -C "$cwd" --no-optional-locks rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    in_git=1
    branch=$(git -C "$cwd" --no-optional-locks symbolic-ref --quiet --short HEAD 2>/dev/null)
    if [ -z "$branch" ]; then
      branch=$(git -C "$cwd" --no-optional-locks rev-parse --short HEAD 2>/dev/null)
    fi
    if [ -n "$(git -C "$cwd" --no-optional-locks status --porcelain 2>/dev/null)" ]; then
      dirty=1
    fi
  fi
  printf '%s|%s|%s' "$in_git" "$branch" "$dirty" > "$cache_file" 2>/dev/null
fi

lines_added=$(toint "$(jget '.cost.total_lines_added // 0' "0")")
lines_removed=$(toint "$(jget '.cost.total_lines_removed // 0' "0")")

# Context data (bar % on line 1, token counts on line 2) only makes sense
# when we actually know the window size. A missing/zero context_window_size
# means no context data at all (older Claude Code versions, or malformed
# input) — omit it everywhere rather than rendering a meaningless 0%.
window_size=$(toint "$(jget '.context_window.context_window_size // 0' "0")")
have_context=0
used_pct=0
if [ "$window_size" -gt 0 ] 2>/dev/null; then
  have_context=1
  used_pct=$(toint "$(jget '.context_window.used_percentage // 0' "0")")
  [ "$used_pct" -gt 100 ] 2>/dev/null && used_pct=100
fi

# ---------------------------------------------------------------------------
# Line 1 — agnoster powerline segments, muted 256-color palette.
# Each segment is "<bg>|<fg>| text " (single-space padding either side).
# The separator between segments takes its fg from the previous segment's
# bg and its bg from the next segment's bg; the trailing separator resets
# its bg to the terminal default so no color bleeds past the line.
# ---------------------------------------------------------------------------
segments=()

path_display=$(shorten_path "$cwd")
segments+=("237|251| ${path_display} ")

if [ "$in_git" = "1" ]; then
  git_fg=108
  git_text="$branch"
  if [ "$dirty" = "1" ]; then
    git_fg=180
    git_text="${git_text} ✗"
  fi
  segments+=("234|${git_fg}| ${git_text} ")
fi

if [ "$have_context" = "1" ]; then
  ctx_fg=108
  if [ "$used_pct" -ge 90 ] 2>/dev/null; then
    ctx_fg=167
  elif [ "$used_pct" -ge 70 ] 2>/dev/null; then
    ctx_fg=180
  fi
  segments+=("236|${ctx_fg}| ${used_pct}% ")
fi

n=${#segments[@]}
line1=""
idx=0
while [ "$idx" -lt "$n" ]; do
  IFS='|' read -r seg_bg seg_fg seg_text <<< "${segments[$idx]}"
  line1="${line1}$(bg "$seg_bg")$(fg "$seg_fg")${seg_text}"

  next_idx=$((idx + 1))
  if [ "$next_idx" -lt "$n" ]; then
    IFS='|' read -r next_bg _ _ <<< "${segments[$next_idx]}"
    line1="${line1}$(fg "$seg_bg")$(bg "$next_bg")${SEP}"
  else
    line1="${line1}$(fg "$seg_bg")${BG_DEFAULT}${SEP}${RESET}"
  fi
  idx=$next_idx
done

# ---------------------------------------------------------------------------
# Line 2 — dimmed plain-text telemetry, no background blocks. Segments are
# appended only when they exist, so dropped segments never leave doubled or
# dangling separators.
# ---------------------------------------------------------------------------
model_name=$(jget '.model.display_name // "Claude"' "Claude")

add_part=""
rem_part=""
[ "$lines_added" -ne 0 ] 2>/dev/null && add_part="${FG_ADD}+${lines_added}${RESET}"
[ "$lines_removed" -ne 0 ] 2>/dev/null && rem_part="${FG_DEL}-${lines_removed}${RESET}"
churn_segment=""
if [ -n "$add_part" ] || [ -n "$rem_part" ]; then
  churn_segment="$add_part"
  [ -n "$add_part" ] && [ -n "$rem_part" ] && churn_segment="${churn_segment} "
  churn_segment="${churn_segment}${rem_part}"
fi

tokens_segment=""
if [ "$have_context" = "1" ]; then
  input_tokens=$(toint "$(jget '.context_window.total_input_tokens // 0' "0")")
  output_tokens=$(toint "$(jget '.context_window.total_output_tokens // 0' "0")")
  total_tokens=$((input_tokens + output_tokens))
  total_fmt=$(format_k "$total_tokens")
  window_fmt=$(format_k "$window_size")
  tokens_segment="${FG_DIM}${total_fmt}/${window_fmt} tokens${RESET}"
fi

cost_raw=$(jget '.cost.total_cost_usd // 0' "0")
case "$cost_raw" in
  ''|*[!0-9.]*) cost_raw="0" ;;
esac
cost_fmt=$(printf '%.2f' "$cost_raw" 2>/dev/null)
[ -z "$cost_fmt" ] && cost_fmt="0.00"
cost_segment="${FG_DIM}\$${cost_fmt}${RESET}"

five_hour_raw=$(jget '.rate_limits.five_hour.used_percentage // empty' "")
rate_segment=""
if [ -n "$five_hour_raw" ]; then
  five_hour=$(toint "$five_hour_raw")
  rate_segment="${FG_DIM}5h ${five_hour}%${RESET}"
fi

sep2=" ${FG_DIM}·${RESET} "

line2="${FG_MODEL}${model_name}${RESET}"
for seg in "$churn_segment" "$tokens_segment" "$cost_segment" "$rate_segment"; do
  [ -n "$seg" ] && line2="${line2}${sep2}${seg}"
done

printf '%s\n%s\n' "$line1" "$line2"
