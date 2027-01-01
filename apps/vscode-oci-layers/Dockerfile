FROM --platform=$BUILDPLATFORM node:26.15.1-alpine@sha256:5f34ae846dc28d3666d2929d94301a3cf79ca946c36f467525ee869dfb171e33 AS build
WORKDIR /src
COPY package.json package-lock.json ./
RUN --mount=type=cache,target=/root/.npm npm ci
COPY . .
RUN npm run typecheck && npm test && npm run build

FROM --platform=$BUILDPLATFORM oven/bun:1.5.0-alpine@sha256:7e147893b5d516a55e86dddb9e2613c9ff255533f43d88ae870f5fc86e897645 AS proxy-deps
WORKDIR /app/proxy
COPY proxy/package.json proxy/bun.lock ./
RUN --mount=type=cache,target=/root/.bun/install/cache bun install --production --frozen-lockfile

FROM oven/bun:1.5.0-distroless@sha256:68cb4fac8a13b70a8f4921ef471fef7978959debf5b7381210665a873b354df2
WORKDIR /app
COPY proxy/ proxy/
COPY --from=proxy-deps /app/proxy/node_modules/ proxy/node_modules/
COPY --from=build /src/package.json /src/README.md /src/scm-diff.png /src/pushed.png public/
COPY --from=build /src/dist/web/ public/dist/web/
ENV HOST=0.0.0.0 PUBLIC_DIR=/app/public
USER 65532
EXPOSE 8080
CMD ["proxy/serve.mjs", "8080"]
