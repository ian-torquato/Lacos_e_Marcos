-- =====================================================================
-- Laços e Marcos — 02_AUTH_API (roda depois do 01_estrutura.sql)
-- Ajustes para o login ser feito pela API em Python (sem o Supabase):
--   * senha criptografada (bcrypt) em auth.users
--   * e-mail único
--   * auth.users deixa de ser legível pelo papel "authenticated"
--   * funções para a API ler e-mails sem expor a tabela inteira
-- =====================================================================

-- Mesmo nome de coluna usado pelo Supabase, para manter compatibilidade.
alter table auth.users add column if not exists encrypted_password text;

create unique index if not exists users_email_unique on auth.users (lower(email));

-- O 01_estrutura.sql dá "grant all" em auth.users para anon/authenticated.
-- Com a API acessando o banco como "authenticated", isso deixaria qualquer
-- usuário logado ler e-mails e senhas (criptografadas) de todo mundo.
revoke all on all tables in schema auth from anon, authenticated;

-- E-mail do usuário logado (tela de perfil)
create or replace function public.my_email() returns text
language sql stable security definer set search_path = public, auth as $$
  select email from auth.users where id = auth.uid();
$$;

-- E-mails dos cuidadores de um bebê, só para quem também acompanha esse bebê
create or replace function public.caregiver_contacts(p_baby uuid)
returns table (profile_id uuid, email text)
language sql stable security definer set search_path = public, auth as $$
  select c.profile_id, u.email
  from baby_caregivers c
  join auth.users u on u.id = c.profile_id
  where c.baby_id = p_baby and is_caregiver(p_baby);
$$;
