-- ============================================================
-- Query 02 — Emails duplicados (ignorando maiúsculas/minúsculas)
-- ============================================================
-- Contexto QA:
--   Regressão do BUG-002 do projeto de teste manual. Se o
--   cadastro não normaliza email pra lowercase antes de gravar,
--   dois usuários podem existir com o "mesmo" email.
--   Esta query detecta o problema na base.
--
-- Conceitos: LOWER(), GROUP BY, HAVING COUNT(*) > 1
-- ============================================================

SELECT
    LOWER(email) AS email_normalizado,
    COUNT(*)    AS quantidade,
    GROUP_CONCAT(id) AS ids_afetados
FROM users
GROUP BY LOWER(email)
HAVING COUNT(*) > 1;

-- Resultado esperado: 1 linha (maria.silva@exemplo.com, 2 ocorrências, ids 1,5)
--
-- Por que GROUP_CONCAT?
--   Pra ter os IDs prontos pra ação corretiva — qual deletar,
--   qual mesclar, qual investigar primeiro.
--
-- Observação:
--   HAVING filtra DEPOIS do agrupamento (sobre resultado da agregação).
--   WHERE filtra ANTES (sobre linhas brutas). Confundir os dois
--   é erro clássico em entrevista.
