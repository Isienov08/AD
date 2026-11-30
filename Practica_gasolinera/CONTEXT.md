# Contexto del proyecto `Practica_gasolinera`

Aplicación de consola en Java de la asignatura **Acceso a Datos** (DAM2) para
gestionar clientes y pagos de repostajes de una gasolinera. El proyecto ha
evolucionado de ficheros CSV a JSON y ha iniciado el diseño de una ampliación
del dominio y de la persistencia en SQLite.

Este documento describe **únicamente este proyecto**: su estructura, su
funcionalidad, el estado de cada fase y cómo compilarlo y ejecutarlo.

---

## Estructura del proyecto

```
Practica_gasolinera/
├── CONTEXT.md                  ← este documento
├── DECISIONS.md                ← decisiones de diseño tomadas
├── style.md                    ← estilo de código del proyecto
├── Practica_gasolinera.iml
├── src/
│   ├── MainConFicheros.java    ← punto de entrada actual
│   ├── app/                    ← controlador y entrada de usuario
│   ├── modelo/                 ← entidades y jerarquías del dominio
│   ├── practicaConFicheros/    ← CSV, JSON y migración entre formatos
│   └── bbdd/                   ← conexión y gestión SQLite (en curso)
├── sql/
│   ├── 01_esquema.sql          ← tablas y claves del diseño ampliado
│   ├── 02_triggers.sql         ← reglas automáticas y triggers
│   ├── 03_datos.sql            ← datos de ejemplo
│   └── 04_comprobaciones.sql   ← consultas y comprobaciones del diseño
├── cliente.csv / pagos.csv     ← almacenamiento de la Práctica 1
├── cliente.json / pagos.json   ← almacenamiento de la Práctica 2
├── gasolinera.sqlite           ← base de datos SQLite
└── out/                        ← clases compiladas (generado, ignorado por Git)
```

---

## Dominio y funcionalidad

El programa muestra un menú con las opciones `0`–`5`:

1. Dar de alta un cliente.
2. Listar clientes.
3. Buscar clientes (por nombre, teléfono o matrícula).
4. Registrar un pago de repostaje (validando que el cliente exista).
5. Consultar pagos.
**0.** Salir (guarda los datos creados durante la sesión).

**`Cliente`**: `id, nombre, telefono, matricula` (matrícula única y normalizada
a mayúsculas).

**`Pagos`**: `id, idCliente, fecha (LocalDate), importe, litros, combustible`.
Importe y litros deben ser mayores que cero y tener como máximo dos decimales.

Las validaciones están repartidas entre los *setters* de las entidades y los
métodos de `GestorUsuario` (matrícula duplicada, existencia del cliente, formato
de fecha, etc.). Los identificadores se generan en `ControladorMenu` como
"último ID + 1".

La ampliación prepara el modelo de las estaciones, empleados, tarjetas,
productos, proveedores, campañas, ventas, devoluciones e incidencias. Muchas
entidades forman parte del diseño y de su esquema SQL, pero todavía no tienen
todas las operaciones de persistencia o interfaz implementadas.

---

## Evolución / estado

| Fase | Estado | Persistencia |
| --- | --- | --- |
| Práctica 1 | Terminada | `GestorFicherosEnCSV` → `cliente.csv`, `pagos.csv` |
| Práctica 2 | Terminada | `GestorFicherosEnJSON` + `MigraCSVtoJson` → `cliente.json`, `pagos.json` |
| Práctica 3 (BBDD) | **En curso** | Diseño SQLite y entidades Java preparados; `GestorBBDD` aún sin implementar → `gasolinera.sqlite` |
| Ampliación de dominio | **En desarrollo** | Modelo Java ampliado y esquema SQL con datos de ejemplo |

`MainConFicheros` es el arranque actual: si no existen los ficheros JSON,
pregunta al usuario si desea migrar desde CSV; después carga todas las entidades
en listas `List<Object>` y solo escribe al salir los objetos creados en la
sesión.

---

## Arquitectura

| Clase / paquete | Responsabilidad |
| --- | --- |
| `MainConFicheros` | Arranca la app, lanza la migración si hace falta, carga los datos, muestra el menú y guarda al salir. |
| `app.ControladorMenu` | Ejecuta las opciones del menú y genera los IDs automáticos. Conserva las firmas con `List<Object>`. |
| `app.GestorUsuario` | Lectura y validación por consola, búsqueda, validación de matrícula duplicada y de cliente existente, y diálogo de migración (`record Rutas`). |
| `modelo.Cliente`, `modelo.Pagos` | Entidades existentes con validación en *setters* y `toString` con formato de tabla (`FORMATO`). |
| `modelo.Estacion`, `modelo.ConfiguracionFacturacion`, `modelo.Surtidor` | Representan la estación, su configuración y sus surtidores. |
| `modelo.Empleado`, `modelo.EmpleadoFuncion` | Identidad del empleado e historial independiente de sus funciones. |
| `modelo.Cajero`, `modelo.Expendedor`, `modelo.ResponsableTienda`, `modelo.JefeEstacion` | Subclases Java con las condiciones específicas de cada función. |
| `modelo.TarjetaFidelizacion`, `modelo.Campana`, `modelo.ParticipacionCampana` | Fidelización y participación de clientes en campañas. |
| `modelo.Producto`, `modelo.ModalidadVenta` | Producto con modalidad estable delegada en `VentaEnvasada` o `VentaGranel`. |
| `modelo.Proveedor`, `modelo.Suministro` | Proveedor y acuerdo asociativo entre proveedor y producto. |
| `modelo.Venta`, `modelo.LineaVenta`, `modelo.Pagos` | Venta de tienda, líneas con precio aplicado y cobros asociados. |
| `modelo.Devolucion`, `modelo.Incidencia` | Devoluciones de líneas pagadas e incidencias con responsable actual. |
| `practicaConFicheros.GestorFichero` | Interfaz: `guardarEnFichero(Object)` y `leerFichero(): List<Object>`. |
| `practicaConFicheros.GestorFicherosEnCSV` | Acceso a CSV con `Files`; serializadores/deserializadores guardados como `Function`. Detecta el tipo por número de campos (4 = cliente, 6 = pago). |
| `practicaConFicheros.GestorFicherosEnJSON` | Igual con JSON: escribe un array de objetos, uno por línea; lee detectando el tipo por número de campos. Usa `clienteId` en los pagos. |
| `practicaConFicheros.MigraCSVtoJson` | Migración de datos entre CSV y JSON. |
| `bbdd.ConexionBBDD` | Abre `jdbc:sqlite:gasolinera.sqlite`, activa `PRAGMA foreign_keys = ON` en cada conexión y crea las tablas (`inicializarTablas`). Tiene un `main` de prueba de conexión. |
| `bbdd.GestorBBDD` | **En construcción**. Declara `SELECT_CLIENTES`, `SELECT_PAGOS`, `INSERT_CLIENTE` e `INSERT_PAGO`; la idea es gestionar clientes y pagos devolviendo `List<Object>` para no cambiar `ControladorMenu` ni `GestorUsuario`. |

La clave de la arquitectura es que todas las capas comparten `List<Object>` con
instancias de `Cliente` y `Pagos`. Eso permite sustituir el gestor de
persistencia (CSV → JSON → BBDD) sin modificar la lógica del menú ni la entrada
de usuario.

---

## Formatos de datos

### CSV

Sin cabecera, separador `,`, codificación UTF-8 y rutas relativas a la carpeta
del proyecto (se crean automáticamente en el primer arranque):

- `cliente.csv`: `id, nombre, telefono, matricula`
- `pagos.csv`: `id, idCliente, fecha (yyyy-MM-dd), importe, litros, combustible`

Importe y litros usan punto como separador decimal.

### JSON

Un array con un objeto por línea; si no existe, se crea con `[]`:

```text
{"id": 1, "nombre": "Idaira", "telefono": "124578963", "matricula": "1478MNC"}
{"id": 1, "clienteId": 2, "fecha": "2026-10-11", "importe": 15.99, "litros": 45.0, "combustible": "Diesel"}
```

Ojo: en JSON el campo del cliente en un pago se llama `clienteId`, mientras que
en CSV es `idCliente` y en la base de datos `id_cliente`.

### SQLite
Definido en `sql/01_esquema.sql`, `sql/02_triggers.sql` y replicado parcialmente en `ConexionBBDD`:

- `cliente`: datos de cliente identificados por una clave técnica y una referencia
  comercial única.
- `estacion`, `configuracion_facturacion` y `surtidor`: estaciones, ficha única
  de facturación y surtidores asociados.
- `empleado` y `empleado_funcion`: identidad del empleado, adscripción, supervisor
  actual e historial de funciones.
- `tarjeta_fidelizacion`: tarjetas con titular opcional.
- `producto`, `producto_envasado` y `producto_granel`: catálogo y datos propios
  de cada modalidad.
- `historial_precio_producto`: cambios reales de precio registrados por trigger.
- `proveedor` y `suministro`: proveedores y acuerdos con productos.
- `campana` y `participacion_campana`: campañas e inscripciones de clientes.
- `venta`, `linea_venta`, `pagos` y `devolucion`: ventas, cobros y devoluciones.
- `incidencia`: incidencia abierta y responsable actual opcional.
- `PRAGMA foreign_keys = ON` debe activarse en cada conexión nueva.

Las relaciones usan claves técnicas enteras autoincrementales. Las referencias
comerciales conservan restricciones de unicidad. Las reglas complejas se
garantizan con combinaciones únicas, campos CHECK y triggers SQLite; las
operaciones conjuntas y las reglas sobre conjuntos completos se terminarán en
una fase posterior.

---

## Compilación y ejecución

Desde la carpeta `Practica_gasolinera/` (el código usa paquetes, `record` y
*text blocks*; se recomienda JDK 21 o superior):

```
javac -d out src/MainConFicheros.java src/app/*.java src/modelo/*.java src/practicaConFicheros/*.java src/bbdd/*.java
java -cp out MainConFicheros
```

Para ejecutar las clases del paquete `bbdd` hace falta añadir al *classpath* el
driver JDBC de SQLite (`org.xerial:sqlite-jdbc`).

`.idea/`, `out/` y los artefactos generados localmente están ignorados por Git.

---

## Material de referencia

En la carpeta raíz del repositorio están el enunciado en PDF de la Práctica 1 y
`DiagramaClaseV2.drawio`, con el diagrama de clases de la gasolinera.

---

## Seguimiento

- 2026-11-27: Leído el enunciado hasta «El personal y la organización del trabajo»; entidades identificadas: Estación (equivalente a Gasolinera), Surtidor y configuración de facturación.
- 2026-11-30: Preparados el esquema SQLite, los datos de ejemplo y las entidades Java de la ampliación. El modelo incluye estaciones, personal y funciones, clientes y tarjetas, productos y modalidades, proveedores y suministros, campañas, ventas y pagos, devoluciones e incidencias.
- 2026-11-30: Implementados en SQLite los triggers de último surtidor, modalidad de producto, último acuerdo de suministro, devoluciones, responsable de incidencia y cambios de precio.
- 2026-11-30: Separados los scripts SQL en esquema, triggers, datos y comprobaciones. Amplidos los datos de ejemplo con varias estaciones, personal, clientes, campañas, tickets y devoluciones sucesivas.
- Pendiente: implementar `GestorBBDD`, migrar la comunicación JDBC a operaciones completas y completar los controles Java de supervisión, periodos solapados y devoluciones acumuladas.


---

## Dudas

- Pendientes de resolver al continuar: estrategia de transacciones para altas
  conjuntas, detección completa de ciclos de supervisión, periodos solapados y
  operaciones simultáneas sobre devoluciones.
