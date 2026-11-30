PRAGMA foreign_keys = ON;

BEGIN TRANSACTION;

-- Ejecutar despues de 01_esquema.sql y 02_triggers.sql, sobre una base de datos vacia.
-- Los identificadores explicitos facilitan seguir las relaciones de ejemplo.

INSERT INTO cliente (
    id, codigo, nombre, telefono, correo_electronico, matricula
) VALUES
    (1, 'CLI-001', 'Ana Garcia', '600123456', 'ana.garcia@example.com', '1234ABC'),
    (2, 'CLI-002', 'Luis Martin', '600234567', 'luis.martin@example.com', '5678DEF'),
    (3, 'CLI-003', 'Marta Ruiz', '600345678', 'marta.ruiz@example.com', NULL),
    (4, 'CLI-004', 'Javier Moreno', '600456789', NULL, '9012GHI'),
    (5, 'CLI-005', 'Lucia Navarro', NULL, 'lucia.navarro@example.com', NULL);

INSERT INTO estacion (
    id, codigo, nombre, direccion, telefono, fecha_apertura
) VALUES
    (1, 'EST-001', 'Gasolinera Central', 'Calle Mayor 25, Madrid', '910123456', '2020-05-15'),
    (2, 'EST-002', 'Gasolinera Norte', 'Avenida Norte 80, Madrid', '910123457', '2021-09-01'),
    (3, 'EST-003', 'Gasolinera Sur', 'Carretera Sur 12, Getafe', '910123458', '2023-03-18');

INSERT INTO empleado (
    id, numero_interno, documento_identidad, nombre, telefono,
    correo_electronico, fecha_incorporacion, id_estacion, id_supervisor
) VALUES
    (1, 1001, '12345678A', 'Elena Sanchez', '611111111',
        'elena.sanchez@example.com', '2020-05-15', 1, NULL),
    (2, 1002, '23456789B', 'Pablo Torres', '622222222',
        'pablo.torres@example.com', '2021-02-01', 1, 1),
    (3, 1003, '34567890C', 'Sara Lopez', '633333333',
        'sara.lopez@example.com', '2022-06-10', 1, 1),
    (4, 1004, '45678901D', 'Diego Perez', '644444444',
        'diego.perez@example.com', '2023-01-20', 1, 1),
    (5, 1005, '56789012E', 'Nuria Gomez', '655555555',
        'nuria.gomez@example.com', '2024-03-05', 1, 1),
    (6, 1006, '67890123F', 'Oscar Vidal', '666666666',
        'oscar.vidal@example.com', '2024-05-20', 2, 1),
    (7, 1007, '78901234G', 'Clara Rivas', '677777777',
        'clara.rivas@example.com', '2025-01-10', 3, NULL),
    (8, 1008, '89012345H', 'Bruno Serra', '688888888',
        'bruno.serra@example.com', '2025-02-15', 2, 6);

INSERT INTO empleado_funcion (
    id, id_empleado, tipo_funcion, fecha_inicio, fecha_fin,
    limite_devoluciones, numero_acreditacion, fecha_caducidad,
    presupuesto_compras, nivel_autorizacion
) VALUES
    (1, 1, 'JEFE_ESTACION', '2020-05-15', NULL,
        NULL, NULL, NULL, NULL, 'TOTAL'),
    (2, 2, 'RESPONSABLE_TIENDA', '2021-02-01', NULL,
        NULL, NULL, NULL, 5000.00, NULL),
    (3, 3, 'CAJERO', '2022-06-10', NULL,
        150.00, NULL, NULL, NULL, NULL),
    (4, 4, 'EXPENDEDOR', '2023-01-20', NULL,
        NULL, 'ACR-EXP-004', '2028-01-20', NULL, NULL),
    (5, 5, 'EXPENDEDOR', '2024-03-05', NULL,
        NULL, 'ACR-EXP-005', '2029-03-05', NULL, NULL),
    (6, 2, 'CAJERO', '2024-01-01', NULL,
        100.00, NULL, NULL, NULL, NULL),
    (7, 3, 'EXPENDEDOR', '2023-01-01', '2023-12-31',
        NULL, 'ACR-EXP-003-A', '2023-12-31', NULL, NULL),
    (8, 3, 'EXPENDEDOR', '2025-01-01', NULL,
        NULL, 'ACR-EXP-003-B', '2029-01-01', NULL, NULL),
    (9, 6, 'RESPONSABLE_TIENDA', '2024-05-20', NULL,
        NULL, NULL, NULL, 3500.00, NULL);

INSERT INTO tarjeta_fidelizacion (
    id, numero, fecha_emision, id_cliente, fecha_asignacion
) VALUES
    (1, '000012345678', '2022-01-10', 1, '2022-01-10'),
    (2, '000087654321', '2023-04-20', 2, '2023-04-20'),
    (3, '000055551111', '2025-09-01', NULL, NULL),
    (4, '000066662222', '2026-01-15', 4, '2026-01-20'),
    (5, '000077773333', '2026-02-01', NULL, NULL);

INSERT INTO configuracion_facturacion (
    id, id_estacion, codigo_configuracion, serie, siguiente_numero, texto_pie
) VALUES
    (1, 1, 'CFG-EST-001', 'A', 1042, 'Gracias por su visita'),
    (2, 2, 'CFG-EST-002', 'B', 2050, 'Le esperamos pronto'),
    (3, 3, 'CFG-EST-003', 'C', 3105, 'Gracias por repostar');

INSERT INTO surtidor (
    id, id_estacion, codigo, numero_visible, combustible, estado
) VALUES
    (1, 1, 'SUR-001', 1, 'Gasolina 95', 'OPERATIVO'),
    (2, 1, 'SUR-002', 2, 'Diesel', 'OPERATIVO'),
    (3, 2, 'SUR-003', 1, 'Gasolina 95', 'OPERATIVO'),
    (4, 2, 'SUR-004', 2, 'Gasolina 98', 'AVERIA'),
    (5, 3, 'SUR-005', 1, 'Diesel', 'OPERATIVO');

INSERT INTO producto (
    id, referencia, descripcion, precio_venta, estado_comercializacion, modalidad
) VALUES
    (1, 'COMB-G95', 'Gasolina sin plomo 95', 1.72, 'ACTIVO', 'GRANEL'),
    (2, 'COMB-DIE', 'Diesel', 1.60, 'ACTIVO', 'GRANEL'),
    (3, 'ACE-1L', 'Aceite de motor 1 litro', 8.50, 'ACTIVO', 'ENVASADO'),
    (4, 'LIM-5L', 'Liquido limpiaparabrisas 5 litros', 4.25, 'ACTIVO', 'ENVASADO'),
    (5, 'CAF-250', 'Cafe molido 250 gramos', 3.60, 'ACTIVO', 'ENVASADO'),
    (6, 'GRA-AVELLANA', 'Avellanas a granel', 12.75, 'RETIRADO', 'GRANEL');

INSERT INTO producto_granel (id_producto, decimales_pesada) VALUES
    (1, 2),
    (2, 2);

INSERT INTO producto_envasado (id_producto, formato_envase) VALUES
    (3, 'Botella de 1 litro'),
    (4, 'Garrafa de 5 litros'),
    (5, 'Paquete de 250 gramos');

INSERT INTO producto_granel (id_producto, decimales_pesada) VALUES
    (6, 3);

INSERT INTO historial_precio_producto (
    id, id_producto, referencia_producto, precio_anterior, precio_nuevo, fecha_hora
) VALUES
    (1, 1, 'COMB-G95', 1.68, 1.72, '2026-11-01 08:00:00');

INSERT INTO proveedor (
    id, codigo, identificacion_fiscal, razon_social, telefono, correo_electronico
) VALUES
    (1, 'PROV-001', 'B12345678', 'Suministros Ibericos SL', '917001001',
        'pedidos@suministros-ibericos.example'),
    (2, 'PROV-002', 'B87654321', 'Energia y Motor SA', '917002002',
        'ventas@energia-motor.example'),
    (3, 'PROV-003', 'B11223344', 'Alimentos y Tienda SA', '917003003',
        'compras@alimentos-tienda.example');

INSERT INTO suministro (
    id, id_producto, id_proveedor, referencia_proveedor, precio_compra, plazo_entrega_dias
) VALUES
    (1, 1, 1, 'IB-G95-001', 1.30, 2),
    (2, 2, 1, 'IB-DIE-001', 1.25, 2),
    (3, 3, 1, 'IB-ACE-1L', 5.20, 3),
    (4, 4, 2, 'EM-LIM-5L', 2.40, 4),
    (5, 1, 2, 'EM-G95-001', 1.32, 3),
    (6, 2, 2, 'EM-DIE-001', 1.27, 3),
    (7, 5, 3, 'AT-CAF-250', 1.90, 5),
    (8, 6, 3, 'AT-AVELLANA-GRANEL', 8.10, 4);

INSERT INTO campana (
    id, codigo, nombre, descripcion, fecha_inicio, fecha_fin
) VALUES
    (1, 'CAM-VERANO-26', 'Verano en carretera',
        'Promocion de fidelizacion para compras durante el verano.',
        '2026-06-01', '2026-08-31'),
    (2, 'CAM-ACEITE-26', 'Cuidado del motor',
        'Descuento para clientes en productos de mantenimiento.',
        '2026-09-01', '2026-12-31'),
    (3, 'CAM-NAVIDAD-26', 'Navidad sin prisa',
        'Campana registrada sin participantes.',
        '2026-12-10', '2027-01-06');

INSERT INTO participacion_campana (
    id_campana, id_cliente, fecha_inscripcion
) VALUES
    (1, 1, '2026-06-03'),
    (1, 2, '2026-06-05'),
    (2, 1, '2026-09-10'),
    (2, 3, '2026-10-12');

INSERT INTO venta (
    id, referencia_ticket, fecha_hora, id_estacion, id_empleado, id_cliente, estado_pago
) VALUES
    (1, 'TCK-2026-0001', '2026-11-28 10:15:00', 1, 3, 1, 'PAGADA'),
    (2, 'TCK-2026-0002', '2026-11-29 12:30:00', 1, 3, NULL, 'PENDIENTE_COBRO'),
    (3, 'TCK-2026-0003', '2026-11-29 15:40:00', 2, 6, 2, 'PAGADA'),
    (4, 'TCK-2026-0004', '2026-11-30 09:05:00', 3, 7, NULL, 'PAGADA'),
    (5, 'TCK-2026-0005', '2026-11-30 17:20:00', 2, 8, 4, 'PENDIENTE_COBRO');

INSERT INTO linea_venta (
    id, id_venta, numero_orden, id_producto, cantidad, precio_aplicado, importe
) VALUES
    (1, 1, 1, 3, 2, 8.50, 17.00),
    (2, 1, 2, 4, 1, 4.25, 4.25),
    (3, 2, 1, 3, 1, 8.50, 8.50),
    (4, 3, 1, 5, 3, 3.60, 10.80),
    (5, 3, 2, 4, 1, 4.25, 4.25),
    (6, 3, 3, 6, 0.500, 12.75, 6.38),
    (7, 4, 1, 1, 20.00, 1.72, 34.40),
    (8, 4, 2, 3, 2, 8.50, 17.00),
    (9, 5, 1, 2, 15.50, 1.60, 24.80),
    (10, 5, 2, 5, 1, 3.60, 3.60),
    (11, 5, 3, 4, 2, 4.25, 8.50);

INSERT INTO pagos (
    id, id_cliente, fecha, importe, litros, combustible, id_venta, hora, medio_pago
) VALUES
    (1, 1, '2026-11-27', 40.00, 25.00, 'Diesel', NULL, NULL, NULL),
    (2, 1, '2026-11-28', 21.25, NULL, NULL, 1, '10:15:00', 'TARJETA'),
    (3, 2, '2026-11-29', 10.05, NULL, NULL, 3, '15:40:00', 'EFECTIVO'),
    (4, 2, '2026-11-29', 5.00, NULL, NULL, 3, '15:41:00', 'TARJETA'),
    (5, NULL, '2026-11-30', 51.40, NULL, NULL, 4, '09:06:00', 'TARJETA');

INSERT INTO devolucion (
    id, id_linea_venta, cantidad, motivo, fecha_hora, id_empleado,
    importe_reintegrado, apta_reventa
) VALUES
    (1, 1, 1, 'Envase sin abrir', '2026-11-28 10:30:00', 3, 8.50, 1),
    (2, 1, 1, 'Segunda unidad defectuosa', '2026-11-28 11:00:00', 3, 8.50, 0),
    (3, 4, 1, 'Cafe con envase danado', '2026-11-29 16:00:00', 6, 3.60, 0),
    (4, 8, 1, 'Aceite incorrecto', '2026-11-30 10:00:00', 7, 8.50, 1);

INSERT INTO incidencia (
    id, referencia, descripcion, fecha_apertura, hora_apertura,
    estado, id_estacion, id_empleado_responsable
) VALUES
    (1, 'INC-2026-001', 'El surtidor 2 muestra un aviso de mantenimiento.',
        '2026-11-29', '09:20:00', 'EN_PROCESO', 1, 4),
    (2, 'INC-2026-002', 'Fallo temporal en el terminal de pagos.',
        '2026-11-29', '14:10:00', 'ABIERTA', 2, NULL),
    (3, 'INC-2026-003', 'Reposicion pendiente en la tienda.',
        '2026-11-30', '08:45:00', 'EN_PROCESO', 1, 2),
    (4, 'INC-2026-004', 'Se requiere revision del surtidor de gasolina.',
        '2026-11-30', '11:30:00', 'ABIERTA', 2, 6);

COMMIT;
