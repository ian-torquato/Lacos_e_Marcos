-- =====================================================================
-- Laços e Marcos — 02_CATALOGOS (rode depois do 01_estrutura.sql)
-- Dados que o app usa de verdade: marcos do desenvolvimento, vacinas,
-- categorias/artigos de orientações e dicas do dia.
-- =====================================================================


-- ---------------------------------------------------------------------
-- 4) CATÁLOGOS (iguais para todos)
-- ---------------------------------------------------------------------

-- Marcos (idade esperada em meses: de X até X+1). Revisar com profissional de saúde.
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (1, 'Postura: pernas e braços fletidos, cabeça lateralizada ', 'motor_grosso', 0, 1);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (2, 'Observa um rosto ', 'social_cognitivo', 0, 1);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (3, 'Reage ao som ', 'social_cognitivo', 0, 1);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (4, 'Eleva a cabeça', 'motor_grosso', 0, 1);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (5, 'Sorri quando estimulada', 'social_cognitivo', 1, 2);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (6, 'Abre as mãos', 'motor_fino', 1, 2);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (7, 'Emite sons', 'linguagem', 1, 2);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (8, 'Movimenta os membros', 'motor_grosso', 1, 2);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (9, 'Responde ativamente ao contato social', 'social_cognitivo', 2, 4);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (10, 'Segura objetos', 'motor_fino', 2, 4);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (11, 'Emite sons, ri alto', 'linguagem', 2, 4);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (12, 'Levanta a cabeça e apoia-se nos antebraços, de bruços', 'motor_grosso', 2, 4);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (13, 'Busca ativa de objetos', 'motor_fino', 4, 6);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (14, 'Leva objetos à boca', 'motor_fino', 4, 6);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (15, 'Localiza o som', 'social_cognitivo', 4, 6);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (16, 'Muda de posição (rola)', 'motor_grosso', 4, 6);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (17, 'Brinca de esconde-achou', 'social_cognitivo', 6, 9);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (18, 'Transfere objetos de uma mão para outra', 'motor_fino', 6, 9);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (19, 'Duplica sílabas', 'linguagem', 6, 9);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (20, 'Senta-se sem apoio', 'motor_grosso', 6, 9);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (21, 'Imita gestos', 'social_cognitivo', 9, 12);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (22, 'Faz pinça', 'motor_fino', 9, 12);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (23, 'Produz “jargão”', 'linguagem', 9, 12);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (24, 'Anda com apoio', 'motor_grosso', 9, 12);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (25, 'Mostra o que quer', 'social_cognitivo', 12, 15);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (26, 'Coloca blocos na caneca', 'motor_fino', 12, 15);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (27, 'Diz uma palavra', 'linguagem', 12, 15);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (28, 'Anda sem apoio', 'motor_grosso', 12, 15);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (29, 'Usa colher ou garfo', 'motor_fino', 15, 18);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (30, 'Constrói torre de 2 cubos', 'motor_fino', 15, 18);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (31, 'Fala 3 palavras', 'linguagem', 15, 18);
INSERT INTO public.milestones (id, title, category, expected_month_min, expected_month_max) OVERRIDING SYSTEM VALUE VALUES (32, 'Anda para trás', 'motor_grosso', 15, 18);
-- [ajuste backend] os INSERTs acima passam o id explicitamente; a coluna é
-- "generated always as identity", então precisam de OVERRIDING SYSTEM VALUE e a
-- sequência tem que andar até o maior id, senão o próximo insert repete o id 1.
select setval(pg_get_serial_sequence('public.milestones', 'id'), (select max(id) from public.milestones));

-- Vacinas do primeiro ano e início do segundo (baseado no calendário do PNI).
-- IMPORTANTE: conferir com o calendário vigente do Ministério da Saúde / Caderneta da Criança.
insert into public.vaccines (name, dose_label, recommended_month) values
  ('BCG',                'Dose única',   0),
  ('Hepatite B',         'Ao nascer',    0),
  ('Pentavalente',       '1ª dose',      2),
  ('Pentavalente',       '2ª dose',      4),
  ('Pentavalente',       '3ª dose',      6),
  ('VIP (poliomielite)', '1ª dose',      2),
  ('VIP (poliomielite)', '2ª dose',      4),
  ('VIP (poliomielite)', '3ª dose',      6),
  ('Pneumocócica 10V',   '1ª dose',      2),
  ('Pneumocócica 10V',   '2ª dose',      4),
  ('Pneumocócica 10V',   'Reforço',     12),
  ('Rotavírus',          '1ª dose',      2),
  ('Rotavírus',          '2ª dose',      4),
  ('Meningocócica C',    '1ª dose',      3),
  ('Meningocócica C',    '2ª dose',      5),
  ('Meningocócica C',    'Reforço',     12),
  ('Febre amarela',      '1ª dose',      9),
  ('Tríplice viral',     '1ª dose',     12),
  ('Tetra viral',        'Dose',        15),
  ('Hepatite A',         'Dose única',  15),
  ('DTP',                '1º reforço',  15),
  ('VOP (gotinha)',      '1º reforço',  15);

-- [ajuste backend] Os 3 UPDATEs abaixo procuram títulos que NÃO existem na lista
-- inserida acima ('Sustenta a cabeça', 'Senta sem apoio', 'Rola de barriga para cima'),
-- então hoje não alteram nada. Confirmar se esses marcos deveriam ser inseridos.
-- Ajuste de faixas de idade para bater com as novas telas
update public.milestones set expected_month_min = 2, expected_month_max = 3 where title = 'Sustenta a cabeça';
update public.milestones set expected_month_min = 6, expected_month_max = 7 where title = 'Senta sem apoio';
update public.milestones set title = 'Rola de barriga para as costas', expected_month_min = 4, expected_month_max = 6
  where title = 'Rola de barriga para cima';
insert into public.milestones (title, category, expected_month_min, expected_month_max)
values ('Leva as mãos à boca', 'motor_fino', 3, 4);

-- ---------------------------------------------------------------------
-- 5) DADOS INICIAIS DE CONTEÚDO (da tela Orientações)
-- ---------------------------------------------------------------------

insert into public.content_categories (slug, title, description, icon, color) values
  ('estimulacao',   'Estimulação',    'Dicas simples para ajudar no desenvolvimento do bebê.', 'teddy',  'verde'),
  ('sinais-alerta', 'Sinais de alerta','Fique atento a sinais que podem indicar atrasos.',      'alert',  'vermelho'),
  ('cuidados',      'Cuidados gerais', 'Cuidados importantes para a saúde e bem-estar.',        'shield', 'azul'),
  ('vacinacao',     'Vacinação',       'Calendário vacinal e informações importantes.',         'syringe','verde-claro');

insert into public.content_articles (category_id, title, summary, body, tips)
select id, 'Brincadeiras que estimulam o desenvolvimento',
  'Atividades simples do dia a dia ajudam no desenvolvimento do bebê.',
  'Brincar é essencial para o crescimento do seu bebê! Atividades simples do dia a dia ajudam no desenvolvimento motor, cognitivo, emocional e social.',
  array['Converse e cante para o bebê.', 'Ofereça brinquedos seguros e coloridos.', 'Reserve um tempo diário para brincar junto.']
from public.content_categories where slug = 'estimulacao';
-- Os textos de "Sinais de alerta", "Cuidados gerais" e "Vacinação" devem ser escritos/revisados
-- por um profissional de saúde antes de entrar aqui.

insert into public.daily_tips (body) values
  ('Estimule com carinho e brincadeiras todos os dias. 💚'),
  ('Fale, brinque e elogie seu bebê todos os dias. 💚');

select name, dose_label, recommended_month
from public.vaccines order by recommended_month, name;