-- ============================================================
-- Query 13 — Distribuição de tarefas por prioridade (%)
-- ============================================================
-- Contexto QA:
--   Sanity check de dados pra dashboard de produto. Se 90% das
--   tarefas são "alta prioridade", ou o usuário está marcando
--   tudo errado, ou o default da UI está bugado. Métrica que
--   QA olha pra suspeitar de problemas.
--
-- Conceitos: window function (SUM OVER), percentual sobre total
-- ============================================================

SELECT
    priority,
    COUNT(*) AS quantidade,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_do_total
FROM tasks
GROUP BY priority
ORDER BY quantidade DESC;

-- Por que SUM(COUNT(*)) OVER ()?
--   É uma WINDOW FUNCTION. `OVER ()` (vazio) significa
--   "agregue sobre TODAS as linhas do resultado", sem
--   particionar. Pega o total geral pra calcular o percentual
--   sem precisar de subquery.
--
-- Alternativa sem window function:
--   SELECT priority, COUNT(*),
--          ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM tasks), 1)
--   FROM tasks GROUP BY priority;
--
--   Funciona, mas a subquery roda separadamente. Em tabelas
--   grandes, window function é mais eficiente porque o banco
--   pode otimizar tudo numa varredura.
--
-- Window functions são SQL moderno (SQL:2003+). Sabê-las separa
-- júnior de pleno em entrevista.
