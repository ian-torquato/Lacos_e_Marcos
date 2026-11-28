"""Marcos do desenvolvimento: catálogo, CRUD dos registros por bebê e alertas."""
from datetime import date
from uuid import UUID

from fastapi import APIRouter, HTTPException, Query, Response, status as http

from app import queries
from app.core.deps import Db, get_baby_or_404, require_role
from app.schemas.common import MilestoneCategory, MilestoneStatus
from app.schemas.milestones import (
    BabyMilestone,
    BabyMilestoneCreate,
    BabyMilestoneUpdate,
    MilestoneAlert,
    MilestoneCatalog,
)

router = APIRouter(tags=["Marcos"])

EDITORS = ("admin", "editor")
WRITE_ERRORS = {
    403: {"description": "Seu acesso a este bebê é só de visualização"},
    404: {"description": "Bebê, marco do catálogo ou registro não encontrado"},
}


def _check_achieved_on(baby: dict, d: date | None) -> None:
    if d is None:
        return
    if d > date.today():
        raise HTTPException(422, "A data do marco não pode estar no futuro")
    if d < baby["birth_date"]:
        raise HTTPException(422, "A data do marco não pode ser anterior ao nascimento")


def _one(conn, baby: dict, milestone_id: int) -> dict:
    rows = queries.baby_milestones(conn, baby, milestone_id=milestone_id)
    if not rows:
        raise HTTPException(404, "Marco não existe no catálogo")
    return rows[0]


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


# ===================================================================== CRUD
# Os registros são identificados pelo id do marco no CATÁLOGO (milestone_id):
# cada bebê tem no máximo um registro por marco, e o app já conhece esses ids.

@router.get(
    "/babies/{baby_id}/milestones/{milestone_id}",
    response_model=BabyMilestone,
    responses={404: {"description": "Bebê ou marco não encontrado"}},
    summary="Consultar um marco do bebê",
    description="Mesmo formato de um item da timeline. Sem registro, vem `status = 'pendente'`.",
)
def get_baby_milestone(baby_id: UUID, milestone_id: int, conn: Db):
    return _one(conn, get_baby_or_404(conn, baby_id), milestone_id)


@router.post(
    "/babies/{baby_id}/milestones",
    response_model=BabyMilestone,
    status_code=http.HTTP_201_CREATED,
    responses={**WRITE_ERRORS, 409: {"description": "Este marco já foi registrado para o bebê (use PUT)"}},
    summary="Registrar um marco",
    description="Registra um marco do catálogo para o bebê. Se `status = 'concluido'` e "
    "`achieved_on` não vier, usa a data de hoje. Só **admin** e **editor**.",
)
def create_baby_milestone(baby_id: UUID, body: BabyMilestoneCreate, conn: Db):
    baby = get_baby_or_404(conn, baby_id)
    require_role(baby, *EDITORS)
    _one(conn, baby, body.milestone_id)  # 404 se o marco não existir no catálogo
    achieved = body.achieved_on
    if achieved is None and body.status == "concluido":
        achieved = date.today()
    _check_achieved_on(baby, achieved)
    exists = conn.execute(
        "select 1 from baby_milestones where baby_id = %s and milestone_id = %s",
        [baby_id, body.milestone_id],
    ).fetchone()
    if exists:
        raise HTTPException(409, "Este marco já foi registrado para o bebê. Use PUT para editar.")
    conn.execute(
        """
        insert into baby_milestones (baby_id, milestone_id, status, achieved_on, notes, registered_by)
        values (%s, %s, %s, %s, %s, auth.uid())
        """,
        [baby_id, body.milestone_id, body.status, achieved, body.notes],
    )
    return _one(conn, baby, body.milestone_id)


@router.put(
    "/babies/{baby_id}/milestones/{milestone_id}",
    response_model=BabyMilestone,
    responses=WRITE_ERRORS,
    summary="Editar o registro de um marco",
    description="Atualiza só os campos enviados. Mudar para `concluido` sem data usa a de hoje; "
    "sair de `concluido` limpa a data (a menos que `achieved_on` seja enviado). "
    "Só **admin** e **editor**.",
)
def update_baby_milestone(baby_id: UUID, milestone_id: int, body: BabyMilestoneUpdate, conn: Db):
    baby = get_baby_or_404(conn, baby_id)
    require_role(baby, *EDITORS)
    current = _one(conn, baby, milestone_id)
    if current["record_id"] is None:
        raise HTTPException(404, "Este marco ainda não foi registrado para o bebê. Use POST.")
    changes = body.model_dump(exclude_unset=True)
    if "status" in changes and changes["status"] is None:
        raise HTTPException(422, "O campo 'status' não pode ficar vazio")
    new_status = changes.get("status", current["status"])
    if "achieved_on" not in changes and "status" in changes:
        if new_status == "concluido" and current["achieved_on"] is None:
            changes["achieved_on"] = date.today()
        elif new_status != "concluido":
            changes["achieved_on"] = None
    _check_achieved_on(baby, changes.get("achieved_on"))
    fields = [f for f in ("status", "achieved_on", "notes") if f in changes]
    if fields:
        sets = ", ".join(f"{f} = %({f})s" for f in fields)
        conn.execute(
            f"update baby_milestones set {sets}, registered_by = auth.uid() where id = %(id)s",
            {**changes, "id": current["record_id"]},
        )
    return _one(conn, baby, milestone_id)


@router.delete(
    "/babies/{baby_id}/milestones/{milestone_id}",
    status_code=http.HTTP_204_NO_CONTENT,
    responses={
        **WRITE_ERRORS,
        409: {"description": "Há fotos/vídeos ligados a este registro; use ?force=true para apagar junto"},
    },
    summary="Excluir o registro de um marco",
    description="Apaga o registro e o marco volta a ficar **pendente** (o catálogo não muda). "
    "As memórias ligadas ao marco continuam existindo. Fotos/vídeos ligados diretamente ao "
    "registro seriam apagados junto, por isso a API recusa (409) a menos que venha `force=true`. "
    "Só **admin** e **editor**.",
)
def delete_baby_milestone(
    baby_id: UUID,
    milestone_id: int,
    conn: Db,
    force: bool = Query(False, description="Apagar também as mídias ligadas ao registro"),
):
    baby = get_baby_or_404(conn, baby_id)
    require_role(baby, *EDITORS)
    current = _one(conn, baby, milestone_id)
    if current["record_id"] is None:
        raise HTTPException(404, "Este marco não tem registro para apagar")
    media = conn.execute(
        "select count(*) as n from baby_media where baby_milestone_id = %s", [current["record_id"]]
    ).fetchone()["n"]
    if media and not force:
        raise HTTPException(
            409, f"Há {media} foto(s)/vídeo(s) ligados a este registro. Use ?force=true para apagar junto."
        )
    conn.execute("delete from baby_milestones where id = %s", [current["record_id"]])
    return Response(status_code=http.HTTP_204_NO_CONTENT)
