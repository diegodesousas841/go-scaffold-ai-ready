#!/usr/bin/env bash
# PostToolUse: formata o arquivo .go que o agente acabou de editar.
# Nunca bloqueia o agente: qualquer falha termina com exit 0.

file=$(jq -r '.tool_input.file_path // empty')
[[ "$file" == *.go ]] || exit 0

root="${CLAUDE_PROJECT_DIR:-$(pwd)}"
rel="${file#"$root"/}"
[[ "$rel" != /* ]] || exit 0 # fora do projeto

cd "$root" || exit 0
if [[ "${DEV_CONTAINER:-}" == "1" ]]; then
  golangci-lint fmt "$rel" >/dev/null 2>&1
else
  docker compose --progress quiet run --rm dev golangci-lint fmt "$rel" >/dev/null 2>&1
fi
exit 0
