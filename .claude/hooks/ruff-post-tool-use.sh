#!/bin/zsh

set -eu

project_dir="${CLAUDE_PROJECT_DIR:-$(pwd)}"
input_json="$(cat)"

file_path="$(
  printf '%s' "$input_json" | python3 -c '
import json
import sys

payload = json.load(sys.stdin)
print(payload.get("tool_input", {}).get("file_path", ""))
'
)"

case "$file_path" in
  *.py|*.pyi|"$project_dir"/pyproject.toml)
    ;;
  *)
    exit 0
    ;;
esac

cd "$project_dir"

UV_CACHE_DIR=.uv-cache uv run ruff check --fix .
UV_CACHE_DIR=.uv-cache uv run ruff format .
