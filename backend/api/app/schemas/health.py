"""Vacinas e crescimento."""
from datetime import date
from uuid import UUID

from pydantic import BaseModel, Field

from app.schemas.common import VaccineStatus


class VaccineCatalog(BaseModel):
    id: int
    name: str
    dose_label: str
    recommended_month: int = Field(description="0 = ao nascer")


class BabyVaccine(VaccineCatalog):
    """Item do calendário vacinal do bebê."""
    status: VaccineStatus = Field(
        description="aplicada | atrasada (idade já passou do mês recomendado) | pendente"
    )
    record_id: UUID | None
    applied_on: date | None
    lot: str | None
    place: str | None
    notes: str | None


class GrowthMeasurement(BaseModel):
    """Uma medida de crescimento (pronta para os gráficos)."""
    id: UUID
    measured_at: date
    chronological_age_days: int
    corrected_age_days: int = Field(description="Igual à cronológica se não for prematuro")
    weight_kg: float | None
    length_cm: float | None
    length_for_chart_cm: float | None = Field(description="Comprimento ajustado pela posição da medida (padrão OMS)")
    head_circumference_cm: float | None
    bmi: float | None
    measurement_position: str | None
    weight_for_age_z: float | None = Field(description="Escores-z: ainda não calculados (vêm null)")
    length_for_age_z: float | None
    head_circumference_for_age_z: float | None
    bmi_for_age_z: float | None
