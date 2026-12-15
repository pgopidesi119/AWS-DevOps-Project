FROM alpine:3.18 AS builder

RUN apk add --no-cache git cmake make g++ grpc-dev protobuf-dev linux-headers \
    && addgroup -S -g 1001 appgroup \
    && adduser -S -D -u 1001 -G appgroup appuser

COPY --chown=appuser:appgroup ./src/currency /currency
COPY --chown=appuser:appgroup ./pb/demo.proto /currency/proto/demo.proto

USER appuser
RUN cd /currency \
    && mkdir -p build && cd build \
    && cmake ../genproto \
    && make -j$(nproc || sysctl -n hw.ncpu || echo 1) demo-proto
