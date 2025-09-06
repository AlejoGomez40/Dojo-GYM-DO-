DELIMITER //

-- funcion duracion grado: INT
CREATE OR REPLACE FUNCTION getDuracion(
    IN a_fechaInicio DATE,
    IN a_fechaFin DATE
)
RETURNS INT
BEGIN
    DECLARE duracion INT;
    DECLARE fechaLimite DATE;

    IF a_fechaFin IS NULL THEN
        SET fechaLimite = CURDATE();
    ELSE
        SET fechaLimite = a_fechaFin;
    END IF;

    SET duracion = TIMESTAMPDIFF(MONTH, a_fechaInicio, fechaLimite);
    RETURN duracion;
END //

-- funcion cumpleTmin grado: BOOLEAN
CREATE OR REPLACE FUNCTION getTiempoMin(
    IN a_gradoCinturon VARCHAR(50),
    IN a_fechaInicio DATE,
    IN a_fechaFIn DATE
)
RETURNS BOOLEAN
BEGIN
    DECLARE cumpleTMin BOOLEAN;
    DECLARE fechaLimite DATE;

    IF(a_fechaFin IS NULL) THEN
        SET fechaLimite = CURDATE();
    ELSE
        SET fechaLimite = a_fechaFin;
    END IF;
    
    IF(a_gradoCinturon='Negro 1ºDan') THEN
        SET cumpleTMin = TIMESTAMPDIFF(YEAR,a_fechaInicio,fechaLimite)>=2;
    ELSEIF(a_gradoCinturon='Negro 2ºDan') THEN
        SET cumpleTMin = TIMESTAMPDIFF(YEAR,a_fechaInicio,fechaLimite)>=3;
    ELSEIF(a_gradoCinturon='Negro 3ºDan') THEN
        SET cumpleTMin = TIMESTAMPDIFF(YEAR,a_fechaInicio,fechaLimite)>=4;
    ELSEIF(a_gradoCinturon='Negro 4ºDan') THEN
        SET cumpleTMin = TIMESTAMPDIFF(YEAR,a_fechaInicio,fechaLimite)>=5;
    ELSEIF(a_gradoCinturon='Negro 5ºDan') THEN
        SET cumpleTMin = TIMESTAMPDIFF(YEAR,a_fechaInicio,fechaLimite)>=6;
    ELSEIF(a_gradoCinturon='Negro 6ºDan') THEN
        SET cumpleTMin = TIMESTAMPDIFF(YEAR,a_fechaInicio,fechaLimite)>=7;
    ELSEIF(a_gradoCinturon='Negro 7ºDan') THEN
        SET cumpleTMin = TIMESTAMPDIFF(YEAR,a_fechaInicio,fechaLimite)>=8;
    ELSEIF(a_gradoCinturon='Negro 8ºDan') THEN
        SET cumpleTMin = TIMESTAMPDIFF(YEAR,a_fechaInicio,fechaLimite)>=9;
    ELSEIF(a_gradoCinturon='Negro 9ºDan') THEN
        SET cumpleTMin = TIMESTAMPDIFF(YEAR,a_fechaInicio,fechaLimite)>=10;
    ELSEIF(a_gradoCinturon='Negro 10ºDan') THEN
        SET cumpleTMin = TRUE;
    ELSE
        SET cumpleTMin = TIMESTAMPDIFF(YEAR,a_fechaInicio,fechaLimite)>=1;
    END IF;

    RETURN cumpleTMin;
END //

-- funcion get estado anuncio: ENUM
-- si fechaHora anterior curdate(): estado=sin publicar
-- si fechaHora => curdate(): estado=publicado
CREATE OR REPLACE FUNCTION getEstadoAnuncio(
    IN a_fechaHora DATE
)
RETURNS VARCHAR(50)
BEGIN
    DECLARE estado VARCHAR(50);

    IF(a_fechaHora>=CURDATE()) THEN
        SET estado = 'Publicado';
    ELSE
        SET estado = 'Sin publicar';
    END IF;
    
    RETURN estado;
END //

-- funcion get estado alumno: ENUM
-- activo: si grupoIdEntreno o grupoIdEspera
-- inactivo: si no grupoIdEntreno y no grupoIdEspera
CREATE OR REPLACE FUNCTION getEstadoAlumno(
    IN a_grupoIdEntreno INT,
    IN a_grupoIdEspera INT
)
RETURNS VARCHAR(50)
BEGIN
    DECLARE estado VARCHAR(50);

    IF(a_grupoIdEntreno IS NULL AND a_grupoIdEspera IS NULL) THEN
        SET estado = 'Inactivo';
    ELSE
        SET estado = 'Activo';
    END IF;

    RETURN estado;
END //

-- procedimiento para trigger informacion contacto
CREATE OR REPLACE PROCEDURE informacionContacto(
    IN a_fechaNacimiento DATE,
    IN a_personaId INT,
    IN a_tutorId INT
)
BEGIN
    DECLARE edad INT;
    DECLARE telefonoAlumno INT DEFAULT NULL;
    DECLARE correoAlumno VARCHAR(255) DEFAULT NULL;
    DECLARE telefonoTutor INT DEFAULT NULL;
    DECLARE correoTutor VARCHAR(255) DEFAULT NULL;

    SET edad = TIMESTAMPDIFF(YEAR, a_fechaNacimiento, CURDATE());

    SELECT telefono, correo
    INTO telefonoAlumno, correoAlumno
    FROM Personas
    WHERE personaId = a_personaId;

    IF edad < 18 THEN -- menor de edad
        IF a_tutorId IS NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un alumno menor de edad debe tener un tutor legal asignado.';
        END IF;

        IF a_tutorId IS NOT NULL THEN
            SELECT telefono, correo
        		INTO telefonoTutor, correoTutor
        		FROM Personas
        			JOIN TutoresLegales ON Personas.personaId = TutoresLegales.personaId
        		WHERE TutoresLegales.tutorId = a_tutorId;

            -- Verificar si el tutor tiene teléfono y correo
            IF telefonoTutor IS NULL THEN
                SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un tutor legal debe tener teléfono de contacto.';
            END IF;

            IF correoTutor IS NULL THEN
                SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un tutor legal debe tener correo de contacto.';
            END IF;
        END IF;

        UPDATE Personas
        SET correo = NULL, telefono = NULL
        WHERE personaId = a_personaId;
    ELSE -- mayor de edad
        IF telefonoAlumno IS NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un alumno mayor de edad debe tener teléfono de contacto.';
        END IF;

        IF correoAlumno IS NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un alumno mayor de edad debe tener correo de contacto.';
        END IF;
    END IF;
END;


-- procedimiento para trigger solape sesiones
CREATE OR REPLACE PROCEDURE sesionesSolapadas(
    IN s_fechaHora DATETIME,
    IN s_grupoId INT
)
BEGIN
    DECLARE sesionesCoincidentes INT DEFAULT 0;
    DECLARE s_ubicacion VARCHAR(100);

    SELECT Grupos.ubicacion
    INTO s_ubicacion
    FROM Grupos
    WHERE Grupos.grupoId = s_grupoId;

    SELECT COUNT(*)
    INTO sesionesCoincidentes
    FROM Sesiones
    JOIN Grupos ON Grupos.grupoId = Sesiones.grupoId
    WHERE Grupos.ubicacion = s_ubicacion
      AND Sesiones.fechaHora = s_fechaHora;

    IF sesionesCoincidentes > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ya existe una sesión programada en esta ubicación y hora.';
    END IF;
END;

-- procedimiento para trigger dni obligatorio
CREATE OR REPLACE PROCEDURE dniObligatorio(
    IN a_fechaNacimiento DATE,
    INOUT a_dni VARCHAR(15)
)
BEGIN
    DECLARE edad INT;
    SET edad = TIMESTAMPDIFF(YEAR, a_fechaNacimiento, CURDATE());

    IF edad < 14 THEN
        SET a_dni = NULL;
    ELSEIF a_dni IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un alumno mayor de 13 debe tener DNI.';
    END IF;
END;

-- procedimiento para trigger alumno dos grupos
CREATE OR REPLACE PROCEDURE alumnoDosGrupos(
    IN a_grupoIdEntreno INT,
    IN a_grupoIdEspera INT
)
BEGIN
    IF a_grupoIdEntreno IS NOT NULL AND a_grupoIdEspera IS NOT NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un alumno no puede pertenecer a dos grupos.';
    END IF;
END;

-- procedimiento para trigger grupo completo
CREATE OR REPLACE PROCEDURE grupoCompleto(
    IN g_idEntreno INT
)
BEGIN
    DECLARE alumnosEnGrupo INT;
    DECLARE capacidadMax INT;

    IF g_idEntreno IS NOT NULL THEN
        SELECT COUNT(*)
        INTO alumnosEnGrupo
        FROM Alumnos
        WHERE grupoIdEntreno = g_idEntreno;

        SELECT limiteAlumnos
        INTO capacidadMax
        FROM Grupos
        WHERE grupoId = g_idEntreno;

        IF alumnosEnGrupo >= capacidadMax THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El grupo está completo.';
        END IF;
    END IF;
END;

-- procedimiento para trigger grupo adecuado
-- alevín infantil <=13 años< juvenil adulto
CREATE OR REPLACE PROCEDURE grupoAdecuado(
    IN alumno INT,
    IN grupoIdEntreno INT,
    IN grupoIdEspera INT
)
BEGIN
    DECLARE nacimiento DATE;
    DECLARE edad INT;
    DECLARE categoriaEntreno VARCHAR(100);
    DECLARE categoriaEspera VARCHAR(100);

    SELECT fechaNacimiento
    INTO nacimiento
    FROM Personas
    JOIN Alumnos ON Personas.personaId = Alumnos.personaId
    WHERE Alumnos.alumnoId = alumno;

    SET edad = TIMESTAMPDIFF(YEAR, nacimiento, CURDATE());

    IF grupoIdEntreno IS NOT NULL THEN
        SELECT categoria
        INTO categoriaEntreno
        FROM Grupos
        WHERE grupoId = grupoIdEntreno;

        IF (categoriaEntreno = 'Alevín-Infantil' AND edad > 13) OR (categoriaEntreno = 'Juvenil-Adulto' AND edad <= 13) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El grupo escogido no es para su edad.';
        END IF;
    END IF;

    IF grupoIdEspera IS NOT NULL THEN
        SELECT categoria
        INTO categoriaEspera
        FROM Grupos
        WHERE grupoId = grupoIdEspera;

        IF (categoriaEspera = 'Alevín-Infantil' AND edad > 13) OR (categoriaEspera = 'Juvenil-Adulto' AND edad <= 13) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El grupo escogido no es para su edad.';
        END IF;
    END IF;
END;

-- procedimiento para trigger fecha grados
CREATE OR REPLACE PROCEDURE fechaGrados(
    IN g_fechaInicio DATE,
    IN g_fechaLicencia DATE,
    IN g_fechaFin DATE
)
BEGIN
    IF g_fechaInicio > CURDATE() 
        OR (g_fechaLicencia IS NOT NULL AND g_fechaLicencia > CURDATE())
        OR (g_fechaFin IS NOT NULL AND g_fechaFin > CURDATE()) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Fecha posterior a hoy no válida.';
    END IF;

    IF g_fechaLicencia IS NULL AND g_fechaFin IS NOT NULL AND NOT (g_fechaInicio < g_fechaFin) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Fecha de fin de grado inválida.';
    END IF;

    IF g_fechaLicencia IS NOT NULL AND g_fechaFin IS NULL AND NOT (g_fechaInicio < g_fechaLicencia) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Fecha de licencia de grado inválida.';
    END IF;

    IF g_fechaLicencia IS NOT NULL AND g_fechaFin IS NOT NULL THEN
        IF (g_fechaInicio > g_fechaLicencia OR g_fechaLicencia > g_fechaFin) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Secuencia de fechas inválida.';
        END IF;
    END IF;
END;

-- procedimiento crear personas
CREATE OR REPLACE PROCEDURE insertarPersona(
    IN p_nombre VARCHAR(100),
    IN p_apellidos VARCHAR(100),
    IN p_correo VARCHAR(255),
    IN p_telefono INT
)
BEGIN
    -- insertar nueva persona
    INSERT INTO Personas (nombre, apellidos, telefono, correo)
    VALUES (p_nombre, p_apellidos, p_telefono, p_correo);
END //

-- prodecimiento crear domicilio
CREATE OR REPLACE PROCEDURE insertarDomicilio(
    IN d_direccion VARCHAR(255),
    IN d_municipio VARCHAR(100),
    IN d_cp INT
)
BEGIN
    -- insertar nuevo domicilio
    INSERT INTO Domicilios (direccion, municipio, cp)
    VALUES (d_direccion, d_municipio, d_cp);
END //

-- prodecimiento crear tutor legal
CREATE OR REPLACE PROCEDURE insertarTutorLegal(
    IN t_correoAlternativo VARCHAR(255),
    IN t_parentesco VARCHAR(50),
    IN t_personaId INT
)
BEGIN
    -- insertar nuevo tutor legal
    INSERT INTO TutoresLegales (correoAlternativo, parentesco, personaId)
    VALUES (t_correoAlternativo, t_parentesco, t_personaId);
END //

-- procedimiento crear grupo
CREATE OR REPLACE PROCEDURE insertarGrupo(
    IN g_nombre VARCHAR(100),
    IN g_ubicacion VARCHAR(100),
    IN g_categoria VARCHAR(100),
    IN g_limiteAlumnos INT,
    IN g_precioMes INT
)
BEGIN
    -- insertar nuevo grupo
    INSERT INTO Grupos(nombre, ubicacion, categoria, limiteAlumnos, precioMes)
    VALUES (g_nombre, g_ubicacion, g_categoria, g_limiteAlumnos, g_precioMes);
END //

-- procedimiento crear alumno
CREATE OR REPLACE PROCEDURE insertarAlumno(
    IN a_razonInscripcion TEXT,
    IN a_fechaNacimiento DATE,
    IN a_codigoFederativo INT,
    IN a_dni VARCHAR(15),
    IN a_clausulaPDD BOOLEAN,
    IN a_personaId INT,
    IN a_domicilioId INT,
    IN a_tutorId INT,
    IN a_grupoIdEntreno INT,
    IN a_grupoIdEspera INT
)
BEGIN
    -- insertar nuevo alumno
    INSERT INTO Alumnos (razonInscripcion, fechaNacimiento, codigoFederativo, dni, clausulaPDD, personaId, domicilioId, tutorId, grupoIdEntreno, grupoIdEspera)
    VALUES (a_razonInscripcion, a_fechaNacimiento, a_codigoFederativo, a_dni, a_clausulaPDD, a_personaId, a_domicilioId, a_tutorId, a_grupoIdEntreno, a_grupoIdEspera);
END //

-- procedimiento crear grado
CREATE OR REPLACE PROCEDURE insertarGrado(
    IN g_gradoCinturon VARCHAR(50),
    IN g_fechaInicio DATE,
    IN g_fechaLicencia DATE,
    IN g_fechaFin DATE,
    IN g_alumnoId INT
)
BEGIN
    -- insertar nuevo grado
    INSERT INTO Grados(gradoCinturon, fechaInicio, fechaFin, fechaLicencia, alumnoId)
    VALUES (g_gradoCinturon, g_fechaInicio, g_fechaFin, g_fechaLicencia, g_alumnoId);
END //

-- procedimiento crear sensei
CREATE OR REPLACE PROCEDURE insertarSensei(
    IN s_personaId INT
)
BEGIN
    -- insertar nuevo sensei
    INSERT INTO Senseis(personaId)
    VALUES (s_personaId);
END //

-- procedimiento crear sesiones
CREATE OR REPLACE PROCEDURE insertarSesion(
    IN s_fechaHora DATE,
    IN s_temporada VARCHAR(50),
    IN s_grupoId INT
)
BEGIN
    -- insertar nueva sesion
    INSERT INTO Sesiones(fechaHora, temporada, grupoId)
    VALUES (s_fechaHora, s_temporada, s_grupoId);
END //

-- procedimiento crear asistencias
CREATE OR REPLACE PROCEDURE insertarAsistencia(
    IN a_alumnoPresente BOOLEAN,
    IN a_alumnoId INT,
    IN a_sesionId INT
)
BEGIN
    -- insertar nueva asistencia
    INSERT INTO Asistencias(alumnoPresente, alumnoId, sesionId)
    VALUES (a_alumnoPresente, a_alumnoId, a_sesionId);
END //

-- procedimiento crear observaciones
CREATE OR REPLACE PROCEDURE insertarObservacion(
    IN o_fecha DATE,
    IN o_argumento VARCHAR(100),
    IN o_alumnoId INT,
    IN o_senseiId INT
)
BEGIN
    -- insertar nueva observacion
    INSERT INTO Observaciones(fecha, argumento, alumnoId, senseiId)
    VALUES (o_fecha, o_argumento, o_alumnoId, o_senseiId);
END //

-- procedimiento crear anuncios
CREATE OR REPLACE PROCEDURE insertarAnuncio(
    IN a_asunto VARCHAR(255),
    IN a_fechaHora DATE,
    IN a_descripcion TEXT,
    IN a_senseiId INT
)
BEGIN
    -- insertar nuevo anuncio
    INSERT INTO Anuncios(asunto, fechaHora, descripcion, senseiId)
    VALUES (a_asunto, a_fechaHora, a_descripcion, a_senseiId);
END //

-- procedimiento crear info sanitarias
CREATE OR REPLACE PROCEDURE insertarInfoSanitaria(
    IN i_argumento TEXT,
    IN i_alumnoId INT
)
BEGIN
    -- insertar nueva info sanitaria
    INSERT INTO InfosSanitarias(argumento, alumnoId)
    VALUES (i_argumento, i_alumnoId);
END //

-- procedimiento crear pagos
CREATE OR REPLACE PROCEDURE insertarPago(
    IN p_cantidad DECIMAL(5,2),
    IN p_fecha DATE,
    IN p_metodo VARCHAR(20),
    IN p_financiamiento VARCHAR(30),
    in p_alumnoId INT
)
BEGIN
    -- insertar nuevo pago
    INSERT INTO Pagos(cantidad, fecha, metodo, financiamiento, alumnoId)
    VALUES (p_cantidad, p_fecha, p_metodo, p_financiamiento, p_alumnoId);
END //