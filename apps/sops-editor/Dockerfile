FROM --platform=$BUILDPLATFORM ghcr.io/getsops/sops:v3.13.3-alpine@sha256:ae501277bf742f1662e0f881f43dd8fd6798b489a8058e921dbf6cda597140ea AS sops

FROM --platform=$BUILDPLATFORM node:26.15.1-alpine@sha256:5f34ae846dc28d3666d2929d94301a3cf79ca946c36f467525ee869dfb171e33 AS build
WORKDIR /src
COPY --from=sops /usr/local/bin/sops /usr/local/bin/sops
COPY package.json package-lock.json ./
RUN --mount=type=cache,target=/root/.npm npm ci
COPY . .
RUN npm test && npm run build

FROM joseluisq/static-web-server:2.44.4@sha256:9816c7236b4ff2b591f0866870943efd56887803bf6fd4e7d7195790933b58d9
COPY --from=build /src/dist /public
COPY sws.toml /sws.toml
ENV SERVER_PORT=8080 SERVER_SECURITY_HEADERS=true SERVER_CONFIG_FILE=/sws.toml
EXPOSE 8080
