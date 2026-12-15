FROM golang:1.27.5-alpine AS builder

WORKDIR /usr/src/app/

COPY ./src/product-catalog/go.mod ./src/product-catalog/go.sum ./
RUN go mod download

COPY ./src/product-catalog/ ./
RUN go build -o product-catalog .

FROM alpine AS runner

WORKDIR /usr/src/app/

RUN addgroup -S -g 1001 appgroup && adduser -S -D -u 1001 -G appgroup appuser
COPY --chown=appuser:appgroup ./src/product-catalog/products/ ./products/
COPY --from=builder --chown=appuser:appgroup /usr/src/app/product-catalog ./

ENV PRODUCT_CATALOG_PORT=8088
ENV HOME=/home/appuser
USER appuser
ENTRYPOINT [ "./product-catalog" ]
