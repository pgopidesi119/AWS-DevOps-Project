FROM node:22-alpine AS deps

WORKDIR /usr/src/app/

COPY ./src/payment/package*.json ./
RUN npm ci --omit=dev

FROM node:22-alpine AS runner

WORKDIR /usr/src/app/
ENV NODE_ENV=production

RUN addgroup -S -g 1001 appgroup && adduser -S -D -u 1001 -G appgroup appuser
COPY --from=deps --chown=appuser:appgroup /usr/src/app/node_modules/ ./node_modules/
COPY --chown=appuser:appgroup ./src/payment/ ./
COPY --chown=appuser:appgroup ./pb/demo.proto ./

EXPOSE ${PAYMENT_PORT}
ENV HOME=/home/appuser
USER appuser
ENTRYPOINT [ "npm", "run", "start" ]
