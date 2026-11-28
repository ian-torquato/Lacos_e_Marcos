# Rotas da API — Laços e Marcos

Base: `http://localhost:8000/api/v1` · Documentação interativa (com o formato exato de cada JSON): **http://localhost:8000/docs**

Todas as rotas, menos cadastro e login, exigem o cabeçalho `Authorization: Bearer <token>`.

**Padrão de erros**
- `401`: sem token, ou token inválido/expirado
- `404`: o recurso não existe **ou** você não tem acesso a ele (a API não revela se um bebê de outra família existe)
- `403`: você acompanha o bebê, mas seu nível de acesso não permite a ação (ex.: viewer tentando editar)
- `409`: conflito (ex.: e-mail já cadastrado, marco já registrado)
- `422`: dado inválido (ex.: `status=xyz`, data de nascimento no futuro)

**Pronto:** todas as leituras (GET), cadastro/login e o **CRUD completo de bebês e de marcos**.
**Falta:** escrita das demais partes (veja o fim do arquivo).

Nos `PUT`, mande **só os campos que mudaram**; os outros continuam iguais.

---

## Autenticação

| Rota | Retorno |
|---|---|
| `POST /auth/register` | Cria a conta. Corpo: `{name, email, password, phone?}`. Retorna `{access_token, token_type, expires_in, user}` (já sai logado) |
| `POST /auth/login` | Corpo: `{email, password}`. Mesmo retorno do cadastro |
| `POST /auth/token` | Igual ao login, em formulário. Só para o botão **Authorize** do Swagger |
| `GET /me` | Meu perfil: `id, name, email, phone, avatar_url, created_at` |

## Bebês

| Rota | Retorno |
|---|---|
| `GET /babies` | Lista dos bebês que eu acompanho: `id, name, birth_date, sex, photo_url, age{months, text, corrected_months, corrected_text}, my_relationship, my_access_role`. Lista vazia = ainda não tem bebê |
| `GET /babies/{id}` | **Dados da criança**: tudo da lista + `gestational_age_weeks/days, is_premature, created_by, created_at, my_notifications_enabled, permissions{can_edit_records, can_edit_baby, can_invite, can_delete_baby}` |
| `GET /babies/{id}/home` | **Home em uma chamada**: `baby, progress, next_milestones (até 3), alerts_count, next_vaccine, next_appointment, latest_growth, daily_tip, unread_notifications` |
| `GET /babies/{id}/caregivers` | Cuidadores: `profile_id, name, email, phone, avatar_url, relationship, access_role, is_primary, is_me, joined_at`. O responsável principal vem primeiro |
| `GET /babies/{id}/progress` | `concluidos, em_desenvolvimento, atencao, total_marcos, percentual, esperados_ate_idade, percentual_esperados` |

**CRUD de bebês**

| Rota | Corpo | Retorno | Quem pode |
|---|---|---|---|
| `POST /babies` | `{name, birth_date, relationship, photo_url?, sex?, gestational_age_weeks?, gestational_age_days?}` | `201` + dados completos (igual ao `GET /babies/{id}`). Quem cadastra vira **admin** | qualquer usuário |
| `PUT /babies/{id}` | qualquer um dos campos acima, menos `relationship` | `200` + dados completos atualizados | admin |
| `DELETE /babies/{id}` | — | `204`. Apaga junto **tudo** do bebê: vínculos, convites, marcos, vacinas, medidas, memórias, agenda e notificações. Catálogos e perfis não mudam | admin |

`age.text` já vem pronto ("7 meses e 12 dias"). `corrected_*` só vem preenchido para prematuros (< 37 semanas).

## Marcos

| Rota | Retorno |
|---|---|
| `GET /milestones?category=` | Catálogo: `id, title, category, expected_month_min, expected_month_max` |
| `GET /babies/{id}/milestones?category=&status=` | **Timeline**: catálogo + situação do bebê: `status` (`concluido`, `em_desenvolvimento`, `atencao` ou `pendente`), `age_window` (`passado`, `atual` ou `futuro`), `record_id, achieved_on, notes, registered_by, registered_by_name, registered_at` |
| `GET /babies/{id}/milestones/alerts` | Marcos possivelmente atrasados: `milestone_id, title, expected_month_min, expected_month_max, baby_age_months` |

**CRUD de marcos do bebê.** O `{milestone_id}` é o id do marco no **catálogo**: cada bebê tem no máximo um registro por marco.

| Rota | Corpo | Retorno | Quem pode |
|---|---|---|---|
| `GET /babies/{id}/milestones/{milestone_id}` | — | Um item da timeline (`pendente` se não registrado) | todos que acompanham |
| `POST /babies/{id}/milestones` | `{milestone_id, status, achieved_on?, notes?}` | `201` + o item. `concluido` sem data usa hoje. `409` se já registrado | admin, editor |
| `PUT /babies/{id}/milestones/{milestone_id}` | `{status?, achieved_on?, notes?}` | `200` + o item. Sair de `concluido` limpa a data | admin, editor |
| `DELETE /babies/{id}/milestones/{milestone_id}?force=` | — | `204`, e o marco volta a `pendente`. `409` se houver fotos ligadas ao registro (use `force=true` para apagar junto). Memórias ligadas ao marco **não** são apagadas | admin, editor |

Conversão sugerida para o `TimelineStatus` do app: `concluido` → `done`, `em_desenvolvimento` → `inProgress`, `pendente` → `todo`, `atencao` → (criar um estado de alerta).

## Vacinas e crescimento

| Rota | Retorno |
|---|---|
| `GET /vaccines` | Catálogo: `id, name, dose_label, recommended_month` |
| `GET /babies/{id}/vaccines` | Calendário do bebê: catálogo + `status` (`aplicada`, `atrasada` ou `pendente`), `record_id, applied_on, lot, place, notes` |
| `GET /babies/{id}/growth?from=&to=` | Medidas em ordem de data: `id, measured_at, chronological_age_days, corrected_age_days, weight_kg, length_cm, length_for_chart_cm, head_circumference_cm, bmi, measurement_position, *_z` (escores-z ainda vêm `null`) |
| `GET /babies/{id}/growth/latest` | Última medida (mesmo formato). `404` se não houver nenhuma |

## Memórias

| Rota | Retorno |
|---|---|
| `GET /babies/{id}/memories` | **Feed**: `{items, total, limit, offset}`. Cada item: `id, caption, memory_at, visibility, author{id,name,avatar_url}, milestone?, media[], likes_count, liked_by_me, likes_preview (até 3), comments_count` |
| `GET /memories/{id}` | Detalhe: tudo do item + `likes[], comments[{id, author, body, created_at, is_mine}], shared_with[]` (só para quem criou), `is_mine` |
| `GET /babies/{id}/album` | `[{month, label: "Abril de 2024", items}]` |
| `GET /media/{id}/file?thumbnail=` | O arquivo da foto/vídeo (binário, não JSON) |

Filtros do feed (os mesmos da tela de filtros):
`type=todos|fotos|videos|marcos` · `from=AAAA-MM-DD` · `to=AAAA-MM-DD` · `milestone_id=` · `visibility=todos|somente_eu|compartilhado_comigo` · `limit=20` (máx. 100) · `offset=0`

Cada mídia vem com `url` (ex.: `/api/v1/media/<id>/file`). Ela também exige o token. No Flutter:
```dart
Image.network('$baseUrl${media.url}', headers: {'Authorization': 'Bearer $token'})
```

## Agenda e notificações

| Rota | Retorno |
|---|---|
| `GET /babies/{id}/appointments?from=&to=&kind=&include_past=` | `id, title, kind (consulta, vacina, conversa_profissional ou lembrete), scheduled_at, notes, created_by`. Por padrão só os próximos |
| `GET /notifications?unread=&baby_id=&limit=` | `{items[{id, type, title, body, baby_id, data, read, created_at}], unread_count}` |

## Orientações

| Rota | Retorno |
|---|---|
| `GET /content/categories` | `id, slug, title, description, icon, color, articles_count` |
| `GET /content/categories/{slug}/articles?age_months=` | `id, category_slug, title, summary, image_path, min_month, max_month` |
| `GET /content/articles/{id}` | Artigo completo: + `body, tips[], created_at` |
| `GET /content/daily-tip` | `{body}`: a mesma dica o dia todo |

---

## O que falta: escrita das outras partes

| Operação | Rota planejada | Quem pode |
|---|---|---|
| Convidar / entrar por código | `POST /babies/{id}/invites` · `POST /invites/accept` | admin · qualquer usuário |
| Alterar nível de um cuidador / remover | `PUT` / `DELETE /babies/{id}/caregivers/{profile_id}` | admin (ou a própria pessoa, para sair) |
| Registrar / apagar vacina | `PUT` / `DELETE /babies/{id}/vaccines/{vaccine_id}` | admin, editor |
| Medidas | `POST /babies/{id}/growth` · `PUT` / `DELETE /babies/{id}/growth/{measurement_id}` | admin, editor |
| Memória (com upload) | `POST /babies/{id}/memories` · `PUT` / `DELETE /memories/{id}` | criar: admin, editor · editar: autor · apagar: autor ou admin |
| Curtir / comentar | `POST` / `DELETE /memories/{id}/like` · `POST /memories/{id}/comments` · `DELETE /comments/{id}` | quem pode ver a memória |
| Agenda | `POST /babies/{id}/appointments` · `PUT` / `DELETE /appointments/{id}` | admin, editor |
| Marcar notificação lida | `PUT /notifications/{id}/read` · `PUT /notifications/read-all` | o próprio usuário |

Catálogos (marcos, vacinas, orientações) não podem ser alterados pela API.
