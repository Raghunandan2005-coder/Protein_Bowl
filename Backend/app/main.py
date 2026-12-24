
from fastapi import FastAPI

app = FastAPI(
    title="Protein Bowl API",
    description="Backend API for the Protein Bowl food ordering platform",
    version="1.0.0",
)


@app.get("/")
def root():
    return {
        "message": "Welcome to Protein Bowl API",
        "status": "running",
    }


@app.get("/health")
def health_check():
    return {
        "status": "healthy",
        "application": "Protein Bowl",
    }
