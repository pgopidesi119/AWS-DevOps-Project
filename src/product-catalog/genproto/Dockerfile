FROM golang:1.27.5-alpine

RUN apk add --no-cache protobuf-dev
RUN addgroup -S -g 1001 appgroup && adduser -S -D -u 1001 -G appgroup appuser
ENV HOME=/home/appuser
ENV GOPATH=/home/appuser/go
ENV GOMODCACHE=/home/appuser/go/pkg/mod
ENV GOCACHE=/home/appuser/.cache/go-build
WORKDIR /build

COPY --chown=appuser:appgroup ./src/product-catalog/go.mod ./
COPY --chown=appuser:appgroup ./src/product-catalog/go.sum ./
COPY --chown=appuser:appgroup ./src/product-catalog/tools.go ./

USER appuser
RUN --mount=type=cache,target=/home/appuser/go/pkg/mod,uid=1001,gid=1001 \
    go mod download
RUN --mount=type=cache,target=/home/appuser/.cache/go-build,uid=1001,gid=1001 \
    go list -e -f '{{range .Imports}}{{.}} {{end}}' tools.go | CGO_ENABLED=0 xargs go install -mod=readonly
