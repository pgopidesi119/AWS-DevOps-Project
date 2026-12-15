FROM golang:1.27.5-alpine AS builder

WORKDIR /usr/src/app/

RUN --mount=type=cache,target=/go/pkg/mod/ \
    --mount=type=bind,source=./src/checkout/go.sum,target=go.sum \
    --mount=type=bind,source=./src/checkout/go.mod,target=go.mod \
    go mod download

RUN --mount=type=cache,target=/go/pkg/mod/ \
    --mount=type=cache,target=/root/.cache/go-build \
    --mount=type=bind,rw,source=./src/checkout,target=. \
    go build -ldflags "-s -w" -o /go/bin/checkout/ ./

FROM alpine AS runner

WORKDIR /usr/src/app/

RUN addgroup -S -g 1001 appgroup && adduser -S -D -u 1001 -G appgroup appuser
COPY --from=builder --chown=appuser:appgroup /go/bin/checkout/ ./

ENV HOME=/home/appuser
EXPOSE ${CHECKOUT_PORT}
USER appuser
ENTRYPOINT [ "./checkout" ]
