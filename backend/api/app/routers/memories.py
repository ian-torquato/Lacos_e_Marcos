"""Memórias: feed com filtros, detalhe, álbum e arquivos de mídia."""
from datetime import date
from typing import Literal
from uuid import UUID

from fastapi import APIRouter, HTTPException, Query
from fastapi.responses import FileResponse
from psycopg import Connection

from app.core import utils
from app.core.config import get_settings
from app.core.deps import Db, get_baby_or_404
from app.schemas.memories import AlbumMonth, MemoryDetail, MemoryPage

router = APIRouter(tags=["Memórias"])

MEMORY_SELECT = """
    select m.id, m.baby_id, m.caption, m.memory_at, m.visibility, m.created_by,
           coalesce(p.name, 'Usuário removido') as author_name, p.avatar_url as author_avatar,
           ms.id as ms_id, ms.title as ms_title,
           ms.expected_month_min as ms_min, ms.expected_month_max as ms_max,
           (select count(*) from memory_likes l where l.memory_id = m.id) as likes_count,
           exists (select 1 from memory_likes l
                   where l.memory_id = m.id and l.profile_id = auth.uid()) as liked_by_me,
           (select count(*) from memory_comments c where c.memory_id = m.id) as comments_count,
           (m.created_by = auth.uid()) as is_mine
    from memories m
    left join profiles p on p.id = m.created_by
    left join milestones ms on ms.id = m.milestone_id
"""


def _person(pid, name, avatar) -> dict:
    return {"id": pid, "name": name or "Usuário removido", "avatar_url": avatar}


def _attach_details(conn: Connection, rows: list[dict]) -> list[dict]:
    """Junta mídias e prévia de curtidas a cada memória (2 consultas para a página toda)."""
    ids = [r["id"] for r in rows]
    media: dict = {i: [] for i in ids}
    likes: dict = {i: [] for i in ids}
    if ids:
        for md in conn.execute(
            """
            select id, memory_id, media_type, position, duration_seconds, thumbnail_path
            from baby_media where memory_id = any(%s) order by position, created_at
            """,
            [ids],
        ):
            media[md["memory_id"]].append({
                "id": md["id"],
                "media_type": md["media_type"],
                "position": md["position"],
                "duration_seconds": md["duration_seconds"],
                "url": utils.media_url(md["id"]),
                "thumbnail_url": utils.media_url(md["id"], thumbnail=True) if md["thumbnail_path"] else None,
            })
        for lk in conn.execute(
            """
            select l.memory_id, l.profile_id, p.name, p.avatar_url
            from memory_likes l left join profiles p on p.id = l.profile_id
            where l.memory_id = any(%s) order by l.created_at
            """,
            [ids],
        ):
            likes[lk["memory_id"]].append(_person(lk["profile_id"], lk["name"], lk["avatar_url"]))

    out = []
    for r in rows:
        out.append({
            "id": r["id"],
            "baby_id": r["baby_id"],
            "caption": r["caption"],
            "memory_at": r["memory_at"],
            "visibility": r["visibility"],
            "author": _person(r["created_by"], r["author_name"], r["author_avatar"]),
            "milestone": (
                {"id": r["ms_id"], "title": r["ms_title"],
                 "expected_month_min": r["ms_min"], "expected_month_max": r["ms_max"]}
                if r["ms_id"] is not None else None
            ),
            "media": media[r["id"]],
            "likes_count": r["likes_count"],
            "liked_by_me": r["liked_by_me"],
            "likes_preview": likes[r["id"]][:3],
            "likes": likes[r["id"]],
            "comments_count": r["comments_count"],
            "is_mine": r["is_mine"],
        })
    return out


@router.get(
    "/babies/{baby_id}/memories",
    response_model=MemoryPage,
    responses={404: {"description": "Bebê não encontrado"}},
    summary="Memórias do bebê (feed)",
    description="Memórias que o usuário pode ver (respeita público / somente eu / compartilhado), "
    "da mais recente para a mais antiga. Os filtros são os mesmos da tela de filtros do app.",
)
def list_memories(
    baby_id: UUID,
    conn: Db,
    type: Literal["todos", "fotos", "videos", "marcos"] = Query(
        "todos", description="fotos/videos = tem mídia desse tipo; marcos = ligada a um marco"
    ),
    start: date | None = Query(None, alias="from", description="Data inicial (AAAA-MM-DD)"),
    end: date | None = Query(None, alias="to", description="Data final (AAAA-MM-DD)"),
    milestone_id: int | None = Query(None, description="Só memórias deste marco"),
    visibility: Literal["todos", "somente_eu", "compartilhado_comigo"] = Query(
        "todos", description="somente_eu = memórias privadas minhas; compartilhado_comigo = alguém compartilhou comigo"
    ),
    limit: int = Query(20, ge=1, le=100),
    offset: int = Query(0, ge=0),
):
    get_baby_or_404(conn, baby_id)
    where = ["m.baby_id = %(baby)s"]
    params: dict = {"baby": baby_id, "limit": limit, "offset": offset}
    if type == "fotos":
        where.append("exists (select 1 from baby_media x where x.memory_id = m.id and x.media_type = 'foto')")
    elif type == "videos":
        where.append("exists (select 1 from baby_media x where x.memory_id = m.id and x.media_type = 'video')")
    elif type == "marcos":
        where.append("m.milestone_id is not null")
    if start:
        where.append("m.memory_at::date >= %(start)s")
        params["start"] = start
    if end:
        where.append("m.memory_at::date <= %(end)s")
        params["end"] = end
    if milestone_id is not None:
        where.append("m.milestone_id = %(ms)s")
        params["ms"] = milestone_id
    if visibility == "somente_eu":
        where.append("m.visibility = 'somente_eu' and m.created_by = auth.uid()")
    elif visibility == "compartilhado_comigo":
        where.append(
            "exists (select 1 from memory_shares s where s.memory_id = m.id and s.profile_id = auth.uid())"
        )
    where_sql = " where " + " and ".join(where)

    total = conn.execute("select count(*) as n from memories m" + where_sql, params).fetchone()["n"]
    rows = conn.execute(
        MEMORY_SELECT + where_sql + " order by m.memory_at desc, m.id limit %(limit)s offset %(offset)s",
        params,
    ).fetchall()
    return {"items": _attach_details(conn, rows), "total": total, "limit": limit, "offset": offset}


@router.get(
    "/memories/{memory_id}",
    response_model=MemoryDetail,
    responses={404: {"description": "Memória não existe ou você não pode vê-la"}},
    summary="Detalhe da memória",
    description="Memória com todas as mídias, quem curtiu, comentários e (para quem criou) "
    "com quem foi compartilhada.",
)
def get_memory(memory_id: UUID, conn: Db):
    row = conn.execute(MEMORY_SELECT + " where m.id = %s", [memory_id]).fetchone()
    if row is None:
        raise HTTPException(404, "Memória não encontrada")
    memory = _attach_details(conn, [row])[0]
    memory["comments"] = [
        {
            "id": c["id"],
            "author": _person(c["author_id"], c["name"], c["avatar_url"]),
            "body": c["body"],
            "created_at": c["created_at"],
            "is_mine": c["is_mine"],
        }
        for c in conn.execute(
            """
            select c.id, c.author_id, p.name, p.avatar_url, c.body, c.created_at,
                   (c.author_id = auth.uid()) as is_mine
            from memory_comments c left join profiles p on p.id = c.author_id
            where c.memory_id = %s order by c.created_at
            """,
            [memory_id],
        )
    ]
    memory["shared_with"] = []
    if memory["is_mine"]:
        memory["shared_with"] = [
            {"person": _person(s["profile_id"], s["name"], s["avatar_url"]),
             "message": s["message"], "shared_at": s["shared_at"]}
            for s in conn.execute(
                """
                select s.profile_id, p.name, p.avatar_url, s.message, s.shared_at
                from memory_shares s left join profiles p on p.id = s.profile_id
                where s.memory_id = %s order by s.shared_at
                """,
                [memory_id],
            )
        ]
    return memory


@router.get(
    "/babies/{baby_id}/album",
    response_model=list[AlbumMonth],
    responses={404: {"description": "Bebê não encontrado"}},
    summary="Álbum por mês",
    description="Quantidade de fotos/vídeos por mês (ex.: 'Abril de 2024 — 12 itens'), do mais recente ao mais antigo.",
)
def get_album(baby_id: UUID, conn: Db):
    get_baby_or_404(conn, baby_id)
    rows = conn.execute(
        "select mes, itens from album_by_month where baby_id = %s order by mes desc", [baby_id]
    ).fetchall()
    return [{"month": r["mes"], "label": utils.month_label(r["mes"]), "items": r["itens"]} for r in rows]


@router.get(
    "/media/{media_id}/file",
    response_class=FileResponse,
    responses={
        200: {"description": "O arquivo (imagem ou vídeo)", "content": {"image/*": {}, "video/*": {}}},
        404: {"description": "Mídia não existe, você não pode vê-la ou o arquivo não está no servidor"},
    },
    summary="Baixar foto/vídeo",
    description="Devolve o arquivo da mídia. Exige o token como as outras rotas "
    "(no Flutter: `Image.network(url, headers: {'Authorization': 'Bearer ...'})`).",
)
def get_media_file(media_id: UUID, conn: Db, thumbnail: bool = False):
    row = conn.execute(
        "select storage_path, thumbnail_path from baby_media where id = %s", [media_id]
    ).fetchone()
    if row is None:
        raise HTTPException(404, "Mídia não encontrada")
    rel = row["thumbnail_path"] if thumbnail else row["storage_path"]
    if not rel:
        raise HTTPException(404, "Miniatura não disponível")
    base = get_settings().media_dir.resolve()
    path = (base / rel).resolve()
    if not path.is_relative_to(base) or not path.is_file():
        raise HTTPException(404, "Arquivo não encontrado no servidor")
    return FileResponse(path)
