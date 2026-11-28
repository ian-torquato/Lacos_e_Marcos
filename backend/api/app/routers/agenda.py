"""Agenda do bebê e notificações do usuário."""
from datetime import date
from uuid import UUID

from fastapi import APIRouter, Query

from app import queries
from app.core.deps import Db, get_baby_or_404
from app.schemas.common import AppointmentKind
from app.schemas.misc import Appointment, NotificationList

router = APIRouter(tags=["Agenda e notificações"])


@router.get(
    "/babies/{baby_id}/appointments",
    response_model=list[Appointment],
    responses={404: {"description": "Bebê não encontrado"}},
    summary="Agenda do bebê",
    description="Consultas, vacinas, conversas e lembretes em ordem de data. "
    "Por padrão só os próximos; use `include_past=true` ou `from`/`to` para outros períodos.",
)
def list_appointments(
    baby_id: UUID,
    conn: Db,
    start: date | None = Query(None, alias="from", description="Data inicial (AAAA-MM-DD)"),
    end: date | None = Query(None, alias="to", description="Data final (AAAA-MM-DD)"),
    kind: AppointmentKind | None = None,
    include_past: bool = False,
):
    get_baby_or_404(conn, baby_id)
    return conn.execute(
        """
        select id, title, kind, scheduled_at, notes, created_by
        from appointments
        where baby_id = %(baby)s
          and (%(kind)s::text is null or kind = %(kind)s)
          and (%(start)s::date is null or scheduled_at::date >= %(start)s)
          and (%(end)s::date is null or scheduled_at::date <= %(end)s)
          and (%(past)s or %(start)s::date is not null or scheduled_at >= now())
        order by scheduled_at
        """,
        {"baby": baby_id, "kind": kind, "start": start, "end": end, "past": include_past},
    ).fetchall()


@router.get(
    "/notifications",
    response_model=NotificationList,
    summary="Minhas notificações",
    description="Notificações do usuário logado (curtidas, comentários, compartilhamentos, "
    "alertas de marco...), da mais recente para a mais antiga, com o total de não lidas.",
)
def list_notifications(
    conn: Db,
    unread: bool = Query(False, description="true = só as não lidas"),
    baby_id: UUID | None = Query(None, description="Só de um bebê"),
    limit: int = Query(50, ge=1, le=200),
):
    rows = conn.execute(
        """
        select id, type, title, body, baby_id, data, (read_at is not null) as read, created_at
        from notifications
        where (not %(unread)s or read_at is null)
          and (%(baby)s::uuid is null or baby_id = %(baby)s)
        order by created_at desc
        limit %(limit)s
        """,
        {"unread": unread, "baby": baby_id, "limit": limit},
    ).fetchall()
    return {"items": rows, "unread_count": queries.unread_notifications(conn)}
