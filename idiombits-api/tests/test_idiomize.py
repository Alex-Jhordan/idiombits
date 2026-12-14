import asyncio
import logging
from collections.abc import Iterator
from unittest.mock import AsyncMock, patch

import pytest
from fastapi.testclient import TestClient

from app.main import app
from app.services.idiomizer import (
    InvalidProviderResponse,
    TranslationProviderError,
    _parse_provider_response,
    _safe_provider_message,
)
from app.schemas import IdiomizeGenerationSchema


@pytest.fixture
def client() -> Iterator[TestClient]:
    with TestClient(app) as test_client:
        yield test_client


def test_idiomize_returns_translation(client: TestClient) -> None:
    with patch(
        "app.main.translate_to_idiomatic_english",
        new_callable=AsyncMock,
    ) as translate:
        translate.return_value = "I don't have enough time to finish that today"
        response = client.post(
            "/api/v1/idiomize",
            json={"spanish_phrase": "No me alcanza el tiempo para terminar eso hoy"},
        )

    assert response.status_code == 200
    assert response.json() == {
        "english_phrase": "I don't have enough time to finish that today"
    }
    translate.assert_awaited_once_with(
        "No me alcanza el tiempo para terminar eso hoy"
    )


@pytest.mark.parametrize(
    "payload",
    [
        {},
        {"spanish_phrase": ""},
        {"spanish_phrase": " \t "},
        {"spanish_phrase": "a" * 201},
        {"spanish_phrase": 123},
    ],
)
def test_idiomize_rejects_invalid_input(
    client: TestClient,
    payload: dict[str, object],
) -> None:
    with patch(
        "app.main.translate_to_idiomatic_english",
        new_callable=AsyncMock,
    ) as translate:
        response = client.post("/api/v1/idiomize", json=payload)

    assert response.status_code == 422
    translate.assert_not_awaited()


def test_idiomize_maps_timeout_to_504(client: TestClient) -> None:
    with patch(
        "app.main.translate_to_idiomatic_english",
        new_callable=AsyncMock,
        side_effect=asyncio.TimeoutError,
    ):
        response = client.post(
            "/api/v1/idiomize",
            json={"spanish_phrase": "Tengo sueño"},
        )

    assert response.status_code == 504
    assert response.json() == {"detail": "Translation provider timed out"}


@pytest.mark.parametrize(
    "provider_error",
    [
        TranslationProviderError(
            "provider failed",
            provider_error_type="APIError",
        ),
        InvalidProviderResponse(
            "invalid provider output",
            failure_reason="invalid response schema",
        ),
    ],
)
def test_idiomize_maps_provider_failures_to_502(
    client: TestClient,
    provider_error: Exception,
) -> None:
    with patch(
        "app.main.translate_to_idiomatic_english",
        new_callable=AsyncMock,
        side_effect=provider_error,
    ):
        response = client.post(
            "/api/v1/idiomize",
            json={"spanish_phrase": "Tengo sueño"},
        )

    assert response.status_code == 502


def test_idiomize_logs_provider_error_type_and_status(
    client: TestClient,
    caplog: pytest.LogCaptureFixture,
) -> None:
    error = TranslationProviderError(
        "provider failed",
        provider_status_code=400,
        provider_error_type="APIError",
    )
    caplog.set_level(logging.WARNING, logger="app.main")
    with patch(
        "app.main.translate_to_idiomatic_english",
        new_callable=AsyncMock,
        side_effect=error,
    ):
        response = client.post(
            "/api/v1/idiomize",
            json={"spanish_phrase": "Tengo sueño"},
        )

    assert response.status_code == 502
    assert "provider_error_type=APIError" in caplog.text
    assert "provider_status=400" in caplog.text
    assert "Tengo sueño" not in caplog.text


def test_safe_provider_message_redacts_phrase_and_api_key() -> None:
    class FakeAPIError:
        message = (
            "Invalid request for phrase Tengo sueño; "
            "credential AIza123456789012345678901234567890"
        )

    safe_message = _safe_provider_message(
        FakeAPIError(),
        "Tengo sueño",
        "AIza123456789012345678901234567890",
    )

    assert safe_message is not None
    assert "Invalid request" in safe_message
    assert "Tengo sueño" not in safe_message
    assert "AIza123456789012345678901234567890" not in safe_message
    assert "[REDACTED]" in safe_message


@pytest.mark.parametrize("provider_status", [429, 503])
def test_idiomize_reports_provider_rate_or_capacity_limit(
    client: TestClient,
    provider_status: int,
) -> None:
    error = TranslationProviderError(
        "provider failed",
        provider_status_code=provider_status,
        provider_error_type="APIError",
    )
    with patch(
        "app.main.translate_to_idiomatic_english",
        new_callable=AsyncMock,
        side_effect=error,
    ):
        response = client.post(
            "/api/v1/idiomize",
            json={"spanish_phrase": "Tengo sueño"},
        )

    assert response.status_code == 502
    assert response.json() == {
        "detail": (
            "Translation provider is rate-limited or overloaded; "
            "check API server logs"
        )
    }


def test_idiomize_reports_invalid_provider_response(client: TestClient) -> None:
    with patch(
        "app.main.translate_to_idiomatic_english",
        new_callable=AsyncMock,
        side_effect=InvalidProviderResponse(
            "invalid provider output",
            failure_reason="invalid response schema",
        ),
    ):
        response = client.post(
            "/api/v1/idiomize",
            json={"spanish_phrase": "Tengo sueño"},
        )

    assert response.status_code == 502
    assert response.json() == {
        "detail": "Translation provider returned an invalid response; "
        "check API server logs"
    }


@pytest.mark.parametrize(
    "provider_text",
    [
        None,
        "",
        "not JSON",
        '{"english_phrase": "   "}',
        '{"unexpected": "field"}',
    ],
)
def test_parser_rejects_malformed_provider_output(
    provider_text: str | None,
) -> None:
    with pytest.raises(InvalidProviderResponse):
        _parse_provider_response(provider_text)


def test_generation_schema_omits_unsupported_additional_properties() -> None:
    schema = IdiomizeGenerationSchema.model_json_schema()

    assert "additionalProperties" not in schema


def test_health_is_available_without_provider_call(client: TestClient) -> None:
    with patch(
        "app.main.translate_to_idiomatic_english",
        new_callable=AsyncMock,
    ) as translate:
        response = client.get("/health")

    assert response.status_code == 200
    assert response.json() == {"status": "ok"}
    translate.assert_not_awaited()