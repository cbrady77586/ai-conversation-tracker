#!/bin/sh
# SessionStart hook. Saves when, how and where a session started to a scratch file named after
# the session id. It does not write to the log. session-log-prompt.sh does that on your first prompt,
# so a session you open and never type in leaves nothing behind.
STATE="${SESSION_LOG_STATE:-$HOME/.claude/state/session-log}"
mkdir -p "$STATE" 2>/dev/null || exit 0
find "$STATE" -type f -mtime +2 -delete 2>/dev/null   # sessions that never got a prompt
IN=$(cat)
SID=$(printf '%s' "$IN" | jq -r '.session_id // empty' 2>/dev/null)
[ -n "$SID" ] || exit 0
case "$SID" in *[!a-zA-Z0-9-]*) exit 0;; esac   # the id becomes a filename; refuse anything else
SRC=$(printf '%s' "$IN" | jq -r '.source // "?"')
CWD=$(printf '%s' "$IN" | jq -r '.cwd // "?"')
# Write through a temp file, so a hook killed mid-write cannot leave an empty scratch file.
T="$STATE/.tmp.$$"
printf '%s\n%s\n%s\n%s\n' "$(date '+%Y-%m-%d')" "$(date '+%H:%M')" "$SRC" "$CWD" > "$T" \
  && mv -f "$T" "$STATE/$SID" || rm -f "$T"
exit 0
