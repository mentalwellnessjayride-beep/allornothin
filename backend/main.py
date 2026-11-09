from fastapi import FastAPI
import os

app = FastAPI(title="All Or Nothin Sovereign Mesh", version="1.0.0")

@app.get("/health")
async def health_check():
    return {
        "status": "active",
        "mode": "autonomous",
        "ecosystem": "All Or Nothin"
    }

if __name__ == "__main__":
    import uvicorn
    port = int(os.getenv("PORT", 8000))
    uvicorn.run("main:app", host="0.0.0.0", port=port, reload=False)
