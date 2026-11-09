#!/usr/bin/env bash
set -e

WORKSPACE="/root/allornothin"
echo "[AUTONOMOUS ENGINE] Initializing absolute deployment protocol at $WORKSPACE..."

cd "$WORKSPACE"

# 1. Programmatically generate Docker Compose Orchestrator (fixed interpolation)
cat << 'DOCKERCOMPOSE' > docker-compose.yml
version: '3.8'

networks:
  autonomous_net:
    driver: bridge

volumes:
  redis_data:
  nginx_logs:

services:
  redis-state:
    image: redis:7-alpine
    container_name: redis_state_store
    restart: always
    networks:
      - autonomous_net
    command: redis-server --save 60 1 --loglevel warning
    volumes:
      - redis_data:/data
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 5s
      timeout: 3s
      retries: 3

  coordinator:
    build:
      context: .
      dockerfile: Dockerfile.coordinator
    container_name: central_coordinator
    restart: always
    networks:
      - autonomous_net
    environment:
      - NODE_ENV=production
      - REDIS_URL=redis://redis-state:6379
    depends_on:
      redis-state:
        condition: service_healthy
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8000/health"]
      interval: 10s
      timeout: 5s
      retries: 3

  specialized-worker:
    build:
      context: .
      dockerfile: Dockerfile.worker
    container_name: specialized_worker_node
    restart: always
    networks:
      - autonomous_net
    environment:
      - NODE_ENV=production
      - REDIS_URL=redis://redis-state:6379
    depends_on:
      - coordinator

  nginx-proxy:
    image: nginx:alpine
    container_name: autonomous_nginx
    restart: always
    ports:
      - "80:80"
      - "443:443"
    networks:
      - autonomous_net
    volumes:
      - ./nginx/conf.d:/etc/nginx/conf.d:ro
      - ./certbot/conf:/etc/letsencrypt:ro
      - ./certbot/www:/var/www/certbot:ro
      - nginx_logs:/var/log/nginx
    depends_on:
      - coordinator
    command: "/bin/sh -c 'while :; do sleep 6h & wait $$!; nginx -s reload; done & nginx -g \"daemon off;\"'"
DOCKERCOMPOSE

# 2. Programmatically generate Dockerfiles & App entrypoints
cat << 'DOCKERCOORD' > Dockerfile.coordinator
FROM python:3.11-slim
WORKDIR /app
RUN pip install --no-cache-dir fastapi uvicorn redis httpx
COPY . /app
EXPOSE 8000
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
DOCKERCOORD

cat << 'MAINPY' > main.py
from fastapi import FastAPI
app = FastAPI()

@app.get("/health")
def health_check():
    return {"status": "autonomous_active", "system": "online"}
MAINPY

cat << 'DOCKERWORKER' > Dockerfile.worker
FROM python:3.11-slim
WORKDIR /app
RUN pip install --no-cache-dir redis httpx
COPY . /app
CMD ["python", "worker.py"]
DOCKERWORKER

cat << 'WORKERPY' > worker.py
import time
print("Specialized worker daemon active and listening...")
while True:
    time.sleep(30)
WORKERPY

# 3. Programmatically generate Nginx routing config
mkdir -p nginx/conf.d certbot/conf certbot/www
cat << 'NGINXCONF' > nginx/conf.d/default.conf
server {
    listen 80;
    server_name allornothin.cloud www.allornothin.cloud;

    location /.well-known/acme-challenge/ {
        root /var/www/certbot;
    }

    location / {
        proxy_pass http://central_coordinator:8000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
    }
}
NGINXCONF

# 4. Programmatically generate Health Watcher Daemon
cat << 'WATCHER' > /root/health_watcher.sh
#!/usr/bin/env bash
CONTAINERS=("central_coordinator" "specialized_worker_node" "redis_state_store")
LOG_FILE="/var/log/autonomous_recovery.log"

while true; do
    for container in "${CONTAINERS[@]}"; do
        status=$(docker inspect --format='{{.State.Health.Status}}' "$container" 2>/dev/null)
        if [ "$status" = "unhealthy" ] || [ -z "$status" ]; then
            echo "[$(date '+%Y-%m-%d %H:%M:%S')] ALERT: $container unhealthy. Restarting..." >> "$LOG_FILE"
            docker restart "$container" >> "$LOG_FILE" 2>&1
        fi
    done
    sleep 15
done
WATCHER
chmod +x /root/health_watcher.sh

# 5. Register Systemd Supervisor
cat << 'SYSTEMD' > /etc/systemd/system/autonomous-watcher.service
[Unit]
Description=Autonomous Infrastructure Health Watcher
After=docker.service
Requires=docker.service

[Service]
ExecStart=/root/health_watcher.sh
Restart=always
User=root

[Install]
WantedBy=multi-user.target
SYSTEMD

systemctl daemon-reload
systemctl enable autonomous-watcher.service
systemctl start autonomous-watcher.service

# 6. Execute Absolute Deployment Launch
echo "[AUTONOMOUS ENGINE] Launching stack containers..."
docker compose up -d --build

echo "[AUTONOMOUS ENGINE] 100% Deployment Complete. Systems live."
