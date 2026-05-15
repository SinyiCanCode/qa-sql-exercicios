-- ============================================================
-- Query 05 — Tarefas concluídas sem data de conclusão
-- ============================================================
-- Contexto QA:
--   Inconsistência de estado. Regra de negócio: se status =
--   'concluida', completed_at deve estar preenchido. Esta
--   query encontra violações pra investigação (bug no app?
--   migração mal feita? UPDATE manual sem trigger?).
--
-- Conceitos: AND, IS NULL combinado com igualdade
-- ============================================================

SELECT
    id,
    user_id,
    title,
    status,
    completed_at,
    created_at
FROM tasks
WHERE status = 'concluida'
  AND completed_at IS NULL;

-- Resultado esperado: 1 linha (tarefa 20 "Conclusão incompleta")
--
-- Como QA usa esse tipo de query:
--   1. Reporta como bug se o app está populando incorretamente
--   2. Dá pro dev investigar: olhar logs do task 20, descobrir
--      qual fluxo causou isso, fechar a brecha
--   3. Depois de corrigido, vira teste automatizado (regressão)
--
-- Query irmã útil:
--   E o inverso? Tarefa com completed_at preenchido mas status
--   'pendente'? Vale rodar pra ver se há esse caso:
--
--   SELECT * FROM tasks
--   WHERE completed_at IS NOT NULL AND status != 'concluida';
