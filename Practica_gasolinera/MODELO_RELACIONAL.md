# Modelo relacional y diccionario de datos

Este documento describe el diseño de la base de datos creada por
`sql/01_esquema.sql`. Los scripts se han desarrollado y comprobado en SQLite,
porque la práctica exige que se pueda preparar y ejecutar localmente. El diseño
pretende trasladarse a MySQL/InnoDB conservando claves, restricciones,
referencias y triggers.

Todas las tablas principales utilizan un entero `id` como clave primaria técnica
y autoincremental. Los códigos, referencias y números comerciales mantienen
restricciones de unicidad propias. Las fechas no sustituyen a los identificadores
técnicos.

## Convenciones

- `PK`: clave primaria.
- Todas las tablas usan un `id` entero autoincremental como `PK`.
- `FK`: clave foránea.
- `UNIQUE`: valor único.
- `CHECK`: restricción que valida datos.
- `ON DELETE CASCADE`: elimina automáticamente los registros asociados.
- `ON DELETE RESTRICT`: impide borrar un registro utilizado por otro.
- `ON DELETE SET NULL`: elimina la referencia y conserva el registro histórico.

## cliente

Guarda los clientes registrados.

| Campo | Tipo | Restricción | Significado |
|---|---|---|---|
| id | INTEGER | PK, AUTOINCREMENT | Identificador técnico |
| codigo | VARCHAR(30) | NOT NULL, UNIQUE | Referencia comercial |
| nombre | VARCHAR(100) | NOT NULL | Nombre del cliente |
| telefono | VARCHAR(20) | Opcional | Contacto telefónico |
| correo_electronico | VARCHAR(120) | Opcional | Contacto electrónico |
| matricula | VARCHAR(15) | Opcional, UNIQUE | Matrícula del vehículo |

Un cliente puede tener una tarjeta o ninguna. Puede participar en campañas,
realizar ventas y tener pagos de repostaje.

## estacion

Representa una estación de servicio.

| Campo | Tipo | Restricción | Significado |
|---|---|---|---|
| id | INTEGER | PK, AUTOINCREMENT | Identificador técnico |
| codigo | VARCHAR(20) | NOT NULL, UNIQUE | Referencia comercial |
| nombre | VARCHAR(100) | NOT NULL | Nombre comercial |
| direccion | VARCHAR(200) | NOT NULL | Dirección |
| telefono | VARCHAR(20) | NOT NULL | Teléfono |
| fecha_apertura | DATE | NOT NULL | Fecha de apertura |

Una estación tiene, como máximo, una configuración de facturación y puede tener
varios surtidores. Se corresponde con la clase Java `Estacion`.

## configuracion_facturacion

Contiene la numeración y los datos de facturación propios de una estación.

| Campo | Tipo | Restricción | Significado |
|---|---|---|---|
| id | INTEGER | PK, AUTOINCREMENT | Identificador técnico |
| id_estacion | INTEGER | NOT NULL, UNIQUE, FK | Estación propietaria |
| codigo_configuracion | VARCHAR(20) | NOT NULL, UNIQUE | Referencia comercial |
| serie | VARCHAR(20) | NOT NULL | Serie de facturación |
| siguiente_numero | INTEGER | NOT NULL, CHECK > 0 | Próximo número |
| texto_pie | VARCHAR(255) | NOT NULL | Texto final de facturas |

`id_estacion` es único para garantizar como máximo una configuración por
estación. Al borrar la estación se eliminan su configuración por
`ON DELETE CASCADE`.

## surtidor

Representa los equipos de repostaje asociados a una estación.

| Campo | Tipo | Restricción | Significado |
|---|---|---|---|
| id | INTEGER | PK, AUTOINCREMENT | Identificador técnico |
| id_estacion | INTEGER | NOT NULL, FK | Estación |
| codigo | VARCHAR(20) | NOT NULL, UNIQUE | Referencia comercial |
| numero_visible | INTEGER | NOT NULL, CHECK > 0 | Número mostrado |
| combustible | VARCHAR(50) | NOT NULL | Tipo de combustible |
| estado | VARCHAR(30) | NOT NULL | Estado operativo |

La combinación `(id_estacion, numero_visible)` impide repetir el número visible
dentro de una misma estación. El borrado de la última estación se realiza con
`ON DELETE CASCADE`. El último surtidor de una estación no puede borrarse:
lo garantiza el trigger `impedir_eliminar_ultimo_surtidor`.

## empleado

Contiene la identidad y adscripción de una persona empleada.

| Campo | Tipo | Restricción | Significado |
|---|---|---|---|
| id | INTEGER | PK, AUTOINCREMENT | Identificador técnico |
| numero_interno | INTEGER | NOT NULL, UNIQUE, CHECK > 0 | Número de empleado |
| documento_identidad | VARCHAR(20) | NOT NULL, UNIQUE | Documento |
| nombre | VARCHAR(100) | NOT NULL | Nombre |
| telefono | VARCHAR(20) | NOT NULL | Teléfono |
| correo_electronico | VARCHAR(120) | NOT NULL | Correo |
| fecha_incorporacion | DATE | NOT NULL | Fecha de incorporación |
| id_estacion | INTEGER | NOT NULL, FK | Estación actual |
| id_supervisor | INTEGER | Opcional, FK a empleado | Supervisor actual |

El `CHECK id_supervisor <> id` impide que una persona se supervise a sí misma.
La detección de ciclos indirectos permanece pendiente en Java y operaciones
transaccionales.

## empleado_funcion

Guarda el historial de funciones de los empleados. Un empleado puede no tener
funciones, tener varias simultáneas o recuperar una función en periodos distintos.

| Campo | Tipo | Restricción | Significado |
|---|---|---|---|
| id | INTEGER | PK, AUTOINCREMENT | Identificador técnico |
| id_empleado | INTEGER | NOT NULL, FK | Empleado |
| tipo_funcion | VARCHAR(30) | NOT NULL, CHECK | CAJERO, EXPENDEDOR, RESPONSABLE_TIENDA o JEFE_ESTACION |
| fecha_inicio | DATE | NOT NULL | Inicio del periodo |
| fecha_fin | DATE | Opcional | Fin del periodo |
| limite_devoluciones | REAL | Solo para CAJERO | Límite autorizado |
| numero_acreditacion | VARCHAR(50) | Solo para EXPENDEDOR | Acreditación |
| fecha_caducidad | DATE | Solo para EXPENDEDOR | Caducidad |
| presupuesto_compras | REAL | Solo para RESPONSABLE_TIENDA | Presupuesto |
| nivel_autorizacion | VARCHAR(50) | Solo para JEFE_ESTACION | Nivel |

`fecha_fin` no puede ser anterior a `fecha_inicio`. El `CHECK` garantiza que
cada tipo conserve únicamente sus campos específicos. El solapamiento de dos
periodos del mismo empleado y función no está resuelto por una única restricción
y deberá comprobarse al guardar el conjunto de asignaciones.

En Java, `EmpleadoFuncion` es una clase abstracta y sus subclases son `Cajero`,
`Expendedor`, `ResponsableTienda` y `JefeEstacion`.

## tarjeta_fidelizacion

Representa los números de tarjetas de fidelización.

| Campo | Tipo | Restricción | Significado |
|---|---|---|---|
| id | INTEGER | PK, AUTOINCREMENT | Identificador técnico |
| numero | VARCHAR(30) | NOT NULL, UNIQUE | Referencia de negocio |
| fecha_emision | DATE | NOT NULL | Fecha de emisión |
| id_cliente | INTEGER | Opcional, UNIQUE, FK | Titular |
| fecha_asignacion | DATE | Opcional | Fecha de entrega |

Las tarjetas sin titular tienen ambos campos de cliente vacíos. Al asignar una
tarjeta deben informarse el cliente y la fecha de asignación. `id_cliente` es
único para que un cliente tenga como máximo una tarjeta simultáneamente.

## producto

Contiene el catálogo común de productos.

| Campo | Tipo | Restricción | Significado |
|---|---|---|---|
| id | INTEGER | PK, AUTOINCREMENT | Identificador técnico |
| referencia | VARCHAR(30) | NOT NULL, UNIQUE | Referencia comercial |
| descripcion | VARCHAR(200) | NOT NULL | Descripción |
| precio_venta | REAL | NOT NULL, CHECK > 0 y máximo dos decimales | Precio actual |
| estado_comercializacion | VARCHAR(20) | NOT NULL, ACTIVO o RETIRADO | Estado |
| modalidad | VARCHAR(10) | NOT NULL, ENVASADO o GRANEL | Modalidad estable |

La modalidad no puede cambiar una vez creado el producto; lo impide el trigger
`impedir_cambio_modalidad_producto`.

En Java, `Producto` delega el cálculo en `ModalidadVenta`. Las clases
`VentaEnvasada` y `VentaGranel` representan cantidades y operaciones propias de
cada modalidad.

## producto_envasado

Guarda la información específica de un producto envasado.

| Campo | Tipo | Restricción | Significado |
|---|---|---|---|
| id | INTEGER | PK, AUTOINCREMENT | Identificador técnico |
| id_producto | INTEGER | NOT NULL, UNIQUE, FK | Producto |
| formato_envase | VARCHAR(100) | NOT NULL | Formato o tamaño |

El producto referenciado debe tener modalidad `ENVASADO`. Los triggers
`validar_producto_envasado` y `validar_actualizacion_producto_envasado`
protegen las inserciones y actualizaciones.

## producto_granel

Guarda la precisión propia de un producto vendido a granel.

| Campo | Tipo | Restricción | Significado |
|---|---|---|---|
| id | INTEGER | PK, AUTOINCREMENT | Identificador técnico |
| id_producto | INTEGER | NOT NULL, UNIQUE, FK | Producto |
| decimales_pesada | INTEGER | NOT NULL, CHECK entre 0 y 6 | Decimales permitidos |

El producto referenciado debe tener modalidad `GRANEL`. Los triggers
`validar_producto_granel` y `validar_actualizacion_producto_granel`
protegen las inserciones y actualizaciones.

## historial_precio_producto

Conserva los cambios reales de precio.

| Campo | Tipo | Restricción | Significado |
|---|---|---|---|
| id | INTEGER | PK, AUTOINCREMENT | Identificador técnico |
| id_producto | INTEGER | Opcional, FK | Producto modificado |
| referencia_producto | VARCHAR(30) | NOT NULL | Referencia histórica |
| precio_anterior | REAL | NOT NULL, CHECK | Precio anterior |
| precio_nuevo | REAL | NOT NULL, CHECK | Precio nuevo |
| fecha_hora | TEXT | NOT NULL, UTC | Momento del cambio |

La inserción la realiza `registrar_cambio_precio_producto`. Solo se crea una
entrada cuando `precio_venta` cambia realmente. Si se elimina el producto,
`id_producto` pasa a `NULL` y se conserva la referencia comercial y los precios
históricos. Al deshacer una transacción desaparece la entrada creada por ella.

## proveedor

Guarda las empresas que suministran productos.

| Campo | Tipo | Restricción | Significado |
|---|---|---|---|
| id | INTEGER | PK, AUTOINCREMENT | Identificador técnico |
| codigo | VARCHAR(30) | NOT NULL, UNIQUE | Código comercial |
| identificacion_fiscal | VARCHAR(30) | NOT NULL, UNIQUE | Identificación fiscal |
| razon_social | VARCHAR(150) | NOT NULL | Razón social |
| telefono | VARCHAR(20) | Opcional | Teléfono |
| correo_electronico | VARCHAR(120) | Opcional | Correo |

## suministro

Representa el acuerdo asociativo entre un producto y un proveedor.

| Campo | Tipo | Restricción | Significado |
|---|---|---|---|
| id | INTEGER | PK, AUTOINCREMENT | Identificador técnico |
| id_producto | INTEGER | NOT NULL, FK | Producto |
| id_proveedor | INTEGER | NOT NULL, FK | Proveedor |
| referencia_proveedor | VARCHAR(50) | NOT NULL | Referencia del proveedor |
| precio_compra | REAL | NOT NULL, CHECK > 0 y dos decimales | Precio acordado |
| plazo_entrega_dias | INTEGER | NOT NULL, CHECK > 0 | Plazo habitual |

Las combinaciones `(id_producto, id_proveedor)` y
`(id_proveedor, referencia_proveedor)` son únicas. Los triggers impiden dejar
sin acuerdos al último proveedor o al último producto asociado.

## campana

Contiene las campañas promocionales.

| Campo | Tipo | Restricción | Significado |
|---|---|---|---|
| id | INTEGER | PK, AUTOINCREMENT | Identificador técnico |
| codigo | VARCHAR(30) | NOT NULL, UNIQUE | Código comercial |
| nombre | VARCHAR(150) | NOT NULL | Nombre |
| descripcion | TEXT | NOT NULL | Descripción |
| fecha_inicio | DATE | NOT NULL | Inicio |
| fecha_fin | DATE | NOT NULL, posterior o igual al inicio | Fin |

Una campaña puede no tener participantes.

## participacion_campana

Es la tabla asociativa entre campañas y clientes.

| Campo | Tipo | Restricción | Significado |
|---|---|---|---|
| id | INTEGER | PK, AUTOINCREMENT | Identificador técnico |
| id_campana | INTEGER | NOT NULL, FK | Campaña |
| id_cliente | INTEGER | NOT NULL, FK | Cliente |
| fecha_inscripcion | DATE | NOT NULL | Fecha de inscripción |

La combinación `(id_campana, id_cliente)` es única e impide asociaciones
repetidas. Ambos borrados utilizan `ON DELETE CASCADE`.

## venta

Representa un ticket de tienda.

| Campo | Tipo | Restricción | Significado |
|---|---|---|---|
| id | INTEGER | PK, AUTOINCREMENT | Identificador técnico |
| referencia_ticket | VARCHAR(30) | NOT NULL, UNIQUE | Referencia comercial |
| fecha_hora | TEXT | NOT NULL | Fecha y hora |
| id_estacion | INTEGER | NOT NULL, FK | Estación |
| id_empleado | INTEGER | NOT NULL, FK | Empleado que realiza la venta |
| id_cliente | INTEGER | Opcional, FK | Cliente registrado |
| estado_pago | VARCHAR(20) | NOT NULL, PENDIENTE_COBRO o PAGADA | Estado |

`id_cliente` puede ser `NULL` para una venta anónima. Los cambios posteriores
del estado y el cálculo acumulado de pagos requerirán una operación JDBC
transaccional.

## linea_venta

Representa cada producto incluido en una venta.

| Campo | Tipo | Restricción | Significado |
|---|---|---|---|
| id | INTEGER | PK, AUTOINCREMENT | Identificador técnico |
| id_venta | INTEGER | NOT NULL, FK | Venta |
| numero_orden | INTEGER | NOT NULL, CHECK > 0 | Orden dentro del ticket |
| id_producto | INTEGER | NOT NULL, FK | Producto |
| cantidad | REAL | NOT NULL, CHECK > 0 | Cantidad vendida |
| precio_aplicado | REAL | NOT NULL, CHECK > 0 y dos decimales | Precio conservado |
| importe | REAL | NOT NULL, CHECK > 0 y dos decimales | Importe de la línea |

La combinación `(id_venta, numero_orden)` impide repetir una posición.
`precio_aplicado` se conserva para que las devoluciones utilicen el precio de
compra aunque el catálogo cambie posteriormente.

## pagos

Esta tabla sirve tanto para los pagos de repostaje antiguos como para los cobros
de ventas de tienda.

| Campo | Tipo | Restricción | Significado |
|---|---|---|---|
| id | INTEGER | PK, AUTOINCREMENT | Identificador técnico |
| id_cliente | INTEGER | Opcional, FK | Cliente del repostaje |
| fecha | DATE | NOT NULL | Fecha del pago |
| importe | REAL | NOT NULL, CHECK > 0 | Importe |
| litros | REAL | Solo repostaje | Litros |
| combustible | VARCHAR(50) | Solo repostaje | Combustible |
| id_venta | INTEGER | Solo venta de tienda, FK | Venta pagada |
| hora | TEXT | Solo venta de tienda | Hora del cobro |
| medio_pago | VARCHAR(30) | Solo venta de tienda | Medio de cobro |

Los dos tipos de pago están separados por un `CHECK`: el repostaje exige cliente,
litros y combustible; el cobro de tienda exige venta, hora y medio de pago.

## devolucion

Registra una devolución sobre una línea de una venta pagada.

| Campo | Tipo | Restricción | Significado |
|---|---|---|---|
| id | INTEGER | PK, AUTOINCREMENT | Identificador técnico |
| id_linea_venta | INTEGER | NOT NULL, FK | Línea original |
| cantidad | REAL | NOT NULL, CHECK > 0 | Cantidad devuelta |
| motivo | TEXT | NOT NULL | Motivo |
| fecha_hora | TEXT | NOT NULL | Fecha y hora |
| id_empleado | INTEGER | NOT NULL, FK | Empleado que registra |
| importe_reintegrado | REAL | NOT NULL, CHECK > 0 y dos decimales | Importe devuelto |
| apta_reventa | INTEGER | NOT NULL, 0 o 1 | Si puede volver a venta |

Los triggers garantizan que:

- la devolución pertenece a una venta pagada;
- la cantidad respeta la modalidad envasada o a granel;
- el importe coincide con el precio aplicado en la línea;
- cantidad e importe acumulados no superan la compra original;
- la devolución no pueda modificarse ni eliminarse.

La comprobación acumulada y las operaciones simultáneas deberán protegerse
también mediante transacciones en la implementación JDBC.

## incidencia

Representa una incidencia abierta por una estación.

| Campo | Tipo | Restricción | Significado |
|---|---|---|---|
| id | INTEGER | PK, AUTOINCREMENT | Identificador técnico |
| referencia | VARCHAR(30) | NOT NULL, UNIQUE | Referencia comercial |
| descripcion | TEXT | NOT NULL | Descripción |
| fecha_apertura | DATE | NOT NULL | Fecha de apertura |
| hora_apertura | TEXT | NOT NULL | Hora de apertura |
| estado | VARCHAR(20) | NOT NULL, CHECK | Estado actual |
| id_estacion | INTEGER | NOT NULL, FK | Estación |
| id_empleado_responsable | INTEGER | Opcional, FK | Responsable actual |

El responsable puede estar sin asignar. Los triggers impiden asignar un empleado
de otra estación y impiden mover de estación a un empleado que tenga
incidencias asignadas.

## Relaciones principales

```text
estacion 1 ── 1 configuracion_facturacion
estacion 1 ── * surtidor
estacion 1 ── * empleado
empleado 1 ── * empleado_funcion
empleado 1 ── * empleado como supervisor

cliente 1 ── 0/1 tarjeta_fidelizacion
cliente 1 ── * participacion_campana ── * campana

producto 1 ── 0/1 producto_envasado
producto 1 ── 0/1 producto_granel
producto 1 ── * suministro ── * proveedor
producto 1 ── * historial_precio_producto

venta 1 ── * linea_venta ── 1 producto
venta 1 ── * pagos
linea_venta 1 ── * devolucion
estacion 1 ── * venta
empleado 1 ── * venta
cliente 0/1 ── * venta

estacion 1 ── * incidencia
empleado 0/1 ── * incidencia
```

## Reglas garantizadas por restricciones o triggers

| Regla | Mecanismo actual |
|---|---|
| Identidad técnica y referencias comerciales únicas | Claves primarias y `UNIQUE` |
| Existencia de registros relacionados | Claves foráneas |
| Último surtidor protegido | Trigger |
| Modalidad de producto estable | Trigger |
| Datos específicos de envasado y granel | Tablas propias y triggers |
| Último acuerdo de proveedor o producto protegido | Triggers |
| Devolución sobre venta pagada | Trigger |
| Cantidad válida según modalidad | Trigger |
| Importe de devolución según precio aplicado | Trigger |
| Devolución acumulada dentro del original | Trigger |
| Devoluciones no modificables ni eliminables | Triggers |
| Responsable de incidencia de la misma estación | Triggers |
| Cambios reales de precio registrados | Trigger |
| Historial preservado tras borrar un producto | `ON DELETE SET NULL` |

## Reglas pendientes en la siguiente fase

Las siguientes reglas afectan a varios registros o dependen de operaciones
conjuntas. No deben presentarse como garantizadas por el esquema actual.

| Regla pendiente | Tratamiento futuro |
|---|---|
| Ciclos de supervisión indirectos | Consultar recursivamente antes de actualizar `id_supervisor` y confirmar dentro de una transacción |
| Periodos solapados de una función | Consultar las asignaciones del empleado y tipo antes del alta o actualización |
| Altas conjuntas de estación/configuración/surtidores | Ejecutar varias inserciones dentro de una misma transacción |
| Altas conjuntas de proveedor/suministros | Insertar primero el proveedor y después sus suministros dentro de una transacción |
| Pago acumulado y cierre de una venta | Sumar los pagos existentes antes de cambiar `PENDIENTE_COBRO` a `PAGADA` |
| Devoluciones simultáneas | Recalcular cantidad e importe acumulados dentro de una transacción bloqueada |
| Líneas modificadas después de cerrar una venta | Bloquear o rechazar cambios sobre una venta con estado `PAGADA` |
| Operaciones simultáneas sobre surtidores y suministros | Usar transacciones JDBC y comprobación inmediata de las filas relacionadas |

## Correspondencia Java y persistencia

Las clases Java del modelo no ejecutan SQL ni abren conexiones. La persistencia
JDBC se incorporará después y debe mantener estas asociaciones:

- `Estacion`, `ConfiguracionFacturacion` y `Surtidor`.
- `Empleado` y `EmpleadoFuncion` con sus subclases.
- `Cliente` y `TarjetaFidelizacion`.
- `Producto`, `ModalidadVenta`, `VentaEnvasada` y `VentaGranel`.
- `Proveedor` y `Suministro`.
- `Campana` y `ParticipacionCampana`.
- `Venta`, `LineaVenta` y `Pagos`.
- `Devolucion` e `Incidencia`.
- `Pagos` conserva de forma compatible el modelo histórico de repostajes y se
  amplía para cobros de venta.
