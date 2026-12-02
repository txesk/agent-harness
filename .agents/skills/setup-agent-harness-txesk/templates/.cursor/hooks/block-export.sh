#!/usr/bin/env bash

set -euo pipefail

input=$(cat)

command=$(echo "$input" | jq -r '.input.command // .command // ""')

if echo "$command" | grep -qiE '(^|[[:space:]]|;|&&|\|)export([[:space:]]|$)'; then
  echo "Blocked: the export command is not allowed by security policy" >&2
  exit 2
fi

exit 0
