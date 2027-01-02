FROM node:24-slim AS builder

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY . .
RUN npm run build

FROM node:24-slim AS runtime

WORKDIR /app

RUN npm install --global serve@14.2.4 \
    && npm cache clean --force \
    && groupadd --gid 10001 appuser \
    && useradd --uid 10001 --gid 10001 --create-home --shell /usr/sbin/nologin appuser

COPY --from=builder --chown=10001:10001 /app/build ./build

ENV NODE_ENV=production

EXPOSE 8080

USER 10001:10001

CMD ["npx", "serve", "-s", "build", "-l", "8080"]