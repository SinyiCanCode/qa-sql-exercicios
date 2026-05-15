-- ============================================================
-- Query 09 — Tempo médio entre criação e conclusão (em dias)
-- ============================================================
-- Contexto QA:
--   SLA / performance de fluxo. Quanto tempo uma tarefa fica
--   aberta em média antes de concluída. Em SaaS de produtividade,
--   é métrica de churn (usuário que demora muito tende a sair).
--
-- Conceitos: JULIANDAY (SQLite), AVG, filtro com JOIN implícito
-- ============================================================

SELECT
    priority,
    COUNT(*) AS tarefas_concluidas,
    ROUND(AVG(JULIANDAY(completed_at) - JULIANDAY(created_at)), 2) AS dias_medios
FROM tasks
WHERE status = 'concluida'
  AND completed_at IS NOT NULL  -- protege contra BUG (query 05)
GROUP BY priority
ORDER BY
    CASE priority
        WHEN 'alta'  THEN 1
        WHEN 'media' THEN 2
        WHEN 'baixa' THEN 3
    END;

-- Notas:
--   JULIANDAY é função SQLite. Em PostgreSQL seria
--   EXTRACT(EPOCH FROM (completed_at - created_at))/86400.
--   Em MySQL seria TIMESTAMPDIFF(DAY, created_at, completed_at).
--   SQL puro não tem aritmética de data padronizada.
--
--   ORDER BY com CASE: pra ordenar por categoria não-alfabética.
--   Sem isso, ordem alfabética: alta, baixa, media — confuso.
--
--   Por que excluir completed_at IS NULL?
--   Por causa do bug detectado na Query 05 (concluída sem
--   data). Sem esse filtro, a média ficaria corrompida.
--   QA pensando em "dado limpo antes de calcular".
