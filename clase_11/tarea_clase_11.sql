-- ==========================================
-- 				CREACIÓN DE TABLAS
-- ==========================================

CREATE TABLE duenos (
    dueno_id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE, -- Evita correos duplicados por dueño
    telefono VARCHAR(30)
);

CREATE TABLE mascotas (
    mascota_id SERIAL PRIMARY KEY,
    dueno_id INT NOT NULL,
    nombre VARCHAR(80) NOT NULL,
    especie VARCHAR(40) NOT NULL,
    peso_kg NUMERIC(5,2) NOT NULL CHECK (peso_kg > 0), -- El peso debe ser mayor que 0
    -- Relación 1:N -> Un dueño puede tener varias mascotas (duenos -> mascotas)
    CONSTRAINT fk_mascotas_duenos
        FOREIGN KEY (dueno_id) REFERENCES duenos (dueno_id)
        ON DELETE CASCADE
);

CREATE TABLE historias_clinicas (
    historia_id SERIAL PRIMARY KEY,
    mascota_id INT NOT NULL UNIQUE, -- Garantiza 1:1 (una historia clínica por mascota)
    fecha_apertura DATE NOT NULL DEFAULT CURRENT_DATE, -- Asigna la fecha actual por defecto
    observaciones TEXT,
    -- Relación 1:1 -> Cada mascota tiene una sola historia clínica (mascotas <-> historias_clinicas)
    CONSTRAINT fk_historias_mascotas
        FOREIGN KEY (mascota_id) REFERENCES mascotas (mascota_id)
        ON DELETE CASCADE
);

CREATE TABLE citas (
    cita_id SERIAL PRIMARY KEY,
    mascota_id INT NOT NULL,
    fecha_hora TIMESTAMP NOT NULL,
    motivo VARCHAR(200) NOT NULL,
    estado VARCHAR(20) NOT NULL DEFAULT 'programada'
        CHECK (estado IN ('programada', 'en_curso', 'completada', 'cancelada')),
    -- Relación 1:N -> Cada cita es de una mascota (mascotas -> citas)
    CONSTRAINT fk_citas_mascotas
        FOREIGN KEY (mascota_id) REFERENCES mascotas (mascota_id)
        ON DELETE RESTRICT
);

CREATE TABLE tratamientos (
    tratamiento_id SERIAL PRIMARY KEY,
    nombre VARCHAR(120) NOT NULL UNIQUE,
    costo NUMERIC(10,2) NOT NULL CHECK (costo >= 0), -- El costo no puede ser negativo
    duracion_min INT NOT NULL DEFAULT 30 CHECK (duracion_min > 0)
);

CREATE TABLE cita_tratamiento (
    cita_id INT NOT NULL,
    tratamiento_id INT NOT NULL,
    cantidad INT NOT NULL DEFAULT 1 CHECK (cantidad > 0),
    notas VARCHAR(200),
    PRIMARY KEY (cita_id, tratamiento_id),
    -- Relación N:N (parte 1) -> Una cita puede incluir varios tratamientos (citas <-> cita_tratamiento)
    CONSTRAINT fk_ct_citas
        FOREIGN KEY (cita_id) REFERENCES citas (cita_id)
        ON DELETE CASCADE,
    -- Relación N:N (parte 2) -> Un tratamiento puede estar en varias citas (tratamientos <-> cita_tratamiento)
    CONSTRAINT fk_ct_tratamientos
        FOREIGN KEY (tratamiento_id) REFERENCES tratamientos (tratamiento_id)
        ON DELETE RESTRICT
);


-- ==========================================
-- 	   INSERCIÓN DE DATOS CON TRANSACCIÓN
-- ==========================================

-- Insercion basica sin mucho mas

BEGIN;

INSERT INTO duenos (nombre, email, telefono) VALUES
('Lucia Fernandez', 'lucia.fernandez@example.com', '+54 379 4001122'),
('Pedro Martinez', 'pedro_martinez_87@example.com', '+54 379 4003344'),
('Sofia Benítez', 'sofia-benitez@example.com', NULL);

INSERT INTO mascotas (dueno_id, nombre, especie, peso_kg) VALUES
(1, 'Toby', 'Perro', 14.50),
(1, 'Asya', 'Gato', 4.20),
(2, 'Rocky', 'Perro', 26.80),
(3, 'Lola', 'Gato', 3.90);

INSERT INTO historias_clinicas (mascota_id, fecha_apertura, observaciones) VALUES
(1, '2025-02-10', 'Vacunacion anual al dia. Leve alergia estacional.'),
(2, '2025-05-18', 'Esterilizada sin complicaciones. Dieta balanceada.'),
(3, '2024-11-03', 'Control de articulaciones y desparasitacion periodica.'),
(4, '2026-01-22', 'Ingreso inicial; sin antecedentes relevantes.');

INSERT INTO citas (mascota_id, fecha_hora, motivo, estado) VALUES
(1, '2026-12-18 10:00:00', 'Control general y refuerzo de vacunas', 'programada'),
(2, '2026-12-10 16:30:00', 'Limpieza dental y chequeo', 'completada'),
(3, '2026-12-19 11:15:00', 'Revision por cojera leve', 'programada'),
(4, '2026-12-05 09:00:00', 'Desparasitacion interna y externa', 'completada');

INSERT INTO tratamientos (nombre, costo, duracion_min) VALUES
('Consulta clinica general', 18000.00, 30),
('Aplicacion de vacuna anual', 22000.00, 15),
('Limpieza dental con ultrasonido', 55000.00, 60),
('Desparasitacion integral', 15000.00, 20);

INSERT INTO cita_tratamiento (cita_id, tratamiento_id, cantidad, notas) VALUES
(1, 1, 1, 'Revision previa a vacuna'),
(1, 2, 1, 'Aplicada en escapula derecha'),
(2, 3, 1, 'Sin sarro severo'),
(3, 1, 1, 'Evaluacion de marcha'),
(4, 4, 1, 'Comprimido segun peso');

-- Confirma todos los cambios si no hubo errores
COMMIT;

-- ==========================================
-- ALTA DE MASCOTA, HISTORIA, CITA Y TRATAMIENTOS
-- ==========================================

-- Insercion escenario realista un poco más complejo registrando una mascota nueva junto con su historia 
-- clínica, agendar una cita y asociarle tratamientos en una sola operación

BEGIN;

-- Registrar nueva mascota para un dueño existente (dueno_id = 1)
INSERT INTO mascotas (dueno_id, nombre, especie, peso_kg)
VALUES (1, 'Mora', 'Perro', 11.40);

-- Abrir su historia clinica 1:1 usando el ID recién generado de mascotas
INSERT INTO historias_clinicas (mascota_id, fecha_apertura, observaciones)
VALUES (
    currval(pg_get_serial_sequence('mascotas', 'mascota_id')),
    CURRENT_DATE,
    'Ingreso por consulta inicial; se realiza control y vacuna.'
);

-- Programar la primera cita para esa misma mascota
INSERT INTO citas (mascota_id, fecha_hora, motivo, estado)
VALUES (
    currval(pg_get_serial_sequence('mascotas', 'mascota_id')), 
    '2026-12-20 17:00:00',
    'Primera revision clinica y vacunacion',
    'programada'
);

-- Asociar múltiples tratamientos (N:N) a la cita recién creada
-- tratamiento_id 1 = Consulta clínica general, tratamiento_id 2 = Aplicación de vacuna anual
INSERT INTO cita_tratamiento (cita_id, tratamiento_id, cantidad, notas)
VALUES
    (currval(pg_get_serial_sequence('citas', 'cita_id')), 1, 1, 'Revision general al ingreso'),
    (currval(pg_get_serial_sequence('citas', 'cita_id')), 2, 1, 'Refuerzo inicial aplicado');

COMMIT;