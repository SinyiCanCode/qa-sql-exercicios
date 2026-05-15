-- ============================================================
-- Query 11 — Auditoria: quem fez o quê na tarefa
-- ============================================================
-- Contexto QA:
--   Investigação de bug reportado pelo usuário ("minha tarefa
--   sumiu / foi alterada sem eu fazer"). QA usa log de auditoria
--   pra reconstruir a história. Esta query une tasks + logs +
--   users pra montar timeline legível.
--
-- Conceitos: JOIN de 3 tabelas, ORDER BY composto
-- ============================================================

SELECT
    t.id AS task_id,
    t.title AS tarefa,
    l.action AS acao,
    u.name AS quem_fez,
    l.created_at AS quando
FROM task_logs l
INNER JOIN tasks t ON l.task_id = t.id
INNER JOIN users u ON l.actor_id = u.id
WHERE t.id = 9  -- exemplo: investigando tarefa "Estudar SQL"
ORDER BY l.created_at;

-- Resultado esperado: 3 linhas
--   1. created   por Bruno em 2026-04-01
--   2. updated   por Bruno em 2026-04-10
--   3. completed por Bruno em 2026-04-15
--
-- Princípio QA:
--   "Quem alterou, quando, o quê" — log de auditoria é uma
--   das primeiras coisas que QA pede em sistema multi-usuário.
--   Sem isso, todo bug de "alguém mexeu no meu dado" é
--   impossível de investigar.
--
-- Variação útil:
--   Pra rodar pra todas as tarefas de um usuário específico:
--   trocar `WHERE t.id = 9` por `WHERE t.user_id = 6`.
