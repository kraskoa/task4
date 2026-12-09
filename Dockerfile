# ---- Build Stage ----
# Use Maven base image from the Docker Hub
FROM maven:3.8.3-openjdk-11-slim AS build

# Set the current working directory inside the image
WORKDIR /app

# Copy the source code to the container
COPY src /app/src
COPY pom.xml /app

# Package the application
RUN mvn clean install -DskipTests

# ---- Deploy Stage ----
# openjdk:11-jdk-slim was removed from Docker Hub; eclipse-temurin is the maintained replacement
FROM eclipse-temurin:11-jre

# Copy the built JAR from the build stage
COPY --from=build /app/target/thymeleaf-0.0.1-SNAPSHOT.jar /app.jar

# Run as an unprivileged user instead of root
RUN groupadd --system app && useradd --system --gid app --no-create-home app
USER app

# Run the application
ENTRYPOINT ["java", "-jar", "/app.jar"]