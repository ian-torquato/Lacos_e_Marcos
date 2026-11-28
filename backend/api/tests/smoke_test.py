"""Teste rápido de todas as rotas usando os dados de exemplo (05_exemplos.sql).

As rotas de escrita criam e apagam os próprios dados, então o teste pode
ser rodado várias vezes sem bagunçar o banco.

Com a API no ar (docker compose up), rode:
    python tests/smoke_test.py               # usa http://localhost:8000
    python tests/smoke_test.py http://x:8000

Só usa a biblioteca padrão do Python.
"""
import json
import sys
import urllib.error
import urllib.request

BASE = (sys.argv[1] if len(sys.argv) > 1 else "http://localhost:8000") + "/api/v1"
MARCOS = "aaaaaaaa-0000-0000-0000-000000000001"
LUISA = "bbbbbbbb-0000-0000-0000-000000000001"

falhas = 0


def call(method, path, token=None, body=None):
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(BASE + path, data=data, method=method)
    req.add_header("Content-Type", "application/json")
    if token:
        req.add_header("Authorization", f"Bearer {token}")
    try:
        with urllib.request.urlopen(req) as r:
            raw = r.read()
            ctype = r.headers.get("content-type", "")
            return r.status, (json.loads(raw) if "json" in ctype else raw)
    except urllib.error.HTTPError as e:
        raw = e.read()
        try:
            return e.code, json.loads(raw)
        except ValueError:
            return e.code, raw


def check(nome, cond, extra=""):
    global falhas
    print(("  ok   " if cond else "  FALHA") + f" {nome} {extra}")
    if not cond:
        falhas += 1


def login(email):
    st, body = call("POST", "/auth/login", body={"email": email, "password": "senha123"})
    assert st == 200, (email, st, body)
    return body["access_token"]


print("Autenticação")
st, _ = call("POST", "/auth/login", body={"email": "maria@teste.com", "password": "errada"})
check("senha errada -> 401", st == 401)
st, _ = call("GET", "/babies")
check("sem token -> 401", st == 401)
maria, joao, lucia, carla = (login(f"{n}@teste.com") for n in ("maria", "joao", "lucia", "carla"))
st, me = call("GET", "/me", maria)
check("GET /me", st == 200 and me["email"] == "maria@teste.com", me.get("name", ""))

print("Bebês")
st, lst = call("GET", "/babies", maria)
check("Maria vê só o Marcos", st == 200 and [b["id"] for b in lst] == [MARCOS], lst[0]["age"]["text"] if lst else "")
st, lst = call("GET", "/babies", carla)
check("Carla vê só a Luísa", st == 200 and [b["id"] for b in lst] == [LUISA])
st, b = call("GET", f"/babies/{MARCOS}", maria)
check("dados da criança (admin)", st == 200 and b["permissions"]["can_edit_baby"])
st, b = call("GET", f"/babies/{MARCOS}", lucia)
check("avó viewer não edita", st == 200 and not b["permissions"]["can_edit_records"])
st, _ = call("GET", f"/babies/{MARCOS}", carla)
check("outra família -> 404", st == 404)
st, b = call("GET", f"/babies/{LUISA}", carla)
check("prematura tem idade corrigida", st == 200 and b["is_premature"] and b["age"]["corrected_text"],
      f"{b.get('age', {}).get('text')} / corrigida {b.get('age', {}).get('corrected_text')}")
st, cg = call("GET", f"/babies/{MARCOS}/caregivers", joao)
check("cuidadores", st == 200 and len(cg) == 3 and cg[0]["is_primary"] and cg[0]["email"], [c["name"] for c in cg])
st, pr = call("GET", f"/babies/{MARCOS}/progress", maria)
check("progresso", st == 200 and pr["concluidos"] > 0, f"{pr.get('concluidos')}/{pr.get('total_marcos')}")
st, h = call("GET", f"/babies/{MARCOS}/home", maria)
check("home", st == 200 and h["daily_tip"] and h["next_appointment"], f"alertas={h.get('alerts_count')}")

print("Marcos")
st, ms = call("GET", "/milestones", maria)
check("catálogo", st == 200 and len(ms) == 33)
st, bm = call("GET", f"/babies/{MARCOS}/milestones", maria)
check("marcos do bebê", st == 200 and len(bm) == 33 and {m["status"] for m in bm} >= {"concluido", "pendente"})
st, bm = call("GET", f"/babies/{MARCOS}/milestones?status=em_desenvolvimento", maria)
check("filtro status", st == 200 and len(bm) == 2)
st, al = call("GET", f"/babies/{MARCOS}/milestones/alerts", maria)
check("alertas", st == 200 and any(a["milestone_id"] == 15 for a in al), [a["title"] for a in al])
st, _ = call("GET", f"/babies/{MARCOS}/milestones", carla)
check("marcos de outra família -> 404", st == 404)

print("Vacinas e crescimento")
st, v = call("GET", "/vaccines", maria)
check("catálogo vacinas", st == 200 and len(v) == 22)
st, v = call("GET", f"/babies/{MARCOS}/vaccines", maria)
check("vacinas do bebê", st == 200 and {x["status"] for x in v} >= {"aplicada", "pendente"})
st, g = call("GET", f"/babies/{MARCOS}/growth", maria)
check("crescimento", st == 200 and len(g) == 5 and g[-1]["bmi"])
st, g = call("GET", f"/babies/{MARCOS}/growth/latest", maria)
check("última medida", st == 200 and g["weight_kg"] == 7.8)

print("Memórias")
st, pg = call("GET", f"/babies/{MARCOS}/memories", maria)
check("Maria vê 4 (inclui a privada)", st == 200 and pg["total"] == 4)
st, pg = call("GET", f"/babies/{MARCOS}/memories", lucia)
check("avó vê 2 (públicas)", st == 200 and pg["total"] == 2)
st, pg = call("GET", f"/babies/{MARCOS}/memories?visibility=compartilhado_comigo", joao)
check("João: compartilhada com ele", st == 200 and pg["total"] == 1)
st, pg = call("GET", f"/babies/{MARCOS}/memories?type=videos", maria)
check("filtro vídeos", st == 200 and pg["total"] == 1)
st, pg = call("GET", f"/babies/{MARCOS}/memories?type=marcos", maria)
check("filtro marcos", st == 200 and pg["total"] == 2)
st, pg = call("GET", f"/babies/{MARCOS}/memories?limit=1&offset=1", maria)
check("paginação", st == 200 and len(pg["items"]) == 1 and pg["total"] == 4)
st, md = call("GET", "/memories/cccccccc-0000-0000-0000-000000000001", lucia)
check("detalhe memória", st == 200 and md["likes_count"] == 2 and len(md["comments"]) == 1 and len(md["media"]) == 2)
st, md = call("GET", "/memories/cccccccc-0000-0000-0000-000000000004", maria)
check("autora vê compartilhamentos", st == 200 and len(md["shared_with"]) == 1)
st, _ = call("GET", "/memories/cccccccc-0000-0000-0000-000000000003", joao)
check("memória 'somente eu' de outra pessoa -> 404", st == 404)
st, al = call("GET", f"/babies/{MARCOS}/album", maria)
check("álbum", st == 200 and len(al) >= 1, [a["label"] for a in al])
st, raw = call("GET", "/media/dddddddd-0000-0000-0000-000000000001/file", lucia)
check("arquivo de mídia", st == 200 and isinstance(raw, bytes) and len(raw) > 1000)
st, _ = call("GET", "/media/dddddddd-0000-0000-0000-000000000004/file", lucia)
check("mídia privada de outra pessoa -> 404", st == 404)

print("Agenda, notificações e orientações")
st, ap = call("GET", f"/babies/{MARCOS}/appointments", maria)
check("agenda (próximos)", st == 200 and len(ap) == 2)
st, ap = call("GET", f"/babies/{MARCOS}/appointments?include_past=true", maria)
check("agenda (com passados)", st == 200 and len(ap) == 3)
st, n = call("GET", "/notifications", maria)
check("notificações", st == 200 and n["unread_count"] > 0, f"não lidas={n.get('unread_count')}")
st, n = call("GET", "/notifications", carla)
check("notificações de outra pessoa não vazam", st == 200 and all(x["baby_id"] != MARCOS for x in n["items"]))
st, c = call("GET", "/content/categories", maria)
check("categorias", st == 200 and len(c) == 4)
st, a = call("GET", "/content/categories/estimulacao/articles", maria)
check("artigos", st == 200 and len(a) == 1)
st, art = call("GET", f"/content/articles/{a[0]['id']}", maria)
check("artigo", st == 200 and len(art["tips"]) == 3)
st, t = call("GET", "/content/daily-tip", maria)
check("dica do dia", st == 200 and t["body"])

print("Cadastro")
import uuid
email = f"novo_{uuid.uuid4().hex[:6]}@teste.com"
st, r = call("POST", "/auth/register", body={"name": "Pessoa Nova", "email": email, "password": "senha1234"})
check("cadastro", st == 201 and r["user"]["name"] == "Pessoa Nova")
st, _ = call("POST", "/auth/register", body={"name": "Pessoa Nova", "email": email, "password": "senha1234"})
check("e-mail repetido -> 409", st == 409)
st, lst = call("GET", "/babies", r["access_token"])
check("usuário novo sem bebês", st == 200 and lst == [])

print("CRUD de bebês")
novo = r["access_token"]
st, nb = call("POST", "/babies", novo, {"name": "Bebê Teste", "birth_date": "2026-05-01",
                                         "relationship": "pai", "gestational_age_weeks": 35})
check("cadastrar criança", st == 201 and nb["my_access_role"] == "admin" and nb["is_premature"])
bid = nb["id"]
st, _ = call("POST", "/babies", novo, {"name": "Futuro", "birth_date": "2099-01-01", "relationship": "pai"})
check("nascimento no futuro -> 422", st == 422)
st, _ = call("POST", "/babies", novo, {"name": "X", "birth_date": "2026-01-01", "relationship": "primo"})
check("vínculo inválido -> 422", st == 422)
st, ub = call("PUT", f"/babies/{bid}", novo, {"name": "Bebê Editado", "sex": "feminino"})
check("editar criança", st == 200 and ub["name"] == "Bebê Editado" and ub["birth_date"] == "2026-05-01"
      and ub["gestational_age_weeks"] == 35)
st, _ = call("PUT", f"/babies/{bid}", novo, {"name": None})
check("nome vazio -> 422", st == 422)
st, _ = call("PUT", f"/babies/{MARCOS}", joao, {"name": "Hack"})
check("editor não edita criança -> 403", st == 403)
st, _ = call("PUT", f"/babies/{MARCOS}", carla, {"name": "Hack"})
check("outra família não edita -> 404", st == 404)
st, _ = call("DELETE", f"/babies/{MARCOS}", lucia)
check("viewer não exclui -> 403", st == 403)
st, lst = call("GET", "/babies", novo)
check("lista do novo usuário tem a criança", st == 200 and [b["id"] for b in lst] == [bid])

print("CRUD de marcos")
st, m = call("GET", f"/babies/{MARCOS}/milestones/20", maria)
check("consultar um marco (pendente)", st == 200 and m["status"] == "pendente")
st, m = call("POST", f"/babies/{MARCOS}/milestones", joao, {"milestone_id": 20, "status": "concluido"})
check("editor registra marco", st == 201 and m["status"] == "concluido" and m["achieved_on"]
      and m["registered_by_name"] == "João Souza")
st, _ = call("POST", f"/babies/{MARCOS}/milestones", joao, {"milestone_id": 20, "status": "concluido"})
check("registrar de novo -> 409", st == 409)
st, _ = call("POST", f"/babies/{MARCOS}/milestones", joao, {"milestone_id": 999, "status": "concluido"})
check("marco fora do catálogo -> 404", st == 404)
st, _ = call("POST", f"/babies/{MARCOS}/milestones", lucia, {"milestone_id": 21, "status": "concluido"})
check("viewer não registra -> 403", st == 403)
st, _ = call("POST", f"/babies/{MARCOS}/milestones", maria,
             {"milestone_id": 21, "status": "concluido", "achieved_on": "2000-01-01"})
check("data antes do nascimento -> 422", st == 422)
st, m = call("PUT", f"/babies/{MARCOS}/milestones/20", maria, {"status": "atencao", "notes": "Ainda precisa de apoio"})
check("editar registro", st == 200 and m["status"] == "atencao" and m["achieved_on"] is None
      and m["notes"] == "Ainda precisa de apoio")
st, _ = call("PUT", f"/babies/{MARCOS}/milestones/21", maria, {"status": "concluido"})
check("editar marco sem registro -> 404", st == 404)
st, pr = call("GET", f"/babies/{MARCOS}/progress", maria)
check("progresso reflete o registro", st == 200 and pr["atencao"] == 2)
st, _ = call("DELETE", f"/babies/{MARCOS}/milestones/20", lucia)
check("viewer não apaga -> 403", st == 403)
st, _ = call("DELETE", f"/babies/{MARCOS}/milestones/20", maria)
st2, m = call("GET", f"/babies/{MARCOS}/milestones/20", maria)
check("apagar registro volta a pendente", st == 204 and st2 == 200 and m["status"] == "pendente")

print("Exclusão de criança (com dados ligados)")
st, _ = call("POST", f"/babies/{bid}/milestones", novo, {"milestone_id": 1, "status": "concluido"})
st2, _ = call("DELETE", f"/babies/{bid}", novo)
st3, _ = call("GET", f"/babies/{bid}", novo)
check("excluir criança com marcos", st == 201 and st2 == 204 and st3 == 404)

print()
print("TUDO OK" if falhas == 0 else f"{falhas} FALHA(S)")
sys.exit(1 if falhas else 0)
