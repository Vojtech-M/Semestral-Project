FROM gradle:8.5-jdk21 AS builder
WORKDIR /app
COPY . .

RUN curl -fsSL https://deb.nodesource.com/setup_20.x | bash - && \
    apt-get install -y nodejs

WORKDIR /app/frontend
RUN npm install && npm run build

WORKDIR /app
ENV GRADLE_OPTS="-Xmx512m -Dorg.gradle.daemon=false"
RUN chmod +x gradlew && ./gradlew bootJar --no-daemon -x test

FROM eclipse-temurin:21-jre
WORKDIR /app
COPY --from=builder /app/build/libs/*.jar app.jar

EXPOSE 8080
ENTRYPOINT ["java", "-Xmx512m", "-jar", "app.jar"]
