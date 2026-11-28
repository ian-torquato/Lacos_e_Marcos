"""Converte erros do PostgreSQL em respostas HTTP claras.

As rotas já checam as permissões antes de gravar. Isto aqui é a rede de
segurança: se o banco recusar algo (RLS, chave duplicada, CHECK...), o app
recebe um erro com sentido, e não um 500.
"""
from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse
from psycopg import errors as pg


def _json(status: int, detail: str) -> JSONResponse:
    return JSONResponse(status_code=status, content={"detail": detail})


def register_error_handlers(app: FastAPI) -> None:
    @app.exception_handler(pg.InsufficientPrivilege)
    async def _forbidden(_: Request, exc: pg.InsufficientPrivilege):
        return _json(403, "Você não tem permissão para esta ação")

    @app.exception_handler(pg.UniqueViolation)
    async def _duplicate(_: Request, exc: pg.UniqueViolation):
        return _json(409, "Registro já existe")

    @app.exception_handler(pg.ForeignKeyViolation)
    async def _fk(_: Request, exc: pg.ForeignKeyViolation):
        return _json(409, "Operação viola um relacionamento entre registros")

    @app.exception_handler(pg.CheckViolation)
    async def _check(_: Request, exc: pg.CheckViolation):
        return _json(422, "Valor não permitido pelo banco de dados")

    @app.exception_handler(pg.RaiseException)
    async def _raised(_: Request, exc: pg.RaiseException):
        # Mensagens de "raise exception" das funções do banco (ex.: convite inválido)
        msg = exc.diag.message_primary or "Operação recusada pelo banco de dados"
        return _json(400, msg)
