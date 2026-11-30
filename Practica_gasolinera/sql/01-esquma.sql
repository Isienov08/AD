PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS estacion (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    direccion VARCHAR(200) NOT NULL,
    telefono VARCHAR(20) NOT NULL,
    fecha_apertura DATE NOT NULL
);

CREATE TABLE IF NOT EXISTS configuracion_facturacion (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    id_estacion INTEGER NOT NULL UNIQUE,
    codigo_configuracion VARCHAR(20) NOT NULL UNIQUE,
    serie VARCHAR(20) NOT NULL,
    siguiente_numero INTEGER NOT NULL CHECK (siguiente_numero > 0),
    texto_pie VARCHAR(255) NOT NULL,
    FOREIGN KEY (id_estacion) REFERENCES estacion(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS surtidor (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    id_estacion INTEGER NOT NULL,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    numero_visible INTEGER NOT NULL CHECK (numero_visible > 0),
    combustible VARCHAR(50) NOT NULL,
    estado VARCHAR(30) NOT NULL,
    FOREIGN KEY (id_estacion) REFERENCES estacion(id) ON DELETE CASCADE,
    UNIQUE (id_estacion, numero_visible)
);

CREATE TRIGGER IF NOT EXISTS impedir_eliminar_ultimo_surtidor
BEFORE DELETE ON surtidor
FOR EACH ROW
WHEN (
    SELECT COUNT(*)
    FROM surtidor
    WHERE id_estacion = OLD.id_estacion
) = 1
BEGIN
    SELECT RAISE(ABORT, 'No se puede eliminar el ultimo surtidor de una estacion');
END;
