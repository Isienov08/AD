# Operaciones futuras mediante JDBC

## 1. Alcance

Este documento describe tres operaciones que se implementarán en la siguiente fase con JDBC. No se implementan ahora: el enunciado de la Fase 1 pide preparar el modelo, el esquema y las comprobaciones, y deja las operaciones de persistencia para después.

Las tres operaciones se han elegido porque cubren las reglas que el diseño actual no puede garantizar con una sola clave foránea o un solo `UNIQUE`:

1. Alta conjunta de estación, configuración de facturación y surtidores.
2. Registro de una venta con sus líneas, sus cobros y el cierre del estado de pago.
3. Registro de una devolución parcial acumulada sobre una línea de venta.

El objetivo final es MySQL/InnoDB. Mientras el prototipo siga en SQLite, se indican las diferencias que afectan a la implementación.

## 2. Convenciones comunes

- Las operaciones van en la capa de persistencia (`bbdd.GestorBBDD` o una clase `bbdd.Gestor...JDBC`). Las clases de `modelo` no abren conexiones ni ejecutan SQL.
- Se usa `PreparedStatement` con parámetros `?`. No se concatenan valores en el SQL.
- Los identificadores técnicos los genera la base de datos. No se calculan en Java con "último ID + 1".
- Toda operación que escribe en varias tablas se ejecuta dentro de una transacción.
- Si una comprobación o una inserción falla, se deshace todo con `rollback`.
- Los mensajes de error se muestran al usuario con `System.out` o `System.err`; la operación lanza una excepción para que el menú decida qué hacer.
- Para leer una clave generada se usa `Statement.RETURN_GENERATED_KEYS` y `getGeneratedKeys()`. Funciona en MySQL y en el driver SQLite.

Patrón común de transacción:

```java
try (Connection conexion = ConexionBBDD.getConexion()) {
    // Desactivamos el guardado automático: nada se confirma hasta commit().
    conexion.setAutoCommit(false);
    try {
        // Aquí van las comprobaciones y las inserciones.
        conexion.commit();
    } catch (SQLException error) {
        // Si algo falla, se deshace todo lo escrito en esta transacción.
        conexion.rollback();
        throw error;
    } finally {
        // Dejamos la conexión como estaba antes de devolverla.
        conexion.setAutoCommit(true);
    }
}
```

## 3. Resumen

| Nº | Operación | Tablas principales | Regla pendiente que resuelve |
|---|---|---|---|
| 1 | `altaEstacionCompleta` | `estacion`, `configuracion_facturacion`, `surtidor` | Alta conjunta y estación sin ficha o sin surtidores |
| 2 | `registrarVentaConCobros` | `venta`, `linea_venta`, `pagos`, `producto` | Venta sin líneas, importe calculado y cierre `PAGADA` |
| 3 | `registrarDevolucionParcial` | `devolucion`, `linea_venta`, `producto`, `venta` | Devoluciones acumuladas y operaciones simultáneas |

## 4. Operación 1: alta completa de una estación

### 4.1. Objetivo

Dar de alta una estación, su única ficha de configuración de facturación y al menos un surtidor como una sola operación. Si falla cualquier paso, no debe quedar una estación a medias.

### 4.2. Datos de entrada

Se pueden agrupar en clases sencillas de entrada. Los nombres coinciden con los del modelo y con los de las tablas.

| Dato | Tipo Java | Obligatorio | Validación |
|---|---|---|---|
| `codigo` de estación | `String` | Sí | No vacío, único en la empresa |
| `nombre` | `String` | Sí | No vacío |
| `direccion` | `String` | Sí | No vacía |
| `telefono` | `String` | Sí | No vacío |
| `fechaApertura` | `LocalDate` | Sí | No nula |
| `codigoConfiguracion` | `String` | Sí | No vacío, único |
| `serie` | `String` | Sí | No vacía |
| `siguienteNumero` | `int` | Sí | Mayor que 0 |
| `textoPie` | `String` | Sí | No vacío |
| `surtidores` | `List<DatosSurtidor>` | Sí | Al menos uno |
| `codigo` de surtidor | `String` | Sí | No vacío, único en la empresa |
| `numeroVisible` | `int` | Sí | Mayor que 0, único dentro de la estación |
| `combustible` | `String` | Sí | No vacío |
| `estado` | `String` | Sí | `OPERATIVO`, `AVERIA` o `FUERA_SERVICIO` |

Firma propuesta:

```java
public int altaEstacionCompleta(DatosAltaEstacion alta) throws SQLException
```

Devuelve el `id` generado de la estación.

### 4.3. Secuencia JDBC

1. Comprobar en Java que la lista de surtidores no es nula ni está vacía. Si está vacía, lanzar `IllegalArgumentException` antes de abrir la transacción.
2. Abrir la conexión y desactivar el autoguardado.
3. Insertar la estación y recuperar su `id`.
4. Insertar la configuración usando ese `id`.
5. Recorrer los surtidores e insertarlos uno a uno con el mismo `id`.
6. Confirmar con `commit`.
7. Si algo falla, `rollback` y devolver el error.

SQL de apoyo:

```sql
INSERT INTO estacion (codigo, nombre, direccion, telefono, fecha_apertura)
VALUES (?, ?, ?, ?, ?);

INSERT INTO configuracion_facturacion
    (id_estacion, codigo_configuracion, serie, siguiente_numero, texto_pie)
VALUES (?, ?, ?, ?, ?);

INSERT INTO surtidor
    (id_estacion, codigo, numero_visible, combustible, estado)
VALUES (?, ?, ?, ?, ?);
```

Lectura del identificador generado:

```java
PreparedStatement ps = conexion.prepareStatement(SQL_ESTACION,
        Statement.RETURN_GENERATED_KEYS);
// ... asignar los parámetros ...
ps.executeUpdate();
try (ResultSet claves = ps.getGeneratedKeys()) {
    if (!claves.next()) {
        throw new SQLException("La base de datos no devolvió el id de la estación.");
    }
    idEstacion = claves.getInt(1);
}
```

### 4.4. Reglas que debe respetar

| Regla | Dónde se garantiza | Qué hace la operación |
|---|---|---|
| Código de estación único | `UNIQUE` en `estacion.codigo` | Comprueba antes para dar un mensaje claro; si falla, `rollback` |
| Código de configuración único | `UNIQUE` en `configuracion_facturacion.codigo_configuracion` | Igual |
| Una configuración por estación | `UNIQUE` en `configuracion_facturacion.id_estacion` | Inserta exactamente una |
| Al menos un surtidor | Java | Rechaza la lista vacía antes de escribir |
| Código de surtidor único en la empresa | `UNIQUE` en `surtidor.codigo` | `rollback` si se repite |
| Número visible único por estación | `UNIQUE (id_estacion, numero_visible)` | `rollback` si se repite |
| El número visible puede repetirse en otra estación | La clave anterior incluye `id_estacion` | No lo impide |
| La estación debe existir para su ficha y sus surtidores | Claves foráneas | Se inserta primero la estación |
| `siguiente_numero` mayor que 0 | `CHECK` | También se valida en Java |
| Estado de servicio cerrado | Java | Lista de valores permitidos; se puede añadir un `CHECK` en una migración |
| Alta completa o nada | Transacción | `commit` solo si terminan las tres tablas |
| No dejar una estación sin ficha | La operación inserta siempre las dos | Otras rutas de alta no deben existir |

### 4.5. Errores esperados

- Estación sin surtidores: `IllegalArgumentException` antes de abrir la conexión.
- Código de estación repetido: error de integridad, `rollback`, mensaje "Ya existe una estación con ese código".
- Código de configuración repetido: error de integridad, `rollback`.
- Número visible repetido en la misma estación: error de integridad, `rollback`.
- Cualquier error inesperado: `rollback` y propagar la `SQLException`.

### 4.6. Pruebas de aceptación

1. Alta correcta con dos surtidores: se crean una estación, una configuración y dos surtidores con el mismo `id_estacion`.
2. Alta con código de estación repetido: no queda ninguna fila nueva.
3. Alta con lista de surtidores vacía: se rechaza antes de escribir.
4. Alta con dos surtidores y el mismo `numeroVisible` en la misma estación: no queda ninguna fila nueva.
5. Alta con el mismo `numeroVisible` en dos estaciones distintas: se acepta.

## 5. Operación 2: registrar una venta con líneas y cobros

### 5.1. Objetivo

Registrar una venta de tienda con al menos una línea, calcular el importe de cada línea con el precio del producto en ese momento, guardar los cobros recibidos y dejar la venta en `PENDIENTE_COBRO` o `PAGADA` según la suma.

### 5.2. Datos de entrada

| Dato | Tipo Java | Obligatorio | Validación |
|---|---|---|---|
| `referenciaTicket` | `String` | Sí | No vacía, única en la empresa |
| `fechaHora` | `LocalDateTime` | Sí | No nula |
| `idEstacion` | `int` | Sí | Mayor que 0 y existente |
| `idEmpleado` | `int` | Sí | Mayor que 0 y existente |
| `idCliente` | `Integer` | No | Si no es nulo, debe existir; `null` = venta anónima |
| `lineas` | `List<DatosLineaVenta>` | Sí | Al menos una |
| `idProducto` | `int` | Sí | Existente y `ACTIVO` |
| `cantidad` | `double` | Sí | Mayor que 0 y válida para la modalidad |
| `pagos` | `List<DatosPagoVenta>` | No | Puede estar vacía mientras la venta no esté cobrada |
| `importe` del pago | `double` | Sí | Mayor que 0 y máximo dos decimales |
| `hora` del pago | `LocalTime` | Sí | No nula |
| `medioPago` | `String` | Sí | No vacío |

Firma propuesta:

```java
public int registrarVentaConCobros(DatosVenta venta) throws SQLException
```

Devuelve el `id` generado de la venta.

### 5.3. Secuencia JDBC

1. Comprobar que hay al menos una línea.
2. Abrir la conexión y desactivar el autoguardado.
3. Insertar la venta con `estado_pago = 'PENDIENTE_COBRO'` y recuperar su `id`.
4. Para cada línea, en el orden de la lista:
   - Leer el producto (`precio_venta`, `estado_comercializacion`, `modalidad` y los datos de `producto_envasado` o `producto_granel`).
   - Rechazar el producto si está `RETIRADO`.
   - Construir un `Producto` con su `ModalidadVenta` y usar `validarCantidad` y `calcularImporte`. Así la regla de cálculo no se duplica.
   - Insertar la línea con `numero_orden` 1, 2, 3... y el importe calculado.
   - Acumular el importe de la venta.
5. Insertar los pagos.
6. Sumar los pagos:
   - Si la suma es mayor que el total, lanzar un error y hacer `rollback`.
   - Si la suma es igual al total, actualizar `venta.estado_pago = 'PAGADA'`.
   - Si la suma es menor, dejar `PENDIENTE_COBRO`.
7. Confirmar con `commit`.

SQL de apoyo:

```sql
INSERT INTO venta
    (referencia_ticket, fecha_hora, id_estacion, id_empleado, id_cliente, estado_pago)
VALUES (?, ?, ?, ?, ?, 'PENDIENTE_COBRO');

INSERT INTO linea_venta
    (id_venta, numero_orden, id_producto, cantidad, precio_aplicado, importe)
VALUES (?, ?, ?, ?, ?, ?);

INSERT INTO pagos
    (id_cliente, fecha, importe, litros, combustible, id_venta, hora, medio_pago)
VALUES (?, ?, ?, NULL, NULL, ?, ?, ?);

UPDATE venta SET estado_pago = 'PAGADA' WHERE id = ?;
```

### 5.4. Reglas que debe respetar

| Regla | Dónde se garantiza | Qué hace la operación |
|---|---|---|
| Referencia de ticket única | `UNIQUE` en `venta.referencia_ticket` | Comprueba antes y hace `rollback` si falla |
| Al menos una línea | Java | Rechaza la lista vacía |
| Número de orden único dentro de la venta | `UNIQUE (id_venta, numero_orden)` | Asigna 1..n sin repetir |
| Producto existente | Clave foránea | `rollback` si no existe |
| Producto activo para una venta nueva | Java | Rechaza `RETIRADO` |
| Cantidad válida según modalidad | `Producto` + `ModalidadVenta` en Java | Un envasado exige entero; un granel respeta los decimales |
| Precio de venta mayor que 0 y dos decimales | `CHECK` + Java | Se lee el precio actual |
| Importe de línea = precio aplicado × cantidad, redondeado a 2 decimales | Java | Se guarda el precio aplicado en la línea |
| Cambios posteriores del catálogo no alteran la línea | Se guarda `precio_aplicado` | No se recalcula al leer |
| Importe del pago mayor que 0 y dos decimales | `CHECK` + Java | Se valida antes de insertar |
| La suma de pagos no supera el total | Java | Error y `rollback` |
| `PAGADA` solo si la suma coincide con el total | Java | Actualiza el estado al final |
| Venta anónima | `id_cliente` admite `NULL` | Se permite `idCliente = null` |
| Empleado y estación existentes | Claves foráneas | `rollback` si no existen |
| Venta, líneas y pagos son una sola operación | Transacción | Todo o nada |

### 5.5. Errores esperados

- Venta sin líneas: `IllegalArgumentException`.
- Ticket repetido: error de integridad, `rollback`.
- Producto inexistente o retirado: error, `rollback`.
- Cantidad 1,5 en un producto envasado: `IllegalArgumentException` de la modalidad.
- Cantidad 1,234 en un granel de dos decimales: `IllegalArgumentException`.
- Pago con suma superior al total: error, `rollback`.
- Pago con suma inferior al total: se guarda la venta como `PENDIENTE_COBRO`.

### 5.6. Pruebas de aceptación

1. Venta anónima con dos líneas y sin pagos: queda `PENDIENTE_COBRO`.
2. Venta identificada con tres líneas y dos pagos que suman el total: queda `PAGADA`.
3. Venta con pago parcial: queda `PENDIENTE_COBRO`.
4. Venta con pago que supera el total: no se guarda nada.
5. Venta con cantidad decimal en un envasado: no se guarda nada.
6. Dos ventas con la misma referencia de ticket: la segunda se rechaza.

## 6. Operación 3: registrar una devolución parcial

### 6.1. Objetivo

Registrar la devolución de parte de una línea de una venta pagada, calculando el reintegro con el precio aplicado en la compra y comprobando que la cantidad y el importe acumulados no superan la línea original.

### 6.2. Datos de entrada

| Dato | Tipo Java | Obligatorio | Validación |
|---|---|---|---|
| `idLineaVenta` | `int` | Sí | Mayor que 0 y existente |
| `cantidad` | `double` | Sí | Mayor que 0 y válida para la modalidad |
| `motivo` | `String` | Sí | No vacío |
| `fechaHora` | `LocalDateTime` | Sí | No nula |
| `idEmpleado` | `int` | Sí | Mayor que 0 y existente |
| `aptaReventa` | `boolean` | Sí | Se guarda como 0 o 1 |

El importe no se recibe del usuario: la operación lo calcula con `precio_aplicado × cantidad`, redondeado a dos decimales. Si la interfaz quiere mostrarlo antes, puede calcular una vista previa, pero el valor que se inserta es el calculado por la operación.

Firma propuesta:

```java
public int registrarDevolucionParcial(DatosDevolucion devolucion) throws SQLException
```

Devuelve el `id` generado de la devolución.

### 6.3. Secuencia JDBC

1. Abrir la conexión y desactivar el autoguardado.
2. Leer la línea y su venta con una consulta que bloquee la fila en MySQL (`FOR UPDATE`). En SQLite se usa `BEGIN IMMEDIATE` o se confía en la serialización de la transacción.
3. Comprobar que la venta está `PAGADA`.
4. Construir el `Producto` con su modalidad y validar la cantidad.
5. Calcular el importe con el precio aplicado.
6. Sumar las devoluciones anteriores de esa línea.
7. Comprobar que `cantidadDevuelta + cantidad` no supera la cantidad comprada y que `importeDevuelto + importe` no supera el importe de la línea.
8. Insertar la devolución.
9. Confirmar con `commit`.

Consulta de bloqueo en MySQL:

```sql
SELECT lv.id, lv.cantidad, lv.importe, lv.precio_aplicado, lv.id_venta,
       p.modalidad, pg.decimales_pesada, v.estado_pago
FROM linea_venta lv
JOIN producto p ON p.id = lv.id_producto
LEFT JOIN producto_granel pg ON pg.id_producto = p.id
JOIN venta v ON v.id = lv.id_venta
WHERE lv.id = ?
FOR UPDATE;
```

Suma acumulada:

```sql
SELECT COALESCE(SUM(cantidad), 0) AS cantidad_devuelta,
       COALESCE(SUM(importe_reintegrado), 0) AS importe_devuelto
FROM devolucion
WHERE id_linea_venta = ?;
```

Inserción:

```sql
INSERT INTO devolucion
    (id_linea_venta, cantidad, motivo, fecha_hora, id_empleado,
     importe_reintegrado, apta_reventa)
VALUES (?, ?, ?, ?, ?, ?, ?);
```

### 6.4. Reglas que debe respetar

| Regla | Dónde se garantiza | Qué hace la operación |
|---|---|---|
| La devolución pertenece a una venta pagada | Trigger `validar_venta_pagada_devolucion` + Java | Comprueba antes de insertar |
| La línea existe | Clave foránea + Java | Error si no existe |
| Cantidad mayor que 0 | `CHECK` + Java | Valida antes |
| Cantidad válida según modalidad | Trigger + `Producto` | Entero para envasado; precisión para granel |
| Reintegro = precio aplicado × cantidad, redondeado | Trigger + Java | Calcula y guarda |
| Cantidad acumulada no supera la comprada | Trigger + Java con transacción | Suma las devoluciones anteriores |
| Importe acumulado no supera el de la línea | Trigger + Java con transacción | Suma los reintegros anteriores |
| La devolución no modifica la línea | No se ejecuta `UPDATE` sobre `linea_venta` | La línea queda intacta |
| Las devoluciones no se modifican ni se eliminan | Triggers | No hay operaciones de edición o borrado |
| El empleado existe | Clave foránea | `rollback` si no existe |
| `apta_reventa` es 0 o 1 | `CHECK` | Se convierte desde `boolean` |
| Varias devoluciones simultáneas no se pisan | Transacción + bloqueo | En MySQL, `FOR UPDATE`; en SQLite, transacción serializada |

### 6.5. Errores esperados

- Línea inexistente: error, `rollback`.
- Venta `PENDIENTE_COBRO`: error, `rollback`.
- Cantidad 1,5 en un envasado: error de modalidad.
- Cantidad con más decimales de los permitidos en un granel: error de modalidad.
- Tercera devolución de 1 unidad sobre una línea de 2: el trigger y la comprobación la rechazan.
- Dos devoluciones simultáneas que juntas superan la línea: una debe fallar; el bloqueo evita que las dos pasen.

### 6.6. Pruebas de aceptación

1. Línea de 2 unidades y 17,00 €: dos devoluciones de 1 unidad y 8,50 € se aceptan.
2. Tercera devolución de 1 unidad: se rechaza.
3. Línea a granel de 0,500 kg con dos decimales: una devolución de 0,250 kg se acepta.
4. Línea a granel con una cantidad de 0,1234 kg y dos decimales: se rechaza.
5. Devolución sobre una venta `PENDIENTE_COBRO`: se rechaza.
6. Devolución con importe calculado distinto del precio aplicado: se rechaza.

## 7. Transacciones y concurrencia

- `setAutoCommit(false)` es lo que convierte varias sentencias en una sola unidad.
- `commit()` confirma; `rollback()` deshace.
- El `finally` debe restaurar `setAutoCommit(true)` y cerrar la conexión.
- En MySQL, `SELECT ... FOR UPDATE` bloquea la fila leída hasta el final de la transacción. Es lo que evita que dos devoluciones simultáneas calculen la misma suma.
- En SQLite no existe `FOR UPDATE`. La escritura se serializa; para operaciones críticas se puede abrir la transacción con `BEGIN IMMEDIATE`.
- Los triggers son la última defensa, no la única. La operación debe comprobar antes para dar un mensaje claro y para que la transacción no dependa solo del error del motor.

## 8. Diferencias entre MySQL y SQLite

| Tema | MySQL/InnoDB | SQLite |
|---|---|---|
| Clave autoincremental | `INTEGER PRIMARY KEY AUTO_INCREMENT` | `INTEGER PRIMARY KEY AUTOINCREMENT` |
| Clave generada | `RETURN_GENERATED_KEYS` | `RETURN_GENERATED_KEYS` con el driver SQLite |
| Bloqueo de fila | `SELECT ... FOR UPDATE` | No existe; transacción serializada |
| Importes | `DECIMAL(10,2)` | `REAL` con `CHECK` de redondeo |
| Fecha y hora | `DATETIME` | `TEXT` ISO-8601 |
| Trigger | `DELIMITER`, `NEW` y `OLD` | `CREATE TRIGGER` con `NEW` y `OLD` |
| Rollback del trigger | InnoDB deshace también la entrada histórica | SQLite deshace la transacción completa |

## 9. Qué queda fuera de esta fase

- No se implementan estos métodos todavía: el enunciado pide dejarlos para la siguiente fase.
- No se implementan las bajas del último surtidor o del último acuerdo; ya están protegidas por triggers y se probarán desde JDBC después.
- No se implementan los ciclos de supervisión ni los periodos solapados; se describen en `MODELO_RELACIONAL.md` y se resolverán con consultas y transacciones en la misma fase.
- No se implementan los tests JUnit de estas operaciones; se añadirán junto con los métodos.
