PRAGMA foreign_keys = ON;

-- ================================
-- TRIGGERS
-- ================================

-- Impide borrar el ultimo surtidor de una estacion.
-- BEFORE DELETE indica que se ejecuta antes de borrar cada fila.
-- FOR EACH ROW permite usar OLD, que contiene los datos de la fila que se intenta borrar.
-- WHEN cuenta los surtidores de esa estacion; si solo queda uno, se cancela el borrado.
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

-- Impide cambiar la modalidad de un producto ya creado.
-- BEFORE UPDATE se ejecuta antes de actualizar; NEW contiene los datos nuevos.
-- OLD contiene los datos anteriores y permite comparar ambas modalidades.
-- Si son distintas, RAISE(ABORT) cancela la actualizacion completa.
CREATE TRIGGER IF NOT EXISTS impedir_cambio_modalidad_producto
BEFORE UPDATE OF modalidad ON producto
FOR EACH ROW
WHEN NEW.modalidad <> OLD.modalidad
BEGIN
    SELECT RAISE(ABORT, 'La modalidad del producto no se puede cambiar');
END;

-- Comprueba al insertar un producto envasado que el producto principal sea ENVASADO.
-- NEW.id_producto es el ID introducido en el nuevo registro.
-- La subconsulta busca su modalidad en la tabla producto.
-- Si no coincide, el trigger impide insertar los datos especificos envasados.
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

-- Comprueba al insertar un producto a granel que el producto principal sea GRANEL.
-- NEW contiene el registro nuevo que se intenta insertar.
-- La subconsulta obtiene la modalidad guardada para ese ID de producto.
-- RAISE(ABORT) cancela la insercion si el tipo no corresponde.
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

-- Impide cambiar el id_producto de un registro envasado por uno que sea GRANEL.
-- BEFORE UPDATE OF id_producto solo se ejecuta si cambia esa columna.
-- NEW.id_producto representa el nuevo producto al que se intentaria asociar.
-- Se cancela la actualizacion si su modalidad no es ENVASADO.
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

-- Impide cambiar el id_producto de un registro a granel por uno que sea ENVASADO.
-- NEW contiene el nuevo ID que se quiere guardar.
-- La subconsulta consulta la modalidad de ese producto.
-- Si no es GRANEL, RAISE(ABORT) cancela la actualizacion.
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

-- Impide dejar al proveedor sin ningun acuerdo de suministro.
-- BEFORE DELETE se ejecuta antes de borrar un suministro.
-- OLD.id_proveedor identifica al proveedor del acuerdo que se intenta eliminar.
-- Si solo existe un acuerdo para ese proveedor, se cancela el borrado.
CREATE TRIGGER IF NOT EXISTS impedir_eliminar_ultimo_acuerdo_proveedor
BEFORE DELETE ON suministro
FOR EACH ROW
WHEN (
    SELECT COUNT(*)
    FROM suministro
    WHERE id_proveedor = OLD.id_proveedor
) = 1
BEGIN
    SELECT RAISE(ABORT, 'No se puede dejar aislado al proveedor sin acuerdos de suministro');
END;

-- Impide dejar al producto sin ningun proveedor asociado.
-- BEFORE DELETE se ejecuta antes de borrar el suministro seleccionado.
-- OLD.id_producto identifica al producto del acuerdo que se intenta eliminar.
-- Si solo queda ese acuerdo, RAISE(ABORT) cancela el borrado.
CREATE TRIGGER IF NOT EXISTS impedir_eliminar_ultimo_acuerdo_producto
BEFORE DELETE ON suministro
FOR EACH ROW
WHEN (
    SELECT COUNT(*)
    FROM suministro
    WHERE id_producto = OLD.id_producto
) = 1
BEGIN
    SELECT RAISE(ABORT, 'No se puede dejar aislado al producto sin proveedores');
END;

-- Una devolucion solo puede registrarse sobre una linea de una venta pagada.
CREATE TRIGGER IF NOT EXISTS validar_venta_pagada_devolucion
BEFORE INSERT ON devolucion
FOR EACH ROW
WHEN NOT EXISTS (
    SELECT 1
    FROM linea_venta
    JOIN venta ON venta.id = linea_venta.id_venta
    WHERE linea_venta.id = NEW.id_linea_venta
        AND venta.estado_pago = 'PAGADA'
)
BEGIN
    SELECT RAISE(ABORT, 'La devolucion solo se permite sobre una venta pagada');
END;

-- Comprueba la cantidad segun la modalidad del producto comprado.
CREATE TRIGGER IF NOT EXISTS validar_cantidad_devolucion
BEFORE INSERT ON devolucion
FOR EACH ROW
WHEN EXISTS (
    SELECT 1
    FROM linea_venta
    JOIN producto ON producto.id = linea_venta.id_producto
    WHERE linea_venta.id = NEW.id_linea_venta
        AND (
            (producto.modalidad = 'ENVASADO'
                AND round(NEW.cantidad) <> NEW.cantidad)
            OR
            (producto.modalidad = 'GRANEL'
                AND ABS(
                    NEW.cantidad
                    - round(
                        NEW.cantidad,
                        (SELECT decimales_pesada
                         FROM producto_granel
                         WHERE id_producto = producto.id)
                    )
                ) > 0.000000001)
        )
)
BEGIN
    SELECT RAISE(ABORT, 'La cantidad devuelta no respeta la modalidad del producto');
END;

-- El reintegro se calcula con el precio aplicado en la linea original.
CREATE TRIGGER IF NOT EXISTS validar_importe_devolucion
BEFORE INSERT ON devolucion
FOR EACH ROW
WHEN EXISTS (
    SELECT 1
    FROM linea_venta
    WHERE linea_venta.id = NEW.id_linea_venta
        AND round(linea_venta.precio_aplicado * NEW.cantidad, 2)
            <> NEW.importe_reintegrado
)
BEGIN
    SELECT RAISE(ABORT, 'El importe reintegrado no coincide con el precio aplicado');
END;

-- Impide que varias devoluciones acumuladas superen la cantidad o el importe
-- ya registrados en la linea original.
CREATE TRIGGER IF NOT EXISTS validar_devolucion_acumulada
BEFORE INSERT ON devolucion
FOR EACH ROW
WHEN (
    NEW.cantidad
    + (SELECT COALESCE(SUM(cantidad), 0)
       FROM devolucion
       WHERE id_linea_venta = NEW.id_linea_venta)
) > (
    SELECT cantidad
    FROM linea_venta
    WHERE id = NEW.id_linea_venta
)
OR (
    NEW.importe_reintegrado
    + (SELECT COALESCE(SUM(importe_reintegrado), 0)
       FROM devolucion
       WHERE id_linea_venta = NEW.id_linea_venta)
) > (
    SELECT importe
    FROM linea_venta
    WHERE id = NEW.id_linea_venta
)
BEGIN
    SELECT RAISE(ABORT, 'La devolucion acumulada supera la linea de venta');
END;

-- Las devoluciones son hechos registrados y no se permiten modificarlas.
CREATE TRIGGER IF NOT EXISTS impedir_modificacion_devolucion
BEFORE UPDATE ON devolucion
FOR EACH ROW
BEGIN
    SELECT RAISE(ABORT, 'Las devoluciones no se pueden modificar');
END;

CREATE TRIGGER IF NOT EXISTS impedir_eliminacion_devolucion
BEFORE DELETE ON devolucion
FOR EACH ROW
BEGIN
    SELECT RAISE(ABORT, 'Las devoluciones no se pueden eliminar');
END;

-- Comprueba que el responsable de una incidencia pertenezca a la misma estacion.
CREATE TRIGGER IF NOT EXISTS validar_responsable_incidencia
BEFORE INSERT ON incidencia
FOR EACH ROW
WHEN NEW.id_empleado_responsable IS NOT NULL
    AND NOT EXISTS (
        SELECT 1
        FROM empleado
        WHERE empleado.id = NEW.id_empleado_responsable
            AND empleado.id_estacion = NEW.id_estacion
    )
BEGIN
    SELECT RAISE(ABORT, 'El responsable debe pertenecer a la estacion de la incidencia');
END;

CREATE TRIGGER IF NOT EXISTS validar_actualizacion_responsable_incidencia
BEFORE UPDATE OF id_estacion, id_empleado_responsable ON incidencia
FOR EACH ROW
WHEN NEW.id_empleado_responsable IS NOT NULL
    AND NOT EXISTS (
        SELECT 1
        FROM empleado
        WHERE empleado.id = NEW.id_empleado_responsable
            AND empleado.id_estacion = NEW.id_estacion
    )
BEGIN
    SELECT RAISE(ABORT, 'El responsable debe pertenecer a la estacion de la incidencia');
END;

-- Impide cambiar de estacion a un empleado que sea responsable de una incidencia.
CREATE TRIGGER IF NOT EXISTS validar_cambio_estacion_responsable
BEFORE UPDATE OF id_estacion ON empleado
FOR EACH ROW
WHEN NEW.id_estacion <> OLD.id_estacion
    AND EXISTS (
        SELECT 1
        FROM incidencia
        WHERE id_empleado_responsable = OLD.id
    )
BEGIN
    SELECT RAISE(ABORT, 'No se puede cambiar de estacion a un responsable de incidencia');
END;

-- Registra solo los cambios reales de precio; la referencia conserva
-- la identidad comercial aunque el producto se elimine posteriormente.
CREATE TRIGGER IF NOT EXISTS registrar_cambio_precio_producto
AFTER UPDATE OF precio_venta ON producto
FOR EACH ROW
WHEN NEW.precio_venta <> OLD.precio_venta
BEGIN
    INSERT INTO historial_precio_producto (
        id_producto, referencia_producto, precio_anterior, precio_nuevo, fecha_hora
    )
    VALUES (
        OLD.id, OLD.referencia, OLD.precio_venta, NEW.precio_venta, datetime('now')
    );
END;
