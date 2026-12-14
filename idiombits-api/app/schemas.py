from pydantic import BaseModel, ConfigDict, Field, field_validator


class IdiomizeRequest(BaseModel):
    spanish_phrase: str = Field(..., min_length=1, max_length=200)

    @field_validator("spanish_phrase")
    @classmethod
    def strip_spanish_phrase(cls, value: str) -> str:
        phrase = value.strip()
        if not phrase:
            raise ValueError("spanish_phrase must not be blank")
        return phrase


class IdiomizeResponse(BaseModel):
    model_config = ConfigDict(extra="forbid")

    english_phrase: str = Field(min_length=1)

    @field_validator("english_phrase")
    @classmethod
    def strip_english_phrase(cls, value: str) -> str:
        phrase = value.strip()
        if not phrase:
            raise ValueError("english_phrase must not be blank")
        return phrase


class IdiomizeGenerationSchema(BaseModel):
    english_phrase: str = Field(min_length=1)