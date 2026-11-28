"""Agenda, notificações, orientações e a home."""
from datetime import datetime
from typing import Any
from uuid import UUID

from pydantic import BaseModel, Field

from app.schemas.babies import BabyDetail, Progress
from app.schemas.common import AppointmentKind, NotificationType
from app.schemas.health import BabyVaccine, GrowthMeasurement
from app.schemas.milestones import BabyMilestone


class Appointment(BaseModel):
    id: UUID
    title: str
    kind: AppointmentKind
    scheduled_at: datetime
    notes: str | None
    created_by: UUID | None


class Notification(BaseModel):
    id: UUID
    type: NotificationType
    title: str
    body: str | None
    baby_id: UUID | None
    data: dict[str, Any] = Field(description="Ex.: {'memory_id': ...} ou {'milestone_id': ...}")
    read: bool
    created_at: datetime


class NotificationList(BaseModel):
    items: list[Notification]
    unread_count: int


class ContentCategory(BaseModel):
    id: int
    slug: str
    title: str
    description: str | None
    icon: str | None = Field(description="Nome do ícone (ex.: 'teddy', 'alert')")
    color: str | None = Field(description="Nome da cor (ex.: 'verde')")
    articles_count: int


class ArticleSummary(BaseModel):
    id: UUID
    category_slug: str
    title: str
    summary: str | None
    image_path: str | None
    min_month: int | None
    max_month: int | None


class Article(ArticleSummary):
    body: str
    tips: list[str] = Field(description="'Dicas práticas'")
    created_at: datetime


class DailyTip(BaseModel):
    body: str | None


class Home(BaseModel):
    """Tudo que a home precisa em uma chamada."""
    baby: BabyDetail
    progress: Progress
    next_milestones: list[BabyMilestone] = Field(description="Até 3 marcos da faixa atual ainda não concluídos")
    alerts_count: int
    next_vaccine: BabyVaccine | None
    next_appointment: Appointment | None
    latest_growth: GrowthMeasurement | None
    daily_tip: str | None
    unread_notifications: int
