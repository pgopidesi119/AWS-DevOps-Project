FROM python:3.12-slim-bookworm AS deps

WORKDIR /usr/src/app
COPY ./src/load-generator/requirements.txt ./
RUN apt-get update \
    && apt-get install -y --no-install-recommends g++ \
    && rm -rf /var/lib/apt/lists/* \
    && pip install --prefix=/reqs -r requirements.txt

FROM python:3.12-slim-bookworm AS runner

WORKDIR /usr/src/app
ENV LOCUST_PLAYWRIGHT=1
ENV PLAYWRIGHT_BROWSERS_PATH=/opt/pw-browsers
ENV HOME=/home/appuser
COPY --from=deps /reqs /usr/local
COPY ./src/load-generator/locustfile.py ./
COPY ./src/load-generator/people.json ./
RUN playwright install --with-deps chromium \
    && groupadd --gid 1001 appgroup \
    && useradd --uid 1001 --gid appgroup --create-home appuser \
    && chown -R appuser:appgroup /usr/src/app /opt/pw-browsers
USER appuser
ENTRYPOINT ["locust", "--skip-log-setup"]
