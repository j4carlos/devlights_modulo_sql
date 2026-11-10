-- 1:1 (Uno a Uno): Un conductor tiene un unico vehiculo asignado, y cada vehiculo esta vinculado a un solo conductor
CREATE TABLE conductores (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    licencia VARCHAR(50) UNIQUE NOT NULL,
    fecha_ingreso DATE NOT NULL
);

CREATE TABLE vehiculos (
    id SERIAL PRIMARY KEY,
    patente VARCHAR(20) UNIQUE NOT NULL,
    modelo VARCHAR(100) NOT NULL,
    conductor_id INT UNIQUE NOT NULL,
    CONSTRAINT fk_vehiculo_conductor 
        FOREIGN KEY (conductor_id) 
        REFERENCES conductores(id)
);


-- 1:N (Uno a Muchos): Un profesor puede dictar muchas clases, pero cada clase pertenece estrictamente a un solo profesor
CREATE TABLE profesores (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    especialidad VARCHAR(100) NOT NULL,
    fecha_contratacion DATE NOT NULL
);

CREATE TABLE clases (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    horario VARCHAR(50) NOT NULL,
    profesor_id INT NOT NULL,
    CONSTRAINT fk_clase_profesor 
        FOREIGN KEY (profesor_id) 
        REFERENCES profesores(id)
);


-- N:N (Muchos a Muchos): Un paciente puede tener varias enfermedades y una enfermedad puede afectar a muchos pacientes, vinculados por una tabla intermedia
CREATE TABLE pacientes (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    fecha_nacimiento DATE NOT NULL,
    telefono VARCHAR(20)
);

CREATE TABLE enfermedades (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    descripcion TEXT,
    nivel_gravedad VARCHAR(50) NOT NULL CHECK (nivel_gravedad IN ('leve', 'moderada', 'grave'))
);

CREATE TABLE pacientes_enfermedades (
    paciente_id INT NOT NULL,
    enfermedad_id INT NOT NULL,
    fecha_diagnostico DATE DEFAULT CURRENT_DATE,
    CONSTRAINT pk_pacientes_enfermedades PRIMARY KEY (paciente_id, enfermedad_id),
    CONSTRAINT fk_pe_paciente 
        FOREIGN KEY (paciente_id) 
        REFERENCES pacientes(id),
    CONSTRAINT fk_pe_enfermedad 
        FOREIGN KEY (enfermedad_id) 
        REFERENCES enfermedades(id) 
);




-- ==========================================
-- 1. INSERTs para Relación 1:1 (Conductores y Vehículos)
-- ==========================================

INSERT INTO conductores (nombre, licencia, fecha_ingreso) VALUES
('Carlos Gómez', 'LIC-001-A', '2022-03-15'),
('María Pérez', 'LIC-002-B', '2023-01-10'),
('Juan Rodríguez', 'LIC-003-C', '2024-05-20');


INSERT INTO vehiculos (patente, modelo, conductor_id) VALUES
('AB123CD', 'Toyota Corolla 2020', 1),
('EF456GH', 'Volkswagen Gol 2019', 2),
('IJ789KL', 'Chevrolet Onix 2022', 3);

/*
-- Error
INSERT INTO vehiculos (patente, modelo, conductor_id) 
VALUES ('NP322YY', 'Ford Fiesta 2018', 1);

ERROR:  Key (conductor_id)=(1) already exists.duplicate key value violates unique constraint "vehiculos_conductor_id_key" 

ERROR:  duplicate key value violates unique constraint "vehiculos_conductor_id_key"
SQL state: 23505
Detail: Key (conductor_id)=(1) already exists.
*/


-- ==========================================
-- 2. INSERTs para Relación 1:N (Profesores y Clases)
-- ==========================================

INSERT INTO profesores (nombre, especialidad, fecha_contratacion) VALUES
('Ana Martínez', 'Matemáticas', '2018-02-01'),
('Roberto Sánchez', 'Historia', '2019-07-15'),
('Lucía Fernández', 'Programación', '2021-03-10');

INSERT INTO clases (nombre, horario, profesor_id) VALUES
('Álgebra I', 'Lunes 08:00 - 10:00', 1),
('Historia Moderna', 'Martes 10:00 - 12:00', 2),
('Bases de Datos', 'Miércoles 14:00 - 17:00', 3);


-- ==========================================
-- 3. INSERTs para Relación N:N (Pacientes, Enfermedades e Intermedia)
-- ==========================================

INSERT INTO pacientes (nombre, fecha_nacimiento, telefono) VALUES
('Sofía Benítez', '1995-04-12', '1122334455'),
('Esteban Quito', '1988-11-25', '1199887766'),
('Camila Sosa', '2001-09-03', '1155443322');

-- Respetando el CHECK ('leve', 'moderada', 'grave')
INSERT INTO enfermedades (nombre, descripcion, nivel_gravedad) VALUES
('Gripe común', 'Infección viral leve de vías respiratorias', 'leve'),
('Hipertensión', 'Presión arterial elevada constante', 'moderada'),
('Apendicitis', 'Inflamación aguda del apéndice', 'grave');

-- Tabla intermedia que relaciona pacientes con enfermedades
INSERT INTO pacientes_enfermedades (paciente_id, enfermedad_id, fecha_diagnostico) VALUES
(1, 1, '2026-05-10'), -- Sofía tiene Gripe común
(1, 2, '2026-06-01'), -- Sofía también tiene Hipertensión
(2, 3, '2026-07-12'), -- Esteban tiene Apendicitis
(3, 1, '2026-08-05'); -- Camila tiene Gripe común