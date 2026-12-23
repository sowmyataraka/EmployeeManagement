# Stage 1: Build the application
# FROM maven:3.9-eclipse-temurin-17 AS build

# WORKDIR /app

# # Copy Maven configuration
# COPY pom.xml .

# # Download dependencies
# RUN mvn dependency:go-offline

# # Copy application source code
# COPY src ./src

# # Build executable JAR
# RUN mvn clean package -DskipTests

# # Stage 2: Run the application
# FROM eclipse-temurin:17-jre

# WORKDIR /app

# COPY --from=build /app/target/*.jar app.jar

# EXPOSE 8080

# ENTRYPOINT ["java", "-jar", "app.jar"]



# Stage 1: Build using Java 21
FROM maven:3.9.9-eclipse-temurin-21 AS build

WORKDIR /app

COPY pom.xml .
RUN mvn dependency:go-offline

COPY src ./src

# Verify Java version and build
RUN java -version && mvn -version && mvn clean package -DskipTests

# Stage 2: Run using Java 21
FROM eclipse-temurin:21-jre

WORKDIR /app

COPY --from=build /app/target/*.jar app.jar

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]
