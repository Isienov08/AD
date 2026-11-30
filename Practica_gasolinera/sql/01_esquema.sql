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

CREATE TABLE IF NOT EXISTS historial_precio_producto (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    id_producto INTEGER,
    referencia_producto VARCHAR(30) NOT NULL,
    precio_anterior REAL NOT NULL
        CHECK (precio_anterior > 0 AND round(precio_anterior, 2) = precio_anterior),
    precio_nuevo REAL NOT NULL
        CHECK (precio_nuevo > 0 AND round(precio_nuevo, 2) = precio_nuevo),
    fecha_hora TEXT NOT NULL,
    FOREIGN KEY (id_producto) REFERENCES producto(id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS producto_envasado (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    id_producto INTEGER NOT NULL UNIQUE,
    formato_envase VARCHAR(100) NOT NULL
        CHECK (length(trim(formato_envase)) > 0),
    FOREIGN KEY (id_producto) REFERENCES producto(id)
);

CREATE TABLE IF NOT EXISTS producto_granel (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    id_producto INTEGER NOT NULL UNIQUE,
    decimales_pesada INTEGER NOT NULL
        CHECK (decimales_pesada >= 0 AND decimales_pesada <= 6),
    FOREIGN KEY (id_producto) REFERENCES producto(id)
);

CREATE TABLE IF NOT EXISTS proveedor (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    codigo VARCHAR(30) NOT NULL UNIQUE
        CHECK (length(trim(codigo)) > 0),
    identificacion_fiscal VARCHAR(30) NOT NULL UNIQUE
        CHECK (length(trim(identificacion_fiscal)) > 0),
    razon_social VARCHAR(150) NOT NULL
        CHECK (length(trim(razon_social)) > 0),
    telefono VARCHAR(20),
    correo_electronico VARCHAR(120)
);

CREATE TABLE IF NOT EXISTS suministro (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    id_producto INTEGER NOT NULL,
    id_proveedor INTEGER NOT NULL,
    referencia_proveedor VARCHAR(50) NOT NULL
        CHECK (length(trim(referencia_proveedor)) > 0),
    precio_compra REAL NOT NULL
        CHECK (precio_compra > 0 AND round(precio_compra, 2) = precio_compra),
    plazo_entrega_dias INTEGER NOT NULL
        CHECK (plazo_entrega_dias > 0),
    UNIQUE (id_producto, id_proveedor),
    UNIQUE (id_proveedor, referencia_proveedor),
    FOREIGN KEY (id_producto) REFERENCES producto(id),
    FOREIGN KEY (id_proveedor) REFERENCES proveedor(id)
);

CREATE TABLE IF NOT EXISTS campana (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    codigo VARCHAR(30) NOT NULL UNIQUE
        CHECK (length(trim(codigo)) > 0),
    nombre VARCHAR(150) NOT NULL
        CHECK (length(trim(nombre)) > 0),
    descripcion TEXT NOT NULL
        CHECK (length(trim(descripcion)) > 0),
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    CHECK (
        date(fecha_inicio) IS NOT NULL
        AND date(fecha_fin) IS NOT NULL
        AND fecha_fin >= fecha_inicio
    )
);

CREATE TABLE IF NOT EXISTS participacion_campana (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    id_campana INTEGER NOT NULL,
    id_cliente INTEGER NOT NULL,
    fecha_inscripcion DATE NOT NULL
        CHECK (date(fecha_inscripcion) IS NOT NULL),
    UNIQUE (id_campana, id_cliente),
    FOREIGN KEY (id_campana) REFERENCES campana(id) ON DELETE CASCADE,
    FOREIGN KEY (id_cliente) REFERENCES cliente(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS venta (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    referencia_ticket VARCHAR(30) NOT NULL UNIQUE
        CHECK (length(trim(referencia_ticket)) > 0),
    fecha_hora TEXT NOT NULL,
    id_estacion INTEGER NOT NULL,
    id_empleado INTEGER NOT NULL,
    id_cliente INTEGER,
    estado_pago VARCHAR(20) NOT NULL DEFAULT 'PENDIENTE_COBRO'
        CHECK (estado_pago IN ('PENDIENTE_COBRO', 'PAGADA')),
    FOREIGN KEY (id_estacion) REFERENCES estacion(id) ON DELETE RESTRICT,
    FOREIGN KEY (id_empleado) REFERENCES empleado(id) ON DELETE RESTRICT,
    FOREIGN KEY (id_cliente) REFERENCES cliente(id) ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS linea_venta (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    id_venta INTEGER NOT NULL,
    numero_orden INTEGER NOT NULL CHECK (numero_orden > 0),
    id_producto INTEGER NOT NULL,
    cantidad REAL NOT NULL CHECK (cantidad > 0),
    precio_aplicado REAL NOT NULL
        CHECK (precio_aplicado > 0
            AND round(precio_aplicado, 2) = precio_aplicado),
    importe REAL NOT NULL
        CHECK (importe > 0
            AND round(importe, 2) = importe),
    UNIQUE (id_venta, numero_orden),
    FOREIGN KEY (id_venta) REFERENCES venta(id) ON DELETE RESTRICT,
    FOREIGN KEY (id_producto) REFERENCES producto(id) ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS pagos (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    id_cliente INTEGER,
    fecha DATE NOT NULL,
    importe REAL NOT NULL CHECK (importe > 0),
    litros REAL,
    combustible VARCHAR(50),
    id_venta INTEGER,
    hora TEXT,
    medio_pago VARCHAR(30),
    CHECK (
        (id_venta IS NULL
            AND id_cliente IS NOT NULL
            AND litros IS NOT NULL AND litros > 0
            AND combustible IS NOT NULL
            AND hora IS NULL AND medio_pago IS NULL)
        OR
        (id_venta IS NOT NULL
            AND litros IS NULL AND combustible IS NULL
            AND hora IS NOT NULL
            AND medio_pago IS NOT NULL
            AND length(trim(medio_pago)) > 0)
    ),
    FOREIGN KEY (id_cliente) REFERENCES cliente(id) ON DELETE RESTRICT,
    FOREIGN KEY (id_venta) REFERENCES venta(id) ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS devolucion (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    id_linea_venta INTEGER NOT NULL,
    cantidad REAL NOT NULL CHECK (cantidad > 0),
    motivo TEXT NOT NULL
        CHECK (length(trim(motivo)) > 0),
    fecha_hora TEXT NOT NULL
        CHECK (datetime(fecha_hora) IS NOT NULL),
    id_empleado INTEGER NOT NULL,
    importe_reintegrado REAL NOT NULL
        CHECK (importe_reintegrado > 0
            AND round(importe_reintegrado, 2) = importe_reintegrado),
    apta_reventa INTEGER NOT NULL DEFAULT 0
        CHECK (apta_reventa IN (0, 1)),
    FOREIGN KEY (id_linea_venta) REFERENCES linea_venta(id) ON DELETE RESTRICT,
    FOREIGN KEY (id_empleado) REFERENCES empleado(id) ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS incidencia (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    referencia VARCHAR(30) NOT NULL UNIQUE
        CHECK (length(trim(referencia)) > 0),
    descripcion TEXT NOT NULL
        CHECK (length(trim(descripcion)) > 0),
    fecha_apertura DATE NOT NULL
        CHECK (date(fecha_apertura) IS NOT NULL),
    hora_apertura TEXT NOT NULL
        CHECK (time(hora_apertura) IS NOT NULL),
    estado VARCHAR(20) NOT NULL DEFAULT 'ABIERTA'
        CHECK (estado IN ('ABIERTA', 'EN_PROCESO', 'RESUELTA', 'CERRADA')),
    id_estacion INTEGER NOT NULL,
    id_empleado_responsable INTEGER,
    FOREIGN KEY (id_estacion) REFERENCES estacion(id) ON DELETE RESTRICT,
    FOREIGN KEY (id_empleado_responsable) REFERENCES empleado(id) ON DELETE RESTRICT
);
