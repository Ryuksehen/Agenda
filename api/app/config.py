import os
from dataclasses import dataclass
from dotenv import load_dotenv

load_dotenv()


@dataclass(frozen=True)
class Settings:
    database_url: str
    port: int
    cors_origins: list[str]
    default_usuario_id: int


def get_settings() -> Settings:
    raw_origins = os.getenv('CORS_ORIGINS', '*').strip()
    origins = (
        ['*']
        if raw_origins == '*' or not raw_origins
        else [item.strip() for item in raw_origins.split(',') if item.strip()]
    )

    return Settings(
        database_url=os.getenv('DATABASE_URL', '').strip(),
        port=int(os.getenv('PORT', '8000')),
        cors_origins=origins,
        default_usuario_id=int(os.getenv('DEFAULT_USUARIO_ID', '1')),
    )
