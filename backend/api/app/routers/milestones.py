"""Marcos do desenvolvimento: catálogo, situação por bebê e alertas."""
from uuid import UUID

from fastapi import APIRouter, Query

from app import queries
from app.core.deps import Db, get_baby_or_404
from app.schemas.common import MilestoneCategory, MilestoneStatus
from app.schemas.milestones import BabyMilestone, MilestoneAlert, MilestoneCatalog

router = APIRouter(tags=["Marcos"])


@router.get(
    "/milestones",
    response_model=list[MilestoneCatalog],
    summary="Catálogo de marcos",
    description="Lista de marcos (igual para todos os bebês), ordenada pela idade esperada.",
)
def list_catalog(conn: Db, category: MilestoneCategory | None = None):
    return conn.execute(
        """
        select id, title, category, expected_month_min, expected_month_max
        from milestones where (%(c)s::text is null or category = %(c)s)
        order by expected_month_min, expected_month_max, id
        """,
        {"c": category},
    ).fetchall()


@router.get(
    "/babies/{baby_id}/milestones",
    response_model=list[BabyMilestone],
    responses={404: {"description": "Bebê não encontrado"}},
    summary="Marcos do bebê (timeline)",
    description="Todos os marcos do catálogo com a situação deste bebê. "
    "Marcos sem registro vêm com `status = 'pendente'`. "
    "Sugestão de conversão no app: concluido → done, em_desenvolvimento → inProgress, "
    "pendente → todo, atencao → (novo estado de alerta).",
)
def list_baby_milestones(
    baby_id: UUID,
    conn: Db,
    category: MilestoneCategory | None = None,
    status: MilestoneStatus | None = Query(None, description="Filtra por status"),
):
    baby = get_baby_or_404(conn, baby_id)
    return queries.baby_milestones(conn, baby, category, status)


@router.get(
    "/babies/{baby_id}/milestones/alerts",
    response_model=list[MilestoneAlert],
    responses={404: {"description": "Bebê não encontrado"}},
    summary="Marcos possivelmente atrasados",
    description="Marcos cuja faixa já passou (até 2 meses depois) e que não estão concluídos. "
    "Obs.: usa a idade cronológica, mesmo para prematuros.",
)
def list_alerts(baby_id: UUID, conn: Db):
    get_baby_or_404(conn, baby_id)
    return conn.execute(
        """
        select milestone_id, title, expected_month_min, expected_month_max, idade_meses as baby_age_months
        from baby_milestone_alerts where baby_id = %s
        order by expected_month_max, milestone_id
        """,
        [baby_id],
    ).fetchall()
