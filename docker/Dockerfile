# Use official Python runtime as base image
FROM python:3.15-slim@sha256:b70a7fb3e60ceaf202ec9643be7d05cfddd334840ec58c54cda64242d743e41d

# Set working directory in container
WORKDIR /app

# Install system dependencies if needed
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates postgresql-client mariadb-client

# Copy requirements file
COPY requirements.txt .

# Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Copy the application files
COPY *.py .
COPY *.sh .

# Make the scripts executable
RUN chmod +x *.py *.sh

# Set the entrypoint
ENTRYPOINT ["python3", "db-user-manager-controller.py"]
