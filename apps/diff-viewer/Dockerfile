FROM --platform=$BUILDPLATFORM node:26.14.0@sha256:7cac8c49096be811e6fd4b965ace0998580f863837b09ad882cc236c461ac48a AS web
WORKDIR /web
COPY web/package.json web/package-lock.json ./
RUN --mount=type=cache,id=npm,target=/root/.npm \
    npm ci
COPY web .
RUN npm test && npm run build

FROM --platform=$BUILDPLATFORM golang:1.27-alpine@sha256:70bd7ddea8b6cbe5d6943cde279d6b67feb10cc924fb9100d1d8757c1575b280 AS server
WORKDIR /src
COPY go.mod *.go ./
ARG TARGETOS TARGETARCH
RUN --mount=type=cache,id=go-build,target=/root/.cache/go-build \
    go test ./... && \
    CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH go build -trimpath -ldflags=-s -o /diff-viewer .

FROM scratch
COPY --from=server /diff-viewer /diff-viewer
COPY --from=web /web/dist /web
USER 65534:65534
EXPOSE 8080
ENTRYPOINT ["/diff-viewer"]
