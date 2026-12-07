from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
    )

    llm_api_key: str
    llm_model_name: str = "gemini-3-flash-preview"


UPSTREAM_TIMEOUT_SECONDS = 8