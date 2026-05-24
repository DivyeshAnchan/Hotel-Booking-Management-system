#!/bin/bash

set -e

FRONTEND_REPO="https://github.com/DivyeshAnchan/Hotel-Booking-Management-system-FE.git"
BACKEND_REPO="https://github.com/DivyeshAnchan/Hotel-Booking-Management-system-BE.git"

FRONTEND_DIR="hotel-frontend"
BACKEND_DIR="hotel-backend"

APP_URL="http://localhost:5173"

check_command() {
  COMMAND_NAME=$1

  if ! command -v "$COMMAND_NAME" > /dev/null 2>&1; then
    echo "$COMMAND_NAME is not installed. Please install it first."
    exit 1
  fi
}

check_docker_access() {
  if ! docker ps > /dev/null 2>&1; then
    echo "Docker is not accessible."
    echo ""
    echo "On Linux, either run:"
    echo "  sudo ./start-hotel-app.sh"
    echo ""
    echo "Or permanently fix Docker permissions:"
    echo "  sudo usermod -aG docker \$USER"
    echo "  logout and login again"
    echo ""
    echo "On Windows/macOS, make sure Docker Desktop is installed and running."
    exit 1
  fi
}

clone_or_pull() {
  REPO_URL=$1
  DIR_NAME=$2

  if [ -d "$DIR_NAME/.git" ]; then
    echo "Updating $DIR_NAME..."
    git -C "$DIR_NAME" pull
  else
    echo "Cloning $DIR_NAME..."
    git clone "$REPO_URL" "$DIR_NAME"
  fi
}

open_browser() {
  if command -v xdg-open > /dev/null 2>&1; then
    xdg-open "$APP_URL" > /dev/null 2>&1 || true
  elif command -v open > /dev/null 2>&1; then
    open "$APP_URL" > /dev/null 2>&1 || true
  elif command -v start > /dev/null 2>&1; then
    start "$APP_URL" > /dev/null 2>&1 || true
  else
    echo "Open manually: $APP_URL"
  fi
}

wait_for_mongo() {
  echo "Waiting for MongoDB to be ready..."

  for i in {1..30}; do
    if docker compose exec -T mongo mongosh --quiet --eval "db.adminCommand('ping').ok" > /dev/null 2>&1; then
      echo "MongoDB is ready."
      return 0
    fi

    echo "MongoDB not ready yet... retry $i/30"
    sleep 2
  done

  echo "MongoDB did not become ready in time."
  docker compose logs mongo
  exit 1
}

wait_for_backend() {
  echo "Waiting for backend to be ready..."

  for i in {1..30}; do
    if curl -fsS "http://localhost:5000" > /dev/null 2>&1; then
      echo "Backend is ready."
      return 0
    fi

    echo "Backend not ready yet... retry $i/30"
    sleep 2
  done

  echo "Backend did not become ready in time."
  docker compose logs backend
  exit 1
}

check_command git
check_command docker
check_docker_access

clone_or_pull "$FRONTEND_REPO" "$FRONTEND_DIR"
clone_or_pull "$BACKEND_REPO" "$BACKEND_DIR"

cat > "$BACKEND_DIR/.env" <<EOF
PORT=5000
MONGO_URI=mongodb://mongo:27017/hotel_booking
JWT_SECRET=hotel_booking_secret
EOF

cat > "$FRONTEND_DIR/.env" <<EOF
VITE_API_BASE_URL=http://localhost:5000/api
EOF

cat > docker-compose.yml <<EOF
services:
  mongo:
    image: mongo:7
    container_name: hotel-mongo
    restart: unless-stopped
    ports:
      - "27018:27017"
    volumes:
      - hotel_mongo_data:/data/db

  backend:
    build:
      context: ./hotel-backend
    container_name: hotel-backend
    restart: unless-stopped
    ports:
      - "5000:5000"
    env_file:
      - ./hotel-backend/.env
    depends_on:
      - mongo

  frontend:
    build:
      context: ./hotel-frontend
    container_name: hotel-frontend
    restart: unless-stopped
    ports:
      - "5173:5173"
    env_file:
      - ./hotel-frontend/.env
    depends_on:
      - backend

volumes:
  hotel_mongo_data:
EOF

echo "Stopping old containers if present..."
docker compose down --remove-orphans || true

echo "Starting application..."
docker compose up -d --build

wait_for_mongo
wait_for_backend

echo "Seeding users..."
docker compose run --rm backend npm run seed:users

echo "Seeding hotels..."
docker compose run --rm backend npm run seed:hotels

echo "Database seeded successfully."

sleep 3

open_browser

echo ""
echo "App started successfully."
echo "Frontend: $APP_URL"
echo "Backend: http://localhost:5000"
echo "MongoDB inside Docker: mongodb://mongo:27017/hotel_booking"
echo "MongoDB from host machine: mongodb://localhost:27018/hotel_booking"