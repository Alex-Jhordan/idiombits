import asyncio
from collections.abc import Iterator
from unittest.mock import AsyncMock, patch

import pytest
from fastapi.testclient import TestClient

from app.main import app
from app.services.idiomizer import (
    InvalidProviderResponse,
    TranslationProviderError,
    _parse_provider_response,
)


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


@pytest.mark.parametrize(
    "provider_error",
    [
        TranslationProviderError("provider failed"),
        InvalidProviderResponse("invalid provider output"),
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


def test_health_is_available_without_provider_call(client: TestClient) -> None:
    with patch(
        "app.main.translate_to_idiomatic_english",
        new_callable=AsyncMock,
    ) as translate:
        response = client.get("/health")

    assert response.status_code == 200
    assert response.json() == {"status": "ok"}
    translate.assert_not_awaited()