FROM --platform=linux/amd64 node:24-bookworm-slim AS builder

WORKDIR /app

COPY package.json package-lock.json ./

RUN npm ci --no-audit --no-fund \
    && npm run build \
    && npm cache clean --force

FROM --platform=linux/amd64 node:24-bookworm-slim AS runtime

WORKDIR /app

ENV NODE_ENV=production

RUN npm install --global serve@14.2.4 \
    && npm cache clean --force \
    && useradd --uid 10001 --create-home --shell /usr/sbin/nologin appuser

COPY --from=builder --chown=10001:10001 /app/build ./build

USER 10001

EXPOSE 8080

CMD ["npx", "serve", "-s", "build", "-l", "8080"]