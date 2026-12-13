import logging
from collections.abc import Callable

from fastapi import Request, Response
from fastapi.responses import JSONResponse

from utils.fastapi_client import get_fastapi

logger = logging.getLogger("uvicorn.error")


def forward_fastapi(endpoint: str | Callable[[Request], str]):
    async def handler(request: Request) -> Response:
        try:
            path = endpoint(request) if callable(endpoint) else endpoint

            result = await get_fastapi(path)

            # These statuses must not carry a body
            if result.status in (204, 304):
                return Response(status_code=result.status)

            return JSONResponse(result.data, status_code=result.status)

        except Exception:
            logger.exception("Forwarding failed")
            return JSONResponse({"error": "Internal Server Error"}, status_code=500)

    return handler
