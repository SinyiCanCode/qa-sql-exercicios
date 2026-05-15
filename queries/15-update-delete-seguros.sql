-- ============================================================
-- Query 15 — Correção de dados: UPDATE e DELETE seguros
-- ============================================================
-- Contexto QA:
--   Detectar bug é metade. Outra metade é corrigir os dados
--   já sujos. Esta seção mostra UPDATE e DELETE com as
--   precauções que QA usa em produção pra não destruir dados
--   por engano.
--
-- Conceitos: SELECT antes de UPDATE/DELETE, transação,
--            preview com WHERE, ROLLBACK como rede de segurança
-- ============================================================

-- ----------- PASSO 1: SEMPRE rodar SELECT com o mesmo WHERE antes -----------
-- Pra ter certeza de quantas linhas vão ser afetadas

SELECT id, name, email
FROM users
WHERE email != LOWER(email);

-- Resultado esperado: 1 linha (Maria id=5, MARIA.SILVA@EXEMPLO.COM)


-- ----------- PASSO 2: Rodar dentro de transação -----------
-- BEGIN abre transação. Sem COMMIT, nada é gravado em disco.

BEGIN TRANSACTION;

UPDATE users
SET email = LOWER(TRIM(email))
WHERE email != LOWER(TRIM(email));

-- Confere o resultado antes de confirmar:
SELECT id, name, email FROM users WHERE id IN (5, 8);

-- Se estiver tudo certo:
-- COMMIT;
--
-- Se algo estiver errado:
-- ROLLBACK;

ROLLBACK;  -- por padrão neste script: descarta. Em produção, troque por COMMIT após validar.


-- ----------- PASSO 3: DELETE da tarefa órfã -----------
-- Mesma cautela: SELECT primeiro, depois DELETE em transação

SELECT id, title, user_id FROM tasks WHERE user_id NOT IN (SELECT id FROM users);
-- Resultado esperado: tarefa 21

BEGIN TRANSACTION;

DELETE FROM tasks
WHERE id IN (SELECT t.id FROM tasks t LEFT JOIN users u ON t.user_id = u.id WHERE u.id IS NULL);

-- Confirme contagem:
SELECT COUNT(*) AS tasks_apos_delete FROM tasks;

ROLLBACK;  -- ou COMMIT após validar


-- ============================================================
-- REGRAS DE OURO DE QA AO MODIFICAR DADOS:
-- ============================================================
-- 1. Sempre rode SELECT com o mesmo WHERE antes — saiba o
--    impacto antes de executar.
-- 2. Use BEGIN TRANSACTION — protege contra "ops".
-- 3. Faça backup antes de operação em massa.
-- 4. Em produção, prefira soft delete (status='excluido')
--    em vez de DELETE hard — recuperação é possível.
-- 5. Nunca rode UPDATE/DELETE sem WHERE, exceto se for o
--    intencional (limpar tabela inteira). Mesmo assim,
--    transação primeiro.
-- 6. Em time grande: peça revisão da query antes de rodar
--    em produção. Pull request pra DDL/DML é boa prática.
-- ============================================================
