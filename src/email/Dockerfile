FROM ruby:3.2.2-slim AS base

FROM base AS deps
WORKDIR /tmp
COPY ./src/email/Gemfile ./src/email/Gemfile.lock ./
RUN apt-get update \
    && apt-get install -y --no-install-recommends build-essential \
    && rm -rf /var/lib/apt/lists/* \
    && bundle install

FROM base AS runner
WORKDIR /email_server
COPY --from=deps /usr/local/bundle/ /usr/local/bundle/
COPY ./src/email/Gemfile ./src/email/Gemfile.lock ./
COPY ./src/email/email_server.rb ./
COPY ./src/email/views/ ./views/
RUN groupadd --gid 1001 appgroup && useradd --uid 1001 --gid appgroup --create-home appuser \
    && chown -R appuser:appgroup /email_server
ENV HOME=/home/appuser
USER appuser
EXPOSE ${EMAIL_PORT}
ENTRYPOINT ["bundle", "exec", "ruby", "email_server.rb"]
