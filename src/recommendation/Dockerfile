FROM python:3.12-slim-bookworm AS deps

WORKDIR /usr/src/app

COPY ./src/recommendation/requirements.txt ./

RUN pip install --no-cache-dir --upgrade pip "setuptools<82" \
    && pip install --no-cache-dir -r requirements.txt

FROM deps AS builder
COPY ./src/recommendation/ ./
RUN opentelemetry-bootstrap -a install

FROM python:3.12-slim-bookworm AS runner
WORKDIR /usr/src/app
COPY --from=builder /usr/local/lib/python3.12/site-packages/ /usr/local/lib/python3.12/site-packages/
COPY --from=builder /usr/src/app/ ./
RUN groupadd --gid 1001 appgroup && useradd --uid 1001 --gid appgroup --create-home appuser \
    && chown -R appuser:appgroup /usr/src/app
ENV RECOMMENDATION_PORT=1010
ENV HOME=/home/appuser
USER appuser
ENTRYPOINT ["python", "recommendation_server.py"]
