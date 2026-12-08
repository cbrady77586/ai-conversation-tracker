#!/bin/sh
# UserPromptSubmit hook. On the FIRST prompt of a session, adds one entry to the session log, then
# deletes the scratch file session-log.sh left. Later prompts find no scratch file and do nothing.
# Prints nothing: anything this hook prints is added to the agent's context.
#
# The scratch file is deleted ONLY after the entry is written. If the write fails, the next prompt
# retries. Every failure is appended to errors.log in the state folder.

# --- Change these two lines ---
LOG="${SESSION_LOG_PATH:-$HOME/Obsidian/MyVault/Session Log.md}"
RESUME_CMD="claude --resume"      # Codex: "codex resume"

STATE="${SESSION_LOG_STATE:-$HOME/.claude/state/session-log}"
ERR="$STATE/errors.log"
MARKER="session-log: newest entry first"
LIMIT=150

fail() { printf '%s  %s  %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "${SID:-no-id}" "$1" >> "$ERR"; exit 0; }

IN=$(cat)
SID=$(printf '%s' "$IN" | jq -r '.session_id // empty' 2>/dev/null)
[ -n "$SID" ] || exit 0
case "$SID" in *[!a-zA-Z0-9-]*) exit 0;; esac
F="$STATE/$SID"
[ -f "$F" ] || exit 0    # not the first prompt of this session

DATE=$(sed -n 1p "$F"); TIME=$(sed -n 2p "$F")
SRC=$(sed -n 3p "$F");  CWD=$(sed -n 4p "$F")
[ -n "$DATE" ] || { rm -f "$F"; fail "scratch file empty"; }
[ -f "$LOG" ] || fail "log not found at $LOG (scratch kept, will retry next prompt)"
grep -q "$MARKER" "$LOG" || fail "marker comment missing from the log (scratch kept)"

# First message on one line, backticks swapped for quotes, cut to LIMIT characters.
ASK=$(printf '%s' "$IN" | jq -r '.prompt // ""' \
  | tr '\n\r\t' '   ' | tr -s ' ' | sed "s/\`/'/g; s/^ //; s/ *$//")
case "$ASK" in
  "") ;;
  *) [ "$(printf '%s' "$ASK" | wc -m)" -gt "$LIMIT" ] \
       && ASK="$(printf '%s' "$ASK" | cut -c1-$LIMIT)..." ;;
esac

SHORT=$(printf '%s' "$CWD" | sed "s|^$HOME|~|")
TMPE=$(mktemp) || fail "mktemp failed"
{
  printf -- '- **%s** · %s · `%s` · %s\n' "$TIME" "$SRC" "$SHORT" "$(hostname)"
  [ -n "$ASK" ] && printf '  "%s"\n' "$ASK"
  printf '  `%s %s`\n' "$RESUME_CMD" "$SID"
} > "$TMPE"

insert() {
  TMPL=$(mktemp) || return 1
  awk -v marker="$MARKER" -v day="## $DATE" -v ef="$TMPE" '
    function emit_entry(   l) { while ((getline l < ef) > 0) print l; close(ef) }
    state == 1 && /^[[:space:]]*$/ { next }
    state == 1 {
      print ""
      if ($0 != day) { print day; print ""; emit_entry(); print ""; print $0 }
      else           { print $0;  print ""; emit_entry() }
      state = 2; next
    }
    { print }
    state == 0 && index($0, marker) { state = 1 }
    END { if (state == 1) { print ""; print day; print ""; emit_entry() } }
  ' "$LOG" > "$TMPL" || { rm -f "$TMPL"; return 1; }
  # Refuse a result that lost the entry or shrank the file.
  [ -s "$TMPL" ] || { rm -f "$TMPL"; return 1; }
  grep -q "$RESUME_CMD $SID" "$TMPL" || { rm -f "$TMPL"; return 1; }
  [ "$(wc -c <"$TMPL")" -gt "$(wc -c <"$LOG")" ] || { rm -f "$TMPL"; return 1; }
  cat "$TMPL" > "$LOG" || { rm -f "$TMPL"; return 1; }   # edit in place so sync tools see a change
  rm -f "$TMPL"
}

if command -v flock >/dev/null 2>&1; then
  ( flock 9; insert ) 9>"$STATE/.lock"; OK=$?
else
  insert; OK=$?
fi
rm -f "$TMPE"

if [ "$OK" -eq 0 ]; then
  rm -f "$F"
else
  fail "insert failed (scratch kept, will retry next prompt)"
fi
exit 0
