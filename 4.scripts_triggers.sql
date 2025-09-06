DELIMITER //
-- telefono y correo obligatorio según edad
-- si alumno menor edad, debe tener tutor
-- si alumno menor edad, tutor debe tener telefono y correo
-- si alumno mayor edad, tutorId a null
-- si alumno mayor edad, alumno debe tener telefono y correo
CREATE OR REPLACE TRIGGER contactoCrearAlumnos
BEFORE INSERT ON Alumnos
FOR EACH ROW
BEGIN
    CALL informacionContacto(
        NEW.fechaNacimiento,
        NEW.personaId,
        NEW.tutorId
    );
END //

CREATE OR REPLACE TRIGGER contactoActualizarAlumnos
BEFORE UPDATE ON Alumnos
FOR EACH ROW
BEGIN
    CALL informacionContacto(
        NEW.fechaNacimiento,
        NEW.personaId,
        NEW.tutorId
    );
END //

-- solape sesiones: fechaHora y ubicacion
CREATE OR REPLACE TRIGGER solapeCreacionSesiones
BEFORE INSERT ON Sesiones
FOR EACH ROW
BEGIN
    CALL sesionesSolapadas(
        NEW.fechaHora,
        NEW.grupoId
    );
END //

CREATE OR REPLACE TRIGGER solapeActualizacionSesiones
BEFORE UPDATE ON Sesiones
FOR EACH ROW
BEGIN
    CALL sesionesSolapadas(
        NEW.fechaHora,
        NEW.grupoId
    );
END //

-- dni a null si alumno <14
CREATE OR REPLACE TRIGGER dniCrearAlumno
BEFORE INSERT ON Alumnos
FOR EACH ROW
BEGIN
    CALL dniObligatorio(
        NEW.fechaNacimiento,
        NEW.dni
    );
END //

CREATE OR REPLACE TRIGGER dniActualizarAlumno
BEFORE UPDATE ON Alumnos
FOR EACH ROW
BEGIN
    CALL dniObligatorio(
        NEW.fechaNacimiento,
        NEW.dni
    );
END //

-- alumno con cpd true
CREATE OR REPLACE TRIGGER proteccionDatos
BEFORE INSERT ON Alumnos
FOR EACH ROW
BEGIN
    IF(NEW.clausulaPDD=FALSE) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'un alumno debe aceptar la cláusula de proteccion de datos';
    END IF;
END //

-- alumnos. grupo id. no se pueden los dos a la vez
CREATE OR REPLACE TRIGGER creacionAlumnoDosGrupos
BEFORE INSERT ON Alumnos
FOR EACH ROW
BEGIN
    CALL alumnoDosGrupos(
        NEW.grupoIdEntreno,
        NEW.grupoIdEspera
    );
END //

CREATE OR REPLACE TRIGGER actualizacionAlumnoDosGrupos
BEFORE UPDATE ON Alumnos
FOR EACH ROW
BEGIN
    CALL alumnoDosGrupos(
        NEW.grupoIdEntreno,
        NEW.grupoIdEspera
    );
END //

-- añadir alumno a grupo completo
CREATE OR REPLACE TRIGGER validarCapacidadGrupoCreacion
BEFORE INSERT ON Alumnos
FOR EACH ROW
BEGIN
    CALL grupoCompleto(NEW.grupoIdEntreno);
END //

CREATE OR REPLACE TRIGGER validarCapacidadGrupoActualizacion
BEFORE UPDATE ON Alumnos
FOR EACH ROW
BEGIN
    CALL grupoCompleto(NEW.grupoIdEntreno);
END //

-- alumno en grupo adecuado
CREATE OR REPLACE TRIGGER grupoAdecuadoCreacion
BEFORE INSERT ON Alumnos
FOR EACH ROW
BEGIN
    CALL grupoAdecuado(NEW.alumnoId,NEW.grupoIdEntreno,NEW.grupoIdEspera);
END //

CREATE OR REPLACE TRIGGER grupoAdecuadoActualizacion
BEFORE UPDATE ON Alumnos
FOR EACH ROW
BEGIN
    CALL grupoAdecuado(NEW.alumnoId,NEW.grupoIdEntreno,NEW.grupoIdEspera);
END //

-- grados fecha
CREATE OR REPLACE TRIGGER fechaCreacionGrados
BEFORE INSERT ON Grados
FOR EACH ROW
BEGIN
    CALL fechaGrados(
        NEW.fechaInicio,
        NEW.fechaLicencia,
        NEW.fechaFin
    );
END //

CREATE OR REPLACE TRIGGER fechaActualizacionGrados
BEFORE UPDATE ON Grados
FOR EACH ROW
BEGIN
    CALL fechaGrados(
        NEW.fechaInicio,
        NEW.fechaLicencia,
        NEW.fechaFin
    );
END //

DELIMITER ;