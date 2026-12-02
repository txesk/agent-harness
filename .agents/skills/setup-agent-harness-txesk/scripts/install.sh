#!/usr/bin/env bash
# Copies the harness templates into a target project without overwriting anything.
# Usage: install.sh <target-dir>

set -euo pipefail

skill_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
templates="$skill_dir/templates"
target="${1:?Usage: install.sh <target-dir>}"
target="$(cd "$target" && pwd)"

created=0
skipped=0

while IFS= read -r -d '' src; do
  rel="${src#"$templates"/}"
  dest_rel="$rel"
  [[ "$rel" == "gitignore" ]] && dest_rel=".gitignore"
  dest="$target/$dest_rel"

  if [[ -e "$dest" || -L "$dest" ]]; then
    if [[ "$dest_rel" == ".gitignore" ]]; then
      # Append only the lines the project's .gitignore does not have yet
      while IFS= read -r line; do
        [[ -z "$line" || "$line" == \#* ]] && continue
        grep -qxF -- "$line" "$dest" || { echo "$line" >> "$dest"; echo "Appended to .gitignore: $line"; }
      done < "$src"
    else
      echo "SKIPPED (exists): $dest_rel"
      skipped=$((skipped + 1))
    fi
    continue
  fi

  mkdir -p "$(dirname "$dest")"
  cp "$src" "$dest"
  [[ "$dest" == *.sh ]] && chmod +x "$dest"
  echo "Created: $dest_rel"
  created=$((created + 1))
done < <(find "$templates" -type f -print0 | sort -z)

echo "Done: $created created, $skipped skipped. Review every SKIPPED file and merge the harness changes into it by hand."
