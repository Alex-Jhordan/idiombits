import asyncio
import logging

from fastapi import FastAPI, HTTPException

from app.config import UPSTREAM_TIMEOUT_SECONDS
from app.schemas import IdiomizeRequest, IdiomizeResponse
from app.services.idiomizer import (
    InvalidProviderResponse,
    TranslationProviderError,
    translate_to_idiomatic_english,
)

logger = logging.getLogger(__name__)

app = FastAPI()


@app.get("/health")
async def health() -> dict[str, str]:
    return {"status": "ok"}


@app.post("/api/v1/idiomize", response_model=IdiomizeResponse)
async def idiomize(request: IdiomizeRequest) -> IdiomizeResponse:
    try:
        english_phrase = await asyncio.wait_for(
            translate_to_idiomatic_english(request.spanish_phrase),
            timeout=UPSTREAM_TIMEOUT_SECONDS,
        )
    except TimeoutError as exc:
        logger.warning("Translation provider request timed out")
        raise HTTPException(
            status_code=504,
            detail="Translation provider timed out",
        ) from exc
    except TranslationProviderError as exc:
        provider_status = exc.provider_status_code
        if provider_status in (429, 503):
            logger.warning(
                "Translation provider rejected request due to rate or capacity "
                "limits (provider_error_type=%s provider_status=%s "
                "provider_message=%s)",
                exc.provider_error_type,
                provider_status,
                exc.provider_message or "unavailable",
            )
            detail = (
                "Translation provider is rate-limited or overloaded; "
                "check API server logs"
            )
        else:
            logger.warning(
                "Translation provider request failed "
                "(provider_error_type=%s provider_status=%s "
                "provider_message=%s)",
                exc.provider_error_type,
                provider_status,
                exc.provider_message or "unavailable",
            )
            detail = (
                "Translation provider request failed; check API server logs"
            )
        raise HTTPException(status_code=502, detail=detail) from exc
    except InvalidProviderResponse as exc:
        logger.warning(
            "Translation provider returned an invalid response "
            "(failure_reason=%s)",
            exc.failure_reason,
        )
        raise HTTPException(
            status_code=502,
            detail=(
                "Translation provider returned an invalid response; "
                "check API server logs"
            ),
        ) from exc

    return IdiomizeResponse(english_phrase=english_phrase)