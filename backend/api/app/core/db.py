"""Conexão com o PostgreSQL.

Ponto principal: as regras de acesso (RLS) que estão no banco continuam valendo.
Em cada requisição autenticada a API abre uma transação e faz:

    SET LOCAL ROLE authenticated;
    set_config('request.jwt.claim.sub', <id do usuário>, true);

Assim `auth.uid()` devolve o usuário logado e o próprio banco filtra o que ele
pode ver. Mesmo que alguém esqueça uma verificação no Python, um usuário nunca
recebe dados de um bebê que não acompanha.
"""
from collections.abc import Iterator
from contextlib import contextmanager
from uuid import UUID

from psycopg import Connection
from psycopg.rows import dict_row
from psycopg_pool import ConnectionPool

from app.core.config import get_settings

pool = ConnectionPool(
    conninfo=get_settings().database_url,
    min_size=1,
    max_size=10,
    open=False,
    kwargs={"row_factory": dict_row},
)


@contextmanager
def connection_as_user(user_id: UUID) -> Iterator[Connection]:
    """Conexão "como o usuário": tudo passa pelas regras de RLS."""
    with pool.connection() as conn:
        with conn.transaction():
            conn.execute("SET LOCAL ROLE authenticated")
            conn.execute(
                "select set_config('request.jwt.claim.sub', %s, true)", [str(user_id)]
            )
            yield conn


@contextmanager
def connection_as_owner() -> Iterator[Connection]:
    """Conexão sem RLS. Só para cadastro e login (antes de existir usuário)."""
    with pool.connection() as conn:
        with conn.transaction():
            yield conn
