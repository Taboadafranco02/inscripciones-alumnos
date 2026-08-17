CREATE TABLE carreras (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE alumnos (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre VARCHAR(120) NOT NULL,
    email VARCHAR(255) NOT NULL,
    telefono VARCHAR(30) NOT NULL,
    nacionalidad VARCHAR(80) NOT NULL,
    carrera_id INTEGER NOT NULL,

    CONSTRAINT fk_alumnos_carreras
        FOREIGN KEY (carrera_id)
        REFERENCES carreras(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

CREATE UNIQUE INDEX uq_alumnos_email
    ON alumnos (LOWER(TRIM(email)));

INSERT INTO carreras (nombre)
VALUES
    ('Analista de Sistemas'),
    ('Ingeniería Informática'),
    ('Programación');