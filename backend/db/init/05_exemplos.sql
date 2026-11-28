-- =====================================================================
-- Laços e Marcos — 05_EXEMPLOS (só para desenvolvimento!)
-- Dados falsos para o front já ter o que mostrar. NÃO usar em produção.
--
-- Usuários (senha de todos: senha123)
--   maria@teste.com  — mãe do Marcos (admin)
--   joao@teste.com   — pai do Marcos (editor)
--   lucia@teste.com  — avó do Marcos (viewer: só visualiza)
--   carla@teste.com  — mãe da Luísa (outra família; NÃO deve ver o Marcos)
--
-- As datas são relativas a "hoje", para as idades e alertas fazerem sentido
-- em qualquer dia em que o banco for criado.
-- =====================================================================

-- Usuários: o gatilho on_auth_user_created cria o perfil (profiles) sozinho
insert into auth.users (id, aud, role, email, raw_user_meta_data, encrypted_password, email_confirmed_at, created_at, updated_at)
values
  ('11111111-1111-1111-1111-111111111111', 'authenticated', 'authenticated', 'maria@teste.com',
   '{"name": "Maria Souza"}', '$2b$10$jfq/PTshI9MTSGFsQ9LuX.U9K/Tdc/lZgSbQnqwpVD1bR.ih/xD5C', now(), now(), now()),
  ('22222222-2222-2222-2222-222222222222', 'authenticated', 'authenticated', 'joao@teste.com',
   '{"name": "João Souza"}',  '$2b$10$jfq/PTshI9MTSGFsQ9LuX.U9K/Tdc/lZgSbQnqwpVD1bR.ih/xD5C', now(), now(), now()),
  ('33333333-3333-3333-3333-333333333333', 'authenticated', 'authenticated', 'lucia@teste.com',
   '{"name": "Lúcia Souza"}', '$2b$10$jfq/PTshI9MTSGFsQ9LuX.U9K/Tdc/lZgSbQnqwpVD1bR.ih/xD5C', now(), now(), now()),
  ('44444444-4444-4444-4444-444444444444', 'authenticated', 'authenticated', 'carla@teste.com',
   '{"name": "Carla Lima"}',  '$2b$10$jfq/PTshI9MTSGFsQ9LuX.U9K/Tdc/lZgSbQnqwpVD1bR.ih/xD5C', now(), now(), now());

update public.profiles set phone = '(85) 90000-0001' where id = '11111111-1111-1111-1111-111111111111';
update public.profiles set phone = '(85) 90000-0002' where id = '22222222-2222-2222-2222-222222222222';

-- Bebês
insert into public.babies (id, name, birth_date, sex, gestational_age_weeks, gestational_age_days, created_by) values
  ('aaaaaaaa-0000-0000-0000-000000000001', 'Marcos Vinicius Souza', current_date - interval '7 months 12 days',
   'masculino', 38, 2, '11111111-1111-1111-1111-111111111111'),
  ('bbbbbbbb-0000-0000-0000-000000000001', 'Luísa Lima', current_date - interval '3 months',
   'feminino', 34, 0, '44444444-4444-4444-4444-444444444444');

insert into public.baby_caregivers (baby_id, profile_id, relationship, access_role) values
  ('aaaaaaaa-0000-0000-0000-000000000001', '11111111-1111-1111-1111-111111111111', 'mae',   'admin'),
  ('aaaaaaaa-0000-0000-0000-000000000001', '22222222-2222-2222-2222-222222222222', 'pai',   'editor'),
  ('aaaaaaaa-0000-0000-0000-000000000001', '33333333-3333-3333-3333-333333333333', 'avo_f', 'viewer'),
  ('bbbbbbbb-0000-0000-0000-000000000001', '44444444-4444-4444-4444-444444444444', 'mae',   'admin');

-- Convite ainda não usado (para testar a tela "Inserir código de convite")
insert into public.baby_invites (baby_id, code, relationship, access_role, created_by) values
  ('aaaaaaaa-0000-0000-0000-000000000001', 'MARCOS01', 'tio_a', 'viewer', '11111111-1111-1111-1111-111111111111');

-- Marcos registrados do Marcos (7 meses). O marco 15 ("Localiza o som", 4–6 meses)
-- fica sem registro de propósito: ele aparece em /milestones/alerts.
insert into public.baby_milestones (baby_id, milestone_id, status, achieved_on, notes, registered_by)
select 'aaaaaaaa-0000-0000-0000-000000000001', m.id,
       case when m.id in (17, 18) then 'em_desenvolvimento'
            when m.id = 14 then 'atencao'
            else 'concluido' end,
       case when m.id in (17, 18, 14) then null
            else (current_date - interval '7 months 12 days' + (m.expected_month_max || ' months')::interval)::date end,
       case when m.id = 14 then 'Ainda não leva objetos à boca com frequência.' end,
       case when m.id % 2 = 0 then '22222222-2222-2222-2222-222222222222'::uuid
            else '11111111-1111-1111-1111-111111111111'::uuid end
from public.milestones m
where m.id in (1,2,3,4,5,6,7,8,9,10,11,12,13,14,16,17,18,33);

-- Vacinas aplicadas (até 6 meses)
insert into public.baby_vaccines (baby_id, vaccine_id, applied_on, lot, place, registered_by)
select 'aaaaaaaa-0000-0000-0000-000000000001', v.id,
       (current_date - interval '7 months 12 days' + (v.recommended_month || ' months')::interval)::date,
       'LOTE' || v.id, 'UBS Centro', '11111111-1111-1111-1111-111111111111'
from public.vaccines v
where v.recommended_month <= 6;

-- Crescimento
insert into public.growth_measurements (baby_id, measured_at, weight_kg, length_cm, head_circumference_cm, measurement_position, registered_by) values
  ('aaaaaaaa-0000-0000-0000-000000000001', current_date - interval '7 months 12 days', 3.30, 49.5, 34.5, 'deitado', '11111111-1111-1111-1111-111111111111'),
  ('aaaaaaaa-0000-0000-0000-000000000001', current_date - interval '6 months 12 days', 4.40, 54.0, 37.0, 'deitado', '11111111-1111-1111-1111-111111111111'),
  ('aaaaaaaa-0000-0000-0000-000000000001', current_date - interval '5 months 12 days', 5.50, 57.5, 39.0, 'deitado', '22222222-2222-2222-2222-222222222222'),
  ('aaaaaaaa-0000-0000-0000-000000000001', current_date - interval '3 months 12 days', 6.90, 63.0, 41.5, 'deitado', '11111111-1111-1111-1111-111111111111'),
  ('aaaaaaaa-0000-0000-0000-000000000001', current_date - interval '1 month 12 days',  7.80, 67.0, 43.0, 'deitado', '11111111-1111-1111-1111-111111111111'),
  ('bbbbbbbb-0000-0000-0000-000000000001', current_date - interval '3 months',         2.20, 45.0, 31.0, 'deitado', '44444444-4444-4444-4444-444444444444');

-- Memórias (as imagens ficam em backend/media/<id do bebê>/)
insert into public.memories (id, baby_id, created_by, caption, memory_at, milestone_id, visibility) values
  ('cccccccc-0000-0000-0000-000000000001', 'aaaaaaaa-0000-0000-0000-000000000001', '11111111-1111-1111-1111-111111111111',
   'Primeiro dia em casa! 💚', now() - interval '7 months 10 days', null, 'publico'),
  ('cccccccc-0000-0000-0000-000000000002', 'aaaaaaaa-0000-0000-0000-000000000001', '22222222-2222-2222-2222-222222222222',
   'Rolou sozinho no tapete!', now() - interval '2 months', 16, 'publico'),
  ('cccccccc-0000-0000-0000-000000000003', 'aaaaaaaa-0000-0000-0000-000000000001', '11111111-1111-1111-1111-111111111111',
   'Foto só para mim.', now() - interval '20 days', null, 'somente_eu'),
  ('cccccccc-0000-0000-0000-000000000004', 'aaaaaaaa-0000-0000-0000-000000000001', '11111111-1111-1111-1111-111111111111',
   'Mandando para o papai ver.', now() - interval '3 days', 17, 'compartilhado'),
  ('cccccccc-0000-0000-0000-000000000005', 'bbbbbbbb-0000-0000-0000-000000000001', '44444444-4444-4444-4444-444444444444',
   'Luísa dormindo.', now() - interval '1 month', null, 'publico');

insert into public.baby_media (id, baby_id, memory_id, media_type, storage_path, position, created_by) values
  ('dddddddd-0000-0000-0000-000000000001', 'aaaaaaaa-0000-0000-0000-000000000001', 'cccccccc-0000-0000-0000-000000000001',
   'foto', 'aaaaaaaa-0000-0000-0000-000000000001/primeiro_dia.png', 1, '11111111-1111-1111-1111-111111111111'),
  ('dddddddd-0000-0000-0000-000000000002', 'aaaaaaaa-0000-0000-0000-000000000001', 'cccccccc-0000-0000-0000-000000000001',
   'foto', 'aaaaaaaa-0000-0000-0000-000000000001/familia.jpg', 2, '11111111-1111-1111-1111-111111111111'),
  ('dddddddd-0000-0000-0000-000000000003', 'aaaaaaaa-0000-0000-0000-000000000001', 'cccccccc-0000-0000-0000-000000000002',
   'foto', 'aaaaaaaa-0000-0000-0000-000000000001/rolou.jpg', 1, '22222222-2222-2222-2222-222222222222'),
  ('dddddddd-0000-0000-0000-000000000004', 'aaaaaaaa-0000-0000-0000-000000000001', 'cccccccc-0000-0000-0000-000000000003',
   'foto', 'aaaaaaaa-0000-0000-0000-000000000001/so_para_mim.jpg', 1, '11111111-1111-1111-1111-111111111111'),
  ('dddddddd-0000-0000-0000-000000000005', 'aaaaaaaa-0000-0000-0000-000000000001', 'cccccccc-0000-0000-0000-000000000004',
   'video', 'aaaaaaaa-0000-0000-0000-000000000001/video_papai.mp4', 1, '11111111-1111-1111-1111-111111111111');
update public.baby_media set duration_seconds = 42 where id = 'dddddddd-0000-0000-0000-000000000005';

-- Compartilhada com o pai. Gera notificação de compartilhamento pelo gatilho.
insert into public.memory_shares (memory_id, profile_id, message) values
  ('cccccccc-0000-0000-0000-000000000004', '22222222-2222-2222-2222-222222222222', 'Olha que fofo!');

-- Curtidas e comentários (geram notificações para a autora pelos gatilhos)
insert into public.memory_likes (memory_id, profile_id) values
  ('cccccccc-0000-0000-0000-000000000001', '22222222-2222-2222-2222-222222222222'),
  ('cccccccc-0000-0000-0000-000000000001', '33333333-3333-3333-3333-333333333333'),
  ('cccccccc-0000-0000-0000-000000000002', '11111111-1111-1111-1111-111111111111');

insert into public.memory_comments (memory_id, author_id, body, created_at) values
  ('cccccccc-0000-0000-0000-000000000001', '33333333-3333-3333-3333-333333333333', 'Que lindo, meu netinho! 😍', now() - interval '7 months 9 days'),
  ('cccccccc-0000-0000-0000-000000000002', '11111111-1111-1111-1111-111111111111', 'Que orgulho!', now() - interval '2 months');

-- Agenda
insert into public.appointments (baby_id, title, scheduled_at, notes, kind, created_by) values
  ('aaaaaaaa-0000-0000-0000-000000000001', 'Consulta com a pediatra', now() + interval '5 days',  'Levar a caderneta.', 'consulta', '11111111-1111-1111-1111-111111111111'),
  ('aaaaaaaa-0000-0000-0000-000000000001', 'Vacina: febre amarela',  now() + interval '50 days', null, 'vacina', '11111111-1111-1111-1111-111111111111'),
  ('aaaaaaaa-0000-0000-0000-000000000001', 'Consulta de rotina',      now() - interval '30 days', null, 'consulta', '11111111-1111-1111-1111-111111111111');

-- Gera os alertas de marco atrasado (o marco 15 do Marcos)
select public.generate_milestone_alerts();
