from datetime import date, datetime
from uuid import UUID

from pydantic import BaseModel, Field

from app.schemas.common import AccessRole, Relationship


class BabyPermissions(BaseModel):
    """O que o usuário logado pode fazer com este bebê (use para mostrar/esconder botões)."""
    can_edit_records: bool = Field(description="Registrar marcos, vacinas, medidas, memórias (admin e editor)")
    can_edit_baby: bool = Field(description="Alterar dados do bebê e configurações (só admin)")
    can_invite: bool = Field(description="Convidar e gerenciar cuidadores (só admin)")
    can_delete_baby: bool = Field(description="Excluir o bebê (só admin)")


class BabyAge(BaseModel):
    months: int = Field(description="Meses completos (idade cronológica)")
    text: str = Field(description="Ex.: '7 meses e 12 dias'")
    corrected_months: int | None = Field(description="Idade corrigida em meses; só para prematuros (< 37 semanas)")
    corrected_text: str | None


class BabySummary(BaseModel):
    """Item da lista de bebês (tela de seleção de perfil)."""
    id: UUID
    name: str
    birth_date: date
    sex: str | None
    photo_url: str | None
    age: BabyAge
    my_relationship: Relationship = Field(description="Meu vínculo com o bebê")
    my_access_role: AccessRole = Field(description="Meu nível de acesso")


class BabyDetail(BabySummary):
    """Dados completos do bebê (tela "Informações da criança")."""
    gestational_age_weeks: int | None
    gestational_age_days: int | None
    is_premature: bool
    created_by: UUID | None
    created_at: datetime
    my_notifications_enabled: bool
    permissions: BabyPermissions


class Caregiver(BaseModel):
    profile_id: UUID
    name: str
    email: str | None
    phone: str | None
    avatar_url: str | None
    relationship: Relationship
    access_role: AccessRole
    is_primary: bool = Field(description="Quem cadastrou o bebê (responsável principal)")
    is_me: bool
    joined_at: datetime


class Progress(BaseModel):
    """Resumo dos marcos (card "65% dos marcos alcançados")."""
    concluidos: int
    em_desenvolvimento: int
    atencao: int
    total_marcos: int = Field(description="Total de marcos no catálogo")
    percentual: float = Field(description="concluidos / total_marcos * 100")
    esperados_ate_idade: int = Field(description="Marcos cuja faixa já começou na idade atual")
    percentual_esperados: float = Field(description="concluidos / esperados_ate_idade * 100 (alternativa ao percentual)")


# ------------------------------------------------------------------ escrita
# Baseados nos schemas BabyCreate / BabyUpdate feitos pela equipe de banco,
# com os campos que a função create_baby e o rascunho do banco exigem.

class BabyCreate(BaseModel):
    """Cadastrar uma criança. Quem cadastra vira admin (responsável principal)."""
    name: str = Field(min_length=1, max_length=120, examples=["Marcos Vinicius"])
    birth_date: date = Field(examples=["2026-04-15"])
    photo_url: str | None = None
    relationship: Relationship = Field(description="Seu vínculo com a criança", examples=["mae"])
    sex: str | None = Field(default=None, examples=["masculino"])
    gestational_age_weeks: int | None = Field(default=None, ge=20, le=45, description="Semanas de gestação ao nascer")
    gestational_age_days: int | None = Field(default=None, ge=0, le=6)


class BabyUpdate(BaseModel):
    """Editar dados da criança. Mande só os campos que mudaram."""
    name: str | None = Field(default=None, min_length=1, max_length=120)
    birth_date: date | None = None
    photo_url: str | None = None
    sex: str | None = None
    gestational_age_weeks: int | None = Field(default=None, ge=20, le=45)
    gestational_age_days: int | None = Field(default=None, ge=0, le=6)
