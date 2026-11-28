"""API do Laços e Marcos.

Documentação interativa (todas as rotas e o formato de cada retorno):
    http://localhost:8000/docs
"""
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.core.config import get_settings
from app.core.db import pool
from app.core.errors import register_error_handlers
from app.routers import agenda, auth, babies, content, health, memories, milestones

API_PREFIX = "/api/v1"


@asynccontextmanager
async def lifespan(_: FastAPI):
    pool.open(wait=True, timeout=30)
    yield
    pool.close()


app = FastAPI(
    title="Laços e Marcos — API",
    version="0.1.0",
    description=(
        "API do app de acompanhamento de bebês.\n\n"
        "**Como testar aqui:** clique em **Authorize**, use `maria@teste.com` no campo *username* "
        "e `senha123` na senha (dados de exemplo). Depois é só abrir uma rota e clicar em *Try it out*.\n\n"
        "Todas as rotas (menos cadastro e login) exigem `Authorization: Bearer <token>`."
    ),
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=get_settings().cors_origins,
    allow_methods=["*"],
    allow_headers=["*"],
)

register_error_handlers(app)

for r in (auth, babies, milestones, health, memories, agenda, content):
    app.include_router(r.router, prefix=API_PREFIX)


@app.get("/", tags=["Sistema"], summary="Mensagem de boas-vindas")
def inicio():
    return {"mensagem": "API Laços e Marcos funcionando!", "docs": "/docs"}


@app.get("/health", tags=["Sistema"], summary="API está no ar?")
def healthcheck():
    with pool.connection() as conn:
        conn.execute("select 1")
    return {"status": "ok"}
