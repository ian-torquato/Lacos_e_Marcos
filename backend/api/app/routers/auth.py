"""Cadastro, login e perfil do usuário logado."""
from typing import Annotated
from uuid import UUID, uuid4

from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.security import OAuth2PasswordRequestForm
from psycopg.types.json import Jsonb

from app.core.db import connection_as_owner
from app.core.deps import Db
from app.core.security import create_access_token, hash_password, verify_password
from app.schemas.auth import LoginIn, Me, RegisterIn, TokenOut

router = APIRouter(tags=["Autenticação"])

ME_SQL = """
    select p.id, p.name, u.email, p.phone, p.avatar_url, p.created_at
    from profiles p join auth.users u on u.id = p.id
    where p.id = %s
"""


def _token_response(conn, user_id: UUID) -> dict:
    token, expires_in = create_access_token(user_id)
    user = conn.execute(ME_SQL, [user_id]).fetchone()
    return {"access_token": token, "token_type": "bearer", "expires_in": expires_in, "user": user}


def _login(email: str, password: str) -> dict:
    with connection_as_owner() as conn:
        row = conn.execute(
            "select id, encrypted_password from auth.users where lower(email) = lower(%s)",
            [email],
        ).fetchone()
        if row is None or not verify_password(password, row["encrypted_password"]):
            raise HTTPException(status.HTTP_401_UNAUTHORIZED, "E-mail ou senha incorretos")
        conn.execute("update auth.users set updated_at = now() where id = %s", [row["id"]])
        return _token_response(conn, row["id"])


@router.post(
    "/auth/register",
    response_model=TokenOut,
    status_code=status.HTTP_201_CREATED,
    summary="Criar conta",
    description="Cria o usuário e já devolve o token (não precisa fazer login depois). "
    "Erro **409** se o e-mail já estiver cadastrado.",
)
def register(body: RegisterIn):
    with connection_as_owner() as conn:
        exists = conn.execute(
            "select 1 from auth.users where lower(email) = lower(%s)", [body.email]
        ).fetchone()
        if exists:
            raise HTTPException(status.HTTP_409_CONFLICT, "E-mail já cadastrado")
        user_id = uuid4()
        # O gatilho on_auth_user_created cria a linha em profiles com o nome
        conn.execute(
            """
            insert into auth.users (id, aud, role, email, raw_user_meta_data, encrypted_password, created_at, updated_at)
            values (%s, 'authenticated', 'authenticated', %s, %s, %s, now(), now())
            """,
            [user_id, body.email.lower(), Jsonb({"name": body.name}), hash_password(body.password)],
        )
        conn.execute(
            "update profiles set name = %s, phone = %s where id = %s",
            [body.name, body.phone, user_id],
        )
        return _token_response(conn, user_id)


@router.post(
    "/auth/login",
    response_model=TokenOut,
    summary="Login (usado pelo app)",
    description="Recebe JSON com e-mail e senha. Erro **401** se estiverem errados.",
)
def login(body: LoginIn):
    return _login(body.email, body.password)


@router.post(
    "/auth/token",
    response_model=TokenOut,
    summary="Login em formulário (usado pelo botão Authorize do Swagger)",
    description="Mesmo que /auth/login, mas em formato de formulário OAuth2. "
    "No Swagger, coloque o **e-mail no campo username**.",
)
def login_form(form: Annotated[OAuth2PasswordRequestForm, Depends()]):
    return _login(form.username, form.password)


@router.get("/me", response_model=Me, summary="Meu perfil", description="Dados do usuário logado.")
def me(conn: Db):
    row = conn.execute(
        "select id, name, my_email() as email, phone, avatar_url, created_at from profiles where id = auth.uid()"
    ).fetchone()
    if row is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Perfil não encontrado")
    return row
