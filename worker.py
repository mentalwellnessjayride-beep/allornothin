import time
import os
import redis

REDIS_HOST = os.getenv("REDIS_HOST", "redis_state_store")
r = redis.Redis(host=REDIS_HOST, port=6379, decode_responses=True)

print("[*] Specialized Worker Node online. Initializing autonomous task loop...")

while True:
    try:
        r.ping()
        # Process background queue items or system telemetry sync
        time.sleep(10)
    except Exception as e:
        print(f"[!] Worker state sync waiting: {e}")
        time.sleep(5)
