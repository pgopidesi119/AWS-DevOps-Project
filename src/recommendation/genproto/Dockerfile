FROM python:3.12-slim-bookworm

WORKDIR /build

RUN python -m pip install grpcio-tools==1.59.2
RUN groupadd --gid 1001 appgroup && useradd --uid 1001 --gid appgroup --create-home appuser \
    && chown -R appuser:appgroup /build
USER appuser
