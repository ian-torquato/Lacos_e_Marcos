from datetime import date, datetime
from uuid import UUID

from typing import Literal

from pydantic import BaseModel, Field

from app.schemas.common import AgeWindow, MilestoneCategory, MilestoneStatus


class MilestoneCatalog(BaseModel):
    id: int
    title: str
    category: MilestoneCategory
    expected_month_min: int
    expected_month_max: int


class BabyMilestone(MilestoneCatalog):
    """Marco do catálogo + situação dele para este bebê (timeline de marcos)."""
    status: MilestoneStatus = Field(description="'pendente' = ainda não registrado")
    age_window: AgeWindow = Field(
        description="Faixa esperada em relação à idade atual: já passou, é agora ou ainda vai chegar"
    )
    record_id: UUID | None = Field(description="id em baby_milestones (null se pendente)")
    achieved_on: date | None
    notes: str | None
    registered_by: UUID | None
    registered_by_name: str | None
    registered_at: datetime | None


class MilestoneAlert(BaseModel):
    """Marco possivelmente atrasado: a idade passou da faixa (até 2 meses depois) sem 'concluido'."""
    milestone_id: int
    title: str
    expected_month_min: int
    expected_month_max: int
    baby_age_months: int


# ------------------------------------------------------------------ escrita
# Baseados nos schemas BabyMilestoneCreate / BabyMilestoneUpdate da equipe de banco.

RecordStatus = Literal["concluido", "em_desenvolvimento", "atencao"]


class BabyMilestoneCreate(BaseModel):
    """Registrar um marco para o bebê (tela "Registrar marco")."""
    milestone_id: int = Field(description="id do marco no catálogo (GET /milestones)", examples=[20])
    status: RecordStatus = Field(examples=["concluido"])
    achieved_on: date | None = Field(default=None, description="Se vazio e status = concluido, usa a data de hoje")
    notes: str | None = Field(default=None, max_length=1000)


class BabyMilestoneUpdate(BaseModel):
    """Editar o registro. Mande só os campos que mudaram."""
    status: RecordStatus | None = None
    achieved_on: date | None = None
    notes: str | None = Field(default=None, max_length=1000)
