USE app_medica;

-- JOIN: Muestra el nombre del paciente, el doctor que lo atendió, el motivo y el diagnóstico.
SELECT
    p.nombre AS NombrePaciente,
    p.apellidos AS ApellidosPaciente,
    d.nombre AS NombreDoctor,
    d.especialidad,
    c.fecha_hora,
    c.motivo,
    con.diagnostico
FROM Citas c
JOIN Pacientes p ON c.id_paciente = p.id_paciente
JOIN Doctores d ON c.id_doctor = d.id_doctor
JOIN Consultas con ON c.id_cita = con.id_cita
WHERE c.estado = 'Confirmada';

-- ORDER BY: Ordenar las citas por fecha, de la más reciente a la más antigua
SELECT
    p.nombre AS NombrePaciente,
    c.fecha_hora,
    d.nombre AS NombreDoctor
FROM Citas c
JOIN Pacientes p ON c.id_paciente = p.id_paciente
JOIN Doctores d ON c.id_doctor = d.id_doctor
ORDER BY c.fecha_hora DESC; -- DESC para mayor a menor, ASC para menor a mayor

-- GROUP BY: Contar el número de citas que tiene cada doctor
SELECT
    d.nombre,
    d.apellidos,
    COUNT(c.id_cita) AS NumeroDeCitas
FROM Doctores d
LEFT JOIN Citas c ON d.id_doctor = c.id_doctor
GROUP BY d.id_doctor;

-- UNION: Crear una lista de todos los nombres (pacientes y doctores)
SELECT nombre, apellidos, 'Paciente' AS Rol FROM Pacientes
UNION
SELECT nombre, apellidos, 'Doctor' AS Rol FROM Doctores;

-- Manipulación de Fechas: Seleccionar citas en un rango de fechas específico
SELECT
    p.nombre,
    p.apellidos,
    fecha_hora,
    motivo
FROM Citas c
JOIN Pacientes p ON c.id_paciente = p.id_paciente
WHERE fecha_hora BETWEEN '2025-09-01 00:00:00' AND '2025-09-07 23:59:59';

-- Procedimiento para sumar las facturas de una fecha específica
DELIMITER $$
CREATE PROCEDURE CalcularVentasDiarias(IN fecha_consulta DATE)
BEGIN
    SELECT
        fecha_consulta AS Fecha,
        SUM(importe) AS VentaTotal,
        COUNT(id_factura) AS NumeroDeFacturas
    FROM Facturas
    WHERE fecha = fecha_consulta;
END $$
DELIMITER ;

-- Para usarlo (ejemplo con el 1 de septiembre de 2025):
CALL CalcularVentasDiarias('2025-09-01');

-- Procedimiento para generar un reporte de pacientes activos en el primer trimestre
DELIMITER $$
CREATE PROCEDURE ReportePacientesActivosTrimestre(IN anio INT)
BEGIN
    -- Define las fechas de inicio y fin del primer trimestre
    SET @fecha_inicio = MAKEDATE(año, 1); -- 1 de enero
    SET @fecha_fin = STR_TO_DATE(CONCAT(año, '-03-31 23:59:59'), '%Y-%m-%d %H:%i:%s');

    SELECT DISTINCT
        p.id_paciente,
        p.nombre,
        p.apellidos,
        p.correo
    FROM Pacientes p
    JOIN Citas c ON p.id_paciente = c.id_paciente
    WHERE c.fecha_hora BETWEEN @fecha_inicio AND @fecha_fin;
END $$
DELIMITER ;

-- Insertar una nueva cita en el primer trimestre)
INSERT INTO Citas (id_paciente, id_doctor, fecha_hora, motivo, estado)
VALUES (1, 1, '2025-02-15 11:30:00', 'Seguimiento de hipertensión', 'Confirmada');

-- Para usarlo (ejemplo con el año 2025):
CALL ReportePacientesActivosTrimestre(2025);

-- Primero aseguramos que la columna 'correo' no permita duplicados.
ALTER TABLE Pacientes ADD UNIQUE (correo);

-- Procedimiento que inserta un paciente y maneja el error de correo duplicado.
DELIMITER $$
CREATE PROCEDURE InsertarPacienteConVerificacion(
    IN p_curp VARCHAR(18),
    IN p_nombre VARCHAR(50),
    IN p_apellidos VARCHAR(80),
    IN p_fecha_nacimiento DATE,
    IN p_sexo ENUM('M','F','Otro'),
    IN p_telefono VARCHAR(15),
    IN p_correo VARCHAR(100)
)
BEGIN
    -- Declarar un handler para el error de "entrada duplicada" (código 1062)
    DECLARE EXIT HANDLER FOR 1062
    BEGIN
        SELECT 'Error: El correo electrónico o el CURP ya están registrados.' AS mensaje;
    END;

    -- Si no hay error, se ejecuta la inserción
    INSERT INTO Pacientes (curp, nombre, apellidos, fecha_nacimiento, sexo, telefono, correo)
    VALUES (p_curp, p_nombre, p_apellidos, p_fecha_nacimiento, p_sexo, p_telefono, p_correo);

    SELECT 'Paciente insertado correctamente.' AS mensaje;
END $$
DELIMITER ;

-- Para probarlo (el segundo llamado dará error porque el correo ya existe):
CALL InsertarPacienteConVerificacion('CURP007', 'Nuevo', 'Paciente', '1999-01-01', 'M', '5500000000', 'nuevo@example.com');
CALL InsertarPacienteConVerificacion('CURP008', 'Otro', 'Paciente', '1998-02-02', 'F', '5511111111', 'juanp@example.com'); -- Este correo ya existe

-- Trigger para evitar que un doctor tenga dos citas al mismo tiempo.
DELIMITER $$
CREATE TRIGGER before_cita_insert
BEFORE INSERT ON Citas
FOR EACH ROW
BEGIN
    DECLARE cita_existente INT;

    SELECT COUNT(*)
    INTO cita_existente
    FROM Citas
    WHERE id_doctor = NEW.id_doctor AND fecha_hora = NEW.fecha_hora;

    IF cita_existente > 0 THEN
        -- Lanza una excepción para detener la inserción
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: El doctor ya tiene una cita programada a esa hora.';
    END IF;
END $$
DELIMITER ;

-- Para probarlo, insertamos una cita a una hora que ya existe para el doctor 1:
INSERT INTO Citas (id_paciente, id_doctor, fecha_hora, motivo)
VALUES (2, 1, '2025-09-01 10:00:00', 'Intento de cita duplicada');

-- Tabla para registrar el seguimiento de pacientes después de una consulta.
CREATE TABLE Seguimiento_Pacientes (
    id_seguimiento INT AUTO_INCREMENT PRIMARY KEY,
    id_paciente INT,
    nombre_paciente VARCHAR(130),
    fecha_hora_consulta DATETIME,
    fecha_registro_seguimiento TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Trigger que se activa después de insertar en 'Consultas' para registrar un seguimiento.
DELIMITER $$
CREATE TRIGGER after_consulta_insert
AFTER INSERT ON Consultas
FOR EACH ROW
BEGIN
    DECLARE v_id_paciente INT;
    DECLARE v_nombre_paciente VARCHAR(130);
    DECLARE v_fecha_hora_cita DATETIME;

    -- Obtener los datos del paciente y la cita relacionados con la nueva consulta
    SELECT c.id_paciente, CONCAT(p.nombre, ' ', p.apellidos), c.fecha_hora
    INTO v_id_paciente, v_nombre_paciente, v_fecha_hora_cita
    FROM Citas c
    JOIN Pacientes p ON c.id_paciente = p.id_paciente
    WHERE c.id_cita = NEW.id_cita;

    -- Insertar el registro en la tabla de seguimiento
    INSERT INTO Seguimiento_Pacientes (id_paciente, nombre_paciente, fecha_hora_consulta)
    VALUES (v_id_paciente, v_nombre_paciente, v_fecha_hora_cita);
END $$
DELIMITER ;

-- Para probarlo insertamos una nueva consulta y luego se revisa la tabla de seguimiento:
INSERT INTO Consultas (id_cita, diagnostico, tratamiento) VALUES (4, 'Control sano', 'Ninguno');
SELECT * FROM Seguimiento_Pacientes;