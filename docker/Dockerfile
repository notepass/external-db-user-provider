# Use official Python runtime as base image
FROM python:3.11-slim@sha256:7032841967d07aa3353905945dc186901c89b6b319c61425f4439f677a4a8a34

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
