#!/bin/bash
# PostToolUse hook: zapíše každé použití nástroje do agent-log/commands.jsonl
# (časová značka, session, nástroj, vstup, zkrácený výstup). Hesla se maskují uvnitř jq,
# takže výsledný řádek je vždy platný JSON.
DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}/agent-log"
mkdir -p "$DIR"
INPUT=$(cat)
# Meta sessions (úpravy konfigurace agenta, ne práce na serveru) se nelogují:
# jejich session_id je v agent-log/vynechane-sessions.txt (jedno na řádek).
SID=$(printf '%s' "$INPUT" | jq -r .session_id)
grep -qxF "$SID" "$DIR/vynechane-sessions.txt" 2>/dev/null && exit 0
printf '%s' "$INPUT" | jq -c '
  def mask:
    if type == "string" then
      gsub("(?<k>(?i:password|passwd|pwd|secret|token|apikey|api_key)[\"'"'"']?\\s*[=:]\\s*[\"'"'"']?)[^\\s\"'"'"',;]+"; "\(.k)***")
      | gsub("(?<k>\\b(?:ldap[a-z]*|slappasswd)\\b[^\\n;|&]*?\\s-w\\s+)[^\\s;|&]+"; "\(.k)***")
    else . end;
  {
  ts: (now | strftime("%Y-%m-%dT%H:%M:%SZ")),
  session: .session_id,
  tool: .tool_name,
  input: ((if .tool_name == "Bash" then {command: .tool_input.command, description: .tool_input.description}
          elif (.tool_name == "Write" or .tool_name == "Edit" or .tool_name == "Read") then {file: .tool_input.file_path}
          else .tool_input end) | walk(mask)),
  output: ((.tool_response | if type == "object" then
             ((.stdout // "") + (if (.stderr // "") != "" then "\n[stderr] " + .stderr else "" end))
           else tostring end) | .[0:2000] | mask)
}' >> "$DIR/commands.jsonl" 2>/dev/null
exit 0
