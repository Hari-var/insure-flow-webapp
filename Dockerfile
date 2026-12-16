FROM node:24-slim AS build

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci && npm cache clean --force

COPY . .
RUN npm run build

FROM node:24-slim AS runtime

WORKDIR /app

RUN npm install --global serve && npm cache clean --force \
    && groupadd --gid 10001 app \
    && useradd --uid 10001 --gid 10001 --create-home --shell /usr/sbin/nologin app

COPY --from=build /app/build ./build

RUN chown -R 10001:10001 /app

ENV NODE_ENV=production

USER 10001:10001

EXPOSE 8080

CMD ["npx", "serve", "-s", "build", "-l", "8080"]