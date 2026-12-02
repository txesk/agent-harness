#!/usr/bin/env bash

set -euo pipefail
shopt -s nullglob

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
project_dir="$(cd "$script_dir/.." && pwd)"
cd "$project_dir"

failed=0

shell_files=(scripts/*.sh .claude/hooks/*.sh .cursor/hooks/*.sh .github/hooks/*.sh .agents/skills/*/scripts/*.sh)

for file in "${shell_files[@]}"; do
  if ! bash -n "$file"; then
    echo "Syntax error in $file" >&2
    failed=1
  fi
done

if command -v shellcheck >/dev/null 2>&1; then
  shellcheck "${shell_files[@]}" || failed=1
else
  echo "shellcheck not installed, skipping lint"
fi

for json in .claude/settings.json .cursor/hooks.json .github/hooks/hooks.json; do
  [[ -f "$json" ]] || continue
  jq empty "$json" || { echo "Invalid JSON in $json" >&2; failed=1; }
done

# Every docs/*.md path in the AGENTS.md docs map must exist
current_dir=""
while IFS= read -r line; do
  entry="$(echo "$line" | sed -E 's/^[│ ]*[├└]── //')"
  [[ "$entry" == "$line" ]] && continue
  if [[ "$entry" == */ ]]; then
    current_dir="$entry"
  elif [[ "$line" =~ ^[├└] ]]; then
    current_dir=""
    path="docs/$entry"
    [[ -f "$path" ]] || { echo "Missing doc referenced in AGENTS.md: $path" >&2; failed=1; }
  else
    path="docs/$current_dir$entry"
    [[ -f "$path" ]] || { echo "Missing doc referenced in AGENTS.md: $path" >&2; failed=1; }
  fi
done < AGENTS.md

# Every skills symlink must point at .agents/skills
for dir in .claude .cursor .github .junie .opencode; do
  link="$dir/skills"
  [[ -e "$link" || -L "$link" ]] || continue
  [[ -L "$link" && "$(readlink "$link")" == "../.agents/skills" ]] \
    || { echo "$link must be a symlink to ../.agents/skills (run make symlinks)" >&2; failed=1; }
done

if [[ "$failed" -ne 0 ]]; then
  echo "Verification failed" >&2
  exit 1
fi

echo "Verification passed"
