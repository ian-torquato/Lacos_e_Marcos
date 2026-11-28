# Rotas da API — Laços e Marcos

Base: `http://localhost:8000/api/v1` · Documentação interativa (com o formato exato de cada JSON): **http://localhost:8000/docs**

Todas as rotas, menos cadastro e login, exigem o cabeçalho `Authorization: Bearer <token>`.

**Padrão de erros**
- `401`: sem token, ou token inválido/expirado
- `404`: o recurso não existe **ou** você não tem acesso a ele (a API não revela se um bebê de outra família existe)
- `409`: conflito (ex.: e-mail já cadastrado)
- `422`: parâmetro inválido (ex.: `status=xyz`)

**Fase 1 (pronta):** leitura (GET), cadastro e login. **Fase 2:** criar, editar e excluir (veja o fim do arquivo).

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

`age.text` já vem pronto ("7 meses e 12 dias"). `corrected_*` só vem preenchido para prematuros (< 37 semanas).

## Marcos

| Rota | Retorno |
|---|---|
| `GET /milestones?category=` | Catálogo: `id, title, category, expected_month_min, expected_month_max` |
| `GET /babies/{id}/milestones?category=&status=` | **Timeline**: catálogo + situação do bebê: `status` (`concluido`, `em_desenvolvimento`, `atencao` ou `pendente`), `age_window` (`passado`, `atual` ou `futuro`), `record_id, achieved_on, notes, registered_by, registered_by_name, registered_at` |
| `GET /babies/{id}/milestones/alerts` | Marcos possivelmente atrasados: `milestone_id, title, expected_month_min, expected_month_max, baby_age_months` |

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

## Fase 2: escrita (ainda não implementada)

| Operação | Rota planejada | Quem pode |
|---|---|---|
| Cadastrar criança | `POST /babies` (usa `create_baby`: quem cria vira admin) | qualquer usuário |
| Editar criança | `PUT /babies/{id}` | admin |
| Excluir criança | `DELETE /babies/{id}` (o banco apaga em cascata marcos, memórias, vacinas...) | admin |
| Convidar / entrar por código | `POST /babies/{id}/invites` · `POST /invites/accept` | admin · qualquer usuário |
| Alterar nível de um cuidador / remover | `PUT` / `DELETE /babies/{id}/caregivers/{profile_id}` | admin (ou a própria pessoa, para sair) |
| Registrar / editar / apagar marco | `PUT` / `DELETE /babies/{id}/milestones/{milestone_id}` | admin, editor |
| Registrar / apagar vacina | `PUT` / `DELETE /babies/{id}/vaccines/{vaccine_id}` | admin, editor |
| Medidas | `POST /babies/{id}/growth` · `PUT` / `DELETE /babies/{id}/growth/{measurement_id}` | admin, editor |
| Memória (com upload) | `POST /babies/{id}/memories` · `PUT` / `DELETE /memories/{id}` | criar: admin, editor · editar: autor · apagar: autor ou admin |
| Curtir / comentar | `POST` / `DELETE /memories/{id}/like` · `POST /memories/{id}/comments` · `DELETE /comments/{id}` | quem pode ver a memória |
| Agenda | `POST /babies/{id}/appointments` · `PUT` / `DELETE /appointments/{id}` | admin, editor |
| Marcar notificação lida | `PUT /notifications/{id}/read` · `PUT /notifications/read-all` | o próprio usuário |

Catálogos (marcos, vacinas, orientações) não podem ser alterados pela API.
