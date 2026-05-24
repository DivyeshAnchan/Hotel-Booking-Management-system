# Hotel Booking Full Stack Starter

One-command startup script for:

- Frontend
- Backend
- MongoDB

using Docker Compose.

The script:

- clones frontend repo
- clones backend repo
- creates `.env` files
- starts MongoDB
- starts backend
- starts Vite frontend
- opens browser automatically

---

# Requirements

Install:

- Docker Desktop
- Git

Official downloads:

```txt
https://www.docker.com/products/docker-desktop
https://git-scm.com/downloads
```

---

# Project Structure

```txt
project-root/
│
├── start-hotel-app.sh
└── docker-compose.yml (auto generated)
```

---

# Setup

Clone repository:

```bash
git clone YOUR_SCRIPT_REPO_URL
```

```bash
cd hotel-booking-starter
```

---

# Configure Repositories

Open:

```txt
start-hotel-app.sh
```

Replace:

```bash
BACKEND_REPO="YOUR_BACKEND_REPO_URL"
```

with your backend repository.

---

# Make Script Executable

```bash
chmod +x start-hotel-app.sh
```

---

# Run Application

```bash
./start-hotel-app.sh
```

The script will automatically:

- clone/update frontend repo
- clone/update backend repo
- generate `.env` files
- generate `docker-compose.yml`
- start MongoDB
- build backend container
- start frontend Vite server
- open browser

# Docker Permission Issue (Linux)

If you get:

```txt
permission denied while trying to connect to the docker API
```

Run Docker commands using:

```bash
sudo
```

Example:

```bash
sudo docker compose up -d --build
```

or

```bash
sudo ./start-hotel-app.sh
```

---

# Permanent Fix (Recommended)

Add your user to docker group:

```bash
sudo usermod -aG docker $USER
```

Then logout and login again.

Verify:

```bash
docker ps
```

If it works without sudo, permissions are fixed.

---

# Windows Users

Make sure:

- Docker Desktop is installed
- Docker Desktop is running

Official download:

```txt
https://www.docker.com/products/docker-desktop
```

Verify Docker:

```bash
docker ps
```

If Docker is not running, start Docker Desktop first.

---

# Frontend URL

```txt
http://localhost:5173
```

---

# Backend URL

```txt
http://localhost:5000
```

---

# MongoDB URL

```txt
mongodb://localhost:27017/hotel_booking
```

---

# Docker Containers

View running containers:

```bash
docker ps
```

---

# Stop Containers

```bash
docker compose down
```

---

# Restart Containers

```bash
docker compose up -d
```

---

# Rebuild Containers

```bash
docker compose up -d --build
```

---

# Remove Everything

```bash
docker compose down -v
```

This removes:
- containers
- networks
- MongoDB volume data

---

# Notes

Frontend runs using:

```txt
Vite Dev Server
```

Backend runs using:

```txt
Node.js + Express
```

MongoDB runs inside:

```txt
Docker Container
```

---

# Technologies

| Technology | Usage |
|---|---|
| Docker Compose | Container orchestration |
| MongoDB | Database |
| Node.js | Backend |
| React + Vite | Frontend |
| Bash Script | Automated startup |

---

# Supported Platforms

- macOS
- Linux
- WSL (Windows Subsystem for Linux)

Git Bash may also work on Windows.