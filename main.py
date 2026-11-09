from fastapi import FastAPI
import os

app = FastAPI(title="All Or Nothin Autonomous Infrastructure", version="1.0.0")

@app.get("/")
async def root():
    return {
        "status": "online",
        "entity": "All Or Nothin LLC",
        "system": "Autonomous Node Infrastructure",
        "node": os.getenv("HOSTNAME", "coordinator-primary")
    }

@app.get("/health")
async def health_check():
    return {"status": "healthy", "service": "operational"}
