DROP DATABASE IF EXISTS Proyecto;
CREATE DATABASE Proyecto;
USE Proyecto;
 
 -- eliminación tablas

DROP TABLE IF EXISTS Pagos;
DROP TABLE IF EXISTS InfosSanitarias;
DROP TABLE IF EXISTS Anuncios;
DROP TABLE IF EXISTS Observaciones;
DROP TABLE IF EXISTS Senseis;
DROP TABLE IF EXISTS Grupos;
DROP TABLE IF EXISTS Asistencias;
DROP TABLE IF EXISTS Sesiones;
DROP TABLE IF EXISTS Grados;
DROP TABLE IF EXISTS TutoresLegales;
DROP TABLE IF EXISTS Alumnos;
DROP TABLE IF EXISTS Domicilios;
DROP TABLE IF EXISTS Personas;
 
-- entidades

CREATE TABLE Personas (
    personaId INT PRIMARY KEY AUTO_INCREMENT,
    telefono INT,
    correo VARCHAR(255),
    nombre VARCHAR(100) NOT NULL,
    apellidos VARCHAR(100) NOT NULL
);

CREATE TABLE Domicilios (
    domicilioId INT PRIMARY KEY AUTO_INCREMENT,
    direccion VARCHAR(255) NOT NULL,
    municipio VARCHAR(100) NOT NULL,
    cp INT NOT NULL
);

CREATE TABLE TutoresLegales (
    tutorId INT PRIMARY KEY AUTO_INCREMENT,
    correoAlternativo VARCHAR(255),
    parentesco VARCHAR(50) NOT NULL,
    personaId INT NOT NULL,
    -- Foreign keys
    FOREIGN KEY (personaId) REFERENCES Personas(personaId) ON DELETE CASCADE
);

CREATE TABLE Grupos (
    grupoId INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    limiteAlumnos INT NOT NULL,
    categoria VARCHAR(100) NOT NULL,
    ubicacion VARCHAR(100) NOT NULL,
    precioMes INT NOT NULL,
    -- Checks/Constraints
    CONSTRAINT c_limite_AlumnosGrupos CHECK (limiteAlumnos >= 0),
    CONSTRAINT c_categoria_Grupos CHECK (categoria IN ("Alevín-Infantil", "Juvenil-Adulto")),
    CONSTRAINT grupos_repetidos UNIQUE (nombre,ubicacion)
);

CREATE TABLE Alumnos (
    alumnoId INT PRIMARY KEY AUTO_INCREMENT,
    razonInscripcion TEXT,
    fechaNacimiento DATE NOT NULL,
    codigoFederativo INT UNIQUE,
    dni VARCHAR(15) UNIQUE,
    clausulaPDD BOOLEAN NOT NULL,
    domicilioId INT NOT NULL,
    personaId INT NOT NULL,
    tutorId INT,
    grupoIdEntreno INT,
    grupoIdEspera INT,
    -- Foreign keys
    FOREIGN KEY (personaId) REFERENCES Personas(personaId) ON DELETE CASCADE,
    FOREIGN KEY (domicilioId) REFERENCES Domicilios(domicilioId),
    FOREIGN KEY (tutorId) REFERENCES TutoresLegales(tutorId),
    FOREIGN KEY (grupoIdEntreno) REFERENCES Grupos(grupoId),
    FOREIGN KEY (grupoIdEspera) REFERENCES Grupos(grupoId)
);

CREATE TABLE Grados (
    gradoId INT PRIMARY KEY AUTO_INCREMENT,
    gradoCinturon VARCHAR(50) NOT NULL,
    fechaInicio DATE NOT NULL DEFAULT CURDATE(),
    fechaFin DATE DEFAULT NULL,
    fechaLicencia DATE DEFAULT NULL,
    alumnoId INT NOT NULL,
    -- Foreign keys
    FOREIGN KEY (alumnoId) REFERENCES Alumnos(alumnoId) ON DELETE CASCADE,
    -- Checks/Constraints
    CONSTRAINT c_gradoCinturon_Grados CHECK (gradoCinturon IN (
        "Blanco",
        "Blanco-Amarillo",
        "Amarillo",
        "Amarillo-Naranja",
        "Naranja",
        "Naranja-Verde",
        "Verde",
        "Verde-Azul",
        "Azul",
        "Marrón",
        "Negro",
        "Negro 1ºDan",
        "Negro 2ºDan",
        "Negro 3ºDan",
        "Negro 4ºDan",
        "Negro 5ºDan",
        "Negro 6ºDan",
        "Negro 7ºDan",
        "Negro 8ºDan",
        "Negro 9ºDan",
        "Negro 10ºDan"
    ))
);

CREATE TABLE Senseis (
    senseiId INT PRIMARY KEY AUTO_INCREMENT,
    personaId INT NOT NULL,
    -- Foreign keys
    FOREIGN KEY (personaId) REFERENCES Personas(personaId) ON DELETE CASCADE
);

CREATE TABLE Sesiones (
    sesionId INT PRIMARY KEY AUTO_INCREMENT,
    fechaHora DATETIME NOT NULL,
    temporada VARCHAR(50),
    grupoId INT NOT NULL,
    -- Foreign keys
    FOREIGN KEY (grupoId) REFERENCES Grupos(grupoId) ON DELETE CASCADE
);

CREATE TABLE Asistencias (
    asistenciaId INT PRIMARY KEY AUTO_INCREMENT,
    alumnoPresente BOOLEAN NOT NULL,
    alumnoId INT NOT NULL,
    sesionId INT NOT NULL,
    -- Foreign keys
    FOREIGN KEY (alumnoId) REFERENCES Alumnos(alumnoId) ON DELETE CASCADE,
    FOREIGN KEY (sesionId) REFERENCES Sesiones(sesionId) ON DELETE CASCADE
);

CREATE TABLE Observaciones (
    observacionId INT PRIMARY KEY AUTO_INCREMENT,
    fecha DATE NOT NULL,
    argumento VARCHAR(100),
    alumnoId INT NOT NULL,
    senseiId INT NOT NULL,
    -- Foreign keys
    FOREIGN KEY (alumnoId) REFERENCES Alumnos(alumnoId) ON DELETE CASCADE,
    FOREIGN KEY (senseiId) REFERENCES Senseis(senseiId) ON DELETE CASCADE
);

CREATE TABLE Anuncios (
    anuncioId INT PRIMARY KEY AUTO_INCREMENT,
    asunto VARCHAR(255) NOT NULL,
    fechaHora DATE NOT NULL DEFAULT CURDATE(),
    descripcion TEXT NOT NULL,
    senseiId INT NOT NULL,
    -- Foreign keys
    FOREIGN KEY (senseiId) REFERENCES Senseis(senseiId) ON DELETE CASCADE
);

CREATE TABLE InfosSanitarias (
    infoSanitariaId INT PRIMARY KEY AUTO_INCREMENT,
    argumento TEXT NOT NULL,
    alumnoId INT NOT NULL,
    -- Foreign keys
    FOREIGN KEY (alumnoId) REFERENCES Alumnos(alumnoId) ON DELETE CASCADE
);

CREATE TABLE Pagos (
    pagoId INT PRIMARY KEY AUTO_INCREMENT,
    cantidad DECIMAL(5,2) NOT NULL,
    fecha DATE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    metodo VARCHAR(20) NOT NULL,
    financiamiento VARCHAR(30) NOT NULL,
    alumnoId INT NOT NULL,
    -- Foreign keys
    FOREIGN KEY (alumnoId) REFERENCES Alumnos(alumnoId) ON DELETE CASCADE,
    -- Checks/Constraints
    CONSTRAINT c_metodoPago_Pagos CHECK (metodo IN (
        "Efectivo",
        "Transferencia bancaria",
        "PayPal",
        "Bizum"
    )),
    CONSTRAINT c_financiamiento_Pagos CHECK (financiamiento IN (
        "Inicial",
        "Mensual",
        "Bimensual"
    ))
);
