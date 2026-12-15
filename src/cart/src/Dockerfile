FROM --platform=$BUILDPLATFORM mcr.microsoft.com/dotnet/sdk:8.0 AS deps
ARG TARGETARCH

WORKDIR /usr/src/app

COPY ./src/cart/src/cart.csproj ./src/
COPY ./pb/ ./pb/
RUN case "$TARGETARCH" in \
      amd64) rid=linux-musl-x64 ;; \
      arm64) rid=linux-musl-arm64 ;; \
      *) echo "Unsupported TARGETARCH: $TARGETARCH" >&2; exit 1 ;; \
    esac \
    && dotnet restore ./src/cart.csproj -r "$rid"

FROM deps AS builder
ARG TARGETARCH
WORKDIR /usr/src/app
COPY ./src/cart/ ./
COPY ./pb/ ./pb/
RUN case "$TARGETARCH" in \
      amd64) rid=linux-musl-x64 ;; \
      arm64) rid=linux-musl-arm64 ;; \
      *) echo "Unsupported TARGETARCH: $TARGETARCH" >&2; exit 1 ;; \
    esac \
    && dotnet publish ./src/cart.csproj -r "$rid" --no-restore -o /cart

FROM mcr.microsoft.com/dotnet/runtime-deps:8.0-alpine3.20 AS runner
WORKDIR /usr/src/app
RUN addgroup -S -g 1001 appgroup && adduser -S -D -u 1001 -G appgroup appuser
COPY --from=builder --chown=appuser:appgroup /cart/ ./

ENV HOME=/home/appuser
ENV DOTNET_HOSTBUILDER__RELOADCONFIGONCHANGE=false

EXPOSE ${CART_PORT}
USER appuser
ENTRYPOINT [ "./cart" ]
