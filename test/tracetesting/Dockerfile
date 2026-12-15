FROM alpine

WORKDIR /app

ARG TRACETEST_IMAGE_VERSION

RUN apk add --no-cache bash jq curl \
    && curl -L https://raw.githubusercontent.com/kubeshop/tracetest/main/install-cli.sh | bash -s -- $TRACETEST_IMAGE_VERSION

WORKDIR /app/test/tracetesting

ENTRYPOINT ["/bin/bash", "/app/test/tracetesting/run.bash"]
