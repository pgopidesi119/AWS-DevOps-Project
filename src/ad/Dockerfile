FROM maven:3.9.9-eclipse-temurin-21 AS deps

WORKDIR /workspace

COPY src/ad/pom.xml ./src/ad/pom.xml
RUN mvn -B -f src/ad/pom.xml dependency:go-offline

FROM deps AS builder
COPY src/ad/pb ./src/ad/pb
COPY src/ad/src ./src/ad/src
RUN mvn -B -f src/ad/pom.xml package

FROM eclipse-temurin:21-jre AS runner

WORKDIR /usr/src/app

RUN groupadd --gid 1001 appgroup && useradd --uid 1001 --gid appgroup --create-home appuser
COPY --from=builder --chown=appuser:appgroup /workspace/src/ad/target/ad-service.jar ./ad-service.jar

ENV AD_PORT=9099
ENV HOME=/home/appuser
USER appuser

ENTRYPOINT ["java", "-jar", "/usr/src/app/ad-service.jar"]

