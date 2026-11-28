"""Bebês: CRUD, cuidadores, progresso e home."""
from datetime import date
from uuid import UUID

from fastapi import APIRouter, HTTPException, Response, status

from app import queries
from app.core.deps import Db, get_baby_or_404, require_role
from app.schemas.babies import BabyCreate, BabyDetail, BabySummary, BabyUpdate, Caregiver, Progress
from app.schemas.misc import Home

router = APIRouter(prefix="/babies", tags=["Bebês"])

NOT_FOUND = {404: {"description": "Bebê não existe ou você não acompanha este bebê"}}
ADMIN_ONLY = {**NOT_FOUND, 403: {"description": "Só o admin do bebê pode fazer isso"}}

# Colunas que podem ser alteradas pelo PUT (evita montar SQL com nomes vindos do usuário)
EDITABLE = ("name", "birth_date", "photo_url", "sex", "gestational_age_weeks", "gestational_age_days")


def _check_birth_date(d: date | None) -> None:
    if d is not None and d > date.today():
        raise HTTPException(422, "Data de nascimento não pode estar no futuro")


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


# ===================================================================== escrita

@router.post(
    "",
    response_model=BabyDetail,
    status_code=status.HTTP_201_CREATED,
    summary="Cadastrar uma criança",
    description="Cria o bebê e vincula o usuário logado como **admin** (responsável principal), "
    "com o vínculo informado em `relationship`. Retorna os dados completos, iguais ao GET.",
)
def create_baby(body: BabyCreate, conn: Db):
    _check_birth_date(body.birth_date)
    baby_id = conn.execute(
        "select create_baby(%s, %s, %s) as id",
        [body.name.strip(), body.birth_date, body.relationship],
    ).fetchone()["id"]
    conn.execute(
        """
        update babies set photo_url = %s, sex = %s, gestational_age_weeks = %s, gestational_age_days = %s
        where id = %s
        """,
        [body.photo_url, body.sex, body.gestational_age_weeks, body.gestational_age_days, baby_id],
    )
    return queries.baby_detail(get_baby_or_404(conn, baby_id))


@router.put(
    "/{baby_id}",
    response_model=BabyDetail,
    responses=ADMIN_ONLY,
    summary="Editar dados da criança",
    description="Atualiza só os campos enviados (os outros continuam iguais). "
    "Para apagar a foto ou a idade gestacional, envie o campo com `null`. Só **admin**.",
)
def update_baby(baby_id: UUID, body: BabyUpdate, conn: Db):
    baby = get_baby_or_404(conn, baby_id)
    require_role(baby, "admin")
    changes = body.model_dump(exclude_unset=True)
    for required in ("name", "birth_date"):
        if required in changes and changes[required] is None:
            raise HTTPException(422, f"O campo '{required}' não pode ficar vazio")
    _check_birth_date(changes.get("birth_date"))
    if "name" in changes:
        changes["name"] = changes["name"].strip()
    fields = [f for f in EDITABLE if f in changes]
    if fields:
        sets = ", ".join(f"{f} = %({f})s" for f in fields)
        conn.execute(f"update babies set {sets} where id = %(id)s", {**changes, "id": baby_id})
    return queries.baby_detail(get_baby_or_404(conn, baby_id))


@router.delete(
    "/{baby_id}",
    status_code=status.HTTP_204_NO_CONTENT,
    responses=ADMIN_ONLY,
    summary="Excluir uma criança",
    description="Exclui o bebê **e tudo que pertence a ele**: vínculos com cuidadores, convites, "
    "marcos registrados, vacinas, medidas, memórias (com mídias, curtidas e comentários), agenda "
    "e notificações. Os catálogos e os perfis dos cuidadores não são afetados. "
    "Não tem volta: o app deve pedir confirmação antes. Só **admin**.",
)
def delete_baby(baby_id: UUID, conn: Db):
    baby = get_baby_or_404(conn, baby_id)
    require_role(baby, "admin")
    conn.execute("delete from babies where id = %s", [baby_id])
    return Response(status_code=status.HTTP_204_NO_CONTENT)
