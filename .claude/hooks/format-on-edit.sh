#!/bin/bash
# Best-effort format the file Claude just edited. Silent fall-through if no
# suitable formatter is installed for the file type — never block the edit,
# never make noise. Wired via PostToolUse in .claude/settings.json.

event=$(cat)
file=$(echo "$event" | jq -r '.tool_input.file_path // .tool_input.notebook_path // empty' 2>/dev/null)
[ -z "$file" ] && exit 0
[ ! -f "$file" ] && exit 0

case "$file" in
  *.py)
    if command -v ruff >/dev/null 2>&1; then
      ruff format "$file" >/dev/null 2>&1 || true
      ruff check --fix --quiet "$file" >/dev/null 2>&1 || true
    elif command -v black >/dev/null 2>&1; then
      black -q "$file" >/dev/null 2>&1 || true
    fi
    ;;
  *.ts|*.tsx|*.js|*.jsx|*.mjs|*.cjs|*.json|*.css|*.scss|*.html|*.md|*.yaml|*.yml|*.astro)
    if [ -x "$CLAUDE_PROJECT_DIR/node_modules/.bin/prettier" ]; then
      "$CLAUDE_PROJECT_DIR/node_modules/.bin/prettier" --write "$file" >/dev/null 2>&1 || true
    elif command -v prettier >/dev/null 2>&1; then
      prettier --write "$file" >/dev/null 2>&1 || true
    fi
    ;;
  *.java)
    # google-java-format if installed; Maven spotless doesn't fit a per-file hook.
    command -v google-java-format >/dev/null 2>&1 \
      && google-java-format --replace "$file" >/dev/null 2>&1 || true
    ;;
  *.go)
    command -v gofmt >/dev/null 2>&1 && gofmt -w "$file" >/dev/null 2>&1 || true
    ;;
  *.tf|*.tfvars)
    command -v terraform >/dev/null 2>&1 && terraform fmt "$file" >/dev/null 2>&1 || true
    ;;
  *.sh|*.bash)
    command -v shfmt >/dev/null 2>&1 && shfmt -w "$file" >/dev/null 2>&1 || true
    ;;
  *.cu|*.cuh|*.cpp|*.cc|*.cxx|*.h|*.hpp|*.hxx|*.c)
    command -v clang-format >/dev/null 2>&1 && clang-format -i "$file" >/dev/null 2>&1 || true
    ;;
esac
exit 0
