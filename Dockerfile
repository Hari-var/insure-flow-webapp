FROM node:24-slim AS build

WORKDIR /app

COPY package.json package-lock.json ./

RUN npm ci \
    && npm run build \
    && npm cache clean --force

FROM node:24-slim AS runtime

WORKDIR /app

ENV NODE_ENV=production

COPY package.json package-lock.json ./

RUN npm ci --omit=dev \
    && npm install --omit=dev --no-save --package-lock=false serve@14.2.4 \
    && npm cache clean --force

COPY --from=build /app/build ./build

USER 10001

EXPOSE 8080

CMD ["npx", "serve", "-s", "build", "-l", "8080"]