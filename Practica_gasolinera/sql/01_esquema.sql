/*
 ****************************************************************************
 DECISIONES GENERALES DEL MODELO
 ****************************************************************************

 1. Base de datos: se usa MySQL/InnoDB. Todas las tablas usan un identificador
    técnico único llamado "id", entero, UNSIGNED y AUTO_INCREMENT.

 2. Los códigos, referencias, matrículas, documentos y números de negocio NO
    sustituyen al campo "id". Se declaran como UNIQUE y, cuando procede, se
    acompañan de reglas adicionales en una combinación única.

 3. Valores monetarios y cantidades: DECIMAL. Precios e importes se almacenan
    con 2 decimales. Las cantidades a granel se almacenan con 3 decimales.
    Criterio común de redondeo monetario: ROUND(..., 2) en MySQL.

 4. Fechas y horas de operaciones se mantienen separadas en columnas DATE y
    TIME. Las modificaciones de una entidad que necesiten saber el instante
    completo pueden usar TIMESTAMP/DATETIME.

 5. Convención de borrado: la aplicación debe borrar primero dependientes.
    En las relaciones críticas se usa RESTRICT para no dejar proveedores,
    productos, estaciones o surtidores aislados. ON DELETE CASCADE se limita
    a asociaciones que no tienen sentido sin su registro principal.

 6. Estación/configuración: la configuración tiene una clave ajena única hacia
    estación. Así hay máximo uno por estación y una configuración no puede
    pertenecer a varias. La estación sin configuración o el alta conjunta deben
    protegerse mediante transacción y validación en aplicación; MySQL no puede
    exigirlo de forma simple con dos tablas nuevas.

 7. Surtidor: estación_id es obligatoria y el par (estacion_id, numero_visible)
    es único. El código de equipo es único en toda la empresa. El último
    surtidor de una estación no debe eliminarse; esta regla cruzada se controla
    desde una operación transaccional futura, no por datos de ejemplo.

 8. Personal: empleado tiene una estación actual obligatoria y un supervisor
    opcional. El supervisor cambia sin modificar ventas anteriores. Los ciclos
    de supervisión no se resuelven por claves foráneas; se validarían antes de
    confirmar el cambio. Las funciones son asignaciones históricas independientes
    mediante asignaciones_funciones y tablas específicas por función.

 9. Periodos de función: se permite recuperar una función anterior siempre que
    no haya dos periodos solapados de la misma función para una persona.
    Una restricción UNIQUE impide la combinación persona-función-fecha_inicio,
    pero el solapamiento entre intervalos exige control de aplicación o trigger
    en fase posterior.

 10. Clientes/tarjetas: nombre y datos de contacto obligatorios mínimos; teléfono
     y email son opcionales. Esta decisión evita obligar a facilitar ambos medios.
     La tarjeta puede existir sin titular; el par se representa con una clave
     ajena cliente_id única y tarjeta_id única.

 11. Productos/modalidades: cada producto tiene modalidad obligatoria. Los datos
     concretos están separados en productos_envasados y productos_a_granel.
     Ambas tablas tienen id_producto UNIQUE. La modalidad estable y la exclusividad
     entre subtipos se comprobarán al crear/editar el producto.

 12. Proveedores/acuerdos: acuerdo_id es el registro técnico; la referencia del
     proveedor es única dentro de ese acuerdo. La combinación vigente
     proveedor-producto es única mediante UNIQUE(proveedor_id, producto_id).
     Si el acuerdo deja aislado al proveedor o producto, se controla en operación.

 13. Campañas: las inscripciones son filas independientes. UNIQUE(campana_id,
     cliente_id) impide inscribirse dos veces.

 14. Ventas: una venta debe pertenecer a una estación y tener un empleado. El
     cliente es opcional para ventas anónimas. El estado de cobro se conserva
     mediante estado_pago. Cada línea guarda el precio unitario aplicado y el
     importe real, de modo que cambios posteriores del catálogo no alteren ventas.

 15. Pagos/Pagos.java: se conserva la tabla "pagos" heredada y sus campos
     id_cliente, fecha, importe, litros y combustible. id_cliente pasa a ser
     opcional para que puedan convivir pagos de tienda sin interpretación. Se
     añaden venta_id, hora, medio_pago y, si hace falta, pagado_por_tercero.
     Los registros antiguos no se reinterpretan: litros y combustible conservan
     sus valores cuando procedan y las nuevas ventas usan medio_pago.

 16. Devoluciones: siempre referencian una línea ya creada y tienen empleado,
     fecha/hora, cantidad, motivo e importe reintegrado. La devolución no modifica
     la línea original. Cantidad e importe acumulados requieren validación
     transaccional futura; el diseño no permite que esta columna acumule sin control.

 17. Incidencias: empleado_responsable es opcional y puede cambiar mediante
     actualización directa en esta fase. Se conserva solo el responsable actual.

 18. Precios: el historial se crea exclusivamente por el trigger separado
     02_triggers.sql. 01_esquema.sql solo crea la tabla y sus restricciones.

 19. Reglas pendientes de esta fase: impedir periodos solapados, ciclos de
     supervisión, devoluciones acumuladas superiores a la venta, baja del último
     surtidor, aislamiento de proveedor/producto, estación sin configuración y
     exclusividad exacta de las modalidades se documentan aquí y se implementarán
     con transacciones, aplicación y/o triggers en la siguiente fase.
*/

CREATE DATABASE IF NOT EXISTS gasolinera
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE gasolinera;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 1;

-- Estación de servicio.
CREATE TABLE estaciones (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    codigo VARCHAR(30) NOT NULL,
    nombre VARCHAR(150) NOT NULL,
    direccion VARCHAR(255) NOT NULL,
    telefono VARCHAR(30) NOT NULL,
    fecha_apertura DATE NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_estaciones_codigo (codigo)
) ENGINE=InnoDB COMMENT='Identidad técnica y datos básicos de cada estación.';

-- Configuración única de facturación asociada a una estación.
CREATE TABLE configuraciones_facturacion (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    estacion_id INT UNSIGNED NOT NULL,
    codigo_configuracion VARCHAR(30) NOT NULL,
    serie_ticket VARCHAR(20) NOT NULL,
    siguiente_numero INT UNSIGNED NOT NULL,
    pie_justificante VARCHAR(500) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_config_estacion (estacion_id),
    UNIQUE KEY uk_config_codigo (codigo_configuracion),
    CONSTRAINT fk_config_estacion
        FOREIGN KEY (estacion_id) REFERENCES estaciones(id)
        ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB COMMENT='Configuración única de facturación: estacion_id es UNIQUE y la creación conjunta se controla por transacción.';

-- Equipos surtidores y su ubicación actual.
CREATE TABLE surtidores (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    estacion_id INT UNSIGNED NOT NULL,
    codigo_equipo VARCHAR(30) NOT NULL,
    numero_visible INT UNSIGNED NOT NULL,
    tipo_combustible VARCHAR(50) NOT NULL,
    estado ENUM('SERVICIO', 'AVERIA', 'FUERA_DE_SERVICIO') NOT NULL DEFAULT 'SERVICIO',
    PRIMARY KEY (id),
    UNIQUE KEY uk_surtidor_codigo (codigo_equipo),
    UNIQUE KEY uk_surtidor_numero_estacion (estacion_id, numero_visible),
    CONSTRAINT fk_surtidor_estacion
        FOREIGN KEY (estacion_id) REFERENCES estaciones(id)
        ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB COMMENT='Surtidor ligado a una estación; el número visible solo se repite entre estaciones.';

-- Empleados y su adscripción actual a una estación.
CREATE TABLE empleados (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    numero_interno VARCHAR(30) NOT NULL,
    documento_identidad VARCHAR(30) NOT NULL,
    nombre VARCHAR(150) NOT NULL,
    telefono VARCHAR(30) NULL,
    email VARCHAR(150) NULL,
    fecha_incorporacion DATE NOT NULL,
    estacion_id INT UNSIGNED NOT NULL,
    supervisor_id INT UNSIGNED NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_empleado_numero (numero_interno),
    UNIQUE KEY uk_empleado_documento (documento_identidad),
    CONSTRAINT fk_empleado_estacion
        FOREIGN KEY (estacion_id) REFERENCES estaciones(id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_empleado_supervisor
        FOREIGN KEY (supervisor_id) REFERENCES empleados(id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB COMMENT='Personal: conserva estación actual y supervisión opcional sin alterar operaciones antiguas.';

-- Clientes registrados; los datos de contacto mínimo son opcionales individualmente.
CREATE TABLE clientes (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    codigo_cliente VARCHAR(30) NOT NULL,
    nombre VARCHAR(150) NOT NULL,
    telefono VARCHAR(30) NULL,
    email VARCHAR(150) NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_cliente_codigo (codigo_cliente)
) ENGINE=InnoDB COMMENT='Clientes registrados; teléfono y email son opcionales y la matrícula no pertenece a este modelo.';

-- Tarjetas recibidas de fábrica o lote; pueden existir todavía sin cliente.
CREATE TABLE tarjetas_fidelizacion (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    numero_tarjeta VARCHAR(50) NOT NULL,
    fecha_emision DATE NOT NULL,
    fecha_asignacion DATE NULL,
    cliente_id INT UNSIGNED NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_tarjeta_numero (numero_tarjeta),
    UNIQUE KEY uk_tarjeta_cliente (cliente_id),
    CONSTRAINT fk_tarjeta_cliente
        FOREIGN KEY (cliente_id) REFERENCES clientes(id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB COMMENT='Tarjetas: pueden estar libres y admiten un único cliente mediante una FK UNIQUE.';

-- Catálogo maestro de productos y su modalidad estable.
CREATE TABLE productos (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    referencia_comercial VARCHAR(50) NOT NULL,
    descripcion VARCHAR(255) NOT NULL,
    precio_venta DECIMAL(10,2) NOT NULL,
    estado_comercializacion ENUM('ACTIVO', 'RETIRADO') NOT NULL DEFAULT 'ACTIVO',
    modalidad ENUM('ENVASADO', 'A_GRANEL') NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_producto_referencia (referencia_comercial),
    CONSTRAINT chk_producto_precio CHECK (precio_venta > 0)
) ENGINE=InnoDB COMMENT='Catálogo maestro con precio vigente y modalidad estable envasada o a granel.';

-- Información específica de productos vendidos por unidades completas.
CREATE TABLE productos_envasados (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    id_producto INT UNSIGNED NOT NULL,
    formato_envase VARCHAR(100) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_env_producto (id_producto),
    CONSTRAINT fk_env_producto
        FOREIGN KEY (id_producto) REFERENCES productos(id)
        ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB COMMENT='Datos exclusivos de productos envasados; id_producto es UNIQUE.';

-- Información específica de productos vendidos por peso.
CREATE TABLE productos_a_granel (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    id_producto INT UNSIGNED NOT NULL,
    precision_pesada DECIMAL(6,3) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_granel_producto (id_producto),
    CONSTRAINT chk_precision_pesada CHECK (precision_pesada > 0),
    CONSTRAINT fk_granel_producto
        FOREIGN KEY (id_producto) REFERENCES productos(id)
        ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB COMMENT='Datos exclusivos de productos a granel y su precisión admitida.';

-- Historial confirmado de cambios reales del precio de venta.
CREATE TABLE historial_precios (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    producto_id INT UNSIGNED NOT NULL,
    precio_anterior DECIMAL(10,2) NOT NULL,
    precio_nuevo DECIMAL(10,2) NOT NULL,
    fecha_hora DATETIME NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT chk_historial_anterior CHECK (precio_anterior > 0),
    CONSTRAINT chk_historial_nuevo CHECK (precio_nuevo > 0),
    CONSTRAINT fk_historial_producto
        FOREIGN KEY (producto_id) REFERENCES productos(id)
        ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB COMMENT='Historial generado por trigger; no contiene cambios fallidos ni actualizaciones del mismo precio.';

-- Catálogo de tipos funcionales disponibles para asignaciones de personal.
CREATE TABLE funciones_personal (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    codigo VARCHAR(30) NOT NULL,
    descripcion VARCHAR(150) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_funcion_codigo (codigo)
) ENGINE=InnoDB COMMENT='Catálogo extensible de funciones que puede crecer sin modificar empleados existentes.';

-- Historial de cada periodo de trabajo en una función.
CREATE TABLE asignaciones_funciones (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    empleado_id INT UNSIGNED NOT NULL,
    funcion_id INT UNSIGNED NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_asignacion_inicio (empleado_id, funcion_id, fecha_inicio),
    CONSTRAINT chk_asignacion_fechas
        CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio),
    CONSTRAINT fk_asignacion_empleado
        FOREIGN KEY (empleado_id) REFERENCES empleados(id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_asignacion_funcion
        FOREIGN KEY (funcion_id) REFERENCES funciones_personal(id)
        ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB COMMENT='Periodos históricos de funciones por empleado; solapes y recuperación se controlan en fase posterior.';

-- Condiciones específicas de la función cajero.
CREATE TABLE condiciones_cajero (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    asignacion_id INT UNSIGNED NOT NULL,
    limite_devoluciones DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_cond_cajero_asignacion (asignacion_id),
    CONSTRAINT chk_limite_devoluciones CHECK (limite_devoluciones >= 0),
    CONSTRAINT fk_cond_cajero_asignacion
        FOREIGN KEY (asignacion_id) REFERENCES asignaciones_funciones(id)
        ON UPDATE RESTRICT ON DELETE CASCADE
) ENGINE=InnoDB COMMENT='Condiciones específicas de cajero para una asignación concreta.';

-- Condiciones específicas de la función expendedor.
CREATE TABLE condiciones_expendedor (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    asignacion_id INT UNSIGNED NOT NULL,
    numero_acreditacion VARCHAR(50) NOT NULL,
    caducidad_acreditacion DATE NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_cond_exp_asignacion (asignacion_id),
    UNIQUE KEY uk_acreditacion_numero (numero_acreditacion),
    CONSTRAINT fk_cond_exp_asignacion
        FOREIGN KEY (asignacion_id) REFERENCES asignaciones_funciones(id)
        ON UPDATE RESTRICT ON DELETE CASCADE
) ENGINE=InnoDB COMMENT='Acreditación específica de expendedores asociada a su periodo de asignación.';

-- Condiciones específicas del responsable de tienda.
CREATE TABLE condiciones_responsable_tienda (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    asignacion_id INT UNSIGNED NOT NULL,
    presupuesto_compras DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_cond_resp_asignacion (asignacion_id),
    CONSTRAINT chk_presupuesto_compras CHECK (presupuesto_compras >= 0),
    CONSTRAINT fk_cond_resp_asignacion
        FOREIGN KEY (asignacion_id) REFERENCES asignaciones_funciones(id)
        ON UPDATE RESTRICT ON DELETE CASCADE
) ENGINE=InnoDB COMMENT='Presupuesto específico de un responsable de tienda durante su asignación.';

-- Condiciones específicas del jefe de estación.
CREATE TABLE condiciones_jefe_estacion (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    asignacion_id INT UNSIGNED NOT NULL,
    nivel_autorizacion VARCHAR(50) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_cond_jefe_asignacion (asignacion_id),
    CONSTRAINT fk_cond_jefe_asignacion
        FOREIGN KEY (asignacion_id) REFERENCES asignaciones_funciones(id)
        ON UPDATE RESTRICT ON DELETE CASCADE
) ENGINE=InnoDB COMMENT='Nivel de autorización específico de jefe para una asignación concreta.';

-- Proveedores que ya tienen acuerdos de suministro vigentes.
CREATE TABLE proveedores (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    codigo_interno VARCHAR(30) NOT NULL,
    identificacion_fiscal VARCHAR(30) NOT NULL,
    razon_social VARCHAR(150) NOT NULL,
    telefono VARCHAR(30) NULL,
    email VARCHAR(150) NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_proveedor_codigo (codigo_interno),
    UNIQUE KEY uk_proveedor_fiscal (identificacion_fiscal)
) ENGINE=InnoDB COMMENT='Proveedores vigentes: no representan contactos comerciales todavía en negociación.';

-- Acuerdo vigente de suministro entre un proveedor y un producto.
CREATE TABLE acuerdos_suministro (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    proveedor_id INT UNSIGNED NOT NULL,
    producto_id INT UNSIGNED NOT NULL,
    referencia_proveedor VARCHAR(50) NOT NULL,
    precio_compra DECIMAL(10,2) NOT NULL,
    plazo_entrega_dias INT UNSIGNED NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_acuerdo_vigente (proveedor_id, producto_id),
    UNIQUE KEY uk_referencia_por_proveedor (proveedor_id, referencia_proveedor),
    CONSTRAINT chk_precio_compra CHECK (precio_compra > 0),
    CONSTRAINT fk_acuerdo_proveedor
        FOREIGN KEY (proveedor_id) REFERENCES proveedores(id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_acuerdo_producto
        FOREIGN KEY (producto_id) REFERENCES productos(id)
        ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB COMMENT='Acuerdo proveedor-producto con referencia, precio y plazo; combinación vigente única.';

-- Campañas promocionales registradas aunque todavía no tengan inscritos.
CREATE TABLE campanas (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    codigo VARCHAR(30) NOT NULL,
    nombre VARCHAR(150) NOT NULL,
    descripcion TEXT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_campana_codigo (codigo),
    CONSTRAINT chk_campana_fechas CHECK (fecha_fin >= fecha_inicio)
) ENGINE=InnoDB COMMENT='Campañas con fechas válidas; pueden existir antes de tener inscritos.';

-- Inscripción de clientes en campañas; no admite duplicados ni participantes ficticios.
CREATE TABLE inscripciones_campana (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    campana_id INT UNSIGNED NOT NULL,
    cliente_id INT UNSIGNED NOT NULL,
    fecha_inscripcion DATE NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_inscripcion_campana_cliente (campana_id, cliente_id),
    CONSTRAINT fk_inscripcion_campana
        FOREIGN KEY (campana_id) REFERENCES campanas(id)
        ON UPDATE RESTRICT ON DELETE CASCADE,
    CONSTRAINT fk_inscripcion_cliente
        FOREIGN KEY (cliente_id) REFERENCES clientes(id)
        ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB COMMENT='Asociación campaña-cliente con inscripción única y sin requerir tarjeta.';

-- Ventas de tienda. El cliente es opcional para conservar compras anónimas.
CREATE TABLE ventas (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    referencia_ticket VARCHAR(50) NOT NULL,
    estacion_id INT UNSIGNED NOT NULL,
    empleado_id INT UNSIGNED NOT NULL,
    cliente_id INT UNSIGNED NULL,
    fecha DATE NOT NULL,
    hora TIME NOT NULL,
    importe_total DECIMAL(10,2) NOT NULL,
    estado_pago ENUM('PENDIENTE', 'PARCIAL', 'PAGADA') NOT NULL DEFAULT 'PENDIENTE',
    PRIMARY KEY (id),
    UNIQUE KEY uk_venta_referencia (referencia_ticket),
    CONSTRAINT chk_venta_importe CHECK (importe_total >= 0),
    CONSTRAINT fk_venta_estacion
        FOREIGN KEY (estacion_id) REFERENCES estaciones(id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_venta_empleado
        FOREIGN KEY (empleado_id) REFERENCES empleados(id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_venta_cliente
        FOREIGN KEY (cliente_id) REFERENCES clientes(id)
        ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB COMMENT='Venta de tienda con estación, empleado y cliente opcional para compras anónimas.';

-- Líneas dentro de un ticket. Conservan el precio aplicado y no dependen del catálogo posterior.
CREATE TABLE lineas_venta (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    venta_id INT UNSIGNED NOT NULL,
    producto_id INT UNSIGNED NOT NULL,
    numero_linea INT UNSIGNED NOT NULL,
    cantidad DECIMAL(10,3) NOT NULL,
    precio_unitario_aplicado DECIMAL(10,2) NOT NULL,
    importe_linea DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_linea_ticket_orden (venta_id, numero_linea),
    CONSTRAINT chk_linea_cantidad CHECK (cantidad > 0),
    CONSTRAINT chk_linea_precio CHECK (precio_unitario_aplicado > 0),
    CONSTRAINT chk_linea_importe CHECK (importe_linea >= 0),
    CONSTRAINT fk_linea_venta
        FOREIGN KEY (venta_id) REFERENCES ventas(id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_linea_producto
        FOREIGN KEY (producto_id) REFERENCES productos(id)
        ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB COMMENT='Línea de ticket con cantidad, precio cobrado e importe histórico preservado.';

-- Pagos; tabla heredada ampliada sin perder litros/combustible ni cliente antiguo.
CREATE TABLE pagos (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    venta_id INT UNSIGNED NULL,
    id_cliente INT UNSIGNED NULL,
    fecha DATE NOT NULL,
    hora TIME NULL,
    importe DECIMAL(10,2) NOT NULL,
    litros DECIMAL(10,2) NULL,
    combustible VARCHAR(50) NULL,
    medio_pago VARCHAR(50) NULL,
    PRIMARY KEY (id),
    CONSTRAINT chk_pago_importe CHECK (importe > 0),
    CONSTRAINT fk_pago_venta
        FOREIGN KEY (venta_id) REFERENCES ventas(id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_pago_cliente_legado
        FOREIGN KEY (id_cliente) REFERENCES clientes(id)
        ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB COMMENT='Pagos heredados ampliados: conserva cliente, importe, litros y combustible; venta y medio de pago son opcionales.';

-- Devoluciones parciales o sucesivas asociadas a líneas concretas.
CREATE TABLE devoluciones (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    linea_venta_id INT UNSIGNED NOT NULL,
    empleado_id INT UNSIGNED NOT NULL,
    cantidad DECIMAL(10,3) NOT NULL,
    motivo VARCHAR(255) NOT NULL,
    fecha DATE NOT NULL,
    hora TIME NOT NULL,
    importe_reintegrado DECIMAL(10,2) NOT NULL,
    apta_reventa BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (id),
    CONSTRAINT chk_devolucion_cantidad CHECK (cantidad > 0),
    CONSTRAINT chk_devolucion_importe CHECK (importe_reintegrado >= 0),
    CONSTRAINT fk_devolucion_linea
        FOREIGN KEY (linea_venta_id) REFERENCES lineas_venta(id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_devolucion_empleado
        FOREIGN KEY (empleado_id) REFERENCES empleados(id)
        ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB COMMENT='Devolución parcial ligada a una línea y un empleado; no modifica la línea original.';

-- Incidencias abiertas por estación y con responsable actual opcional.
CREATE TABLE incidencias (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    referencia VARCHAR(50) NOT NULL,
    estacion_id INT UNSIGNED NOT NULL,
    empleado_responsable_id INT UNSIGNED NULL,
    descripcion TEXT NOT NULL,
    fecha_apertura DATE NOT NULL,
    hora_apertura TIME NOT NULL,
    estado ENUM('ABIERTA', 'EN_PROCESO', 'RESUELTA', 'CERRADA') NOT NULL DEFAULT 'ABIERTA',
    PRIMARY KEY (id),
    UNIQUE KEY uk_incidencia_referencia (referencia),
    CONSTRAINT fk_incidencia_estacion
        FOREIGN KEY (estacion_id) REFERENCES estaciones(id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_incidencia_responsable
        FOREIGN KEY (empleado_responsable_id) REFERENCES empleados(id)
        ON UPDATE RESTRICT ON DELETE SET NULL
) ENGINE=InnoDB COMMENT='Incidencia con responsable actual opcional; no confunde responsable con supervisor o función.';
