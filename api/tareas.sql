-- Tabla del recurso del CRUD (se ejecuta una vez en postgres-db)
CREATE TABLE IF NOT EXISTS tareas (
  id SERIAL PRIMARY KEY,
  titulo VARCHAR(100) NOT NULL,
  completada BOOLEAN NOT NULL DEFAULT false
);
