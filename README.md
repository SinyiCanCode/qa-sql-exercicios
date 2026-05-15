# QA SQL — Exercícios práticos

Coleção de queries SQL focadas em **problemas reais que QA resolve**: detecção de inconsistências de dados, validação de regressão de bugs, sanity checks, auditoria e correção segura. Cada query é acompanhada do contexto de QA que a justifica.

O banco utilizado é o mesmo domínio do meu portfolio (`bughunter-backend` e `qa-teste-manual`) — TaskFlow, um gerenciador de tarefas fictício — o que permite continuidade conceitual entre os projetos.

---

## Stack

- **SQLite 3** — zero configuração, roda em qualquer máquina sem servidor
- SQL padrão (queries portáveis para PostgreSQL e MySQL com ajustes mínimos)

---

## Como rodar

### Pré-requisitos

- `sqlite3` instalado (já vem em macOS; Linux: `apt install sqlite3`; Windows: download em [sqlite.org](https://sqlite.org/download.html))

### Setup do banco

```bash
bash setup.sh
```

O script cria o arquivo `taskflow.db` com schema e dados de exemplo.

### Rodar uma query

```bash
sqlite3 -header -column taskflow.db < queries/01-usuarios-nunca-logaram.sql
```

### Shell interativo (recomendado para explorar)

```bash
sqlite3 taskflow.db
sqlite> .headers on
sqlite> .mode column
sqlite> SELECT * FROM users LIMIT 5;
```

---

## Estrutura

```
qa-sql-exercicios/
├── schema/
│   ├── 01-schema.sql       # DDL: tabelas users, tasks, task_logs
│   └── 02-seed.sql         # dados de exemplo (com dados "sujos" propositais)
├── queries/
│   ├── 01-usuarios-nunca-logaram.sql
│   ├── 02-emails-duplicados.sql
│   ├── 03-emails-invalidos.sql
│   ├── 04-tarefas-orfas.sql
│   ├── 05-concluidas-sem-data.sql
│   ├── 06-tarefas-duplicadas.sql
│   ├── 07-metricas-por-usuario.sql
│   ├── 08-top-usuarios-ativos.sql
│   ├── 09-tempo-medio-conclusao.sql
│   ├── 10-usuarios-inativos.sql
│   ├── 11-auditoria-tarefa.sql
│   ├── 12-tarefas-sem-log.sql
│   ├── 13-distribuicao-prioridade.sql
│   ├── 14-sanity-checks.sql
│   └── 15-update-delete-seguros.sql
└── setup.sh
```

---

## Índice de queries por categoria

### 🔍 Detecção de bugs e inconsistências
| Query | O que detecta | Conceito principal |
|---|---|---|
| 01 | Usuários cadastrados que nunca logaram | `IS NULL` |
| 02 | Emails duplicados (ignorando caixa) | `LOWER()`, `GROUP BY`, `HAVING` |
| 03 | Emails com formato inválido na base | `LIKE`, `CASE WHEN`, `TRIM` |
| 04 | Tarefas órfãs (user_id sem usuário) | `LEFT JOIN ... IS NULL` |
| 05 | Tarefas concluídas sem data de conclusão | Validação de estado |
| 06 | Tarefas duplicadas (mesmo título/usuário) | `GROUP BY` múltiplas colunas |
| 12 | Tarefas sem log de criação | `LEFT JOIN` para detectar ausência |

### 📊 Métricas e relatórios
| Query | O que calcula | Conceito principal |
|---|---|---|
| 07 | Métricas de produtividade por usuário | `LEFT JOIN`, `SUM(CASE)`, `NULLIF` |
| 08 | Top 3 usuários mais ativos | `INNER JOIN`, `LIMIT`, ordenação |
| 09 | Tempo médio entre criação e conclusão | Aritmética de datas, `AVG` |
| 10 | Usuários inativos há mais de 30 dias | `JULIANDAY`, filtro de data |
| 13 | Distribuição percentual por prioridade | Window function (`OVER`) |

### 🔧 Auditoria e operação
| Query | Para que serve | Conceito principal |
|---|---|---|
| 11 | Auditoria: timeline de uma tarefa | JOIN de 3 tabelas |
| 14 | Sanity check consolidado da base | `UNION ALL`, subqueries |
| 15 | UPDATE/DELETE seguros (transação) | `BEGIN`, `ROLLBACK`, prevenção |

---

## Continuidade com os outros projetos do portfolio

Este repo conversa diretamente com os outros:

- **Query 02** detecta na base o BUG-002 reportado em [qa-teste-manual](https://github.com/SEU_USUARIO/qa-teste-manual) (login case-sensitive). Quando o app não normaliza email no cadastro, o banco acumula duplicatas como esta query encontra.

- **Query 03** detecta o BUG-001 (email inválido aceito) que [bughunter-backend](https://github.com/SEU_USUARIO/bughunter-backend) impede de acontecer com validação Pydantic — mas que pode existir em bases legadas que foram criadas antes da correção.

- **Query 05** detecta o tipo de inconsistência que testes de contrato no [bughunter-backend](https://github.com/SEU_USUARIO/bughunter-backend) previnem.

QA pensa em camadas: prevenção (validação no app), detecção (queries de auditoria), correção (UPDATE/DELETE seguros). Este repo é a camada de **detecção**.

---

## Princípios aplicados

1. **Toda query tem propósito de QA.** Não há "liste todos os usuários" descontextualizado — cada query resolve um problema real.
2. **Dados de teste incluem casos sujos.** O seed contém propositalmente: emails duplicados em variação de caixa, formato inválido, tarefa órfã, tarefa concluída sem data, duplicatas. Isso permite que as queries de detecção realmente encontrem algo.
3. **Comentários explicam o "por quê", não o "o quê".** Cada query é precedida pelo contexto de QA e seguida pela justificativa das decisões técnicas (por que LEFT JOIN, por que `NULLIF`, etc.).
4. **Portabilidade quando possível.** Onde uso função específica do SQLite (`JULIANDAY`), comento qual é o equivalente em PostgreSQL e MySQL.
