-- ============================================================
-- Query 07 — Métricas de produtividade por usuário
-- ============================================================
-- Contexto QA:
--   Dashboard pro PM. Quantas tarefas cada usuário tem,
--   quantas concluiu, taxa de conclusão. Útil pra QA validar
--   se os contadores do app batem com os dados reais do banco
--   (regressão de relatórios).
--
-- Conceitos: LEFT JOIN, COUNT condicional, divisão protegida
-- ============================================================

SELECT
    u.id,
    u.name,
    COUNT(t.id)                                          AS total_tarefas,
    SUM(CASE WHEN t.status = 'concluida' THEN 1 ELSE 0 END) AS concluidas,
    SUM(CASE WHEN t.status = 'pendente'  THEN 1 ELSE 0 END) AS pendentes,
    ROUND(
        100.0 * SUM(CASE WHEN t.status = 'concluida' THEN 1 ELSE 0 END)
        / NULLIF(COUNT(t.id), 0),
        1
    ) AS taxa_conclusao_pct
FROM users u
LEFT JOIN tasks t ON t.user_id = u.id
GROUP BY u.id, u.name
ORDER BY total_tarefas DESC;

-- Por que LEFT JOIN e não INNER?
--   Pra incluir usuários SEM tarefas (total=0). Com INNER,
--   eles sumiriam do relatório — bug clássico de relatórios.
--
-- Por que NULLIF(COUNT(t.id), 0)?
--   Proteção contra divisão por zero. Usuário sem tarefa
--   teria 0/0 = erro. NULLIF transforma 0 em NULL, e
--   qualquer coisa dividida por NULL é NULL — sem crash.
--
-- Por que SUM(CASE WHEN...) e não COUNT(WHERE...)?
--   COUNT com condição precisaria de subquery. SUM(CASE) faz
--   na mesma agregação. Padrão muito comum em relatórios.
--
-- Em PostgreSQL existe sintaxe mais limpa:
--   COUNT(*) FILTER (WHERE t.status = 'concluida')
--   SQLite não suporta FILTER, daí SUM(CASE).
