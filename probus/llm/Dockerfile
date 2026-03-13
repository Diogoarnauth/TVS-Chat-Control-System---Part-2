FROM ollama/ollama:latest

# Copiamos o script de arranque
COPY start-ollama.sh /usr/local/bin/start-ollama.sh

RUN chmod +x /usr/local/bin/start-ollama.sh

# O Ollama guarda modelos em /root/.ollama; o volume vem do compose
ENTRYPOINT ["/usr/local/bin/start-ollama.sh"]
