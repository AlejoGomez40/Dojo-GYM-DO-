-- vista grados con duracion y cumpleTMin
CREATE OR REPLACE VIEW VistaGrados AS
SELECT 
    gradoId, 
    gradoCinturon,
    fechaInicio,
    fechaLicencia,
    alumnoId,
    getDuracion(fechaInicio, fechaFin) AS duracion,
    getTiempoMin(gradoCinturon, fechaInicio, fechaFin) AS cumpleTMin
FROM Grados;

-- vista anuncios con estado
CREATE OR REPLACE VIEW VistaAnuncios AS
SELECT
    anuncioId,
    senseiId,
    asunto,
    descripcion,
    fechaHora,
    getEstadoAnuncio(fechaHora) AS estadoAnuncio
FROM Anuncios;

-- vista alumnos con estado
CREATE OR REPLACE VIEW VistaAlumnos AS
SELECT
    alumnoId,
    codigoFederativo,
    getEstadoAlumno(grupoIdEntreno, grupoIdEspera) AS estadoAlumno,
    personaId,
    tutorId,
    fechaNacimiento,
    dni,
    domicilioId,
    grupoIdEntreno,
    grupoIdEspera,
    razonInscripcion,
    clausulaPDD
FROM Alumnos;

-- historial ascensos
-- de cada alumno, los grados que ha tenido
CREATE OR REPLACE VIEW historialAscensos AS
SELECT Personas.personaId, Personas.nombre, Personas.apellidos, VistaGrados.gradoCinturon, VistaGrados.fechaInicio, VistaGrados.duracion
FROM VistaGrados
    JOIN Alumnos ON VistaGrados.alumnoId = Alumnos.alumnoId
    JOIN Personas ON Alumnos.personaId = Personas.personaId
ORDER BY Personas.personaId, VistaGrados.fechaInicio ASC;

-- informe grupo
-- asistencia media de la última temporada
-- alumnos con valor de asistencia mayor
CREATE OR REPLACE VIEW asistenciasAlumnos AS
SELECT Grupos.grupoId, Sesiones.temporada, Alumnos.alumnoId, COUNT(Asistencias.alumnoPresente) as totalAsistencias
FROM Asistencias
    JOIN Alumnos ON Asistencias.alumnoId = Alumnos.alumnoId
    JOIN Sesiones ON Asistencias.sesionId = Sesiones.sesionId
    JOIN Grupos ON Grupos.grupoId = Sesiones.grupoId
WHERE Asistencias.alumnoPresente = TRUE 
GROUP BY Sesiones.temporada, Grupos.grupoId, Alumnos.alumnoId;

CREATE OR REPLACE VIEW informeGrupo AS
SELECT 
    asistenciasAlumnos.grupoId,
    asistenciasAlumnos.temporada,
    asistenciaMediaPorGrupo.asistenciaMedia AS asistenciaMedia, 
    asistenciasMaximaGrupo.mayorAsistencia AS asistenciaMaxima,
    asistenciasAlumnos.alumnoId AS alumnoMayorAsistencia
FROM asistenciasAlumnos
    JOIN (
        SELECT grupoId, temporada, MAX(totalAsistencias) AS mayorAsistencia
        FROM asistenciasAlumnos
        GROUP BY grupoId, temporada
    ) AS asistenciasMaximaGrupo
        ON asistenciasAlumnos.grupoId = asistenciasMaximaGrupo.grupoId
            AND asistenciasAlumnos.temporada = asistenciasMaximaGrupo.temporada
            AND asistenciasAlumnos.totalAsistencias = asistenciasMaximaGrupo.mayorAsistencia
    JOIN (
        SELECT grupoId, temporada, AVG(totalAsistencias) AS asistenciaMedia
        FROM asistenciasAlumnos
        GROUP BY grupoId, temporada
    ) AS asistenciaMediaPorGrupo
        ON asistenciasAlumnos.grupoId = asistenciaMediaPorGrupo.grupoId
            AND asistenciasAlumnos.temporada = asistenciaMediaPorGrupo.temporada
WHERE asistenciasAlumnos.temporada = ( 
    SELECT MAX(Sesiones.temporada) 
    FROM Sesiones
)
GROUP BY asistenciasAlumnos.grupoId, asistenciasAlumnos.temporada, asistenciasAlumnos.alumnoId;

-- informe individual de alumno
-- de todas las temporadas en las que estaba activo
-- porcentaje asistencia por temporada: sesiones asistidas / sesiones totales
-- grados que ha tenido
-- observaciones
CREATE OR REPLACE VIEW informes AS
SELECT 
    Alumnos.alumnoId,
    sesionesTotales.temporada,
    (sesionesAsistidas.totalAsistido * 100 / sesionesTotales.total) AS porcentajeAsistencia, 
    historialAscensos.gradoCinturon, 
    historialAscensos.fechaInicio, 
    historialAscensos.duracion, 
    Observaciones.fecha,
    Observaciones.argumento
FROM Alumnos
    JOIN historialAscensos ON historialAscensos.personaId = Alumnos.personaId
    JOIN Observaciones ON Observaciones.alumnoId = Alumnos.alumnoId
    JOIN ( -- sesiones asistidas
        SELECT Asistencias.alumnoId, COUNT(Asistencias.alumnoId) as totalAsistido, Sesiones.temporada
        FROM Asistencias
            JOIN Sesiones ON Sesiones.sesionId = Asistencias.sesionId
        WHERE Asistencias.alumnoPresente = TRUE
        GROUP BY Asistencias.alumnoId, Sesiones.temporada
    ) AS sesionesAsistidas 
        ON Alumnos.alumnoId = sesionesAsistidas.alumnoId
    JOIN ( -- sesiones totales
        SELECT Asistencias.alumnoId, COUNT(Asistencias.alumnoId) as total, Sesiones.temporada
        FROM Asistencias
            JOIN Sesiones ON Sesiones.sesionId = Asistencias.sesionId
        GROUP BY Asistencias.alumnoId, Sesiones.temporada
    ) AS sesionesTotales 
        ON Alumnos.alumnoId = sesionesTotales.alumnoId 
            AND sesionesAsistidas.temporada = sesionesTotales.temporada;