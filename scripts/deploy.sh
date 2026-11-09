#!/usr/bin/env bash
set -e

echo "[+] Building Sovereign Container..."
docker build -t allornothin-mesh .

echo "[+] Deploying container instance..."
docker stop autonomous_node 2>/dev/null || true
docker rm autonomous_node 2>/dev/null || true
docker run -d --name autonomous_node -p 8000:8000 --restart always allornothin-mesh

echo "[✓] Sovereign mesh node active on port 8000."
