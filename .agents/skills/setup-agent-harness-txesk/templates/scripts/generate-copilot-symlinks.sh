#!/usr/bin/env bash

set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
project_dir="$(cd "$script_dir/.." && pwd)"

mkdir -p "$project_dir/.github"
ln -sfn "../.agents/skills" "$project_dir/.github/skills"
