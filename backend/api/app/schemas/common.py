"""Tipos e valores aceitos que se repetem em várias respostas (iguais aos CHECKs do banco)."""
from typing import Literal

Relationship = Literal["mae", "pai", "avo_f", "avo_m", "baba", "tio_a", "outro"]
AccessRole = Literal["admin", "editor", "viewer"]
MilestoneCategory = Literal["motor_grosso", "motor_fino", "linguagem", "social_cognitivo"]
# "pendente" não existe no banco: significa "sem registro ainda"
MilestoneStatus = Literal["concluido", "em_desenvolvimento", "atencao", "pendente"]
AgeWindow = Literal["passado", "atual", "futuro"]
VaccineStatus = Literal["aplicada", "atrasada", "pendente"]
MediaType = Literal["foto", "video"]
Visibility = Literal["publico", "somente_eu", "compartilhado"]
AppointmentKind = Literal["consulta", "vacina", "conversa_profissional", "lembrete"]
NotificationType = Literal[
    "alerta_marco", "lembrete_agenda", "curtida", "comentario", "compartilhamento", "convite"
]
