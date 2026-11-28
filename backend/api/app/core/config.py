"""Configurações lidas das variáveis de ambiente (arquivo .env no docker-compose)."""
from functools import lru_cache
from pathlib import Path

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    database_url: str = "postgresql://app:app@localhost:5432/lacos_e_marcos"

    # Troque em produção! Qualquer texto longo e aleatório serve.
    jwt_secret: str = "troque-este-segredo-em-producao"
    jwt_algorithm: str = "HS256"
    jwt_expire_minutes: int = 60 * 24 * 7  # 7 dias

    # Pasta onde ficam as fotos e vídeos (dentro do container: /media)
    media_dir: Path = Path("/media")

    # Origens liberadas para chamar a API pelo navegador (Flutter web).
    # "*" é prático em desenvolvimento.
    cors_origins: list[str] = ["*"]


@lru_cache
def get_settings() -> Settings:
    return Settings()
