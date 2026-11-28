"""Orientações (artigos por categoria) e dica do dia."""
from uuid import UUID

from fastapi import APIRouter, HTTPException, Query

from app.core.deps import Db
from app.schemas.misc import Article, ArticleSummary, ContentCategory, DailyTip

router = APIRouter(prefix="/content", tags=["Orientações"])

ARTICLE_COLS = """
    a.id, c.slug as category_slug, a.title, a.summary, a.image_path, a.min_month, a.max_month
"""


@router.get(
    "/categories",
    response_model=list[ContentCategory],
    summary="Categorias de orientações",
    description="Cards da tela Orientações (Estimulação, Sinais de alerta...), com o nº de artigos publicados.",
)
def list_categories(conn: Db):
    return conn.execute(
        """
        select c.id, c.slug, c.title, c.description, c.icon, c.color,
               (select count(*) from content_articles a where a.category_id = c.id) as articles_count
        from content_categories c order by c.id
        """
    ).fetchall()


@router.get(
    "/categories/{slug}/articles",
    response_model=list[ArticleSummary],
    responses={404: {"description": "Categoria não encontrada"}},
    summary="Artigos de uma categoria",
    description="Use `age_months` para mostrar só os artigos indicados para a idade do bebê "
    "(artigos sem faixa de idade aparecem sempre).",
)
def list_articles(
    slug: str,
    conn: Db,
    age_months: int | None = Query(None, ge=0, description="Idade do bebê em meses"),
):
    if not conn.execute("select 1 from content_categories where slug = %s", [slug]).fetchone():
        raise HTTPException(404, "Categoria não encontrada")
    return conn.execute(
        f"""
        select {ARTICLE_COLS}
        from content_articles a join content_categories c on c.id = a.category_id
        where c.slug = %(slug)s
          and (%(age)s::int is null
               or ((a.min_month is null or a.min_month <= %(age)s)
                   and (a.max_month is null or a.max_month >= %(age)s)))
        order by a.created_at
        """,
        {"slug": slug, "age": age_months},
    ).fetchall()


@router.get(
    "/articles/{article_id}",
    response_model=Article,
    responses={404: {"description": "Artigo não encontrado"}},
    summary="Artigo completo",
)
def get_article(article_id: UUID, conn: Db):
    row = conn.execute(
        f"""
        select {ARTICLE_COLS}, a.body, a.tips, a.created_at
        from content_articles a join content_categories c on c.id = a.category_id
        where a.id = %s
        """,
        [article_id],
    ).fetchone()
    if row is None:
        raise HTTPException(404, "Artigo não encontrado")
    return row


@router.get(
    "/daily-tip",
    response_model=DailyTip,
    summary="Dica do dia",
    description="A mesma dica o dia inteiro; muda a cada dia.",
)
def daily_tip(conn: Db):
    return {"body": conn.execute("select get_daily_tip() as t").fetchone()["t"]}
