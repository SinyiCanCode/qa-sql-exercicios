-- ============================================================
-- Query 04 — Tarefas órfãs (user_id sem usuário correspondente)
-- ============================================================
-- Contexto QA:
--   Bug crítico de integridade — tarefa existe sem dono.
--   Causa típica: DELETE em users sem CASCADE, ou import
--   manual de dados sem validar FK. Mesmo com FOREIGN KEY
--   declarada, SQLite não força por padrão (PRAGMA off).
--
-- Conceitos: LEFT JOIN, IS NULL pra detectar "não existe"
-- ============================================================

SELECT
    t.id,
    t.title,
    t.user_id AS user_id_inexistente,
    t.created_at
FROM tasks t
LEFT JOIN users u ON t.user_id = u.id
WHERE u.id IS NULL;

-- Resultado esperado: 1 linha (tarefa 21 "Tarefa fantasma", user_id=999)
--
-- Padrão importante:
--   "LEFT JOIN ... WHERE [tabela_direita].id IS NULL"
--   é o jeito clássico de encontrar registros sem
--   correspondência na outra tabela. Em entrevista, recrutador
--   adora pedir isso.
--
-- Alternativa equivalente:
--   SELECT * FROM tasks WHERE user_id NOT IN (SELECT id FROM users);
--   Funciona, mas LEFT JOIN é geralmente mais performático
--   em bancos grandes porque permite uso de índice.
