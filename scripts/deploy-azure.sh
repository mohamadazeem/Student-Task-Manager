#!/usr/bin/env bash

set -euo pipefail

cd /home/azureuser/Student-Task-Manager

echo "Checking deployment configuration..."

test -r .env
test -r backend/.env
test -f docker-compose.azure.yml

echo "Validating Docker Compose..."

docker compose \
  -f docker-compose.yml \
  -f docker-compose.azure.yml \
  config --quiet

echo "Pulling latest application images..."

docker compose \
  -f docker-compose.yml \
  -f docker-compose.azure.yml \
  pull frontend backend

echo "Deploying application..."

docker compose \
  -f docker-compose.yml \
  -f docker-compose.azure.yml \
  up -d --no-build --wait --wait-timeout 120 \
  postgres backend frontend

echo "Checking application health..."

for attempt in $(seq 1 30); do

  if curl -fsS --max-time 5 \
    http://localhost:3000/ > /dev/null; then

    status=$(curl -s --max-time 5 \
      -o /dev/null \
      -w '%{http_code}' \
      http://localhost:3000/api/tasks || true)

    if [ "$status" = "401" ]; then
      echo "Azure deployment successful!"
      exit 0
    fi

  fi

  echo "Waiting for application: attempt $attempt"
  sleep 2

done

echo "Azure health check failed."
exit 1
