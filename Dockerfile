FROM node:24-bookworm-slim AS build

WORKDIR /app

COPY package.json package-lock.json ./

RUN npm ci \
    && npm cache clean --force

COPY . .

RUN npm run build


FROM node:24-bookworm-slim AS runtime

WORKDIR /app

COPY package.json package-lock.json ./

RUN npm install \
      --omit=dev \
      --ignore-scripts \
      --no-save \
      --no-package-lock \
      serve@14.2.4 \
    && npm cache clean --force

COPY --from=build /app/build ./build

RUN groupadd --gid 10001 app \
    && useradd \
      --uid 10001 \
      --gid 10001 \
      --home-dir /app \
      --no-create-home \
      --shell /usr/sbin/nologin \
      app

USER 10001:10001

EXPOSE 8080

CMD ["npx", "serve", "-s", "build", "-l", "8080"]