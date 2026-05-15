-- ============================================================
-- TaskFlow — Schema de banco para exercícios de QA
-- ============================================================
-- Modelado para SQLite (mas usa SQL padrão — funciona em
-- PostgreSQL e MySQL com ajustes mínimos).
--
-- Domínio: aplicação de gerenciamento de tarefas (mesmo
-- domínio do bughunter-backend e qa-teste-manual).
-- ============================================================

DROP TABLE IF EXISTS task_logs;
DROP TABLE IF EXISTS tasks;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
    id           INTEGER PRIMARY KEY AUTOINCREMENT,
    name         TEXT NOT NULL,
    email        TEXT NOT NULL,
    password_hash TEXT NOT NULL,
    is_active    INTEGER NOT NULL DEFAULT 1,  -- 1=ativo, 0=desativado
    created_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_login_at TIMESTAMP  -- NULL = nunca logou
);

CREATE TABLE tasks (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id     INTEGER NOT NULL,
    title       TEXT NOT NULL,
    description TEXT DEFAULT '',
    priority    TEXT NOT NULL DEFAULT 'media',   -- alta, media, baixa
    status      TEXT NOT NULL DEFAULT 'pendente', -- pendente, concluida
    created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP,  -- NULL = não concluída
    FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE TABLE task_logs (
    id         INTEGER PRIMARY KEY AUTOINCREMENT,
    task_id    INTEGER NOT NULL,
    action     TEXT NOT NULL,  -- created, updated, deleted, completed
    actor_id   INTEGER NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (task_id) REFERENCES tasks(id),
    FOREIGN KEY (actor_id) REFERENCES users(id)
);

-- Índices que um QA atento sugeriria após análise
CREATE INDEX idx_tasks_user_id ON tasks(user_id);
CREATE INDEX idx_tasks_status ON tasks(status);
CREATE INDEX idx_users_email ON users(email);
