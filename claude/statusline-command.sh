#!/bin/sh
input=$(cat)
cwd=$(echo "$input" | jq -r '.cwd')

# --- Line 1: [model] <folder> | branch ---

# Model id
model=$(echo "$input" | jq -r '.model.id // empty')
if [ -n "$model" ]; then
  printf '\033[36m[%s]\033[0m' "$model"
else
  printf '\033[36m[unknown]\033[0m'
fi

# Full cwd with home directory replaced by ~
home=$(echo "$HOME")
case "$cwd" in
  "$home"*) folder="~${cwd#$home}" ;;
  *)        folder="$cwd" ;;
esac
printf ' \033[34m%s\033[0m' "$folder"

# Git branch (no parentheses)
branch=$(git -C "$cwd" -c core.fsync=none symbolic-ref --short HEAD 2>/dev/null)
if [ -n "$branch" ]; then
  printf ' \033[37m|\033[0m \033[35m%s\033[0m' "$branch"
fi

# --- Line 2: context visual ---
printf '\n'

# Context window progress bar (10 blocks wide)
used_pct=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
if [ -n "$used_pct" ]; then
  filled=$(echo "$used_pct" | awk '{printf "%d", int($1 / 10 + 0.5)}')
  empty=$((10 - filled))
  bar=""
  i=0
  while [ $i -lt $filled ]; do
    bar="${bar}█"
    i=$((i + 1))
  done
  i=0
  while [ $i -lt $empty ]; do
    bar="${bar}░"
    i=$((i + 1))
  done
  printf '\033[33m[%s] %d%%\033[0m' "$bar" "$used_pct"
else
  printf '\033[33m[░░░░░░░░░░] -%%\033[0m'
fi

# 5-hour and 7-day rolling usage limits (Claude Max plans only — absent if not applicable)
five_pct=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
if [ -n "$five_pct" ]; then
  five_pct_int=$(printf '%.0f' "$five_pct")
  printf '  \033[90m5h: %d%%\033[0m' "$five_pct_int"
fi

seven_pct=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')
if [ -n "$seven_pct" ]; then
  seven_pct_int=$(printf '%.0f' "$seven_pct")
  printf '  \033[90m7d: %d%%\033[0m' "$seven_pct_int"
fi
