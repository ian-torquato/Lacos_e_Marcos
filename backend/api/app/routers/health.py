"""Vacinas e crescimento."""
from datetime import date
from uuid import UUID

from fastapi import APIRouter, HTTPException, Query

from app import queries
from app.core.deps import Db, get_baby_or_404
from app.schemas.health import BabyVaccine, GrowthMeasurement, VaccineCatalog

router = APIRouter(tags=["Vacinas e crescimento"])

NOT_FOUND = {404: {"description": "Bebê não encontrado"}}


@router.get(
    "/vaccines",
    response_model=list[VaccineCatalog],
    summary="Calendário de vacinas (catálogo)",
)
def list_vaccine_catalog(conn: Db):
    return conn.execute(
        "select id, name, dose_label, recommended_month from vaccines order by recommended_month, name, id"
    ).fetchall()


@router.get(
    "/babies/{baby_id}/vaccines",
    response_model=list[BabyVaccine],
    responses=NOT_FOUND,
    summary="Vacinas do bebê",
    description="Calendário completo com a situação de cada dose: aplicada (com data, lote e local), "
    "atrasada ou pendente.",
)
def list_baby_vaccines(baby_id: UUID, conn: Db):
    return queries.baby_vaccines(conn, get_baby_or_404(conn, baby_id))


@router.get(
    "/babies/{baby_id}/growth",
    response_model=list[GrowthMeasurement],
    responses=NOT_FOUND,
    summary="Histórico de crescimento",
    description="Medidas em ordem de data, com idade cronológica/corrigida, IMC e comprimento "
    "ajustado para o gráfico.",
)
def list_growth(
    baby_id: UUID,
    conn: Db,
    start: date | None = Query(None, alias="from", description="Data inicial (AAAA-MM-DD)"),
    end: date | None = Query(None, alias="to", description="Data final (AAAA-MM-DD)"),
):
    get_baby_or_404(conn, baby_id)
    return queries.growth(conn, baby_id, start, end)


@router.get(
    "/babies/{baby_id}/growth/latest",
    response_model=GrowthMeasurement,
    responses={404: {"description": "Bebê não encontrado ou sem nenhuma medida"}},
    summary="Última medida",
)
def latest_growth(baby_id: UUID, conn: Db):
    get_baby_or_404(conn, baby_id)
    row = queries.latest_growth(conn, baby_id)
    if row is None:
        raise HTTPException(404, "Nenhuma medida registrada")
    return row
