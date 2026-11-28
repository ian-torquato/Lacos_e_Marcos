# Backend — Laços e Marcos

> Primeira vez? Comece pelo [README principal](../README.md), que tem o passo a passo completo
> (instalação, como baixar o projeto, como ligar o app à API e problemas comuns).

API em **Python (FastAPI)** sobre **PostgreSQL**, tudo rodando no **Docker**.

- Rotas e o que cada uma devolve: [ROTAS.md](ROTAS.md)
- Documentação interativa (para testar no navegador): http://localhost:8000/docs

## 1. O que instalar (uma vez só)

Só o **Docker** (no Windows, com WSL). O passo a passo completo, inclusive a solução para o erro
*"WSL is not installed"*, está no [README principal](../README.md#1-instalar-as-ferramentas-uma-vez-só).

Python, PostgreSQL e pgAdmin **não** precisam ser instalados: o Docker cuida disso.

## 2. Subir

```bash
cd backend
cp .env.example .env          # no Windows (PowerShell): copy .env.example .env
docker compose up -d --build
```

A primeira vez demora alguns minutos, porque o Docker baixa as imagens. Depois:

| O quê | Onde |
|---|---|
| API (Swagger) | http://localhost:8000/docs |
| pgAdmin | http://localhost:5050 (já vem com o servidor "Laços e Marcos (Docker)" configurado; senha do banco: `app`) |
| PostgreSQL (para conectar pelo seu pgAdmin ou DBeaver) | `localhost:5432` · banco `lacos_e_marcos` · usuário `app` · senha `app` |

**Testar no Swagger:** clique em **Authorize**, coloque `maria@teste.com` em *username* e `senha123` em *password*. Depois, em qualquer rota, clique em *Try it out* → *Execute*.

Ou rode o teste automático de todas as rotas:
```bash
python tests/smoke_test.py      # dentro de backend/api, com a API no ar
```

## 3. Dados de exemplo

O script `db/init/05_exemplos.sql` cria (senha de todos: `senha123`):

| Usuário | Papel |
|---|---|
| `maria@teste.com` | mãe do **Marcos** (admin) |
| `joao@teste.com` | pai do Marcos (editor) |
| `lucia@teste.com` | avó do Marcos (viewer: só visualiza) |
| `carla@teste.com` | mãe da **Luísa**, outra família e prematura. Serve para testar que uma família não vê a outra |

O Marcos tem marcos registrados, vacinas, medidas de crescimento, memórias com fotos, curtidas, comentários, agenda e notificações. As datas são relativas ao dia em que o banco foi criado.

**Não use esses dados em produção.** Para um banco limpo, remova o `05_exemplos.sql` da pasta antes de criar o banco.

## 4. Comandos do dia a dia

```bash
docker compose ps               # o que está rodando
docker compose logs -f api      # logs da API (erros aparecem aqui)
docker compose restart api      # reinicia só a API
docker compose down             # para tudo (os dados ficam salvos)
docker compose down -v          # para tudo e APAGA o banco
```

- **Mudou código Python?** A API reinicia sozinha (modo `--reload`).
- **Mudou algum `.sql` em `db/init/`?** Esses scripts só rodam quando o banco é criado. Rode `docker compose down -v` e depois `docker compose up -d` para recriar.
- **Mudou o `requirements.txt`?** Rode `docker compose up -d --build`.

## 5. Estrutura

```
backend/
├── docker-compose.yml     # db (Postgres 16) + api + pgadmin
├── .env.example
├── db/init/               # rodam em ordem na criação do banco
│   ├── 01_estrutura.sql   # tabelas, RLS, funções (do time de banco)
│   ├── 02_auth_api.sql    # senha em auth.users + funções para a API
│   ├── 03_crescimento.sql # medidas e campos do bebê (recriado do rascunho)
│   ├── 04_catalogos.sql   # marcos, vacinas, orientações (do time de banco, com correção)
│   └── 05_exemplos.sql    # dados falsos para desenvolvimento
├── media/                 # fotos/vídeos (pasta = id do bebê)
├── pgadmin/servers.json
└── api/
    ├── Dockerfile
    ├── requirements.txt
    ├── tests/smoke_test.py
    └── app/
        ├── main.py        # cria a API e registra as rotas
        ├── queries.py     # consultas reaproveitadas (a home usa várias)
        ├── core/          # config, banco, segurança (JWT/senha), dependências
        ├── routers/       # um arquivo por assunto (babies, milestones, memories...)
        └── schemas/       # formato de cada resposta (aparece no Swagger)
```

## 6. Como a segurança funciona

As regras de acesso (RLS) estão **no banco** (`01_estrutura.sql`). A cada requisição, a API faz
`SET LOCAL ROLE authenticated` e informa ao banco quem é o usuário (o `auth.uid()` passa a devolver
o id dele). Assim, o próprio PostgreSQL só devolve os bebês, memórias e mídias que aquela pessoa
pode ver, mesmo que alguém esqueça uma verificação no Python.

Para criar uma rota nova, use a dependência `Db` (`from app.core.deps import Db`): ela já entrega a
conexão "como o usuário logado".

## 7. Pendências conhecidas

- `03_crescimento.sql` foi **recriado a partir do rascunho** do banco. Os CHECKs, as regras de RLS e as views são palpites. Substituir pelo backup real (*Plain / Only schema*) quando houver.
- Os escores-z de crescimento ainda não são calculados (vêm `null`).
- Os alertas de marco usam a idade cronológica, mesmo para prematuros.
- O CRUD está pronto só para bebês e marcos; o restante da escrita está listado no fim do `ROTAS.md`.
- Ao excluir um bebê, os arquivos de foto/vídeo dele em `media/` continuam no disco (só os registros saem do banco).
- O upload de fotos e vídeos entra junto com o CRUD de memórias. Por enquanto só existem as imagens de exemplo em `media/`; o vídeo de exemplo não tem arquivo, então a rota devolve 404 para ele.
- Antes de qualquer uso real: trocar `JWT_SECRET` e as senhas do `.env`, e criar um usuário do banco sem superusuário para a API.
