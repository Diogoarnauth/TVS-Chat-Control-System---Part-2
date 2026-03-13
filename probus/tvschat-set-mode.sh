#!/usr/bin/env bash
set -e

MODE="$1"

if [ "$MODE" != "prod" ] && [ "$MODE" != "dev" ]; then
  echo "Uso: ./tvschat-set-mode.sh {prod|dev}"
  exit 1
fi

# Nome do projeto vem de name: tvschat-probus
ENTRY_CONTAINER="tvschat-probus-entry-1"
LLM_NET="tvschat-probus_llm_net"

if [ "$MODE" = "dev" ]; then
  echo ">> DEV: a ligar entry à rede do LLM e a mudar config nginx..."
  docker network connect "$LLM_NET" "$ENTRY_CONTAINER" || true
  docker compose exec entry set-mode dev
else
  echo ">> PROD: a desligar entry da rede do LLM e a mudar config nginx..."
  docker network disconnect "$LLM_NET" "$ENTRY_CONTAINER" || true
  docker compose exec entry set-mode prod
fi
