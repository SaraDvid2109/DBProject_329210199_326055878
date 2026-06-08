from functools import lru_cache
from pathlib import Path

from pydantic_settings import BaseSettings, SettingsConfigDict

# Load .env from DBProject root, Stage 5, or backend folder
_ROOT = Path(__file__).resolve().parents[3]
_ENV_CANDIDATES = [
    _ROOT / ".env",
    Path(__file__).resolve().parents[2] / ".env",
    Path(__file__).resolve().parents[1] / ".env",
]


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=[str(p) for p in _ENV_CANDIDATES if p.exists()],
        env_file_encoding="utf-8",
        extra="ignore",
    )

    db_name: str = "clothing_store_db"
    db_user: str = "postgres"
    db_password: str = ""
    db_host: str = "localhost"
    db_port: int = 5432

    app_username: str = "admin"
    app_password: str = "clothohub2025"
    jwt_secret: str = "clothohub-dev-secret-change-in-production"
    jwt_expire_minutes: int = 480

    @property
    def database_url(self) -> str:
        return (
            f"postgresql://{self.db_user}:{self.db_password}"
            f"@{self.db_host}:{self.db_port}/{self.db_name}"
        )


@lru_cache
def get_settings() -> Settings:
    return Settings()
