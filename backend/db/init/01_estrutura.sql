-- =====================================================================
-- Laços e Marcos — 01_ESTRUTURA (pgAdmin / PostgreSQL 15+)
-- Cria SÓ a estrutura: compatibilidade, tabelas, views, funções, gatilhos e regras de segurança.
-- Não insere nenhum dado. Rode num banco novo e vazio. Depois rode:
--   02_catalogos.sql  e  03_exemplos.sql (opcional)
-- =====================================================================

-- =====================================================================
-- Laços e Marcos — COMPATIBILIDADE com PostgreSQL local (pgAdmin)
-- Rode este arquivo PRIMEIRO, num banco novo e vazio. Depois rode, nesta ordem:
--   1) lacos_e_marcos_supabase.sql
--   2) lacos_e_marcos_v2_memorias.sql
-- Ele cria "versões de mentira" do que o Supabase já traz pronto
-- (usuários, login, armazenamento de arquivos e papéis de acesso).
-- Requer PostgreSQL 15 ou superior (por causa de security_invoker nas views).
-- =====================================================================

-- Papéis usados pelas regras de segurança (RLS)
do $$
begin
  if not exists (select 1 from pg_roles where rolname = 'anon') then
    create role anon nologin;
  end if;
  if not exists (select 1 from pg_roles where rolname = 'authenticated') then
    create role authenticated nologin;
  end if;
end $$;

create schema if not exists auth;
create schema if not exists storage;

grant usage on schema public, auth, storage to anon, authenticated;

-- Usuários (no Supabase esta tabela já existe e é gerenciada pelo login)
create table auth.users (
  id                 uuid primary key,
  instance_id        uuid,
  aud                text,
  role               text,
  email              text,
  raw_user_meta_data jsonb,
  email_confirmed_at timestamptz,
  created_at         timestamptz,
  updated_at         timestamptz
);

-- auth.uid(): quem é o usuário logado.
-- Aqui ele lê um valor que você define na sessão (veja o exemplo no final do arquivo).
create function auth.uid() returns uuid
language sql stable as $$
  select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid;
$$;

-- Armazenamento de arquivos (no Supabase já existe)
create table storage.buckets (
  id     text primary key,
  name   text not null,
  public boolean not null default false
);

create table storage.objects (
  id        uuid primary key default gen_random_uuid(),
  bucket_id text references storage.buckets(id),
  name      text,
  owner     uuid
);

-- Devolve as pastas do caminho (tudo menos o nome do arquivo)
create function storage.foldername(name text) returns text[]
language sql immutable as $$
  select (string_to_array(name, '/'))[1:array_length(string_to_array(name, '/'), 1) - 1];
$$;

-- Permissões padrão para as tabelas e funções que os próximos scripts vão criar
alter default privileges in schema public grant all on tables    to anon, authenticated;
alter default privileges in schema public grant all on sequences to anon, authenticated;
alter default privileges in schema public grant all on functions to anon, authenticated;
grant all on all tables in schema auth, storage to anon, authenticated;

-- ---------------------------------------------------------------------
-- COMO TESTAR AS REGRAS DE SEGURANÇA (depois de rodar os 3 arquivos)
-- Quem é dono do banco (postgres) enxerga tudo, sem passar pelo RLS.
-- Para simular um usuário do app, rode estas linhas juntas:
--
--   set role authenticated;
--   select set_config('request.jwt.claim.sub', '11111111-1111-1111-1111-111111111111', false); -- Mamãe
--   select * from babies;          -- deve mostrar o Marcos
--
--   select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-000000000000', false); -- ninguém
--   select * from babies;          -- deve vir vazio
--
--   reset role;                    -- volta a ser dono
-- ---------------------------------------------------------------------


-- =====================================================================
-- Laços e Marcos — banco de dados de exemplo (Supabase / PostgreSQL)
-- Como usar: Supabase > SQL Editor > cole tudo > Run.
-- Partes: 1) tabelas  2) segurança (RLS)  3) funções  4) catálogos  5) dados de exemplo
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1) TABELAS
-- ---------------------------------------------------------------------

-- Perfil de quem usa o app (1 para 1 com auth.users, que o Supabase já cria)
create table public.profiles (
  id          uuid primary key references auth.users(id) on delete cascade,
  name        text not null,
  phone       text,
  created_at  timestamptz not null default now()
);

-- Bebês
create table public.babies (
  id          uuid primary key default gen_random_uuid(),
  name        text not null,
  birth_date  date not null,
  photo_url   text,
  created_by  uuid references public.profiles(id),
  created_at  timestamptz not null default now()
);

-- Quem acompanha cada bebê (N:N: mãe, pai, babá, avós...)
create table public.baby_caregivers (
  baby_id       uuid not null references public.babies(id) on delete cascade,
  profile_id    uuid not null references public.profiles(id) on delete cascade,
  relationship  text not null check (relationship in ('mae','pai','avo_f','avo_m','baba','outro')),
  access_role   text not null default 'editor' check (access_role in ('admin','editor','viewer')),
  joined_at     timestamptz not null default now(),
  primary key (baby_id, profile_id)
);

-- Códigos de convite ("Inserir código de convite")
create table public.baby_invites (
  id            uuid primary key default gen_random_uuid(),
  baby_id       uuid not null references public.babies(id) on delete cascade,
  code          text not null unique,
  relationship  text not null check (relationship in ('mae','pai','avo_f','avo_m','baba','outro')),
  access_role   text not null default 'editor' check (access_role in ('admin','editor','viewer')),
  created_by    uuid references public.profiles(id),
  expires_at    timestamptz not null default now() + interval '7 days',
  used_by       uuid references public.profiles(id),
  used_at       timestamptz
);

-- Catálogo de marcos do desenvolvimento (igual para todos os bebês)
create table public.milestones (
  id                 smallint generated always as identity primary key,
  title              text not null,
  category           text not null check (category in ('motor_grosso','motor_fino','linguagem','social_cognitivo')),
  expected_month_min smallint not null,
  expected_month_max smallint not null
);

-- Registro de um marco para um bebê (tela "Registrar marco")
create table public.baby_milestones (
  id            uuid primary key default gen_random_uuid(),
  baby_id       uuid not null references public.babies(id) on delete cascade,
  milestone_id  smallint not null references public.milestones(id),
  status        text not null check (status in ('concluido','em_desenvolvimento','atencao')),
  achieved_on   date,
  notes         text,
  registered_by uuid references public.profiles(id),
  created_at    timestamptz not null default now(),
  unique (baby_id, milestone_id)
);

-- Fotos e vídeos (o arquivo fica no Storage; aqui só o caminho)
create table public.baby_media (
  id                uuid primary key default gen_random_uuid(),
  baby_id           uuid not null references public.babies(id) on delete cascade,
  baby_milestone_id uuid references public.baby_milestones(id) on delete cascade,
  media_type        text not null check (media_type in ('foto','video')),
  storage_path      text not null,   -- padrão: <baby_id>/<arquivo>
  created_by        uuid references public.profiles(id),
  created_at        timestamptz not null default now()
);

-- Catálogo de vacinas (calendário infantil)
create table public.vaccines (
  id                smallint generated always as identity primary key,
  name              text not null,
  dose_label        text not null,
  recommended_month smallint not null    -- 0 = ao nascer
);

-- Vacinas aplicadas em cada bebê
create table public.baby_vaccines (
  id            uuid primary key default gen_random_uuid(),
  baby_id       uuid not null references public.babies(id) on delete cascade,
  vaccine_id    smallint not null references public.vaccines(id),
  applied_on    date not null,
  lot           text,
  place         text,
  notes         text,
  registered_by uuid references public.profiles(id),
  created_at    timestamptz not null default now(),
  unique (baby_id, vaccine_id)
);

-- Agenda (consultas, retornos, lembretes)
create table public.appointments (
  id            uuid primary key default gen_random_uuid(),
  baby_id       uuid not null references public.babies(id) on delete cascade,
  title         text not null,
  scheduled_at  timestamptz not null,
  notes         text,
  created_by    uuid references public.profiles(id),
  created_at    timestamptz not null default now()
);

create index on public.baby_caregivers (profile_id);
create index on public.baby_milestones (baby_id);
create index on public.baby_vaccines (baby_id);
create index on public.appointments (baby_id, scheduled_at);

-- Resumo para a home ("65% dos marcos alcançados")
create view public.baby_progress with (security_invoker = true) as
select
  b.id as baby_id,
  count(*) filter (where bm.status = 'concluido')          as concluidos,
  count(*) filter (where bm.status = 'em_desenvolvimento') as em_desenvolvimento,
  count(*) filter (where bm.status = 'atencao')            as atencao,
  (select count(*) from public.milestones)                 as total_marcos,
  round(100.0 * count(*) filter (where bm.status = 'concluido')
        / (select count(*) from public.milestones))        as percentual
from public.babies b
left join public.baby_milestones bm on bm.baby_id = b.id
group by b.id;

-- Cria o perfil automaticamente quando alguém se cadastra
create function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, name)
  values (new.id, coalesce(new.raw_user_meta_data->>'name', split_part(new.email, '@', 1)))
  on conflict do nothing;
  return new;
end $$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------------------------------------------------------------------
-- 2) SEGURANÇA (Row Level Security): cada pessoa só vê os bebês que acompanha
-- ---------------------------------------------------------------------

create function public.is_caregiver(b uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from baby_caregivers where baby_id = b and profile_id = auth.uid());
$$;

create function public.can_edit(b uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from baby_caregivers
                 where baby_id = b and profile_id = auth.uid() and access_role in ('admin','editor'));
$$;

create function public.is_admin(b uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from baby_caregivers
                 where baby_id = b and profile_id = auth.uid() and access_role = 'admin');
$$;

alter table public.profiles        enable row level security;
alter table public.babies          enable row level security;
alter table public.baby_caregivers enable row level security;
alter table public.baby_invites    enable row level security;
alter table public.milestones      enable row level security;
alter table public.baby_milestones enable row level security;
alter table public.baby_media      enable row level security;
alter table public.vaccines        enable row level security;
alter table public.baby_vaccines   enable row level security;
alter table public.appointments    enable row level security;

-- profiles: vê o próprio e o de quem divide algum bebê com você
create policy "profiles_select" on public.profiles for select to authenticated
  using (id = auth.uid() or exists (
    select 1 from baby_caregivers a join baby_caregivers b on a.baby_id = b.baby_id
    where a.profile_id = auth.uid() and b.profile_id = profiles.id));
create policy "profiles_update_own" on public.profiles for update to authenticated
  using (id = auth.uid());

-- catálogos: leitura para qualquer usuário logado
create policy "milestones_select" on public.milestones for select to authenticated using (true);
create policy "vaccines_select"   on public.vaccines   for select to authenticated using (true);

-- babies
create policy "babies_select" on public.babies for select to authenticated using (is_caregiver(id));
create policy "babies_update" on public.babies for update to authenticated using (can_edit(id));
create policy "babies_delete" on public.babies for delete to authenticated using (is_admin(id));

-- baby_caregivers (inserção só pelas funções create_baby / accept_invite)
create policy "caregivers_select" on public.baby_caregivers for select to authenticated using (is_caregiver(baby_id));
create policy "caregivers_update" on public.baby_caregivers for update to authenticated using (is_admin(baby_id));
create policy "caregivers_delete" on public.baby_caregivers for delete to authenticated
  using (is_admin(baby_id) or profile_id = auth.uid());

-- convites: só admin
create policy "invites_admin" on public.baby_invites for all to authenticated
  using (is_admin(baby_id)) with check (is_admin(baby_id));

-- tabelas filhas: todos os cuidadores veem; admin/editor escrevem
create policy "bm_select" on public.baby_milestones for select to authenticated using (is_caregiver(baby_id));
create policy "bm_write"  on public.baby_milestones for all to authenticated
  using (can_edit(baby_id)) with check (can_edit(baby_id));

create policy "media_select" on public.baby_media for select to authenticated using (is_caregiver(baby_id));
create policy "media_write"  on public.baby_media for all to authenticated
  using (can_edit(baby_id)) with check (can_edit(baby_id));

create policy "bv_select" on public.baby_vaccines for select to authenticated using (is_caregiver(baby_id));
create policy "bv_write"  on public.baby_vaccines for all to authenticated
  using (can_edit(baby_id)) with check (can_edit(baby_id));

create policy "appt_select" on public.appointments for select to authenticated using (is_caregiver(baby_id));
create policy "appt_write"  on public.appointments for all to authenticated
  using (can_edit(baby_id)) with check (can_edit(baby_id));

-- Storage privado para fotos e vídeos (pasta = id do bebê)
insert into storage.buckets (id, name, public) values ('baby-media', 'baby-media', false)
on conflict do nothing;

create policy "media_storage_select" on storage.objects for select to authenticated
  using (bucket_id = 'baby-media' and is_caregiver(((storage.foldername(name))[1])::uuid));
create policy "media_storage_insert" on storage.objects for insert to authenticated
  with check (bucket_id = 'baby-media' and can_edit(((storage.foldername(name))[1])::uuid));
create policy "media_storage_delete" on storage.objects for delete to authenticated
  using (bucket_id = 'baby-media' and can_edit(((storage.foldername(name))[1])::uuid));

-- ---------------------------------------------------------------------
-- 3) FUNÇÕES CHAMADAS PELO FLUTTER (supabase.rpc)
-- ---------------------------------------------------------------------

-- "Criar perfil do bebê": cria o bebê e já vincula quem criou como admin
create function public.create_baby(p_name text, p_birth date, p_relationship text)
returns uuid language plpgsql security definer set search_path = public as $$
declare v_id uuid;
begin
  insert into babies (name, birth_date, created_by) values (p_name, p_birth, auth.uid())
  returning id into v_id;
  insert into baby_caregivers (baby_id, profile_id, relationship, access_role)
  values (v_id, auth.uid(), p_relationship, 'admin');
  return v_id;
end $$;

-- Gera um código de convite (só admin do bebê)
create function public.create_invite(p_baby uuid, p_relationship text, p_role text default 'editor')
returns text language plpgsql security definer set search_path = public as $$
declare v_code text := upper(substr(md5(random()::text || clock_timestamp()::text), 1, 8));
begin
  if not is_admin(p_baby) then raise exception 'Sem permissão para convidar'; end if;
  insert into baby_invites (baby_id, code, relationship, access_role, created_by)
  values (p_baby, v_code, p_relationship, p_role, auth.uid());
  return v_code;
end $$;

-- "Inserir código de convite"
create function public.accept_invite(p_code text)
returns uuid language plpgsql security definer set search_path = public as $$
declare v baby_invites;
begin
  select * into v from baby_invites
  where code = upper(p_code) and used_at is null and expires_at > now();
  if not found then raise exception 'Convite inválido ou expirado'; end if;
  insert into baby_caregivers (baby_id, profile_id, relationship, access_role)
  values (v.baby_id, auth.uid(), v.relationship, v.access_role)
  on conflict do nothing;
  update baby_invites set used_by = auth.uid(), used_at = now() where id = v.id;
  return v.baby_id;
end $$;


-- =====================================================================
-- Laços e Marcos — MIGRAÇÃO v2 (rode DEPOIS do lacos_e_marcos_supabase.sql)
-- Novidades: memórias, curtidas, comentários, compartilhamento, filtros/álbum,
-- notificações, alerta de marco atrasado, orientações e dica do dia.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 0) AJUSTES NAS TABELAS EXISTENTES
-- ---------------------------------------------------------------------

alter table public.profiles add column avatar_url text;

-- Botão "Notificações" do perfil (por pessoa, por bebê)
alter table public.baby_caregivers add column notifications_enabled boolean not null default true;

-- Novo tipo de vínculo: tio/tia (aparece como "Tia Lú" nas telas)
alter table public.baby_caregivers drop constraint baby_caregivers_relationship_check;
alter table public.baby_caregivers add constraint baby_caregivers_relationship_check
  check (relationship in ('mae','pai','avo_f','avo_m','baba','tio_a','outro'));
alter table public.baby_invites drop constraint baby_invites_relationship_check;
alter table public.baby_invites add constraint baby_invites_relationship_check
  check (relationship in ('mae','pai','avo_f','avo_m','baba','tio_a','outro'));

-- Agenda: "Agendar conversa com profissional"
alter table public.appointments add column kind text not null default 'consulta'
  check (kind in ('consulta','vacina','conversa_profissional','lembrete'));

-- Permissões por perfil (conforme tela "Home personalizado"):
--   admin  = mãe/pai: acesso completo, convida cuidadores, altera configurações
--   editor = babá/avós: registra marcos e observações, NÃO altera configurações
--   viewer = só visualiza (ex.: tia)
-- Antes, editor podia alterar o bebê; agora só admin.
drop policy "babies_update" on public.babies;
create policy "babies_update" on public.babies for update to authenticated using (is_admin(id));

-- Idade do bebê em meses completos
create function public.baby_age_months(p_birth date) returns int
language sql stable as $$
  select (extract(year from age(current_date, p_birth)) * 12 + extract(month from age(current_date, p_birth)))::int;
$$;


-- Progresso: agora também informa quantos marcos já eram esperados para a idade
-- (as telas mostram "8/16" e "11 de 25": escolham qual denominador usar)
create or replace view public.baby_progress with (security_invoker = true) as
select
  b.id as baby_id,
  count(*) filter (where bm.status = 'concluido')          as concluidos,
  count(*) filter (where bm.status = 'em_desenvolvimento') as em_desenvolvimento,
  count(*) filter (where bm.status = 'atencao')            as atencao,
  (select count(*) from public.milestones)                 as total_marcos,
  round(100.0 * count(*) filter (where bm.status = 'concluido')
        / (select count(*) from public.milestones))        as percentual,
  (select count(*) from public.milestones m
    where m.expected_month_min <= public.baby_age_months(b.birth_date)) as esperados_ate_idade
from public.babies b
left join public.baby_milestones bm on bm.baby_id = b.id
group by b.id;

-- ---------------------------------------------------------------------
-- 1) MEMÓRIAS
-- ---------------------------------------------------------------------

create table public.memories (
  id           uuid primary key default gen_random_uuid(),
  baby_id      uuid not null references public.babies(id) on delete cascade,
  created_by   uuid not null references public.profiles(id),
  caption      text check (char_length(caption) <= 500),
  memory_at    timestamptz not null default now(),       -- "Data e hora"
  milestone_id smallint references public.milestones(id), -- "Relacionar a um marco (opcional)"
  visibility   text not null default 'publico'
               check (visibility in ('publico','somente_eu','compartilhado')),
  created_at   timestamptz not null default now()
);
create index on public.memories (baby_id, memory_at desc);

-- Fotos/vídeos passam a pertencer a uma memória (1/3, 2/3... = position)
alter table public.baby_media
  add column memory_id uuid references public.memories(id) on delete cascade,
  add column position smallint not null default 1,
  add column duration_seconds int,
  add column thumbnail_path text;
create index on public.baby_media (memory_id);

-- Com quem a memória foi compartilhada (máx. 10) + mensagem (máx. 200)
create table public.memory_shares (
  memory_id  uuid not null references public.memories(id) on delete cascade,
  profile_id uuid not null references public.profiles(id) on delete cascade,
  message    text check (char_length(message) <= 200),
  shared_at  timestamptz not null default now(),
  primary key (memory_id, profile_id)
);

-- Link para "Copiar link" (a página pública precisaria de uma Edge Function)
create table public.memory_share_links (
  id         uuid primary key default gen_random_uuid(),
  memory_id  uuid not null references public.memories(id) on delete cascade,
  token      text not null unique default md5(random()::text || clock_timestamp()::text),
  created_by uuid not null references public.profiles(id),
  expires_at timestamptz,
  revoked    boolean not null default false
);

create table public.memory_likes (
  memory_id  uuid not null references public.memories(id) on delete cascade,
  profile_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (memory_id, profile_id)
);

create table public.memory_comments (
  id         uuid primary key default gen_random_uuid(),
  memory_id  uuid not null references public.memories(id) on delete cascade,
  author_id  uuid not null references public.profiles(id),
  body       text not null check (char_length(body) between 1 and 500),
  created_at timestamptz not null default now()
);
create index on public.memory_comments (memory_id, created_at);

-- Álbum por data: "Abril de 2024 — 12 itens"
create view public.album_by_month with (security_invoker = true) as
select m.baby_id, date_trunc('month', m.memory_at)::date as mes, count(bm.id) as itens
from public.memories m
join public.baby_media bm on bm.memory_id = m.id
group by m.baby_id, date_trunc('month', m.memory_at);

-- Quem pode ver uma memória:
--  público = todos que acompanham o bebê | somente_eu = só quem criou |
--  compartilhado = quem criou + pessoas escolhidas
create function public.can_view_memory(mem uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from memories m
    where m.id = mem and is_caregiver(m.baby_id) and (
      m.visibility = 'publico'
      or m.created_by = auth.uid()
      or (m.visibility = 'compartilhado' and exists (
            select 1 from memory_shares s where s.memory_id = m.id and s.profile_id = auth.uid()))
    ));
$$;

-- Regras do compartilhamento: até 10 pessoas, todas precisam acompanhar o bebê
create function public.check_memory_share() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if (select count(*) from memory_shares where memory_id = new.memory_id) >= 10 then
    raise exception 'Máximo de 10 pessoas por memória';
  end if;
  if not exists (select 1 from memories m join baby_caregivers c on c.baby_id = m.baby_id
                 where m.id = new.memory_id and c.profile_id = new.profile_id) then
    raise exception 'Essa pessoa não acompanha este bebê';
  end if;
  return new;
end $$;
create trigger memory_shares_check before insert on public.memory_shares
  for each row execute function public.check_memory_share();

-- ---------------------------------------------------------------------
-- 2) NOTIFICAÇÕES E ALERTAS
-- ---------------------------------------------------------------------

create table public.notifications (
  id         uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles(id) on delete cascade,
  baby_id    uuid references public.babies(id) on delete cascade,
  type       text not null check (type in ('alerta_marco','lembrete_agenda','curtida','comentario','compartilhamento','convite')),
  title      text not null,
  body       text,
  data       jsonb not null default '{}',
  read_at    timestamptz,
  created_at timestamptz not null default now()
);
create index on public.notifications (profile_id, created_at desc);

-- Cria a notificação respeitando o botão "Notificações" do perfil
create function public.notify(p_profile uuid, p_baby uuid, p_type text, p_title text, p_body text, p_data jsonb default '{}')
returns void language plpgsql security definer set search_path = public as $$
begin
  if exists (select 1 from baby_caregivers where baby_id = p_baby and profile_id = p_profile and notifications_enabled) then
    insert into notifications (profile_id, baby_id, type, title, body, data)
    values (p_profile, p_baby, p_type, p_title, p_body, p_data);
  end if;
end $$;
revoke execute on function public.notify(uuid, uuid, text, text, text, jsonb) from public, anon, authenticated;

create function public.trg_like_notify() returns trigger
language plpgsql security definer set search_path = public as $$
declare m memories; who text;
begin
  select * into m from memories where id = new.memory_id;
  if m.created_by <> new.profile_id then
    select name into who from profiles where id = new.profile_id;
    perform notify(m.created_by, m.baby_id, 'curtida', who || ' curtiu sua memória',
                   left(coalesce(m.caption, ''), 80), jsonb_build_object('memory_id', m.id));
  end if;
  return new;
end $$;
create trigger memory_likes_notify after insert on public.memory_likes
  for each row execute function public.trg_like_notify();

create function public.trg_comment_notify() returns trigger
language plpgsql security definer set search_path = public as $$
declare m memories; who text;
begin
  select * into m from memories where id = new.memory_id;
  if m.created_by <> new.author_id then
    select name into who from profiles where id = new.author_id;
    perform notify(m.created_by, m.baby_id, 'comentario', who || ' comentou na sua memória',
                   left(new.body, 80), jsonb_build_object('memory_id', m.id));
  end if;
  return new;
end $$;
create trigger memory_comments_notify after insert on public.memory_comments
  for each row execute function public.trg_comment_notify();

create function public.trg_share_notify() returns trigger
language plpgsql security definer set search_path = public as $$
declare m memories; who text;
begin
  select * into m from memories where id = new.memory_id;
  select name into who from profiles where id = m.created_by;
  perform notify(new.profile_id, m.baby_id, 'compartilhamento', who || ' compartilhou uma memória com você',
                 coalesce(new.message, ''), jsonb_build_object('memory_id', m.id));
  return new;
end $$;
create trigger memory_shares_notify after insert on public.memory_shares
  for each row execute function public.trg_share_notify();

-- Marcos "possivelmente atrasados": a idade passou da faixa esperada (até 2 meses depois)
-- e o marco ainda não foi registrado como concluído.
create view public.baby_milestone_alerts with (security_invoker = true) as
select b.id as baby_id, b.birth_date, m.id as milestone_id, m.title,
       m.expected_month_min, m.expected_month_max,
       public.baby_age_months(b.birth_date) as idade_meses
from public.babies b
join public.milestones m
  on public.baby_age_months(b.birth_date) > m.expected_month_max
 and public.baby_age_months(b.birth_date) <= m.expected_month_max + 2
where not exists (
  select 1 from public.baby_milestones bm
  where bm.baby_id = b.id and bm.milestone_id = m.id and bm.status = 'concluido');

-- Gera as notificações de alerta (1 vez por marco/pessoa). Rodar 1x por dia.
create function public.generate_milestone_alerts() returns int
language plpgsql security definer set search_path = public as $$
declare n int := 0; r record;
begin
  for r in
    select a.baby_id, a.milestone_id, a.title, c.profile_id
    from baby_milestone_alerts a
    join baby_caregivers c on c.baby_id = a.baby_id and c.access_role in ('admin','editor')
    where not exists (
      select 1 from notifications x
      where x.profile_id = c.profile_id and x.baby_id = a.baby_id and x.type = 'alerta_marco'
        and (x.data->>'milestone_id')::int = a.milestone_id)
  loop
    perform notify(r.profile_id, r.baby_id, 'alerta_marco', 'Atenção: marco possivelmente atrasado',
                   'O marco “' || r.title || '” ainda não foi registrado e já deveria ter sido observado.',
                   jsonb_build_object('milestone_id', r.milestone_id));
    n := n + 1;
  end loop;
  return n;
end $$;
revoke execute on function public.generate_milestone_alerts() from public, anon, authenticated;

-- Agendamento diário (ative a extensão pg_cron em Database > Extensions):
-- select cron.schedule('alertas-marcos', '0 12 * * *', 'select public.generate_milestone_alerts()');
-- Obs.: a notificação que aparece na tela de bloqueio do celular precisa de push (Firebase Cloud
-- Messaging). O banco guarda a notificação; uma Edge Function pode enviar o push.

-- ---------------------------------------------------------------------
-- 3) ORIENTAÇÕES E DICA DO DIA
-- ---------------------------------------------------------------------

create table public.content_categories (
  id          smallint generated always as identity primary key,
  slug        text not null unique,
  title       text not null,
  description text,
  icon        text,
  color       text
);

create table public.content_articles (
  id           uuid primary key default gen_random_uuid(),
  category_id  smallint not null references public.content_categories(id),
  title        text not null,
  summary      text,
  body         text not null,
  tips         text[] not null default '{}',   -- "Dicas práticas"
  min_month    smallint,                        -- opcional: mostrar só para certa idade
  max_month    smallint,
  image_path   text,
  published    boolean not null default true,
  created_at   timestamptz not null default now()
);
create index on public.content_articles (category_id);

create table public.daily_tips (
  id     smallint generated always as identity primary key,
  body   text not null,
  active boolean not null default true
);

-- Escolhe uma dica por dia (a mesma o dia todo)
create function public.get_daily_tip() returns text
language sql stable as $$
  select body from public.daily_tips where active
  order by md5(id::text || current_date::text) limit 1;
$$;

-- ---------------------------------------------------------------------
-- 4) SEGURANÇA (RLS) DAS NOVAS TABELAS
-- ---------------------------------------------------------------------

alter table public.memories           enable row level security;
alter table public.memory_shares      enable row level security;
alter table public.memory_share_links enable row level security;
alter table public.memory_likes       enable row level security;
alter table public.memory_comments    enable row level security;
alter table public.notifications      enable row level security;
alter table public.content_categories enable row level security;
alter table public.content_articles   enable row level security;
alter table public.daily_tips         enable row level security;

-- memórias
create policy "memories_select" on public.memories for select to authenticated using (can_view_memory(id));
create policy "memories_insert" on public.memories for insert to authenticated
  with check (can_edit(baby_id) and created_by = auth.uid());
create policy "memories_update" on public.memories for update to authenticated using (created_by = auth.uid());
create policy "memories_delete" on public.memories for delete to authenticated
  using (created_by = auth.uid() or is_admin(baby_id));

-- mídia: agora respeita a privacidade da memória
-- (a política antiga "media_write" valia para tudo, inclusive leitura; troco por políticas separadas)
drop policy "media_select" on public.baby_media;
drop policy "media_write"  on public.baby_media;
create policy "media_select" on public.baby_media for select to authenticated
  using (is_caregiver(baby_id) and (memory_id is null or can_view_memory(memory_id)));
create policy "media_insert" on public.baby_media for insert to authenticated with check (can_edit(baby_id));
create policy "media_update" on public.baby_media for update to authenticated using (can_edit(baby_id));
create policy "media_delete" on public.baby_media for delete to authenticated
  using (can_edit(baby_id) and (created_by = auth.uid() or is_admin(baby_id)));

-- compartilhamento: autor gerencia; destinatário enxerga o próprio
create policy "shares_select" on public.memory_shares for select to authenticated
  using (profile_id = auth.uid()
         or exists (select 1 from memories m where m.id = memory_id and m.created_by = auth.uid()));
create policy "shares_insert" on public.memory_shares for insert to authenticated
  with check (exists (select 1 from memories m where m.id = memory_id and m.created_by = auth.uid()));
create policy "shares_delete" on public.memory_shares for delete to authenticated
  using (exists (select 1 from memories m where m.id = memory_id and m.created_by = auth.uid()));

create policy "links_author" on public.memory_share_links for all to authenticated
  using (created_by = auth.uid())
  with check (created_by = auth.uid()
              and exists (select 1 from memories m where m.id = memory_id and m.created_by = auth.uid()));

-- curtidas e comentários: quem pode ver a memória pode interagir
create policy "likes_select" on public.memory_likes for select to authenticated using (can_view_memory(memory_id));
create policy "likes_insert" on public.memory_likes for insert to authenticated
  with check (profile_id = auth.uid() and can_view_memory(memory_id));
create policy "likes_delete" on public.memory_likes for delete to authenticated using (profile_id = auth.uid());

create policy "comments_select" on public.memory_comments for select to authenticated using (can_view_memory(memory_id));
create policy "comments_insert" on public.memory_comments for insert to authenticated
  with check (author_id = auth.uid() and can_view_memory(memory_id));
create policy "comments_delete" on public.memory_comments for delete to authenticated
  using (author_id = auth.uid()
         or exists (select 1 from memories m where m.id = memory_id and is_admin(m.baby_id)));

-- notificações: cada um vê e marca como lida só as suas
create policy "notif_select" on public.notifications for select to authenticated using (profile_id = auth.uid());
create policy "notif_update" on public.notifications for update to authenticated using (profile_id = auth.uid());

-- conteúdo: leitura para qualquer usuário logado
create policy "cat_select"  on public.content_categories for select to authenticated using (true);
create policy "art_select"  on public.content_articles   for select to authenticated using (published);
create policy "tips_select" on public.daily_tips         for select to authenticated using (active);
