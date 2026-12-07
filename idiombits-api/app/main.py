import asyncio

from fastapi import FastAPI, HTTPException

from app.config import UPSTREAM_TIMEOUT_SECONDS
from app.schemas import IdiomizeRequest, IdiomizeResponse
from app.services.idiomizer import (
    InvalidProviderResponse,
    TranslationProviderError,
    translate_to_idiomatic_english,
)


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
        raise HTTPException(
            status_code=504,
            detail="Translation service temporarily unavailable",
        ) from exc
    except (TranslationProviderError, InvalidProviderResponse) as exc:
        raise HTTPException(
            status_code=502,
            detail="Translation service temporarily unavailable",
        ) from exc

    return IdiomizeResponse(english_phrase=english_phrase)