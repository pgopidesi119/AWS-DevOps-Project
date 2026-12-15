FROM --platform=${BUILDPLATFORM} mcr.microsoft.com/dotnet/sdk:8.0 AS deps
ARG TARGETARCH
WORKDIR /src
COPY ["/src/accounting/Accounting.csproj", "Accounting/"]
COPY ["/pb/demo.proto", "Accounting/proto/"]
RUN case "$TARGETARCH" in \
      amd64) rid=linux-x64 ;; \
      arm64) rid=linux-arm64 ;; \
      *) echo "Unsupported TARGETARCH: $TARGETARCH" >&2; exit 1 ;; \
    esac \
    && dotnet restore "./Accounting/Accounting.csproj" -r "$rid"

FROM deps AS builder
ARG TARGETARCH
ARG BUILD_CONFIGURATION=Release
COPY ["/src/accounting/", "Accounting/"]
COPY ["/pb/demo.proto", "Accounting/proto/"]
WORKDIR /src/Accounting
RUN case "$TARGETARCH" in \
      amd64) rid=linux-x64 ;; \
      arm64) rid=linux-arm64 ;; \
      *) echo "Unsupported TARGETARCH: $TARGETARCH" >&2; exit 1 ;; \
    esac \
    && dotnet publish "./Accounting.csproj" -r "$rid" -c "$BUILD_CONFIGURATION" --no-restore -o /app/publish /p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS runner
WORKDIR /app
RUN groupadd --gid 1001 appgroup && useradd --uid 1001 --gid appgroup --create-home appuser
COPY --from=builder --chown=appuser:appgroup /app/publish/ ./
RUN mkdir -p /var/log/opentelemetry/dotnet && chown -R appuser:appgroup /var/log/opentelemetry/dotnet /app
ENV HOME=/home/appuser
USER appuser
ENTRYPOINT ["./instrument.sh", "dotnet", "Accounting.dll"]
