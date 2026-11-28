from datetime import datetime
from uuid import UUID

from pydantic import BaseModel, EmailStr, Field


class RegisterIn(BaseModel):
    name: str = Field(min_length=2, max_length=120, examples=["Maria Souza"])
    email: EmailStr = Field(examples=["maria@teste.com"])
    password: str = Field(min_length=8, max_length=72, examples=["senha123"])
    phone: str | None = Field(default=None, examples=["(85) 90000-0001"])


class LoginIn(BaseModel):
    email: EmailStr = Field(examples=["maria@teste.com"])
    password: str = Field(examples=["senha123"])


class Me(BaseModel):
    id: UUID
    name: str
    email: str | None
    phone: str | None
    avatar_url: str | None
    created_at: datetime


class TokenOut(BaseModel):
    access_token: str = Field(description="Enviar em todas as rotas: `Authorization: Bearer <token>`")
    token_type: str = "bearer"
    expires_in: int = Field(description="Segundos até o token expirar")
    user: Me
