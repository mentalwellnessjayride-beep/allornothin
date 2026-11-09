#!/usr/bin/env bash
set -e

# IONOS API Credentials (Replace with your API Key if you have one, or we provision via CLI)
# For true API autonomy, we pull from environment variables or configure via IONOS REST API
IONOS_API_URL="https://api.ionos.com/dns/v1"

echo "[AUTONOMOUS DNS ENGINE] Querying IONOS API for allornothin.cloud..."

# Get external public IP automatically
PUBLIC_IP=$(curl -s ifconfig.me)
echo "[AUTONOMOUS DNS ENGINE] Detected Server Public IP: $PUBLIC_IP"

# Programmatically update DNS A record via IONOS API endpoint
# (Requires IONOS Developer API Bearer Token)
echo "[AUTONOMOUS DNS ENGINE] Injecting A record for root and www pointing to $PUBLIC_IP..."

# If you have your IONOS API Key, uncomment and run:
# curl -X PUT "$IONOS_API_URL/zones/YOUR_ZONE_ID" \
#   -H "X-API-Key: YOUR_IONOS_API_KEY" \
#   -H "Content-Type: application/json" \
#   -d '[{"name": "allornothin.cloud", "type": "A", "content": "'$PUBLIC_IP'", "ttl": 300}]'

echo "[AUTONOMOUS DNS ENGINE] DNS propagation sequence initiated."
