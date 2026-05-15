-- ============================================================
-- Seed data — TaskFlow
-- ============================================================
-- IMPORTANTE: o seed inclui propositalmente dados "sujos" para
-- exercitar queries de QA reais:
--
-- - Email duplicado em variação de caixa (BUG-002)
-- - Email com formato inválido (BUG-001 que escapou ao validador)
-- - Tarefa órfã (user_id que não existe) — bug de integridade
-- - Usuário cadastrado mas que nunca logou
-- - Tarefa marcada como concluída sem completed_at preenchido
-- - Espaços em branco em campos
-- ============================================================

-- ----------- USUÁRIOS -----------

INSERT INTO users (id, name, email, password_hash, is_active, created_at, last_login_at) VALUES
    (1, 'Maria Silva',    'maria.silva@exemplo.com', 'hash_1', 1, '2026-01-10 09:00:00', '2026-05-14 18:30:00'),
    (2, 'João Souza',     'joao@exemplo.com',        'hash_2', 1, '2026-01-15 10:00:00', '2026-05-13 09:15:00'),
    (3, 'Ana Pereira',    'ana.pereira@exemplo.com', 'hash_3', 1, '2026-02-01 11:00:00', NULL),  -- nunca logou
    (4, 'Carlos Mendes',  'carlos@exemplo.com',      'hash_4', 0, '2026-02-10 12:00:00', '2026-03-01 10:00:00'),  -- desativado
    (5, 'Maria Silva',    'MARIA.SILVA@EXEMPLO.COM', 'hash_5', 1, '2026-02-15 14:00:00', '2026-05-10 11:00:00'),  -- DUPLICADO em caixa diferente
    (6, 'Bruno Almeida',  'bruno@exemplo.com',       'hash_6', 1, '2026-03-01 15:00:00', '2026-05-15 08:00:00'),
    (7, 'Lucia Santos',   'lucia@invalido',          'hash_7', 1, '2026-03-15 16:00:00', '2026-04-01 17:00:00'),  -- email sem TLD (BUG-001)
    (8, 'Pedro Oliveira', '  pedro@exemplo.com  ',   'hash_8', 1, '2026-04-01 09:00:00', NULL),  -- nunca logou + espaços
    (9, 'Sofia Costa',    'sofia@exemplo.com',       'hash_9', 1, '2026-04-15 10:00:00', '2026-05-01 12:00:00'),
    (10, 'Rafael Lima',   'rafael@exemplo.com',      'hash_10', 1, '2026-05-01 11:00:00', '2026-05-14 22:00:00');

-- ----------- TAREFAS -----------

INSERT INTO tasks (id, user_id, title, description, priority, status, created_at, completed_at) VALUES
    -- Maria (id=1) tem várias tarefas
    (1,  1, 'Comprar leite',         'Mercado da esquina', 'media', 'pendente',  '2026-05-10 09:00:00', NULL),
    (2,  1, 'Pagar conta de luz',    'Vence dia 20',       'alta',  'concluida', '2026-05-11 10:00:00', '2026-05-12 15:00:00'),
    (3,  1, 'Ler livro',             '',                   'baixa', 'pendente',  '2026-05-12 11:00:00', NULL),
    -- João (id=2)
    (4,  2, 'Renovar CNH',           'Vence em 30 dias',   'alta',  'pendente',  '2026-05-01 09:00:00', NULL),
    (5,  2, 'Marcar consulta',       'Dentista',           'media', 'concluida', '2026-04-20 14:00:00', '2026-05-05 10:00:00'),
    -- Ana (id=3) nunca logou, mas tem tarefa (dado estranho — talvez bug de teste)
    (6,  3, 'Tarefa órfã do Ana',    '',                   'baixa', 'pendente',  '2026-02-02 10:00:00', NULL),
    -- Carlos (desativado, mas tem tarefas antigas)
    (7,  4, 'Tarefa antiga 1',       '',                   'media', 'concluida', '2026-02-15 09:00:00', '2026-02-20 11:00:00'),
    (8,  4, 'Tarefa antiga 2',       '',                   'baixa', 'pendente',  '2026-02-25 10:00:00', NULL),
    -- Bruno (id=6) muito ativo
    (9,  6, 'Estudar SQL',           'Curso online',       'alta',  'concluida', '2026-04-01 09:00:00', '2026-04-15 18:00:00'),
    (10, 6, 'Praticar SQL',          'Exercícios',         'media', 'concluida', '2026-04-16 09:00:00', '2026-04-30 17:00:00'),
    (11, 6, 'Aprender PostgreSQL',   '',                   'media', 'pendente',  '2026-05-01 09:00:00', NULL),
    (12, 6, 'Aprender PostgreSQL',   'Duplicada?',         'media', 'pendente',  '2026-05-02 09:00:00', NULL),  -- DUPLICATA
    (13, 6, 'Revisar testes',        '',                   'alta',  'pendente',  '2026-05-10 09:00:00', NULL),
    -- Lucia (id=7) email inválido
    (14, 7, 'Tarefa de teste',       '',                   'media', 'pendente',  '2026-03-20 09:00:00', NULL),
    -- Sofia (id=9)
    (15, 9, 'Backup mensal',         'Servidor de teste',  'alta',  'concluida', '2026-04-20 09:00:00', '2026-04-20 18:00:00'),
    (16, 9, 'Auditoria de logs',     '',                   'media', 'pendente',  '2026-05-01 09:00:00', NULL),
    -- Rafael (id=10) — múltiplas tarefas urgentes
    (17, 10, 'Code review pendente', 'PR #142',            'alta',  'pendente',  '2026-05-10 09:00:00', NULL),
    (18, 10, 'Deploy produção',      'Sexta',              'alta',  'pendente',  '2026-05-13 09:00:00', NULL),
    (19, 10, 'Bug crítico',          'Cliente reportou',   'alta',  'concluida', '2026-05-14 08:00:00', '2026-05-14 14:00:00'),
    -- BUG DE DADOS: marcada como concluída mas sem completed_at
    (20, 1, 'Conclusão incompleta',  '',                   'media', 'concluida', '2026-05-13 09:00:00', NULL),
    -- TAREFA ÓRFÃ: user_id 999 não existe
    (21, 999, 'Tarefa fantasma',     'Bug de integridade', 'media', 'pendente',  '2026-05-14 09:00:00', NULL);

-- ----------- LOGS -----------

INSERT INTO task_logs (task_id, action, actor_id, created_at) VALUES
    (1,  'created',   1, '2026-05-10 09:00:00'),
    (2,  'created',   1, '2026-05-11 10:00:00'),
    (2,  'completed', 1, '2026-05-12 15:00:00'),
    (3,  'created',   1, '2026-05-12 11:00:00'),
    (4,  'created',   2, '2026-05-01 09:00:00'),
    (5,  'created',   2, '2026-04-20 14:00:00'),
    (5,  'completed', 2, '2026-05-05 10:00:00'),
    (9,  'created',   6, '2026-04-01 09:00:00'),
    (9,  'updated',   6, '2026-04-10 10:00:00'),
    (9,  'completed', 6, '2026-04-15 18:00:00'),
    (10, 'created',   6, '2026-04-16 09:00:00'),
    (10, 'completed', 6, '2026-04-30 17:00:00'),
    (11, 'created',   6, '2026-05-01 09:00:00'),
    (12, 'created',   6, '2026-05-02 09:00:00'),
    (13, 'created',   6, '2026-05-10 09:00:00'),
    (17, 'created',   10, '2026-05-10 09:00:00'),
    (18, 'created',   10, '2026-05-13 09:00:00'),
    (19, 'created',   10, '2026-05-14 08:00:00'),
    (19, 'completed', 10, '2026-05-14 14:00:00'),
    (20, 'created',   1, '2026-05-13 09:00:00');
    -- Note: tarefa 20 marcada como concluída mas SEM log de 'completed' — outra inconsistência
