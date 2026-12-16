FROM node:24-slim AS build

WORKDIR /app

COPY package.json package-lock.json ./

RUN npm ci \
    && npm cache clean --force

COPY . .

RUN npm run build \
    && npm prune --omit=dev \
    && npm install --no-save --ignore-scripts serve \
    && npm cache clean --force

FROM node:24-slim AS runtime

WORKDIR /app

RUN groupadd --gid 10001 app \
    && useradd --uid 10001 --gid 10001 --create-home --shell /usr/sbin/nologin app

ENV NODE_ENV=production

COPY --from=build --chown=10001:10001 /app/build ./build
COPY --from=build --chown=10001:10001 /app/node_modules ./node_modules

USER 10001:10001

EXPOSE 8080

CMD ["npx", "serve", "-s", "build", "-l", "8080"]