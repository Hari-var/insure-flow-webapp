FROM node:24-slim AS build

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci \
    && npm cache clean --force

COPY . .
RUN npm run build \
    && npm cache clean --force

FROM node:24-slim AS runtime

WORKDIR /app
ENV NODE_ENV=production

RUN groupadd --gid 10001 app \
    && useradd --uid 10001 --gid 10001 --create-home --shell /usr/sbin/nologin app

COPY package.json package-lock.json ./
RUN npm ci --omit=dev \
    && npm cache clean --force

COPY . .
COPY --from=build /app/build ./build

RUN chown -R 10001:10001 /app

USER 10001:10001

EXPOSE 8080

CMD ["npx", "serve", "-s", "build", "-l", "8080"]
