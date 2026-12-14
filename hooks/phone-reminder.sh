#!/bin/sh
# UserPromptSubmit hook: tracks /mode for this session and, while phone mode is on,
# adds a one-line reminder to every message so the phone rules hold across a long session.

input=$(cat)
session=$(printf '%s' "$input" | sed -n 's/.*"session_id" *: *"\([^"]*\)".*/\1/p' | head -n 1)
prompt=$(printf '%s' "$input" | sed -n 's/.*"prompt" *: *"\([^"]*\).*/\1/p' | head -n 1)
[ -n "$session" ] || exit 0

dir="${TMPDIR:-/tmp}/claude-mode"
state="$dir/$session"
mkdir -p "$dir"

lower=$(printf '%s' "$prompt" | tr '[:upper:]' '[:lower:]' | sed "s/’/'/g; s/^[[:space:]]*//; s/[[:space:]]*$//; s|^/phone-desk:mode|/mode|")
case "$lower" in
  "/mode phone"*|*"i'm on my phone"*|*"im on my phone"*|*"i am on my phone"*) echo phone > "$state" ;;
  "/mode desk"*|*"back at my desk"*|*"i'm back at my"*) rm -f "$state" ;;
  "/mode") if [ -f "$state" ]; then rm -f "$state"; else echo phone > "$state"; fi ;;
esac

if [ -f "$state" ]; then
  echo "Phone mode is on (mode skill): lead with the answer in a few short sentences; no file paths, code, commands or tables; show screenshots or video instead of pointing to them; put full drafts and decisions in the question card."
fi
exit 0
