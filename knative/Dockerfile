# Use a suitable base image (example for Quarkus/Java - adjust based on your app)
FROM registry.access.redhat.com/ubi8/openjdk-17-runtime:latest

# Set working directory
WORKDIR /app

# Copy your application (adjust according to your build output)
COPY target/quarkus-app /app/

# Expose the port your app listens on
EXPOSE 8088

# Run the application
CMD ["java", "-jar", "/app/quarkus-run.jar"]