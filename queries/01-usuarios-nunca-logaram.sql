-- ============================================================
-- Query 01 — Usuários cadastrados que nunca logaram
-- ============================================================
-- Contexto QA:
--   Métrica de ativação. Quem se cadastra e não loga é um
--   sinal de problema (email de confirmação não chegou,
--   onboarding ruim, bug no fluxo de login).
--
-- Conceitos: WHERE com IS NULL
-- ============================================================

SELECT
    id,
    name,
    email,
    created_at
FROM users
WHERE last_login_at IS NULL
ORDER BY created_at;

-- Resultado esperado: 2 linhas (Ana Pereira, Pedro Oliveira)
--
-- Atenção: usar `= NULL` NÃO funciona em SQL. NULL não é igual
-- a nada, nem a si mesmo. Sempre use `IS NULL` / `IS NOT NULL`.
