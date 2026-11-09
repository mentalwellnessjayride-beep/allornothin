#!/bin/bash
echo "=== All Or Nothin LLC Autonomous Self-Healing Gateway ==="

# Check if autonomous_nginx is restarting or down
if [ -z "$(docker ps -q -f name=autonomous_nginx -f status=running)" ]; then
    echo "[!] Nginx gateway is down. Inspecting logs..."
    docker logs autonomous_nginx --tail 20
    
    echo "[*] Re-verifying Nginx configuration syntax..."
    docker run --rm -v /root/allornothin/nginx/nginx.conf:/etc/nginx/nginx.conf:ro nginx:alpine nginx -t
    
    echo "[*] Forcing clean restart of Nginx gateway..."
    docker compose up -d --force-recreate autonomous_nginx
fi

echo "[*] Fleet Status Summary:"
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
