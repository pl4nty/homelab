FROM --platform=$BUILDPLATFORM golang:1.27-alpine@sha256:8a75a689dd0c842764e6df05ff6d8a06fd2c2824f3668352f747bef28e6b39fa AS builder
WORKDIR /build
COPY --from=src . .
RUN apk add --update git gcc
ARG TARGETOS TARGETARCH
# go install puts cross-compiled binaries in /go/bin/<os>_<arch>/, which isn't on PATH
RUN GOOS=$TARGETOS GOARCH=$TARGETARCH CGO_ENABLED=0 \
  go build -gcflags "-N -l" -o /out/flares ./cmd/flares

FROM alpine:latest@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e
RUN apk add --update --no-cache \
  ca-certificates && \
  update-ca-certificates
COPY --from=builder /out/flares /usr/local/bin/flares
WORKDIR /usr/local/bin/
ENTRYPOINT ["flares"]
