#!/usr/bin/env bash
# Checks that every bash export-blocking hook in a project blocks `export` and allows harmless commands.
# Usage: check-hooks.sh <target-dir>

set -euo pipefail

target="${1:?Usage: check-hooks.sh <target-dir>}"
cd "$target"

failed=0

expect() { # expect <label> <block|allow> <hook> <json>
  local label="$1" want="$2" hook="$3" json="$4" out code
  set +e
  out="$(echo "$json" | bash "$hook" 2>&1)"
  code=$?
  set -e
  local got="allow"
  if [[ "$code" -eq 2 || "$out" == *'"continue":false'* ]]; then got="block"; fi
  if [[ "$got" == "$want" ]]; then
    echo "ok   $hook: $label -> $got"
  else
    echo "FAIL $hook: $label -> $got (wanted $want)" >&2
    failed=1
  fi
}

for cmd_want in "export FOO=bar:block" "echo hi && export X=1:block" "echo report:allow" "git log | grep exporter:allow"; do
  cmd="${cmd_want%:*}"; want="${cmd_want##*:}"
  [[ -f .claude/hooks/block-export.sh ]] && expect "$cmd" "$want" .claude/hooks/block-export.sh "$(jq -n --arg c "$cmd" '{tool_input:{command:$c}}')"
  [[ -f .github/hooks/block-export.sh ]] && expect "$cmd" "$want" .github/hooks/block-export.sh "$(jq -n --arg c "$cmd" '{tool_input:{command:$c}}')"
  [[ -f .cursor/hooks/block-export.sh ]] && expect "$cmd" "$want" .cursor/hooks/block-export.sh "$(jq -n --arg c "$cmd" '{input:{command:$c}}')"
done

exit "$failed"
