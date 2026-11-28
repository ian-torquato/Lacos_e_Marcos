"""Bebês: lista, dados, cuidadores, progresso e home."""
from uuid import UUID

from fastapi import APIRouter

from app import queries
from app.core.deps import Db, get_baby_or_404
from app.schemas.babies import BabyDetail, BabySummary, Caregiver, Progress
from app.schemas.misc import Home

router = APIRouter(prefix="/babies", tags=["Bebês"])

NOT_FOUND = {404: {"description": "Bebê não existe ou você não acompanha este bebê"}}


@router.get(
    "",
    response_model=list[BabySummary],
    summary="Listar meus bebês",
    description="Bebês que o usuário logado acompanha, com idade e o vínculo dele. "
    "Lista vazia = usuário ainda não criou nem foi convidado para nenhum bebê.",
)
def list_babies(conn: Db):
    rows = conn.execute(
        """
        select b.*, c.relationship as my_relationship, c.access_role as my_access_role
        from babies b
        join baby_caregivers c on c.baby_id = b.id and c.profile_id = auth.uid()
        order by c.joined_at, b.name
        """
    ).fetchall()
    return [queries.baby_summary(r) for r in rows]


@router.get(
    "/{baby_id}",
    response_model=BabyDetail,
    responses=NOT_FOUND,
    summary="Dados da criança",
    description="Dados completos do bebê, idade (cronológica e corrigida, se prematuro) "
    "e o que o usuário logado pode fazer (`permissions`).",
)
def get_baby(baby_id: UUID, conn: Db):
    return queries.baby_detail(get_baby_or_404(conn, baby_id))


@router.get(
    "/{baby_id}/home",
    response_model=Home,
    responses=NOT_FOUND,
    summary="Home do bebê (tudo em uma chamada)",
    description="Bebê, progresso, próximos marcos, nº de alertas, próxima vacina, "
    "próximo compromisso, última medida, dica do dia e notificações não lidas.",
)
def get_home(baby_id: UUID, conn: Db):
    baby = get_baby_or_404(conn, baby_id)
    milestones = queries.baby_milestones(conn, baby)
    next_milestones = [
        m for m in milestones if m["age_window"] == "atual" and m["status"] != "concluido"
    ][:3]
    vaccines = queries.baby_vaccines(conn, baby)
    next_vaccine = next((v for v in vaccines if v["status"] != "aplicada"), None)
    alerts = conn.execute(
        "select count(*) as n from baby_milestone_alerts where baby_id = %s", [baby_id]
    ).fetchone()["n"]
    return {
        "baby": queries.baby_detail(baby),
        "progress": queries.progress(conn, baby_id),
        "next_milestones": next_milestones,
        "alerts_count": alerts,
        "next_vaccine": next_vaccine,
        "next_appointment": queries.next_appointment(conn, baby_id),
        "latest_growth": queries.latest_growth(conn, baby_id),
        "daily_tip": conn.execute("select get_daily_tip() as t").fetchone()["t"],
        "unread_notifications": queries.unread_notifications(conn),
    }


@router.get(
    "/{baby_id}/caregivers",
    response_model=list[Caregiver],
    responses=NOT_FOUND,
    summary="Cuidadores do bebê",
    description="Todos que acompanham o bebê (tela Cuidadores). O responsável principal vem primeiro.",
)
def list_caregivers(baby_id: UUID, conn: Db):
    baby = get_baby_or_404(conn, baby_id)
    return conn.execute(
        """
        select c.profile_id, p.name, cc.email, p.phone, p.avatar_url,
               c.relationship, c.access_role, c.joined_at,
               (c.profile_id = %(creator)s) as is_primary,
               (c.profile_id = auth.uid()) as is_me
        from baby_caregivers c
        join profiles p on p.id = c.profile_id
        left join caregiver_contacts(%(baby)s) cc on cc.profile_id = c.profile_id
        where c.baby_id = %(baby)s
        order by (c.profile_id = %(creator)s) desc,
                 case c.access_role when 'admin' then 1 when 'editor' then 2 else 3 end,
                 p.name
        """,
        {"baby": baby_id, "creator": baby["created_by"]},
    ).fetchall()


@router.get(
    "/{baby_id}/progress",
    response_model=Progress,
    responses=NOT_FOUND,
    summary="Progresso dos marcos",
    description="Contagem por status e percentuais. Há dois percentuais porque as telas "
    "mostram denominadores diferentes ('8/16' e '11 de 25'): o time escolhe qual usar.",
)
def get_progress(baby_id: UUID, conn: Db):
    get_baby_or_404(conn, baby_id)
    return queries.progress(conn, baby_id)
