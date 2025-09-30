-- ========================================
-- CREACIÓN DE BASE DE DATOS
-- ========================================
DROP DATABASE IF EXISTS app_medica;
CREATE DATABASE app_medica;
USE app_medica;

-- ========================================
-- TABLAS
-- ========================================

-- Pacientes
CREATE TABLE Pacientes (
    id_paciente INT AUTO_INCREMENT PRIMARY KEY,
    curp VARCHAR(18) UNIQUE NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    apellidos VARCHAR(80) NOT NULL,
    fecha_nacimiento DATE NOT NULL,
    sexo ENUM('M','F','Otro') NOT NULL,
    telefono VARCHAR(15),
    correo VARCHAR(100)
);

-- Departamentos
CREATE TABLE Departamentos (
    id_departamento INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    ubicacion VARCHAR(100)
);

-- Doctores
CREATE TABLE Doctores (
    id_doctor INT AUTO_INCREMENT PRIMARY KEY,
    cedula_profesional VARCHAR(20) UNIQUE NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    apellidos VARCHAR(80) NOT NULL,
    especialidad VARCHAR(50),
    id_departamento INT,
    FOREIGN KEY (id_departamento) REFERENCES Departamentos(id_departamento)
);

-- Citas
CREATE TABLE Citas (
    id_cita INT AUTO_INCREMENT PRIMARY KEY,
    id_paciente INT NOT NULL,
    id_doctor INT NOT NULL,
    fecha_hora DATETIME NOT NULL,
    motivo VARCHAR(200),
    estado ENUM('Pendiente','Confirmada','Cancelada') DEFAULT 'Pendiente',
    FOREIGN KEY (id_paciente) REFERENCES Pacientes(id_paciente),
    FOREIGN KEY (id_doctor) REFERENCES Doctores(id_doctor)
);

-- Consultas
CREATE TABLE Consultas (
    id_consulta INT AUTO_INCREMENT PRIMARY KEY,
    id_cita INT NOT NULL,
    diagnostico VARCHAR(200),
    tratamiento VARCHAR(200),
    observaciones TEXT,
    FOREIGN KEY (id_cita) REFERENCES Citas(id_cita)
);

-- Medicamentos
CREATE TABLE Medicamentos (
    id_medicamento INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    fabricante VARCHAR(100),
    presentacion VARCHAR(50)
);

-- Recetas
CREATE TABLE Recetas (
    id_receta INT AUTO_INCREMENT PRIMARY KEY,
    id_consulta INT NOT NULL,
    id_medicamento INT NOT NULL,
    dosis VARCHAR(50),
    frecuencia VARCHAR(50),
    duracion VARCHAR(50),
    FOREIGN KEY (id_consulta) REFERENCES Consultas(id_consulta),
    FOREIGN KEY (id_medicamento) REFERENCES Medicamentos(id_medicamento)
);

-- Análisis clínicos
CREATE TABLE Analisis_Clinicos (
    id_analisis INT AUTO_INCREMENT PRIMARY KEY,
    id_paciente INT NOT NULL,
    id_consulta INT NOT NULL,
    tipo VARCHAR(100),
    fecha_solicitud DATE,
    resultado TEXT,
    FOREIGN KEY (id_paciente) REFERENCES Pacientes(id_paciente),
    FOREIGN KEY (id_consulta) REFERENCES Consultas(id_consulta)
);

-- Habitaciones
CREATE TABLE Habitaciones (
    id_habitacion INT AUTO_INCREMENT PRIMARY KEY,
    numero INT NOT NULL,
    tipo ENUM('Individual','Compartida','UCI'),
    estado ENUM('Disponible','Ocupada','Mantenimiento') DEFAULT 'Disponible'
);

-- Ingresos
CREATE TABLE Ingresos (
    id_ingreso INT AUTO_INCREMENT PRIMARY KEY,
    id_paciente INT NOT NULL,
    id_habitacion INT NOT NULL,
    fecha_ingreso DATE NOT NULL,
    fecha_alta DATE,
    motivo VARCHAR(200),
    FOREIGN KEY (id_paciente) REFERENCES Pacientes(id_paciente),
    FOREIGN KEY (id_habitacion) REFERENCES Habitaciones(id_habitacion)
);

-- Facturas
CREATE TABLE Facturas (
    id_factura INT AUTO_INCREMENT PRIMARY KEY,
    id_paciente INT NOT NULL,
    id_consulta INT NOT NULL,
    fecha DATE NOT NULL,
    importe DECIMAL(10,2) NOT NULL,
    estado_pago ENUM('Pendiente','Pagada') DEFAULT 'Pendiente',
    FOREIGN KEY (id_paciente) REFERENCES Pacientes(id_paciente),
    FOREIGN KEY (id_consulta) REFERENCES Consultas(id_consulta)
);

-- Historial médico
CREATE TABLE Historial_Medico (
    id_historial INT AUTO_INCREMENT PRIMARY KEY,
    id_paciente INT NOT NULL,
    fecha_creacion DATE NOT NULL,
    alergias VARCHAR(200),
    tipo_sangre ENUM('A+','A-','B+','B-','AB+','AB-','O+','O-'),
    antecedentes TEXT,
    FOREIGN KEY (id_paciente) REFERENCES Pacientes(id_paciente)
);

-- ========================================
-- POBLACION DE TABLAS (5 registros)
-- ========================================

-- Pacientes
INSERT INTO Pacientes (curp, nombre, apellidos, fecha_nacimiento, sexo, telefono, correo) VALUES
('CURP001', 'Juan', 'Pérez López', '1990-05-10', 'M', '5512345678', 'juanp@example.com'),
('CURP002', 'María', 'García Torres', '1985-03-22', 'F', '5598765432', 'mariag@example.com'),
('CURP003', 'Luis', 'Hernández Díaz', '2000-08-15', 'M', '5522233344', 'luis@example.com'),
('CURP004', 'Ana', 'Ramírez Soto', '1995-11-30', 'F', '5533355566', 'ana@example.com'),
('CURP005', 'Carlos', 'Martínez Ríos', '1988-01-18', 'M', '5544455566', 'carlos@example.com');

-- Departamentos
INSERT INTO Departamentos (nombre, ubicacion) VALUES
('Cardiología', 'Piso 1'),
('Pediatría', 'Piso 2'),
('Dermatología', 'Piso 3'),
('Ginecología', 'Piso 2'),
('Neurología', 'Piso 4');

-- Doctores
INSERT INTO Doctores (cedula_profesional, nombre, apellidos, especialidad, id_departamento) VALUES
('CED001', 'Laura', 'Hernández Ruiz', 'Cardiología', 1),
('CED002', 'Miguel', 'Sánchez Ortiz', 'Pediatría', 2),
('CED003', 'Paola', 'Ramírez Díaz', 'Dermatología', 3),
('CED004', 'Fernando', 'Gómez Torres', 'Ginecología', 4),
('CED005', 'Elena', 'López Castillo', 'Neurología', 5);

-- Citas
INSERT INTO Citas (id_paciente, id_doctor, fecha_hora, motivo, estado) VALUES
(1, 1, '2025-09-01 10:00:00', 'Chequeo general', 'Confirmada'),
(2, 2, '2025-09-02 12:00:00', 'Revisión pediátrica', 'Pendiente'),
(3, 3, '2025-09-03 09:00:00', 'Problema en la piel', 'Confirmada'),
(4, 4, '2025-09-04 15:00:00', 'Control ginecológico', 'Pendiente'),
(5, 5, '2025-09-05 11:00:00', 'Dolor de cabeza recurrente', 'Cancelada');

-- Consultas
INSERT INTO Consultas (id_cita, diagnostico, tratamiento, observaciones) VALUES
(1, 'Hipertensión leve', 'Medicamento antihipertensivo', 'Revisar presión cada semana'),
(2, 'Revisión anual', 'Vitaminas pediátricas', 'Niño sano'),
(3, 'Dermatitis alérgica', 'Pomada tópica', 'Evitar alérgenos'),
(4, 'Revisión rutinaria', 'No se requiere tratamiento', 'Paciente estable'),
(5, 'Migraña', 'Analgésicos y descanso', 'Controlar el estrés');

-- Medicamentos
INSERT INTO Medicamentos (nombre, fabricante, presentacion) VALUES
('Paracetamol', 'Genéricos SA', 'Tabletas'),
('Ibuprofeno', 'Farmacorp', 'Cápsulas'),
('Amoxicilina', 'Laboratorios XYZ', 'Suspensión'),
('Loratadina', 'Medic Pharma', 'Tabletas'),
('Metformina', 'Salud Global', 'Tabletas');

-- Recetas
INSERT INTO Recetas (id_consulta, id_medicamento, dosis, frecuencia, duracion) VALUES
(1, 5, '500mg', 'Cada 12h', '30 días'),
(2, 1, '250mg', 'Cada 8h', '5 días'),
(3, 4, '10mg', 'Cada 24h', '7 días'),
(4, 2, '400mg', 'Cada 12h', '10 días'),
(5, 3, '500mg', 'Cada 8h', '7 días');

-- Análisis clínicos
INSERT INTO Analisis_Clinicos (id_paciente, id_consulta, tipo, fecha_solicitud, resultado) VALUES
(1, 1, 'Análisis de sangre', '2025-09-01', 'Normal'),
(2, 2, 'Rayos X', '2025-09-02', 'Sin anomalías'),
(3, 3, 'Biopsia de piel', '2025-09-03', 'Inflamación leve'),
(4, 4, 'Ultrasonido', '2025-09-04', 'Normal'),
(5, 5, 'Resonancia magnética', '2025-09-05', 'Lesión leve');

-- Habitaciones
INSERT INTO Habitaciones (numero, tipo, estado) VALUES
(101, 'Individual', 'Disponible'),
(102, 'Compartida', 'Ocupada'),
(201, 'Individual', 'Mantenimiento'),
(202, 'UCI', 'Disponible'),
(301, 'Compartida', 'Disponible');

-- Ingresos
INSERT INTO Ingresos (id_paciente, id_habitacion, fecha_ingreso, fecha_alta, motivo) VALUES
(1, 1, '2025-08-20', '2025-08-25', 'Observación médica'),
(2, 2, '2025-08-22', NULL, 'Tratamiento pediátrico'),
(3, 3, '2025-08-23', '2025-08-24', 'Cirugía menor'),
(4, 4, '2025-08-24', NULL, 'Complicación ginecológica'),
(5, 5, '2025-08-25', NULL, 'Dolor intenso de cabeza');

-- Facturas
INSERT INTO Facturas (id_paciente, id_consulta, fecha, importe, estado_pago) VALUES
(1, 1, '2025-09-01', 1200.50, 'Pagada'),
(2, 2, '2025-09-02', 800.00, 'Pendiente'),
(3, 3, '2025-09-03', 950.75, 'Pagada'),
(4, 4, '2025-09-04', 500.00, 'Pendiente'),
(5, 5, '2025-09-05', 1500.00, 'Pendiente');

-- Historial médico
INSERT INTO Historial_Medico (id_paciente, fecha_creacion, alergias, tipo_sangre, antecedentes) VALUES
(1, '2025-01-01', 'Polen', 'O+', 'Hipertensión en familia'),
(2, '2025-01-02', 'Ninguna', 'A+', 'Asma en infancia'),
(3, '2025-01-03', 'Mariscos', 'B-', 'Sin antecedentes graves'),
(4, '2025-01-04', 'Penicilina', 'AB+', 'Cirugía previa'),
(5, '2025-01-05', 'Lactosa', 'O-', 'Diabetes en familia');
