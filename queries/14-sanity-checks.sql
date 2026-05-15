-- ============================================================
-- Query 14 — Sanity checks consolidados (relatório de saúde dos dados)
-- ============================================================
-- Contexto QA:
--   Em vez de rodar 5 queries separadas, junto todos os sanity
--   checks em um relatório de uma linha — útil pra dashboard de
--   data quality ou pra rodar como smoke test do banco antes de
--   um ciclo de teste.
--
-- Conceitos: UNION ALL, subquery escalar
-- ============================================================

SELECT 'Total de usuários' AS metrica, CAST(COUNT(*) AS TEXT) AS valor
FROM users
UNION ALL
SELECT 'Usuários ativos', CAST(COUNT(*) AS TEXT)
FROM users WHERE is_active = 1
UNION ALL
SELECT 'Emails duplicados (ignorando caixa)',
       CAST((SELECT COUNT(*) FROM (
           SELECT 1 FROM users GROUP BY LOWER(email) HAVING COUNT(*) > 1
       )) AS TEXT)
UNION ALL
SELECT 'Emails com formato inválido',
       CAST(COUNT(*) AS TEXT)
FROM users
WHERE email NOT LIKE '%@%.%' OR email != TRIM(email)
UNION ALL
SELECT 'Tarefas órfãs (user_id inválido)',
       CAST(COUNT(*) AS TEXT)
FROM tasks t LEFT JOIN users u ON t.user_id = u.id
WHERE u.id IS NULL
UNION ALL
SELECT 'Tarefas concluídas sem data',
       CAST(COUNT(*) AS TEXT)
FROM tasks
WHERE status = 'concluida' AND completed_at IS NULL
UNION ALL
SELECT 'Tarefas duplicadas no mesmo usuário',
       CAST((SELECT COUNT(*) FROM (
           SELECT 1 FROM tasks GROUP BY user_id, LOWER(TRIM(title))
           HAVING COUNT(*) > 1
       )) AS TEXT);

-- Por que UNION ALL e não UNION?
--   UNION remove duplicatas (mais lento). UNION ALL não remove
--   (mais rápido). Aqui não tem duplicata possível, então
--   UNION ALL é a escolha certa.
--
-- Por que CAST AS TEXT?
--   Em UNION, todas as colunas precisam ter tipo compatível.
--   Misturar TEXT e INTEGER pode falhar em alguns bancos.
--   Cast garante consistência.
--
-- Padrão de uso real:
--   Rodar antes/depois de migração de dados pra comparar
--   "antes vs depois". Ou agendar como cron job pra monitorar
--   degradação da qualidade dos dados ao longo do tempo.
