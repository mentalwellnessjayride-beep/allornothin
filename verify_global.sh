#!/bin/bash
echo "=== All Or Nothin LLC Autonomous Infrastructure Status ==="
echo "[*] Checking Docker Container Fleet..."
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

echo -e "\n[*] Testing Local FastAPI Endpoint..."
curl -s http://localhost/ | python3 -m json.tool

echo -e "\n[*] Checking Nginx SSL Configuration..."
docker exec autonomous_nginx nginx -t

echo -e "\n[*] Verifying Certificate Expiration..."
docker run --rm -v /root/allornothin/certbot/conf:/etc/letsencrypt certbot/certbot certificates
