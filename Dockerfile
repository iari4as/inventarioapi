# syntax=docker/dockerfile:1

# ==========================================
# Stage 1: Build the application
# Official Maven image with Java 17
# ==========================================
FROM maven:3.9-eclipse-temurin-17 AS build

WORKDIR /workspace

# Resolve dependencies first so they are cached in their own layer
COPY pom.xml ./
RUN mvn -B -q dependency:go-offline

# Compile and package the application (tests run in the Jenkins pipeline)
COPY src ./src
RUN mvn -B -q clean package -DskipTests

# ==========================================
# Stage 2: Runtime image
# Official Java 17 JRE (Spring Boot compatible)
# ==========================================
FROM eclipse-temurin:17-jre

# Run the application as a non-root user
RUN groupadd --system spring && useradd --system --gid spring spring

WORKDIR /app

COPY --from=build /workspace/target/*.jar app.jar

RUN chown -R spring:spring /app

USER spring

# Application port
EXPOSE 8080

# Container start command
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
