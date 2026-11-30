PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS cliente (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    codigo VARCHAR(30) NOT NULL UNIQUE CHECK (length(trim(codigo)) > 0),
    nombre VARCHAR(100) NOT NULL CHECK (length(trim(nombre)) > 0),
    telefono VARCHAR(20),
    correo_electronico VARCHAR(120),
    matricula VARCHAR(15) UNIQUE
);

CREATE TABLE IF NOT EXISTS estacion (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    direccion VARCHAR(200) NOT NULL,
    telefono VARCHAR(20) NOT NULL,
    fecha_apertura DATE NOT NULL
);

CREATE TABLE IF NOT EXISTS empleado (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    numero_interno INTEGER NOT NULL UNIQUE CHECK (numero_interno > 0),
    documento_identidad VARCHAR(20) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    telefono VARCHAR(20) NOT NULL,
    correo_electronico VARCHAR(120) NOT NULL,
    fecha_incorporacion DATE NOT NULL,
    id_estacion INTEGER NOT NULL,
    id_supervisor INTEGER,
    CHECK (id_supervisor IS NULL OR id_supervisor <> id),
    FOREIGN KEY (id_estacion) REFERENCES estacion(id),
    FOREIGN KEY (id_supervisor) REFERENCES empleado(id)
);

CREATE TABLE IF NOT EXISTS empleado_funcion (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    id_empleado INTEGER NOT NULL,
    tipo_funcion VARCHAR(30) NOT NULL CHECK (
        tipo_funcion IN ('CAJERO', 'EXPENDEDOR', 'RESPONSABLE_TIENDA', 'JEFE_ESTACION')
    ),
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE,
    limite_devoluciones REAL,
    numero_acreditacion VARCHAR(50),
    fecha_caducidad DATE,
    presupuesto_compras REAL,
    nivel_autorizacion VARCHAR(50),
    CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio),
    CHECK (
        (tipo_funcion = 'CAJERO'
            AND limite_devoluciones IS NOT NULL AND limite_devoluciones >= 0
            AND numero_acreditacion IS NULL AND fecha_caducidad IS NULL
            AND presupuesto_compras IS NULL AND nivel_autorizacion IS NULL)
        OR
        (tipo_funcion = 'EXPENDEDOR'
            AND limite_devoluciones IS NULL
            AND numero_acreditacion IS NOT NULL AND length(trim(numero_acreditacion)) > 0
            AND fecha_caducidad IS NOT NULL
            AND presupuesto_compras IS NULL AND nivel_autorizacion IS NULL)
        OR
        (tipo_funcion = 'RESPONSABLE_TIENDA'
            AND limite_devoluciones IS NULL
            AND numero_acreditacion IS NULL AND fecha_caducidad IS NULL
            AND presupuesto_compras IS NOT NULL AND presupuesto_compras >= 0
            AND nivel_autorizacion IS NULL)
        OR
        (tipo_funcion = 'JEFE_ESTACION'
            AND limite_devoluciones IS NULL
            AND numero_acreditacion IS NULL AND fecha_caducidad IS NULL
            AND presupuesto_compras IS NULL
            AND nivel_autorizacion IS NOT NULL AND length(trim(nivel_autorizacion)) > 0)
    ),
    FOREIGN KEY (id_empleado) REFERENCES empleado(id)
);

CREATE TABLE IF NOT EXISTS tarjeta_fidelizacion (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    numero VARCHAR(30) NOT NULL UNIQUE CHECK (length(trim(numero)) > 0),
    fecha_emision DATE NOT NULL,
    id_cliente INTEGER UNIQUE CHECK (id_cliente IS NULL OR id_cliente > 0),
    fecha_asignacion DATE,
    CHECK (
        (id_cliente IS NULL AND fecha_asignacion IS NULL)
        OR (id_cliente IS NOT NULL AND fecha_asignacion IS NOT NULL)
    ),
    CHECK (fecha_asignacion IS NULL OR fecha_asignacion >= fecha_emision),
    FOREIGN KEY (id_cliente) REFERENCES cliente(id)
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

CREATE TABLE IF NOT EXISTS producto (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    referencia VARCHAR(30) NOT NULL UNIQUE
        CHECK (length(trim(referencia)) > 0),
    descripcion VARCHAR(200) NOT NULL
        CHECK (length(trim(descripcion)) > 0),
    precio_venta REAL NOT NULL
        CHECK (precio_venta > 0 AND round(precio_venta, 2) = precio_venta),
    estado_comercializacion VARCHAR(20) NOT NULL
        CHECK (estado_comercializacion IN ('ACTIVO', 'RETIRADO')),
    modalidad VARCHAR(10) NOT NULL
        CHECK (modalidad IN ('ENVASADO', 'GRANEL'))
);

CREATE TABLE IF NOT EXISTS producto_envasado (
    id_producto INTEGER PRIMARY KEY,
    formato_envase VARCHAR(100) NOT NULL
        CHECK (length(trim(formato_envase)) > 0),
    FOREIGN KEY (id_producto) REFERENCES producto(id)
);

CREATE TABLE IF NOT EXISTS producto_granel (
    id_producto INTEGER PRIMARY KEY,
    decimales_pesada INTEGER NOT NULL
        CHECK (decimales_pesada >= 0 AND decimales_pesada <= 6),
    FOREIGN KEY (id_producto) REFERENCES producto(id)
);

CREATE TRIGGER IF NOT EXISTS impedir_cambio_modalidad_producto
BEFORE UPDATE OF modalidad ON producto
FOR EACH ROW
WHEN NEW.modalidad <> OLD.modalidad
BEGIN
    SELECT RAISE(ABORT, 'La modalidad del producto no se puede cambiar');
END;

CREATE TRIGGER IF NOT EXISTS validar_producto_envasado
BEFORE INSERT ON producto_envasado
FOR EACH ROW
WHEN (
    SELECT modalidad
    FROM producto
    WHERE id = NEW.id_producto
) <> 'ENVASADO'
BEGIN
    SELECT RAISE(ABORT, 'La modalidad del producto debe ser ENVASADO');
END;

CREATE TRIGGER IF NOT EXISTS validar_producto_granel
BEFORE INSERT ON producto_granel
FOR EACH ROW
WHEN (
    SELECT modalidad
    FROM producto
    WHERE id = NEW.id_producto
) <> 'GRANEL'
BEGIN
    SELECT RAISE(ABORT, 'La modalidad del producto debe ser GRANEL');
END;

CREATE TRIGGER IF NOT EXISTS validar_actualizacion_producto_envasado
BEFORE UPDATE OF id_producto ON producto_envasado
FOR EACH ROW
WHEN (
    SELECT modalidad
    FROM producto
    WHERE id = NEW.id_producto
) <> 'ENVASADO'
BEGIN
    SELECT RAISE(ABORT, 'La modalidad del producto debe ser ENVASADO');
END;

CREATE TRIGGER IF NOT EXISTS validar_actualizacion_producto_granel
BEFORE UPDATE OF id_producto ON producto_granel
FOR EACH ROW
WHEN (
    SELECT modalidad
    FROM producto
    WHERE id = NEW.id_producto
) <> 'GRANEL'
BEGIN
    SELECT RAISE(ABORT, 'La modalidad del producto debe ser GRANEL');
END;
