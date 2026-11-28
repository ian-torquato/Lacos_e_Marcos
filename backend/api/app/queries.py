"""Consultas reaproveitadas por mais de uma rota (ex.: a home junta várias)."""
from datetime import date
from uuid import UUID

from psycopg import Connection

from app.core import utils


# ---------------------------------------------------------------- bebê
def baby_age(row: dict) -> dict:
    birth = row["birth_date"]
    cb = utils.corrected_birth(birth, row.get("gestational_age_weeks"), row.get("gestational_age_days"))
    return {
        "months": utils.age_months(birth),
        "text": utils.age_text(birth),
        "corrected_months": utils.age_months(cb) if cb else None,
        "corrected_text": utils.age_text(cb) if cb else None,
    }


def baby_summary(row: dict) -> dict:
    return {
        "id": row["id"],
        "name": row["name"],
        "birth_date": row["birth_date"],
        "sex": row.get("sex"),
        "photo_url": row.get("photo_url"),
        "age": baby_age(row),
        "my_relationship": row["my_relationship"],
        "my_access_role": row["my_access_role"],
    }


def baby_detail(row: dict) -> dict:
    role = row["my_access_role"]
    return {
        **baby_summary(row),
        "gestational_age_weeks": row.get("gestational_age_weeks"),
        "gestational_age_days": row.get("gestational_age_days"),
        "is_premature": utils.is_premature(row.get("gestational_age_weeks"), row.get("gestational_age_days")),
        "created_by": row["created_by"],
        "created_at": row["created_at"],
        "my_notifications_enabled": row["my_notifications_enabled"],
        "permissions": {
            "can_edit_records": role in ("admin", "editor"),
            "can_edit_baby": role == "admin",
            "can_invite": role == "admin",
            "can_delete_baby": role == "admin",
        },
    }


def progress(conn: Connection, baby_id: UUID) -> dict:
    r = conn.execute("select * from baby_progress where baby_id = %s", [baby_id]).fetchone()
    esperados = r["esperados_ate_idade"] or 0
    return {
        "concluidos": r["concluidos"],
        "em_desenvolvimento": r["em_desenvolvimento"],
        "atencao": r["atencao"],
        "total_marcos": r["total_marcos"],
        "percentual": float(r["percentual"] or 0),
        "esperados_ate_idade": esperados,
        "percentual_esperados": round(100.0 * r["concluidos"] / esperados, 1) if esperados else 0.0,
    }


# ---------------------------------------------------------------- marcos
def baby_milestones(
    conn: Connection,
    baby: dict,
    category: str | None = None,
    status: str | None = None,
    milestone_id: int | None = None,
) -> list[dict]:
    rows = conn.execute(
        """
        select m.id, m.title, m.category, m.expected_month_min, m.expected_month_max,
               coalesce(bm.status, 'pendente') as status,
               bm.id as record_id, bm.achieved_on, bm.notes,
               bm.registered_by, p.name as registered_by_name, bm.created_at as registered_at
        from milestones m
        left join baby_milestones bm on bm.milestone_id = m.id and bm.baby_id = %(baby)s
        left join profiles p on p.id = bm.registered_by
        where (%(category)s::text is null or m.category = %(category)s)
          and (%(status)s::text is null or coalesce(bm.status, 'pendente') = %(status)s)
          and (%(mid)s::int is null or m.id = %(mid)s)
        order by m.expected_month_min, m.expected_month_max, m.id
        """,
        {"baby": baby["id"], "category": category, "status": status, "mid": milestone_id},
    ).fetchall()
    age = utils.age_months(baby["birth_date"])
    for r in rows:
        if age >= r["expected_month_max"]:
            r["age_window"] = "passado"
        elif age >= r["expected_month_min"]:
            r["age_window"] = "atual"
        else:
            r["age_window"] = "futuro"
    return rows


# ---------------------------------------------------------------- vacinas
def baby_vaccines(conn: Connection, baby: dict) -> list[dict]:
    rows = conn.execute(
        """
        select v.id, v.name, v.dose_label, v.recommended_month,
               bv.id as record_id, bv.applied_on, bv.lot, bv.place, bv.notes
        from vaccines v
        left join baby_vaccines bv on bv.vaccine_id = v.id and bv.baby_id = %s
        order by v.recommended_month, v.name, v.id
        """,
        [baby["id"]],
    ).fetchall()
    age = utils.age_months(baby["birth_date"])
    for r in rows:
        if r["record_id"]:
            r["status"] = "aplicada"
        elif r["recommended_month"] < age:
            r["status"] = "atrasada"
        else:
            r["status"] = "pendente"
    return rows


# ---------------------------------------------------------------- crescimento
GROWTH_SQL = """
    select d.measurement_id as id, d.measured_at, d.chronological_age_days, d.corrected_age_days,
           d.weight_kg, d.length_cm, d.length_for_chart_cm, d.head_circumference_cm, d.bmi,
           d.measurement_position,
           g.weight_for_age_z, g.length_for_age_z, g.head_circumference_for_age_z, g.bmi_for_age_z
    from growth_measurements_dashboard d
    join growth_measurements g on g.id = d.measurement_id
    where d.baby_id = %(baby)s
      and (%(start)s::date is null or d.measured_at >= %(start)s)
      and (%(end)s::date is null or d.measured_at <= %(end)s)
"""


def growth(conn: Connection, baby_id: UUID, start: date | None = None, end: date | None = None) -> list[dict]:
    return conn.execute(
        GROWTH_SQL + " order by d.measured_at",
        {"baby": baby_id, "start": start, "end": end},
    ).fetchall()


def latest_growth(conn: Connection, baby_id: UUID) -> dict | None:
    return conn.execute(
        GROWTH_SQL + " order by d.measured_at desc limit 1",
        {"baby": baby_id, "start": None, "end": None},
    ).fetchone()


# ---------------------------------------------------------------- agenda / avisos
def next_appointment(conn: Connection, baby_id: UUID) -> dict | None:
    return conn.execute(
        """
        select id, title, kind, scheduled_at, notes, created_by
        from appointments where baby_id = %s and scheduled_at >= now()
        order by scheduled_at limit 1
        """,
        [baby_id],
    ).fetchone()


def unread_notifications(conn: Connection) -> int:
    return conn.execute(
        "select count(*) as n from notifications where read_at is null"
    ).fetchone()["n"]
