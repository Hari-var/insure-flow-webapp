FROM node:24-slim AS build

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY . .
RUN npm run build \
    && npm prune --omit=dev \
    && npm cache clean --force

FROM node:24-slim AS runtime

WORKDIR /app

COPY --from=build /app /app

ENV NODE_ENV=production

USER 10001

EXPOSE 8080

CMD ["npx", "serve", "-s", "build", "-l", "8080"]
