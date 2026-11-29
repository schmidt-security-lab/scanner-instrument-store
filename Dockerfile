FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /workspace

COPY pom.xml ./
COPY src ./src
RUN mvn --batch-mode --no-transfer-progress -Dmaven.test.skip=true package

FROM eclipse-temurin:21.0.13.1_2-jre-alpine-3.23@sha256:ede6cb5d82663c549e1656c160d25c63c3607085ea5a78005af81a72e6f62d0e AS runtime
WORKDIR /app

RUN apk upgrade --no-cache \
    && addgroup -g 10001 app \
    && adduser -u 10001 -G app -D -H -s /sbin/nologin app

COPY --from=build --chown=10001:10001 /workspace/target/instrument-store-1.0.0-SNAPSHOT.jar /app/application.jar

USER 10001:10001
ENV SERVER_ADDRESS=0.0.0.0 \
    SERVER_PORT=8080
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=5s --start-period=60s --retries=3 \
    CMD wget -q -O /dev/null http://127.0.0.1:8080/api/products || exit 1
ENTRYPOINT ["java", "-jar", "/app/application.jar"]
