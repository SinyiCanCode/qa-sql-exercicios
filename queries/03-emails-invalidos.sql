-- ============================================================
-- Query 03 — Emails com formato inválido na base
-- ============================================================
-- Contexto QA:
--   Regressão do BUG-001. Se em algum momento a validação
--   falhou, podem existir emails sem TLD, sem @, com espaços, etc.
--   Esta query encontra a sujeira pra limpeza ou contato.
--
-- Conceitos: NOT LIKE, OR, TRIM, validação de string
-- ============================================================

SELECT
    id,
    name,
    email,
    CASE
        WHEN email != TRIM(email)              THEN 'tem espaços nas pontas'
        WHEN email NOT LIKE '%@%'              THEN 'sem @'
        WHEN email NOT LIKE '%@%.%'            THEN 'sem TLD'
        WHEN email LIKE '%@%@%'                THEN '@ duplicado'
        WHEN email LIKE '% %'                  THEN 'espaço no meio'
        ELSE 'outro motivo'
    END AS problema
FROM users
WHERE
    email != TRIM(email)
    OR email NOT LIKE '%@%.%'
    OR email LIKE '%@%@%'
    OR email LIKE '% %';

-- Resultado esperado: 2 linhas
--   - Lucia (id=7) com 'lucia@invalido' → "sem TLD"
--   - Pedro (id=8) com '  pedro@exemplo.com  ' → "tem espaços nas pontas"
--
-- Por que CASE WHEN?
--   Em vez de uma query por tipo de erro, classifico todos em
--   uma query só com diagnóstico legível. Mais útil pro time.
--
-- Limitação:
--   LIKE não substitui regex. Em PostgreSQL eu usaria `~`
--   com regex completa. SQLite não tem regex nativo — LIKE é
--   o que dá pra fazer.
