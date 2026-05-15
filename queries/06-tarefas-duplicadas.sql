-- ============================================================
-- Query 06 — Tarefas duplicadas (mesmo título, mesmo usuário)
-- ============================================================
-- Contexto QA:
--   Sintoma de bug: usuário clica duas vezes em "Salvar" e
--   cria duas tarefas iguais. Esta query encontra duplicatas
--   pra (a) confirmar o bug existe e (b) limpar a base.
--
-- Conceitos: GROUP BY com múltiplas colunas, HAVING, agregação
-- ============================================================

SELECT
    user_id,
    title,
    COUNT(*) AS ocorrencias,
    MIN(created_at) AS primeira_criacao,
    MAX(created_at) AS ultima_criacao,
    GROUP_CONCAT(id) AS ids
FROM tasks
GROUP BY user_id, LOWER(TRIM(title))
HAVING COUNT(*) > 1
ORDER BY ocorrencias DESC;

-- Resultado esperado: 1 linha
--   user_id=6, title='Aprender PostgreSQL', 2 ocorrências (ids 11,12)
--
-- Por que LOWER(TRIM(title)) no GROUP BY?
--   "  POSTGRESQL  " e "PostgreSQL" são a mesma intenção
--   pro usuário. Normalizar antes de agrupar pega duplicatas
--   "quase iguais" também — comportamento real esperado.
--
-- Decisão de QA depois:
--   Reportar como bug do botão de submit (precisa desabilitar
--   após primeiro clique — exatamente o que o LoginForm do
--   bughunter-frontend faz). Sugerir UNIQUE(user_id, title)?
--   Provavelmente não — usuário legítimo pode querer duas
--   tarefas com mesmo título em momentos diferentes.
