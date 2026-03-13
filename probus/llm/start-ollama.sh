#!/usr/bin/env sh
set -e

# 1. Arranca o servidor do Ollama em background
/bin/ollama serve &

# Guarda o PID para o wait no fim
OLLAMA_PID=$!

# 2. Verifica se o modelo smollm2:135m já existe
if ! /bin/ollama list | grep -q "smollm2:135m"; then
  echo "Modelo smollm2:135m não encontrado. A instalar..."
  /bin/ollama pull smollm2:135m
else
  echo "Modelo smollm2:135m já instalado."
fi

# 3. Mantém o container vivo enquanto o servidor estiver a correr
wait "$OLLAMA_PID"
