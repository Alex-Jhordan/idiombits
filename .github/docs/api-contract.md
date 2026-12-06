# API Contract

## 1. Overview
The locally run backend exposes a single stateless REST endpoint that receives a Spanish phrase and returns its natural, everyday English adaptation.

The backend uses Google's Gemini model `gemini-3-flash-preview`. Its API key is read from the backend's local environment and is never shipped in the Android app.

- **Base URL:** Local FastAPI service at `/api/v1`; the app's development configuration supplies the host address.
- **Content-Type:** `application/json`
- **Authentication:** None (local service)

## 2. Endpoints

### `POST /idiomize`
Translates and adapts a Spanish phrase into natural, colloquial/everyday English.

#### Request Body
```json
{
  "spanish_phrase": "No me alcanza el tiempo para terminar eso hoy"
}
```

| Field | Type | Required | Constraints |
| :--- | :--- | :--- | :--- |
| `spanish_phrase` | `string` | Yes | Min length after trimming: `1` char, Max length: `200` chars |

#### Success Response (`200 OK`)
```json
{
  "english_phrase": "I don't have enough time to finish that today"
}
```

| Field | Type | Description |
| :--- | :--- | :--- |
| `english_phrase` | `string` | Single optimal everyday English translation (no extra notes) |

#### Error Responses
- **`422 Unprocessable Entity`:** Input text is empty or whitespace-only, exceeds 200 characters, or has invalid JSON structure.
- **`502 Bad Gateway`:** Upstream LLM provider failed or returned an unparseable response.
- **`504 Gateway Timeout`:** Upstream LLM provider exceeded the 8-second processing limit.

```json
{
  "detail": "Translation service temporarily unavailable"
}
```

## 3. Backend System Prompt Specification
The FastAPI service must enforce structured output (JSON mode) with the following system instruction:

```text
You are an expert bilingual translator specializing in natural, everyday spoken English.
Your task is to translate the user's Spanish phrase into the single most natural, idiomatic English expression used in daily conversation.

Rules:
1. Avoid literal, word-for-word robotic translations.
2. Use a standard, natural, conversational tone (neither overly formal nor obscure slang).
3. Return ONLY valid JSON with a single key "english_phrase". Do not include explanations, alternatives, phonetic guides, or extra commentary.
4. Preserve the original intent, tense, and emotional nuance of the Spanish input.
```

