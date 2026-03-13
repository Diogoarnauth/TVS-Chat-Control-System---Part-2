FROM ollama/ollama AS builder

RUN ollama serve & \
    sleep 5 && \
    ollama pull smollm2:135m


FROM ollama/ollama

COPY --from=builder /root/.ollama /root/.ollama