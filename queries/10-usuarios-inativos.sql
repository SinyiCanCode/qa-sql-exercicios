-- ============================================================
-- Query 10 — Usuários inativos há mais de 30 dias
-- ============================================================
-- Contexto QA:
--   Validação de campanha de re-engajamento. Se o app dispara
--   email "sentimos sua falta" pra inativos de 30+ dias, QA
--   precisa garantir que (a) a lista do app bate com a fonte
--   da verdade e (b) usuários que logaram ontem NÃO recebem.
--
-- Conceitos: comparação de data, função de data atual, NULL handling
-- ============================================================

-- Versão SQLite
SELECT
    id,
    name,
    email,
    last_login_at,
    CAST(JULIANDAY('now') - JULIANDAY(last_login_at) AS INTEGER) AS dias_sem_login
FROM users
WHERE is_active = 1
  AND last_login_at IS NOT NULL
  AND JULIANDAY('now') - JULIANDAY(last_login_at) > 30
ORDER BY last_login_at;

-- Por que excluir last_login_at IS NULL?
--   Decisão de produto: "nunca logou" é fluxo diferente de
--   "logou e parou de logar". Campanhas costumam ser distintas.
--   A Query 01 cobre os "nunca logaram" pra outro tipo de
--   acionamento (onboarding).
--
-- Por que CAST AS INTEGER?
--   JULIANDAY retorna float (44.78 dias). Pro relatório,
--   "44 dias" é mais legível.
--
-- Pegadinha de QA:
--   "Inativos há 30 dias" — é > 30 ou >= 30? Em entrevista,
--   essa ambiguidade é teste. Resposta correta: PERGUNTAR.
--   Sem critério claro, validação é impossível. Aqui usei
--   ">" porque o contexto é "mais de 30".
