FROM --platform=linux/amd64 node:24-slim AS build

WORKDIR /app

COPY package.json package-lock.json ./

RUN npm ci \
    && npm run build \
    && npm cache clean --force

COPY . .


FROM --platform=linux/amd64 node:24-slim AS runtime

WORKDIR /app

COPY package.json package-lock.json ./

RUN npm ci --omit=dev \
    && npm install --global serve \
    && npm cache clean --force

COPY --from=build /app/build ./build

RUN groupadd --gid 10001 app \
    && useradd --uid 10001 --gid 10001 --create-home --shell /usr/sbin/nologin app \
    && chown -R 10001:10001 /app

ENV NODE_ENV=production

USER 10001:10001

EXPOSE 8080

CMD ["npx", "serve", "-s", "build", "-l", "8080"]