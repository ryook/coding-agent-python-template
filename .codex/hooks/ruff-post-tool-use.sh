#!/bin/zsh

set -eu

input_json="$(cat)"

parsed="$(
  printf '%s' "$input_json" | python3 -c '
import json
import re
import sys

payload = json.load(sys.stdin)
cwd = payload.get("cwd", "")
command = payload.get("tool_input", {}).get("command", "")

readonly_prefixes = (
    "pwd",
    "ls",
    "cat",
    "head",
    "tail",
    "sed -n",
    "rg",
    "find",
    "nl",
    "wc",
    "which",
    "git status",
    "git diff",
    "git show",
)

mutation_patterns = (
    r"\.pyi?$",
    r"pyproject\.toml",
    r"(^|\s)(touch|mv|cp|mkdir|chmod|chown|patch|git apply)($|\s)",
    r"sed\s+-i",
    r"perl\s+-pi",
    r"(^|\s)uv\s+(add|remove|sync|lock)($|\s)",
    r"(>|>>|\btee\b)",
)

should_run = False
normalized = command.strip()
if normalized and not any(normalized.startswith(prefix) for prefix in readonly_prefixes):
    should_run = any(re.search(pattern, command) for pattern in mutation_patterns)

print(json.dumps({"cwd": cwd, "should_run": should_run}))
'
)"

should_run="$(printf '%s' "$parsed" | python3 -c 'import json,sys; print("true" if json.load(sys.stdin)["should_run"] else "false")')"
project_dir="$(printf '%s' "$parsed" | python3 -c 'import json,sys; print(json.load(sys.stdin)["cwd"])')"

if [ "$should_run" != "true" ] || [ -z "$project_dir" ]; then
  exit 0
fi

cd "$project_dir"

check_output=""
format_output=""
check_status=0
format_status=0

if ! check_output="$(UV_CACHE_DIR=.uv-cache uv run ruff check --fix . 2>&1)"; then
  check_status=$?
fi

if ! format_output="$(UV_CACHE_DIR=.uv-cache uv run ruff format . 2>&1)"; then
  format_status=$?
fi

if [ "$check_status" -eq 0 ] && [ "$format_status" -eq 0 ]; then
  exit 0
fi

message="Codex PostToolUse ran Ruff after a Bash command, but follow-up is still needed."

if [ -n "$check_output" ]; then
  message="$message ruff check --fix: $check_output"
fi

if [ -n "$format_output" ]; then
  message="$message ruff format: $format_output"
fi

printf '%s' "$message" | python3 -c '
import json
import sys

message = sys.stdin.read().strip()
print(json.dumps({"systemMessage": message}))
'
