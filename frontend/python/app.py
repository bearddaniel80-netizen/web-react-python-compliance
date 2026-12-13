from pathlib import Path

from fastapi import FastAPI, HTTPException
from fastapi.responses import FileResponse
from fastapi.staticfiles import StaticFiles

app = FastAPI(
    title="My React Python Application",
    version="1.0.0"
)

DIST_DIR = Path(__file__).parent / "static" / "dist"


# API endpoints
@app.get("/api/hello")
async def hello():
    return {
        "message": "Hello from Python FastAPI!"
    }


@app.get("/api/status")
async def status():
    return {
        "status": "running"
    }


# Serve compiled React assets
app.mount(
    "/assets",
    StaticFiles(directory=DIST_DIR / "assets"),
    name="assets"
)


# Serve React application
@app.get("/")
async def index():
    return FileResponse(DIST_DIR / "index.html")

@app.get("/feature/{kind}")
async def feature(kind: str):
    return FileResponse(DIST_DIR / "feature" / f"{kind}.html")

@app.get("/format/{kind}")
async def format(kind: str):
    return FileResponse(DIST_DIR / "format" / f"{kind}.html")


# React Router fallback
@app.get("/{path:path}")
async def react_app(path: str):

    file_path = DIST_DIR / path

    if file_path.is_file():
        return FileResponse(file_path)

    # Missing assets should return 404
    if Path(path).suffix:
        raise HTTPException(status_code=404)

    # React handles frontend routes
    return FileResponse(DIST_DIR / "index.html")