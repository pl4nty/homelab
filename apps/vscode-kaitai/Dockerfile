FROM --platform=$BUILDPLATFORM node:26.15.1-alpine@sha256:5f34ae846dc28d3666d2929d94301a3cf79ca946c36f467525ee869dfb171e33 AS build
WORKDIR /src
COPY package.json package-lock.json ./
RUN --mount=type=cache,target=/root/.npm npm ci
COPY . .
RUN npm run typecheck && npm test && npm run build

FROM oven/bun:1.5.0-distroless@sha256:68cb4fac8a13b70a8f4921ef471fef7978959debf5b7381210665a873b354df2
WORKDIR /app
COPY server/ server/
COPY --from=build /src/package.json /src/README.md /src/language-configuration.json public/
COPY --from=build /src/syntaxes/ public/syntaxes/
COPY --from=build /src/dist/web/ public/dist/web/
COPY --from=build /src/dist/webview/ public/dist/webview/
COPY --from=build /src/media/ public/media/
ENV HOST=0.0.0.0 PUBLIC_DIR=/app/public
USER 65532
EXPOSE 8080
CMD ["server/serve.mjs", "8080"]
