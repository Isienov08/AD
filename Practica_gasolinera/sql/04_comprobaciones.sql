PRAGMA foreign_keys = ON;

-- ==================================================
-- Comprobaciones de integridad y datos de ejemplo
-- ==================================================

-- Deben aparecer 3 estaciones, 3 configuraciones y 5 surtidores.
SELECT e.codigo, e.nombre, c.codigo_configuracion,
       COUNT(s.id) AS numero_surtidores
FROM estacion e
LEFT JOIN configuracion_facturacion c ON c.id_estacion = e.id
LEFT JOIN surtidor s ON s.id_estacion = e.id
GROUP BY e.id, e.codigo, e.nombre, c.codigo_configuracion
ORDER BY e.id;

-- Deben aparecer clientes con tarjeta, sin tarjeta y tarjetas sin asignar.
SELECT c.codigo, c.nombre, t.numero AS tarjeta
FROM cliente c
LEFT JOIN tarjeta_fidelizacion t ON t.id_cliente = c.id
ORDER BY c.id;

SELECT id, numero
FROM tarjeta_fidelizacion
WHERE id_cliente IS NULL;

-- El empleado 3 recupera EXPENDEDOR despues de un periodo finalizado.
-- El empleado 2 tiene simultaneamente RESPONSABLE_TIENDA y CAJERO.
-- El empleado 7 no tiene funciones.
SELECT e.id, e.nombre, ef.tipo_funcion,
       ef.fecha_inicio, ef.fecha_fin
FROM empleado e
LEFT JOIN empleado_funcion ef ON ef.id_empleado = e.id
WHERE e.id IN (2, 3, 7)
ORDER BY e.id, ef.fecha_inicio;

-- Deben aparecer 11 lineas en 5 tickets y tres tickets con varias lineas.
SELECT v.id, v.referencia_ticket, v.estado_pago,
       COUNT(lv.id) AS numero_lineas,
       SUM(lv.importe) AS importe_ticket
FROM venta v
JOIN linea_venta lv ON lv.id_venta = v.id
GROUP BY v.id, v.referencia_ticket, v.estado_pago
ORDER BY v.id;

-- Se demuestra una devolucion parcial sucesiva sobre la linea 1.
SELECT lv.id AS linea,
       lv.cantidad AS cantidad_vendida,
       lv.importe AS importe_vendido,
       COALESCE(SUM(d.cantidad), 0) AS cantidad_devuelta,
       COALESCE(SUM(d.importe_reintegrado), 0) AS importe_devuelto
FROM linea_venta lv
LEFT JOIN devolucion d ON d.id_linea_venta = lv.id
WHERE lv.id = 1
GROUP BY lv.id, lv.cantidad, lv.importe;

-- ==================================================
-- Comprobacion del trigger obligatorio de precio
-- ==================================================

BEGIN;

-- Cambio real: crea una entrada.
UPDATE producto
SET precio_venta = 1.75
WHERE id = 1;

SELECT id, referencia_producto, precio_anterior, precio_nuevo
FROM historial_precio_producto
WHERE id_producto = 1
ORDER BY id DESC
LIMIT 1;

-- Este cambio al mismo precio no crea una entrada.
UPDATE producto
SET precio_venta = 1.75
WHERE id = 1;

-- Modificar solo la descripcion tampoco crea una entrada.
UPDATE producto
SET descripcion = 'Gasolina sin plomo 95 octanos'
WHERE id = 1;

-- Los cambios anteriores quedan deshechos al final de este bloque.
ROLLBACK;

SELECT precio_venta
FROM producto
WHERE id = 1;

SELECT COUNT(*) AS entradas_precio_despues_del_rollback
FROM historial_precio_producto
WHERE id_producto = 1;

-- ==================================================
-- Intentos que deben fallar y sus mensajes esperados
-- ==================================================

-- Clave duplicada: UN cliente con el mismo codigo.
-- Resultado esperado: constraint failed (codigo UNIQUE).
-- INSERT INTO cliente (codigo, nombre) VALUES ('CLI-001', 'Duplicado');

-- Asociacion repetida: campana 1 y cliente 1 ya participan.
-- Resultado esperado: constraint failed (UNIQUE de id_campana e id_cliente).
-- INSERT INTO participacion_campana (id_campana, id_cliente, fecha_inscripcion)
-- VALUES (1, 1, '2026-12-01');

-- Referencia inexistente: estacion 999 no existe.
-- Resultado esperado: FOREIGN KEY constraint failed.
-- INSERT INTO surtidor (id_estacion, codigo, numero_visible, combustible, estado)
-- VALUES (999, 'SUR-999', 99, 'Diesel', 'OPERATIVO');

-- Ultimo surtidor: no se puede eliminar el unico surtidor de una estacion.
-- Resultado esperado: trigger impedir_eliminar_ultimo_surtidor.
-- DELETE FROM surtidor WHERE id = 5;

-- Cambio de modalidad: no se puede cambiar ENVASADO a GRANEL.
-- Resultado esperado: trigger impedir_cambio_modalidad_producto.
-- UPDATE producto SET modalidad = 'GRANEL' WHERE id = 3;

-- Devolucion acumulada excesiva.
-- Resultado esperado: trigger validar_devolucion_acumulada.
-- INSERT INTO devolucion (
--     id_linea_venta, cantidad, motivo, fecha_hora,
--     id_empleado, importe_reintegrado, apta_reventa
-- ) VALUES (1, 1, 'Exceso', '2026-11-30 12:00:00', 3, 8.50, 1);
