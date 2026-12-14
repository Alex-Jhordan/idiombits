import re

from google import genai
from google.genai import errors, types
import httpx
from pydantic import ValidationError

from app.config import Settings
from app.schemas import IdiomizeGenerationSchema, IdiomizeResponse


SYSTEM_PROMPT = """\
You are an expert bilingual translator specializing in natural, everyday spoken English.
Translate the user's Spanish phrase into the single most natural, idiomatic English expression used in daily conversation.
Avoid literal, word-for-word robotic translations. Use a standard, natural, conversational tone, neither overly formal nor obscure slang.
Preserve the original intent, tense, and emotional nuance.
Return only valid JSON with one key, "english_phrase". Do not include explanations, alternatives, phonetic guides, or extra commentary.
"""
GEMINI_API_VERSION = "v1beta"


class TranslationTimeoutError(TimeoutError):
    pass


class TranslationProviderError(RuntimeError):
    def __init__(
        self,
        message: str,
        *,
        provider_status_code: int | None = None,
        provider_error_type: str,
        provider_message: str | None = None,
    ) -> None:
        super().__init__(message)
        self.provider_status_code = provider_status_code
        self.provider_error_type = provider_error_type
        self.provider_message = provider_message


class InvalidProviderResponse(RuntimeError):
    def __init__(self, message: str, *, failure_reason: str) -> None:
        super().__init__(message)
        self.failure_reason = failure_reason


def _parse_provider_response(response_text: str | None) -> str:
    if response_text is None or not response_text.strip():
        raise InvalidProviderResponse(
            "The translation provider returned an empty response",
            failure_reason="empty response",
        )

    try:
        response = IdiomizeResponse.model_validate_json(response_text)
    except ValidationError as exc:
        raise InvalidProviderResponse(
            "The translation provider returned invalid JSON",
            failure_reason="invalid response schema",
        ) from exc

    return response.english_phrase


def _safe_provider_message(
    error: object,
    spanish_phrase: str,
    api_key: str,
) -> str | None:
    message = getattr(error, "message", None)
    if not isinstance(message, str):
        response_json = getattr(error, "response_json", None)
        error_body = (
            response_json.get("error") if isinstance(response_json, dict) else None
        )
        message = (
            error_body.get("message") if isinstance(error_body, dict) else None
        )
    if not isinstance(message, str) or not message.strip():
        return None

    safe_message = message
    if api_key:
        safe_message = safe_message.replace(api_key, "[REDACTED]")
    if spanish_phrase:
        safe_message = safe_message.replace(spanish_phrase, "[phrase redacted]")
    safe_message = re.sub(
        r"AIza[0-9A-Za-z_-]{20,}",
        "[REDACTED]",
        safe_message,
    )
    safe_message = " ".join(safe_message.split())
    return safe_message[:300] or None


async def translate_to_idiomatic_english(spanish_phrase: str) -> str:
    settings = Settings()
    client = genai.Client(
        api_key=settings.llm_api_key,
        http_options=types.HttpOptions(api_version=GEMINI_API_VERSION),
    )
    async_client = client.aio

    try:
        response = await async_client.models.generate_content(
            model=settings.llm_model_name,
            contents=spanish_phrase,
            config=types.GenerateContentConfig(
                system_instruction=SYSTEM_PROMPT,
                response_mime_type="application/json",
                response_schema=IdiomizeGenerationSchema,
            ),
        )
    except (TimeoutError, httpx.TimeoutException) as exc:
        raise TranslationTimeoutError("The translation provider timed out") from exc
    except errors.APIError as exc:
        if exc.code in (408, 504):
            raise TranslationTimeoutError("The translation provider timed out") from exc
        raise TranslationProviderError(
            "The translation provider request failed",
            provider_status_code=exc.code,
            provider_error_type=type(exc).__name__,
            provider_message=_safe_provider_message(
                exc,
                spanish_phrase,
                settings.llm_api_key,
            ),
        ) from exc
    except (errors.UnknownApiResponseError, httpx.RequestError) as exc:
        raise TranslationProviderError(
            "The translation provider request failed",
            provider_error_type=type(exc).__name__,
        ) from exc
    finally:
        await async_client.aclose()
        client.close()

    return _parse_provider_response(response.text)