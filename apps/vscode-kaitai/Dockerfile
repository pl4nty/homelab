FROM --platform=$BUILDPLATFORM node:26.14.0-alpine@sha256:454d0b047f8c94058fee4e5c4c05c6ff84eb61989321c334cbb6f343f295a9eb AS build
WORKDIR /src
COPY package.json package-lock.json ./
RUN --mount=type=cache,target=/root/.npm npm ci
COPY . .
RUN npm run typecheck && npm test && npm run build

FROM oven/bun:1.4.5-distroless@sha256:3a210956422ad81cf7532e1fc1f2eb9275d6ef4c2337a9d25d530f798e80726a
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
