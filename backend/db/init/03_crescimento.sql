-- =====================================================================
-- Laços e Marcos — 03_CRESCIMENTO (roda depois do 02_auth_api.sql)
--
-- ATENÇÃO: RECRIADO A PARTIR DO RASCUNHO (diagrama exportado do banco real).
-- O rascunho tem as colunas, mas não tem os CHECKs, as regras de RLS nem a
-- definição das views. O que está aqui é um palpite que funciona; quando
-- houver o backup "Plain / Only schema" do banco atual, este arquivo deve
-- ser substituído pela versão real.
--
-- Diferenças intencionais em relação ao rascunho:
--   * growth_measurements.baby_id com ON DELETE CASCADE (no rascunho não tem,
--     e isso impede excluir um bebê que tenha medidas)
--   * registered_by aceita nulo e usa ON DELETE SET NULL (igual às outras tabelas)
-- =====================================================================

-- Novas colunas do bebê
alter table public.babies
  add column if not exists sex                   text,      -- valores aceitos: confirmar com o banco real
  add column if not exists gestational_age_weeks smallint,  -- idade gestacional ao nascer
  add column if not exists gestational_age_days  smallint;

-- Medidas de crescimento
create table public.growth_measurements (
  id                           uuid primary key default gen_random_uuid(),
  baby_id                      uuid not null references public.babies(id) on delete cascade,
  measured_at                  date not null,
  weight_kg                    numeric(5,2),
  length_cm                    numeric(5,2),
  head_circumference_cm        numeric(5,2),
  measurement_position         text,         -- ex.: 'deitado' / 'em_pe' (confirmar)
  registered_by                uuid references public.profiles(id) on delete set null,
  created_at                   timestamptz not null default now(),
  -- escores-z (curvas da OMS). Ainda não há nada que preencha estes campos.
  weight_for_age_z             numeric,
  length_for_age_z             numeric,
  head_circumference_for_age_z numeric,
  bmi_for_age_z                numeric
);
create index on public.growth_measurements (baby_id, measured_at);

alter table public.growth_measurements enable row level security;
create policy "growth_select" on public.growth_measurements for select to authenticated
  using (is_caregiver(baby_id));
create policy "growth_write" on public.growth_measurements for all to authenticated
  using (can_edit(baby_id)) with check (can_edit(baby_id));

-- Idade na data da medida. Idade corrigida só para prematuros (< 37 semanas):
-- desconta o que faltou para 40 semanas.
create view public.growth_measurements_with_age with (security_invoker = true) as
select
  g.id                    as measurement_id,
  g.baby_id,
  b.name                  as baby_name,
  b.sex,
  b.birth_date,
  g.measured_at,
  g.weight_kg,
  g.length_cm,
  g.head_circumference_cm,
  g.measurement_position,
  (g.measured_at - b.birth_date)::int as chronological_age_days,
  case
    when b.gestational_age_weeks is not null
     and b.gestational_age_weeks * 7 + coalesce(b.gestational_age_days, 0) < 259
    then ((g.measured_at - b.birth_date)
          - (280 - (b.gestational_age_weeks * 7 + coalesce(b.gestational_age_days, 0))))::int
    else (g.measured_at - b.birth_date)::int
  end                     as corrected_age_days
from public.growth_measurements g
join public.babies b on b.id = g.baby_id;

-- Para os gráficos: comprimento ajustado pela posição (padrão OMS: até 2 anos
-- se mede deitado; medido em pé soma 0,7 cm, e depois dos 2 anos medido deitado
-- desconta 0,7 cm) e IMC.
create view public.growth_measurements_dashboard with (security_invoker = true) as
select
  a.*,
  case
    when a.length_cm is null then null
    when a.chronological_age_days < 731 and a.measurement_position = 'em_pe'   then a.length_cm + 0.7
    when a.chronological_age_days >= 731 and a.measurement_position = 'deitado' then a.length_cm - 0.7
    else a.length_cm
  end as length_for_chart_cm,
  case
    when a.weight_kg is not null and a.length_cm > 0
    then round(a.weight_kg / ((a.length_cm / 100.0) ^ 2), 2)
  end as bmi
from public.growth_measurements_with_age a;
