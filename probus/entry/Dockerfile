FROM nginx:alpine

COPY nginx.prod.conf /etc/nginx/nginx.prod.conf
COPY nginx.dev.conf  /etc/nginx/nginx.dev.conf

#ALTERAÇÃO Criar link simbólico inicial (modo prod), em vez de copiar 
RUN ln -sf /etc/nginx/nginx.prod.conf /etc/nginx/conf.d/default.conf

COPY set-mode /usr/local/bin/set-mode
RUN chmod +x /usr/local/bin/set-mode
