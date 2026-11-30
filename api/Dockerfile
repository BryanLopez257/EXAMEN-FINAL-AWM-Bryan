FROM node:24-alpine

WORKDIR /app

# 1) Primero los manifiestos: esta capa se reutiliza de la caché mientras
#    las dependencias no cambien.
COPY package.json package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force

# 2) Después el código, que cambia con más frecuencia.
COPY --chown=node:node src ./src

ENV NODE_ENV=production \
    PORT=3000

# 3) Sin privilegios de root: usuario "node" incluido en la imagen oficial.
USER node

EXPOSE 3000

CMD ["node", "src/server.js"]
