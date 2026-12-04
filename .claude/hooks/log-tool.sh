#!/bin/bash
# PostToolUse hook: zapíše každé použití nástroje do agent-log/commands.jsonl
# (časová značka, session, nástroj, vstup, zkrácený výstup). Hesla se maskují.
DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}/agent-log"
mkdir -p "$DIR"
INPUT=$(cat)
# Meta sessions (úpravy konfigurace agenta, ne práce na serveru) se nelogují:
# jejich session_id je v agent-log/vynechane-sessions.txt (jedno na řádek).
SID=$(echo "$INPUT" | jq -r .session_id)
grep -qxF "$SID" "$DIR/vynechane-sessions.txt" 2>/dev/null && exit 0
echo "$INPUT" | jq -c '{
  ts: (now | strftime("%Y-%m-%dT%H:%M:%SZ")),
  session: .session_id,
  tool: .tool_name,
  input: (if .tool_name == "Bash" then {command: .tool_input.command, description: .tool_input.description}
          elif (.tool_name == "Write" or .tool_name == "Edit" or .tool_name == "Read") then {file: .tool_input.file_path}
          else .tool_input end),
  output: ((.tool_response | if type == "object" then
             ((.stdout // "") + (if (.stderr // "") != "" then "\n[stderr] " + .stderr else "" end))
           else tostring end) | .[0:2000])
}' 2>/dev/null \
| sed -E 's/((password|passwd|pwd|secret|token|apikey|api_key)[\\"]*[[:space:]]*[=:][[:space:]]*)[^[:space:]",]+/\1***/Ig; s/(-w[[:space:]]+)[^[:space:]"]+/\1***/g' \
>> "$DIR/commands.jsonl"
exit 0
