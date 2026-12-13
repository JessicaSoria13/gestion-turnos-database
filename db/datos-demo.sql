-- ============================================================
-- Datos de demo - un mes de consultorio funcionando
-- ============================================================
-- Para la presentación: simula un consultorio que viene usando
-- NEXA Salud desde hace un mes, así se ven el paginado, el buscador
-- y la historia clínica con datos reales.
--
-- Reemplaza todo lo que haya en la base (igual que datos-prueba.sql).
-- Las fechas se calculan desde el día en que se corre el script:
-- turnos de los últimos 30 días y de las próximas 2 semanas.
-- Siempre genera los mismos datos para la misma fecha.
--
-- Contraseña de todos los usuarios: "123456".
--   Médica (ADMINISTRADOR): DNI 30111222
--   Pacientes: Juan Pérez 32111222 y María Gómez 33222111, más 58 pacientes
--
-- Ejecutar en pgAdmin, sobre la base turnos_medicos, con el backend
-- levantado al menos una vez (para que existan las tablas).
-- ============================================================

TRUNCATE TABLE
    password_reset_token, tratamiento, diagnostico, consulta_medica, turno, cobertura,
    bloqueo, disponibilidad, medico_especialidad, medico, paciente,
    usuario, financiador
RESTART IDENTITY CASCADE;

-- 1. Obras sociales y prepagas
INSERT INTO financiador (nombre, cuit, activo) VALUES
('IOMA',          '30-99999999-9', true),  -- 1
('OSDE',          '30-88888888-8', true),  -- 2
('PAMI',          '30-55555555-5', true),  -- 3
('Swiss Medical', '30-66666666-6', true),  -- 4
('Galeno',        '30-77777777-7', true),  -- 5
('Medifé',        '30-44444444-4', true);  -- 6

-- 2. Usuarios (la médica y 60 pacientes)
INSERT INTO usuario (dni, contrasena, rol, activo) VALUES
('30111222', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'ADMINISTRADOR', true),
('32111222', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('33222111', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('37711097', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('50229815', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('40251262', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('18691783', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('25832948', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('46538433', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('36723241', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('42398420', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('32235623', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('40476198', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('51291200', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('17578825', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('26170619', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('15173731', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('44607337', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('47479324', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('28658463', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('36866513', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('37184450', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('19975192', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('43520884', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('52597399', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('22554882', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('40974716', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('46119613', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('49605924', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('15896910', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('44632416', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('18803757', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('30243921', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('40305253', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('32637145', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('41990857', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('25545977', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('21575816', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('25311569', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('16116091', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('48975156', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('17977645', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('32727864', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('29136120', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('29629253', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('28188586', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('23145915', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('51936729', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('42685658', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('19791325', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('43617942', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('23447889', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('27808530', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('32581265', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('30477019', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('14615580', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('35979871', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('51180111', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('41635783', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('42744784', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true),
('30874931', '$2b$10$Nvf/LrVFh0D7rpNvKSu7G.Svz4qTZ04PfW0sPU3DorP1LL4/OphQm', 'PACIENTE', true);

-- 3. Médica
INSERT INTO medico (id_usuario, nombre_apellido, dni, matricula, activo) VALUES
(1, 'Dra. Ana López', '30111222', 'MP-12345', true);

INSERT INTO medico_especialidad (id_medico, especialidad) VALUES
(1, 'Clínica Médica'),
(1, 'Pediatría');

-- 4. Pacientes
INSERT INTO paciente (id_usuario, nombre_apellido, dni, fecha_nacimiento, email, celular, domicilio, activo) VALUES
(2, 'Juan Pérez', '32111222', '1990-02-15', 'juan.perez@example.com', '1122334455', 'Av. Siempre Viva 123', true),
(3, 'María Gómez', '33222111', '1985-07-20', 'maria.gomez@example.com', '1133445566', 'Calle Falsa 456', true),
(4, 'Claudia Torres', '37711097', '1962-09-04', NULL, '1122516291', 'San Martín 1876', true),
(5, 'Josefina Martínez', '50229815', '1978-01-27', 'josefina.martinez@example.com', '1159124259', 'Av. Belgrano 2463', true),
(6, 'Gonzalo Silva', '40251262', '2002-03-10', 'gonzalo.silva@example.com', '1157598229', 'Colón 840', true),
(7, 'Florencia Domínguez', '18691783', '1996-02-18', NULL, '1165660869', '25 de Mayo 1851', true),
(8, 'Ramiro Gutiérrez', '25832948', '1994-05-08', 'ramiro.gutierrez@example.com', NULL, 'Sarmiento 2251', true),
(9, 'Tomás Pereyra', '46538433', '2010-02-04', 'tomas.pereyra@example.com', '1152813758', 'Italia 260', true),
(10, 'Carlos Martínez', '36723241', '1993-06-23', 'carlos.martinez@example.com', '1124614603', 'San Martín 1205', true),
(11, 'Santiago Martínez', '42398420', '2010-10-22', 'santiago.martinez@example.com', '1143287128', 'Av. Belgrano 1991', true),
(12, 'Rocío Ruiz', '32235623', '1969-04-25', 'rocio.ruiz@example.com', '1153320000', 'San Martín 781', true),
(13, 'Juan Silva', '40476198', '1984-09-09', 'juan.silva@example.com', '1135485471', 'Rivadavia 439', true),
(14, 'Natalia Torres', '51291200', '1957-08-27', 'natalia.torres@example.com', NULL, 'Italia 2289', true),
(15, 'Milagros Sosa', '17578825', '2005-09-20', 'milagros.sosa@example.com', '1165672621', '25 de Mayo 1707', true),
(16, 'Daniela Silva', '26170619', '2016-07-02', 'daniela.silva@example.com', '1127377163', 'Moreno 315', true),
(17, 'Florencia Fernández', '15173731', '1968-06-20', 'florencia.fernandez@example.com', '1129969054', 'Colón 1133', true),
(18, 'Rocío Peralta', '44607337', '1961-08-15', 'rocio.peralta@example.com', NULL, 'Pellegrini 1503', true),
(19, 'Bruno Herrera', '47479324', '2006-01-07', 'bruno.herrera@example.com', '1121814790', '25 de Mayo 1320', true),
(20, 'Jorge Sánchez', '28658463', '1984-03-12', 'jorge.sanchez@example.com', '1162710894', 'Mitre 899', true),
(21, 'Hernán Medina', '36866513', '1962-09-16', NULL, NULL, 'Sarmiento 2034', true),
(22, 'Laura Flores', '37184450', '1995-12-12', 'laura.flores@example.com', '1133200727', 'Moreno 937', true),
(23, 'Santiago Sosa', '19975192', '2016-06-26', 'santiago.sosa@example.com', '1167747485', 'Mitre 2058', true),
(24, 'Natalia Luna', '43520884', '1975-12-13', 'natalia.luna@example.com', NULL, 'Rivadavia 796', true),
(25, 'Carolina Rodríguez', '52597399', '2015-03-20', 'carolina.rodriguez@example.com', '1156819952', '25 de Mayo 636', true),
(26, 'Valentina Fernández', '22554882', '1975-09-24', 'valentina.fernandez@example.com', '1134162811', 'Av. Belgrano 1131', true),
(27, 'Silvia Aguirre', '40974716', '1983-05-18', 'silvia.aguirre@example.com', '1143742043', 'España 2489', true),
(28, 'Gustavo Ledesma', '46119613', '2005-03-17', 'gustavo.ledesma@example.com', '1160839410', 'Av. Belgrano 713', true),
(29, 'Emiliano Díaz', '49605924', '2011-09-17', 'emiliano.diaz@example.com', NULL, '25 de Mayo 332', true),
(30, 'Graciela Flores', '15896910', '2004-08-18', 'graciela.flores@example.com', NULL, 'Moreno 2170', true),
(31, 'Pablo Godoy', '44632416', '1998-09-18', 'pablo.godoy@example.com', '1137420943', '25 de Mayo 929', true),
(32, 'Benjamín Juárez', '18803757', '1989-08-11', 'benjamin.juarez@example.com', NULL, 'Colón 1340', true),
(33, 'Ezequiel Díaz', '30243921', '2021-06-05', 'ezequiel.diaz@example.com', '1126316651', 'Italia 2095', true),
(34, 'Romina Benítez', '40305253', '2014-07-11', 'romina.benitez@example.com', NULL, 'Moreno 179', true),
(35, 'Elena Correa', '32637145', '1990-06-17', 'elena.correa@example.com', NULL, 'Mitre 529', true),
(36, 'Julieta Herrera', '41990857', '1977-03-27', 'julieta.herrera@example.com', '1137354957', 'Italia 711', true),
(37, 'Nicolás Godoy', '25545977', '1968-05-02', 'nicolas.godoy@example.com', '1121129557', 'Colón 462', true),
(38, 'Hernán Herrera', '21575816', '1952-05-28', NULL, '1148035421', 'Sarmiento 629', true),
(39, 'Sofía Ledesma', '25311569', '1972-05-02', 'sofia.ledesma@example.com', '1155640567', 'Mitre 1287', true),
(40, 'Juan Godoy', '16116091', '1981-01-09', NULL, '1132714210', '25 de Mayo 2044', true),
(41, 'Graciela Juárez', '48975156', '1997-11-16', 'graciela.juarez@example.com', '1140654970', 'Pellegrini 981', true),
(42, 'Mónica Pereyra', '17977645', '1956-07-12', 'monica.pereyra@example.com', NULL, 'Pellegrini 1146', true),
(43, 'Abril Ruiz', '32727864', '1978-09-22', 'abril.ruiz@example.com', '1150833365', 'Rivadavia 745', true),
(44, 'Andrea Juárez', '29136120', '1984-09-11', 'andrea.juarez@example.com', '1143929941', 'Rivadavia 104', true),
(45, 'Elena Ortiz', '29629253', '2009-11-07', 'elena.ortiz@example.com', NULL, 'San Martín 689', true),
(46, 'Daniela Domínguez', '28188586', '1988-05-21', 'daniela.dominguez@example.com', '1130418794', 'Colón 1695', true),
(47, 'Joaquín Gutiérrez', '23145915', '1991-12-20', 'joaquin.gutierrez@example.com', '1154425586', 'Colón 1858', true),
(48, 'Emiliano Godoy', '51936729', '2017-01-27', 'emiliano.godoy@example.com', '1166528329', 'Colón 1041', true),
(49, 'Julieta Rodríguez', '42685658', '1980-02-13', NULL, NULL, '25 de Mayo 1101', true),
(50, 'Tomás Herrera', '19791325', '2003-09-18', 'tomas.herrera@example.com', '1151800100', 'Sarmiento 404', true),
(51, 'Thiago Herrera', '43617942', '1957-12-21', 'thiago.herrera@example.com', NULL, 'Colón 1276', true),
(52, 'Ramiro González', '23447889', '1969-02-20', 'ramiro.gonzalez@example.com', '1140429088', 'Alem 2425', true),
(53, 'Carolina Fernández', '27808530', '1977-11-04', 'carolina.fernandez@example.com', '1139162502', 'España 2008', true),
(54, 'Mateo Díaz', '32581265', '1967-08-01', NULL, '1150162143', 'Sarmiento 1684', true),
(55, 'Silvia Acosta', '30477019', '1952-12-17', 'silvia.acosta@example.com', '1154141255', 'Sarmiento 561', true),
(56, 'Federico Castro', '14615580', '1991-01-06', 'federico.castro@example.com', '1168800409', 'Rivadavia 1804', true),
(57, 'Rocío Ortiz', '35979871', '1960-06-25', 'rocio.ortiz@example.com', '1133135965', 'Pellegrini 148', true),
(58, 'Bruno Aguirre', '51180111', '1987-07-28', 'bruno.aguirre@example.com', '1138465356', 'Av. Belgrano 1249', true),
(59, 'Florencia López', '41635783', '1971-04-09', 'florencia.lopez@example.com', '1148705657', 'Av. Belgrano 1738', true),
(60, 'Diego Correa', '42744784', '1956-12-14', 'diego.correa@example.com', '1139207115', 'España 300', true),
(61, 'Diego Álvarez', '30874931', '1991-05-10', 'diego.alvarez@example.com', '1147260242', 'Colón 1077', true);

-- 5. Agenda semanal: lunes, martes, miércoles y jueves, turnos de 30 minutos
INSERT INTO disponibilidad (id_medico, dia_semana, hora_inicio, hora_fin, duracion_turno_min, activo) VALUES
(1, 'LUNES',     '09:00', '17:00', 30, true),
(1, 'MARTES',    '15:00', '21:00', 30, true),
(1, 'MIERCOLES', '09:00', '13:00', 30, true),
(1, 'JUEVES',    '14:00', '19:00', 30, true);

-- 6. Coberturas (unos 3 de cada 4 pacientes tienen obra social)
INSERT INTO cobertura (id_paciente, id_financiador, numero_afiliado, plan, activo) VALUES
(1, 2, '123456789', '210', true),
(2, 1, '987654321', 'Plan 3', true),
(3, 5, '26071569', 'Azul', true),
(4, 1, '37900177', 'Plan 3', true),
(5, 6, '54672257', 'Plata', true),
(6, 3, '42760619', NULL, true),
(7, 1, '52854075', 'Plan 1', true),
(8, 3, '12695323', NULL, true),
(9, 3, '60582073', NULL, true),
(10, 1, '76860010', 'Plan 3', true),
(11, 4, '26894495', 'SMG20', true),
(12, 3, '61614871', NULL, true),
(13, 5, '51878080', 'Azul', true),
(14, 5, '73520992', 'Oro', true),
(15, 5, '80848359', 'Oro', true),
(17, 1, '40037983', 'Plan 1', true),
(18, 1, '96885593', 'Plan 3', true),
(19, 1, '10183346', 'Plan 1', true),
(20, 1, '96638318', 'Plan 3', true),
(22, 5, '25050194', 'Azul', true),
(23, 3, '62087477', NULL, true),
(24, 1, '11404137', 'Plan 3', true),
(26, 4, '96513477', 'SMG20', true),
(27, 3, '83417397', NULL, true),
(28, 5, '97194544', 'Oro', true),
(29, 3, '76882068', NULL, true),
(30, 3, '99570878', NULL, true),
(32, 1, '55372513', 'Plan 3', true),
(33, 5, '36585799', 'Azul', true),
(35, 1, '37543972', 'Plan 3', true),
(37, 3, '40978634', NULL, true),
(38, 3, '24630814', NULL, true),
(39, 3, '75102676', NULL, true),
(41, 2, '62809304', '210', true),
(42, 2, '65752022', '210', true),
(43, 2, '62790744', '310', true),
(46, 1, '32230984', 'Plan 3', true),
(47, 6, '14280698', 'Plata', true),
(48, 5, '60181809', 'Oro', true),
(49, 1, '10385302', 'Plan 1', true),
(50, 4, '66396028', 'SMG20', true),
(51, 3, '61020143', NULL, true),
(53, 5, '21778983', 'Azul', true),
(54, 3, '60024878', NULL, true),
(55, 4, '73690921', 'SMG20', true),
(56, 3, '93940881', NULL, true),
(57, 1, '72283819', 'Plan 1', true),
(59, 3, '18435817', NULL, true),
(60, 4, '92809450', 'SMG20', true);

-- 7. Bloqueos: una capacitación hace dos semanas (sus turnos quedaron cancelados) y las fiestas
INSERT INTO bloqueo (id_medico, fecha_desde, fecha_hasta, motivo, activo) VALUES
(1, date_trunc('week', CURRENT_DATE)::date - 14, date_trunc('week', CURRENT_DATE)::date - 14, 'Capacitación', true),
(1, '2026-12-24', '2026-12-25', 'Feriado - Navidad', true),
(1, '2026-12-31', '2027-01-01', 'Feriado - Año Nuevo', true);

-- 8. Turnos, consultas, diagnósticos y tratamientos
-- Recorre cada día desde hace 30 días hasta dentro de 14, y cada horario de la agenda.
--   Días pasados: 7 de cada 10 horarios tienen turno. 85 % atendidos y 15 % cancelados.
--   Hoy y días futuros: menos ocupación, todos confirmados (y quedan horarios libres).
--   El día de la capacitación: los turnos que había quedaron cancelados con ese motivo.
--   Los feriados no tienen turnos.
-- Cada turno atendido tiene su consulta, un diagnóstico y un tratamiento que corresponden al motivo.
-- Los motivos respetan la edad: control pediátrico solo para chicos, presión o diabetes solo para adultos.
DO $$
DECLARE
    motivos      text[] := ARRAY['Control anual','Dolor de garganta','Fiebre','Control de presión','Dolor de cabeza','Control pediátrico','Resultados de análisis','Tos persistente','Dolor abdominal','Apto físico','Control de diabetes','Dolor lumbar'];
    diagnosticos text[] := ARRAY['Paciente sano','Faringitis aguda','Síndrome gripal','Hipertensión arterial leve','Cefalea tensional','Desarrollo acorde a la edad','Colesterol elevado','Bronquitis aguda','Gastritis','Apto para actividad física','Diabetes tipo 2 controlada','Lumbalgia mecánica'];
    tratamientos text[] := ARRAY['Control en 12 meses','Ibuprofeno 400 mg cada 8 horas','Paracetamol 500 mg cada 8 horas y reposo','Enalapril 10 mg, 1 por día','Paracetamol 1 g si hay dolor','Control en 6 meses','Dieta baja en grasas y nuevo análisis','Amoxicilina 500 mg cada 8 horas','Omeprazol 20 mg en ayunas','Sin tratamiento','Metformina 850 mg con el almuerzo','Diclofenac 75 mg cada 12 horas'];
    duraciones   text[] := ARRAY['12 meses','5 días','5 días','3 meses','Según dolor','6 meses','2 meses','7 días','30 días',NULL,'Continuo','7 días'];
    observ       text[] := ARRAY['Buen estado general.','Se explican pautas de alarma.','Se indica control con resultados.','Paciente refiere mejoría parcial.','Sin hallazgos relevantes al examen.','Se solicita laboratorio de rutina.'];
    cancelados   text[] := ARRAY['Problemas laborales','Se sintió mejor','Viaje','Tiene otro compromiso',NULL];
    dias         text[] := ARRAY['LUNES','MARTES','MIERCOLES','JUEVES','VIERNES','SABADO','DOMINGO'];
    d date; disp record; h time; r float8; k int;
    v_pac int; v_cob int; v_est text; v_mot text; v_turno int; v_cons int; v_diag int;
    capacitacion date := date_trunc('week', CURRENT_DATE)::date - 14;
BEGIN
    PERFORM setseed(0.42);
    FOR d IN SELECT g::date FROM generate_series(CURRENT_DATE - 30, CURRENT_DATE + 14, interval '1 day') g LOOP
        CONTINUE WHEN d BETWEEN '2026-12-24' AND '2026-12-25' OR d BETWEEN '2026-12-31' AND '2027-01-01';
        FOR disp IN SELECT * FROM disponibilidad WHERE dia_semana::text = dias[extract(isodow FROM d)::int] LOOP
            h := disp.hora_inicio;
            WHILE h + make_interval(mins => disp.duracion_turno_min) <= disp.hora_fin LOOP
                r := random();
                IF (d < CURRENT_DATE AND r < 0.70) OR (d = CURRENT_DATE AND r < 0.40)
                   OR (d > CURRENT_DATE AND r < 0.35 - (d - CURRENT_DATE) * 0.015) THEN
                    v_pac := 1 + floor(random() * 60)::int;
                    k := 1 + floor(random() * 12)::int;
                    -- El control pediátrico es solo para menores de 14; a los chicos les tocan motivos de su edad
                    SELECT CASE
                             WHEN age(d, fecha_nacimiento) < interval '14 years'
                               THEN (ARRAY[6, 6, 2, 3, 8])[1 + floor(random() * 5)::int]
                             WHEN k IN (4, 6, 7, 11) AND age(d, fecha_nacimiento) < interval '30 years' THEN 1
                             WHEN k = 6 THEN 1
                             ELSE k
                           END INTO k
                    FROM paciente WHERE id_paciente = v_pac;
                    v_cob := NULL;
                    IF random() < 0.85 THEN
                        SELECT id_cobertura INTO v_cob FROM cobertura WHERE id_paciente = v_pac LIMIT 1;
                    END IF;
                    v_mot := NULL;
                    IF d = capacitacion THEN
                        v_est := 'CANCELADO'; v_mot := 'Capacitación';
                    ELSIF d < CURRENT_DATE AND random() < 0.15 THEN
                        v_est := 'CANCELADO';
                        v_mot := cancelados[1 + floor(random() * 5)::int];
                    ELSIF d < CURRENT_DATE THEN
                        v_est := 'ATENDIDO';
                    ELSE
                        v_est := 'CONFIRMADO';
                    END IF;

                    INSERT INTO turno (id_paciente, id_medico, id_disponibilidad, id_cobertura, fecha, hora, estado, motivo_consulta, motivo_cancelacion)
                    VALUES (v_pac, 1, disp.id_disponibilidad, v_cob, d, h, v_est, motivos[k], v_mot)
                    RETURNING id_turno INTO v_turno;

                    IF v_est = 'ATENDIDO' THEN
                        INSERT INTO consulta_medica (id_turno, observaciones)
                        VALUES (v_turno, observ[1 + floor(random() * 6)::int])
                        RETURNING id_consulta INTO v_cons;
                        INSERT INTO diagnostico (id_consulta, descripcion, activo)
                        VALUES (v_cons, diagnosticos[k], true)
                        RETURNING id_diagnostico INTO v_diag;
                        IF tratamientos[k] <> 'Sin tratamiento' THEN
                            INSERT INTO tratamiento (id_diagnostico, descripcion, duracion, estado, activo)
                            VALUES (v_diag, tratamientos[k], duraciones[k],
                                    CASE WHEN d < CURRENT_DATE - 14 THEN 'FINALIZADO' ELSE 'EN_CURSO' END, true);
                        END IF;
                    END IF;
                END IF;
                h := h + make_interval(mins => disp.duracion_turno_min);
            END LOOP;
        END LOOP;
    END LOOP;
END $$;

-- Resumen de lo que quedó cargado
SELECT estado, count(*) AS turnos FROM turno GROUP BY estado ORDER BY estado;