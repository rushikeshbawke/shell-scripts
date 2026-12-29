#!/bin/bash


set -Eeuo pipefail

APP_DIR="/opt/myapp"
IMAGE_NAME="myapp:latest"

error_exit() {
    echo "ERROR: $1" >&2
    exit 1
}

echo "Starting deployment..."

# Step 1: Check application directory
if [ ! -d "$APP_DIR" ]; then
    error_exit "Application directory not found"
fi

# Step 2: Change directory
cd "$APP_DIR" || error_exit "Cannot access application directory"

# Step 3: Update code
echo "Pulling latest code..."

git pull --ff-only || error_exit "Git pull failed"

# Step 4: Build Docker image
echo "Building Docker image..."

docker build -t "$IMAGE_NAME" . || error_exit "Docker build failed"

# Step 5: Start application container
echo "Starting container..."

docker run -d --name myapp-new "$IMAGE_NAME" \
    || error_exit "Container creation failed"

echo "Deployment commands completed successfully!"