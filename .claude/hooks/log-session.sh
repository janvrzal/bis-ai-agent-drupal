#!/bin/bash
# SessionStart / SessionEnd hook: zapíše začátek a konec session (verze Claude Code, model)
# a na konci zkopíruje celý přepis do agent-log/transcripts/.
DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}/agent-log"
mkdir -p "$DIR/transcripts"
INPUT=$(cat)
# Meta sessions se nelogují (viz log-tool.sh).
grep -qxF "$(echo "$INPUT" | jq -r .session_id)" "$DIR/vynechane-sessions.txt" 2>/dev/null && exit 0
VERSION=$(claude --version 2>/dev/null | head -1)
# Verze konfigurace agenta = aktuální commit tohoto repozitáře (+ příznak neuložených změn).
ROOT="${CLAUDE_PROJECT_DIR:-$(pwd)}"
CFG=$(git -C "$ROOT" rev-parse --short HEAD 2>/dev/null || echo "bez-commitu")
[ -n "$(git -C "$ROOT" status --porcelain 2>/dev/null)" ] && CFG="$CFG+neulozene-zmeny"
echo "$INPUT" | jq -c --arg v "$VERSION" --arg cfg "$CFG" '{
  ts: (now | strftime("%Y-%m-%dT%H:%M:%SZ")),
  event: .hook_event_name,
  session: .session_id,
  source: (.source // .reason // null),
  model: (.model // null),
  claude_code_version: $v,
  config_commit: $cfg,
  transcript: .transcript_path
}' >> "$DIR/sessions.jsonl"

if [ "$(echo "$INPUT" | jq -r .hook_event_name)" = "SessionEnd" ]; then
  T=$(echo "$INPUT" | jq -r .transcript_path)
  S=$(echo "$INPUT" | jq -r .session_id)
  [ -f "$T" ] && cp "$T" "$DIR/transcripts/$(date +%F)_$S.jsonl"
fi
exit 0
