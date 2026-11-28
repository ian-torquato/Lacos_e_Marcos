"""Cálculos de idade e formatação em português usados por várias rotas."""
from datetime import date, timedelta
from uuid import UUID

from dateutil.relativedelta import relativedelta

MESES = [
    "Janeiro", "Fevereiro", "Março", "Abril", "Maio", "Junho",
    "Julho", "Agosto", "Setembro", "Outubro", "Novembro", "Dezembro",
]

TERMO_DIAS = 40 * 7       # gestação a termo
PREMATURO_DIAS = 37 * 7   # abaixo disso usa idade corrigida


def _plural(n: int, singular: str, plural: str) -> str:
    return f"{n} {singular if n == 1 else plural}"


def _juntar(partes: list[str]) -> str:
    if len(partes) <= 1:
        return partes[0] if partes else ""
    return ", ".join(partes[:-1]) + " e " + partes[-1]


def age_months(birth: date, ref: date | None = None) -> int:
    d = relativedelta(ref or date.today(), birth)
    return max(d.years * 12 + d.months, 0)


def age_text(birth: date, ref: date | None = None) -> str:
    """Ex.: '7 meses e 12 dias', '1 ano e 3 meses', '15 dias'."""
    ref = ref or date.today()
    if ref < birth:
        return "ainda não nasceu"
    d = relativedelta(ref, birth)
    if d.years:
        partes = [_plural(d.years, "ano", "anos")]
        if d.months:
            partes.append(_plural(d.months, "mês", "meses"))
        return _juntar(partes)
    partes = []
    if d.months:
        partes.append(_plural(d.months, "mês", "meses"))
    if d.days or not partes:
        partes.append(_plural(d.days, "dia", "dias"))
    return _juntar(partes)


def gestational_days(weeks: int | None, days: int | None) -> int | None:
    if weeks is None:
        return None
    return weeks * 7 + (days or 0)


def is_premature(weeks: int | None, days: int | None) -> bool:
    g = gestational_days(weeks, days)
    return g is not None and g < PREMATURO_DIAS


def corrected_birth(birth: date, weeks: int | None, days: int | None) -> date | None:
    """Data de nascimento 'corrigida' (como se tivesse nascido com 40 semanas)."""
    if not is_premature(weeks, days):
        return None
    return birth + timedelta(days=TERMO_DIAS - gestational_days(weeks, days))


def month_label(d: date) -> str:
    return f"{MESES[d.month - 1]} de {d.year}"


def media_url(media_id: UUID | str, thumbnail: bool = False) -> str:
    url = f"/api/v1/media/{media_id}/file"
    return url + "?thumbnail=true" if thumbnail else url
