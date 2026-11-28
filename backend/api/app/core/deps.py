"""Dependências usadas pelas rotas: usuário logado e conexão com o banco."""
from collections.abc import Iterator
from typing import Annotated
from uuid import UUID

import jwt
from fastapi import Depends, HTTPException, status
from fastapi.security import OAuth2PasswordBearer
from psycopg import Connection

from app.core.db import connection_as_user
from app.core.security import decode_access_token

# tokenUrl é a rota usada pelo botão "Authorize" do Swagger (/docs)
oauth2_scheme = OAuth2PasswordBearer(tokenUrl="/api/v1/auth/token")


def get_current_user_id(token: Annotated[str, Depends(oauth2_scheme)]) -> UUID:
    try:
        return decode_access_token(token)
    except (jwt.InvalidTokenError, KeyError, ValueError):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Token inválido ou expirado",
            headers={"WWW-Authenticate": "Bearer"},
        )


CurrentUserId = Annotated[UUID, Depends(get_current_user_id)]


def get_db(user_id: CurrentUserId) -> Iterator[Connection]:
    with connection_as_user(user_id) as conn:
        yield conn


Db = Annotated[Connection, Depends(get_db)]


def get_baby_or_404(conn: Connection, baby_id: UUID) -> dict:
    """Bebê + vínculo do usuário logado.

    Por causa do RLS, um bebê que o usuário não acompanha simplesmente não
    aparece: respondemos 404 sem revelar se ele existe.
    """
    row = conn.execute(
        """
        select b.*, c.relationship as my_relationship, c.access_role as my_access_role,
               c.notifications_enabled as my_notifications_enabled
        from babies b
        join baby_caregivers c on c.baby_id = b.id and c.profile_id = auth.uid()
        where b.id = %s
        """,
        [baby_id],
    ).fetchone()
    if row is None:
        raise HTTPException(status_code=404, detail="Bebê não encontrado")
    return row


def require_role(baby: dict, *roles: str) -> None:
    """403 se o meu nível de acesso ao bebê não estiver entre `roles`."""
    if baby["my_access_role"] not in roles:
        quem = " ou ".join(roles)
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail=f"Só {quem} pode fazer isso com este bebê",
        )
