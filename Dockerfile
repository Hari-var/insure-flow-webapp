FROM --platform=linux/amd64 node:24-slim AS build

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci && npm cache clean --force

COPY . .
RUN npm run build

FROM --platform=linux/amd64 node:24-slim AS runtime

WORKDIR /app

ENV NODE_ENV=production

COPY package.json package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force

COPY --from=build /app/build ./build

RUN groupadd --system --gid 10001 app \
    && useradd --system --uid 10001 --gid 10001 --no-create-home app \
    && chown -R 10001:10001 /app

USER 10001:10001

EXPOSE 8080

CMD ["npx", "serve", "-s", "build", "-l", "8080"]