FROM node:alpine

# 1) Copiar ficheiros de dependências primeiro para aproveitar cache
COPY package*.json /home/node/chat/

# 2) Diretório de trabalho
WORKDIR /home/node/chat

# 3) Instalar dependências
RUN npm install && chown -R node:node /home/node

# 4) Copiar resto da aplicação
COPY --chown=node:node . .

# 5) Garantir que tudo em /home/node pertence a node:node
#RUN chown -R node:node /home/node

# 6) Definir variável de ambiente e expor porta
ENV NODE_PORT=54315   
EXPOSE ${NODE_PORT}

# 7) Mudar para o utilizador node
USER node

# 8) Comando de arranque
CMD ["node", "tvschat.js"]
