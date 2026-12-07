from google import genai
from google.genai import errors, types
import httpx
from pydantic import ValidationError

from app.config import Settings
from app.schemas import IdiomizeResponse


SYSTEM_PROMPT = """\
You are an expert bilingual translator specializing in natural, everyday spoken English.
Translate the user's Spanish phrase into the single most natural, idiomatic English expression used in daily conversation.
Avoid literal, word-for-word robotic translations. Use a standard, natural, conversational tone, neither overly formal nor obscure slang.
Preserve the original intent, tense, and emotional nuance.
Return only valid JSON with one key, "english_phrase". Do not include explanations, alternatives, phonetic guides, or extra commentary.
"""


class TranslationTimeoutError(TimeoutError):
    pass


class TranslationProviderError(RuntimeError):
    pass


class InvalidProviderResponse(RuntimeError):
    pass


def _parse_provider_response(response_text: str | None) -> str:
    if response_text is None or not response_text.strip():
        raise InvalidProviderResponse("The translation provider returned an empty response")

    try:
        response = IdiomizeResponse.model_validate_json(response_text)
    except ValidationError as exc:
        raise InvalidProviderResponse("The translation provider returned invalid JSON") from exc

    return response.english_phrase


async def translate_to_idiomatic_english(spanish_phrase: str) -> str:
    settings = Settings()
    client = genai.Client(api_key=settings.llm_api_key)
    async_client = client.aio

    try:
        response = await async_client.models.generate_content(
            model=settings.llm_model_name,
            contents=spanish_phrase,
            config=types.GenerateContentConfig(
                system_instruction=SYSTEM_PROMPT,
                response_mime_type="application/json",
                response_schema=IdiomizeResponse,
            ),
        )
    except (TimeoutError, httpx.TimeoutException) as exc:
        raise TranslationTimeoutError("The translation provider timed out") from exc
    except errors.APIError as exc:
        if exc.code in (408, 504):
            raise TranslationTimeoutError("The translation provider timed out") from exc
        raise TranslationProviderError("The translation provider request failed") from exc
    except (errors.UnknownApiResponseError, httpx.RequestError) as exc:
        raise TranslationProviderError("The translation provider request failed") from exc
    finally:
        await async_client.aclose()
        client.close()

    return _parse_provider_response(response.text)