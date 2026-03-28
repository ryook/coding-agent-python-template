# Repository Guidelines

## Goal

Keep the project small, typed, and easy for coding agents to work in safely.

## Tooling

- Install dependencies with `uv sync --dev`
- Install Lefthook with `uv run lefthook install` when the repo is under Git
- `PostToolUse` handles Ruff autofix and formatting for Python-related edits
- Run the full pre-push suite with `uv run lefthook run pre-push`
- Run `uv run pyright` after meaningful Python changes
- Run `uv run pytest` after behavior changes

## Working Agreement

- Do not manually run Ruff after every edit; rely on the automatic hooks unless you need an explicit check
- Run type-checking after changes to types, public APIs, or multiple Python modules
- Update tests alongside behavior changes
- Avoid adding large dependencies without a clear reason
