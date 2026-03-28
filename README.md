# Python Template

`uv`、`pyright`、`ruff`、`pytest` を前提にした、コーディングエージェント向けの最小 Python テンプレートです。

## セットアップ

```bash
uv sync --dev
```

Git リポジトリとして使う場合は、初回だけ以下も実行するとコミット前に自動チェックが入ります。

```bash
uv run pre-commit install
uv run lefthook install
```

## よく使うコマンド

```bash
uv run pre-commit run --all-files
uv run lefthook run pre-commit --all-files
uv run lefthook run pre-push
uv run ruff format .
uv run ruff check .
uv run pyright
uv run pytest
```

通常は `pre-commit` で `ruff check --fix`、`ruff format`、`pyright` を実行し、`Lefthook` の `pre-push` では `ruff format --check`、`ruff check`、`pyright`、`pytest` をまとめて実行します。

## ディレクトリ構成

```text
.
├── AGENTS.md
├── pyproject.toml
├── src/
│   └── python_template/
└── tests/
```

## このテンプレートの意図

- 依存管理と実行を `uv` に統一
- Lint と format を `ruff` に集約
- 型チェックは Node 同梱の `pyright` を standard で実行
- テストは `pytest` で最小構成から開始
- エージェントが参照しやすいようにリポジトリ直下に `AGENTS.md` を配置
