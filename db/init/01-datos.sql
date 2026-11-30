-- Se ejecuta solo la primera vez, cuando el volumen de datos está vacío
CREATE TABLE IF NOT EXISTS tareas (
  id            SERIAL PRIMARY KEY,
  titulo        TEXT NOT NULL,
  descripcion   TEXT NOT NULL DEFAULT '',
  fecha_entrega DATE,
  completada    BOOLEAN NOT NULL DEFAULT false,
  creada_en     TIMESTAMPTZ NOT NULL DEFAULT now()
);

INSERT INTO tareas (titulo, fecha_entrega) VALUES
  ('Informe de Docker', '2026-12-04'),
  ('Práctica de Kubernetes', '2026-12-11'),
  ('Proyecto integrador', '2027-01-15');
