#estagio 1: dependências de produção
# as -> da um apelido as etapas do build
FROM node:22-alpine AS deps-prod
WORKDIR /app
COPY package.json package-lock.json ./
RUN --mount=type=cache,target=/root/.npm \
    npm ci --omit=dev --ignore-scripts

#npm ci instala exatamente o que está no package-lock
#mount=type=cache guarda o cache do npm entre builds
#omit=dev não instala devDependencies(tudo para construir e testes o projeto, mas não necessarias para produção)

#estagio 2: build (precisa das devDependencies)
FROM node:22-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN --mount=type=cache,target=/root/.npm \
    npm ci
COPY /tsconfig.build.json ./
COPY /tsconfig.json ./
COPY migrations ./migrations
COPY src ./src
RUN npm run build

#estagio 3: imagem final
FROM node:22-alpine AS runtime
ENV NODE_ENV=production
WORKDIR /app

#chown esta dando permissoes
COPY --from=deps-prod --chown=node:node /app/node_modules ./node_modules
COPY --from=build     --chown=node:node /app/dist ./dist
COPY --chown=node:node package.json ./

USER node
EXPOSE 3000

HEALTHCHECK --interval=10s --timeout=3s --start-period=10s --retries=3 \
  CMD wget -qO- http://localhost:3000/health || exit 1

CMD ["node", "dist/main/server.js"]