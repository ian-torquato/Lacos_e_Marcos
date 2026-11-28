from datetime import date, datetime
from uuid import UUID

from pydantic import BaseModel, Field

from app.schemas.common import MediaType, Visibility


class PersonRef(BaseModel):
    id: UUID
    name: str
    avatar_url: str | None


class MilestoneRef(BaseModel):
    id: int
    title: str
    expected_month_min: int
    expected_month_max: int


class Media(BaseModel):
    id: UUID
    media_type: MediaType
    position: int = Field(description="Ordem dentro da memória (1/3, 2/3...)")
    duration_seconds: int | None = Field(description="Só vídeos")
    url: str = Field(description="GET autenticado que devolve o arquivo")
    thumbnail_url: str | None


class MemorySummary(BaseModel):
    """Card do feed / grade de memórias."""
    id: UUID
    baby_id: UUID
    caption: str | None
    memory_at: datetime
    visibility: Visibility
    author: PersonRef
    milestone: MilestoneRef | None
    media: list[Media]
    likes_count: int
    liked_by_me: bool
    likes_preview: list[PersonRef] = Field(description="Até 3 pessoas que curtiram (avatares do card)")
    comments_count: int


class MemoryPage(BaseModel):
    items: list[MemorySummary]
    total: int
    limit: int
    offset: int


class Comment(BaseModel):
    id: UUID
    author: PersonRef
    body: str
    created_at: datetime
    is_mine: bool


class Share(BaseModel):
    person: PersonRef
    message: str | None
    shared_at: datetime


class MemoryDetail(MemorySummary):
    """Tela de detalhe da memória."""
    likes: list[PersonRef]
    comments: list[Comment]
    shared_with: list[Share] = Field(description="Só aparece preenchido para quem criou a memória")
    is_mine: bool


class AlbumMonth(BaseModel):
    month: date = Field(description="Primeiro dia do mês")
    label: str = Field(description="Ex.: 'Abril de 2024'")
    items: int
