-- ============================================================
-- Query 12 — Tarefas sem log de criação (bug de auditoria)
-- ============================================================
-- Contexto QA:
--   Regra: toda tarefa criada deve gerar log com action='created'.
--   Se a aplicação esquece de logar, o histórico fica furado.
--   Esta query detecta tarefas "sem rastro" — sintoma de bug
--   no código ou de bypass de fluxo (INSERT direto no banco).
--
-- Conceitos: subquery com NOT IN, LEFT JOIN como alternativa
-- ============================================================

-- Versão com LEFT JOIN (geralmente mais performática)
SELECT
    t.id,
    t.title,
    t.user_id,
    t.created_at
FROM tasks t
LEFT JOIN task_logs l
    ON l.task_id = t.id
    AND l.action = 'created'
WHERE l.id IS NULL;

-- Resultado esperado: várias tarefas sem log 'created'
--   (no seed, só algumas têm log — propositalmente)
--
-- Versão alternativa com NOT IN (cuidado!):
--
--   SELECT id, title FROM tasks
--   WHERE id NOT IN (
--       SELECT task_id FROM task_logs WHERE action = 'created'
--   );
--
-- Por que cuidado com NOT IN?
--   Se a subquery retornar QUALQUER NULL, o NOT IN inteiro
--   retorna NULL (e a linha fica fora). Pegadinha clássica.
--   LEFT JOIN não tem esse problema.
--
-- Como QA usa:
--   Reportar como bug se o app deveria sempre logar e não loga
--   → indica que o INSERT em task e INSERT em task_logs não
--   estão na mesma transação. Sugestão: usar transaction
--   atômica (BEGIN / COMMIT / ROLLBACK).
