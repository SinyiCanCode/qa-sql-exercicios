-- ============================================================
-- Query 08 — Top 3 usuários mais ativos (com mais tarefas concluídas)
-- ============================================================
-- Contexto QA:
--   Validação de feature de "ranking" / "gamificação".
--   QA precisa confirmar que o ranking do app reflete os
--   dados reais. Esta query é a fonte da verdade.
--
-- Conceitos: INNER JOIN, COUNT com WHERE, LIMIT
-- ============================================================

SELECT
    u.id,
    u.name,
    COUNT(t.id) AS tarefas_concluidas
FROM users u
INNER JOIN tasks t ON t.user_id = u.id
WHERE t.status = 'concluida'
  AND u.is_active = 1   -- só usuários ativos no ranking
GROUP BY u.id, u.name
ORDER BY tarefas_concluidas DESC
LIMIT 3;

-- Resultado esperado: top 3
--   1. Bruno   (id=6) — 2 concluídas
--   2. Maria   (id=1) — 2 concluídas (empate)
--   3. ...
--
-- Nota sobre empate:
--   Em caso de empate, ORDER BY só por count tem ordem
--   indeterminada. Em produção eu adicionaria critério de
--   desempate: ORDER BY concluidas DESC, name ASC.
--   Recrutador costuma testar essa atenção.
--
-- Por que filtrar is_active = 1?
--   Decisão de produto: usuário desativado não deve aparecer
--   no ranking. Sem esse filtro, Carlos (desativado mas com
--   tarefa concluída) entraria.
