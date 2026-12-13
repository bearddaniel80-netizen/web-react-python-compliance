import logging
import os
from dataclasses import dataclass
from pathlib import Path
from typing import Any

import httpx
from fastapi import UploadFile

logger = logging.getLogger("uvicorn.error")

MAX_UPLOAD_SIZE = 100 * 1024 * 1024


def read_secret(name: str) -> str:
    path = Path("/run/secrets") / name

    try:
        return path.read_text(encoding="utf-8").strip()
    except OSError as err:
        logger.error("Could not read secret: %s", path)
        raise SystemExit(1) from err


FASTAPI_URL = os.environ["FASTAPI_URL"]
FASTAPI_INTERNAL_KEY = read_secret("fastapi_internal_key")

# Node's fetch follows redirects and waits ~300s; httpx by default does neither
client = httpx.AsyncClient(follow_redirects=True, timeout=300.0, trust_env=False)


@dataclass
class FastapiResult:
    status: int
    ok: bool
    data: Any


async def close_client() -> None:
    await client.aclose()


async def _request(
    method: str,
    path: str,
    body: Any = None,
    headers: dict[str, str] | None = None,
) -> FastapiResult:
    response = await client.request(
        method,
        f"{FASTAPI_URL}{path}",
        headers={
            "X-Internal-Key": FASTAPI_INTERNAL_KEY,
            "Accept": "application/json",
            **(headers or {}),
        },
        json=body,  # sets Content-Type: application/json when not None
    )

    return _parse_response(response)


async def get_fastapi(
    path: str, *, body: Any = None, headers: dict[str, str] | None = None
) -> FastapiResult:
    return await _request("GET", path, body, headers)


async def post_fastapi(
    path: str, *, body: Any = None, headers: dict[str, str] | None = None
) -> FastapiResult:
    return await _request("POST", path, body, headers)


async def upload_to_fastapi(
    path: str, file: UploadFile, fields: dict[str, Any] | None = None
) -> FastapiResult:
    # Metadata only, as in the Node version: file contents are not sent
    body = {
        "filename": file.filename,
        "content_type": file.content_type,
        **(fields or {}),
    }

    return await post_fastapi(path, body=body)


def _parse_response(response: httpx.Response) -> FastapiResult:
    if "application/json" in response.headers.get("content-type", ""):
        data = response.json()
    else:
        data = response.text

    return FastapiResult(status=response.status_code, ok=response.is_success, data=data)
