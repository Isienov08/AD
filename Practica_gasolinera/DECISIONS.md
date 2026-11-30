# DECISIONES DE DISEÑO
En este documento se podra ir viendo la toma de decisiones y la explicacion de cada una.

---

#### 27/11/2026 - Configuracion de facturacion en una tabla propia
Se representa la configuracion de facturacion en configuracion_facturacion, separada de estacion. Cada estacion tiene como mucho una configuracion mediante id_estacion UNIQUE. Al borrar una estacion, su configuracion se elimina en cascada con ON DELETE CASCADE.

#### 27/11/2026 - Proteccion del ultimo surtidor
Se valida la eliminacion del ultimo surtidor en Java y en SQLite. En Java se dara un mensaje claro antes de intentar la operacion; el trigger impedir_eliminar_ultimo_surtidor impide el borrado directamente en la base de datos si la estacion solo tiene un surtidor.

#### 27/11/2026 - Paquete modelo para todas las entidades
Se crea el paquete modelo para contener todas las entidades del proyecto: Cliente y Pagos, que ya existian, y las nuevas entidades que se iran incorporando. De esta forma, todas las clases que representan datos del dominio quedan agrupadas y separadas de la logica de la aplicacion y del acceso a ficheros o base de datos.

#### 27/11/2026 - Clases Java de estacion, configuracion y surtidor
Las entidades Estacion, ConfiguracionFacturacion y Surtidor se representan con clases Java independientes en el paquete modelo. Cada clase contiene atributos que coinciden con su tabla SQLite, getters y setters validados, un constructor y el formato FORMATO para mostrar los datos en consola.

#### 30/11/2026 - Funciones e historial del empleado en una tabla
Empleado representa a la persona y empleado_funcion representa cada periodo en que desempeña una funcion, con sus fechas y condiciones. empleado_funcion guardara el tipo de funcion y los datos especificos de cajero, expendedor, responsable de tienda o jefe de estacion; no habra tablas fisicas separadas para esos subtipos. Cada asignacion tendra exactamente un tipo, mientras que un empleado podra tener varias asignaciones simultaneas o ninguna, y podra volver a una funcion con una nueva asignacion sin alterar el historial. Las reglas se validaran tanto en Java como en SQLite mediante triggers.

#### 30/11/2026 - Jerarquia Java para funciones del empleado
En Java, EmpleadoFuncion es una clase abstracta con los datos comunes de cada asignacion y Cajero, Expendedor, ResponsableTienda y JefeEstacion son sus subclases, cada una con sus datos propios. Empleado conserva los datos personales, telefono y correo electronico, su estacion actual y el supervisor opcional. En SQLite, las asignaciones se guardaran en una sola tabla con el tipo de funcion y los campos especificos.

#### 30/11/2026 - No registrar al cliente ocasional como entidad
No se creara una entidad para las personas que compran sin registrarse. La venta se conservara y podrá no estar asociada a un cliente registrado, tal como indica el enunciado.

#### 30/11/2026 - Tarjeta de fidelizacion con titular opcional
TarjetaFidelizacion representa una tarjeta con numero unico, fecha de emision y una asociacion opcional con el ID de Cliente. El numero se guarda como texto para conservar posibles ceros iniciales. La tabla tarjeta_fidelizacion admite tarjetas sin asignar y usa id_cliente UNIQUE para impedir que un cliente tenga dos tarjetas simultaneamente. La clase ofrece operaciones para asignar y desasignar el titular junto con su fecha; no se modifica Cliente porque su ID existente sirve como referencia.

#### 30/11/2026 - Modalidades de producto mediante composicion
Producto contiene una ModalidadVenta, que implementan VentaEnvasada y VentaGranel. Cada modalidad valida sus cantidades y calcula el importe con sus propias reglas; Producto delega esas operaciones en la modalidad que tiene asignada.

#### 30/11/2026 - Acuerdo proveedor-producto con entidad asociativa
Proveedor representa al proveedor con codigo, identificacion fiscal, razon social y datos de contacto opcionales. Suministro representa el acuerdo vigente entre un proveedor y un producto mediante sus IDs tecnicos y contiene la referencia del proveedor, el precio de compra y el plazo de entrega. La tabla permite varios proveedores por producto y varios productos por proveedor, impidiendo acuerdos repetidos. Los triggers impiden eliminar el ultimo acuerdo de un proveedor o de un producto.

#### 30/11/2026 - Campañas y participaciones con una tabla asociativa
Campana representa una promoción y ParticipacionCampana la relación entre una campaña y un cliente. Así, una campaña puede tener varios clientes y un cliente puede participar en varias campañas. La participación conserva su fecha de inscripción.

#### 30/11/2026 - Ventas y pagos de tienda ampliados en el modelo existente
Venta representa una compra de tienda y LineaVenta los productos incluidos en ella. Cada línea conserva el precio aplicado en el momento de la compra, aunque el precio del producto cambie posteriormente. Pagos mantiene los pagos de repostaje y también representa los pagos de las ventas de tienda.

#### 30/11/2026 - Devoluciones ligadas a una linea pagada
Devolucion se relaciona con una LineaVenta concreta para identificar qué producto y cantidad se devuelve. El importe reintegrado se basa en el precio aplicado en la compra original, no en el precio actual del producto. Cada devolución conserva sus datos para mantener el historial de la operación.

#### 30/11/2026 - Incidencias y responsable actual
Incidencia representa una incidencia abierta en una estacion y conserva su referencia, descripcion, fecha y hora de apertura y estado. El responsable actual es opcional y se guarda mediante id_empleado_responsable. Un empleado puede no tener incidencias o puede ser responsable de varias. La asignacion debe pertenecer a la misma estacion y se valida mediante triggers SQL y setters Java.

#### 30/11/2026 - Historial automatico de cambios de precio en SQLite
El trigger registrar_cambio_precio_producto crea una entrada solo cuando cambia realmente el precio. Se conservan el precio anterior, el nuevo, la fecha y hora UTC y la referencia comercial del producto. La referencia al producto es opcional y se pone a NULL al eliminarlo, de modo que el historial permanece identificable. En esta fase se mantiene SQLite, aunque el enunciado exige MySQL/InnoDB para este comportamiento.

#### 30/11/2026 - Supervisión actual de empleados
Empleado guarda en id_supervisor al único supervisor actual de una persona. El valor es opcional y referencia a otro empleado, de modo que varias personas pueden depender del mismo supervisor y una persona puede no tener ninguno. Java impide asignarse a uno mismo y SQLite impide que id_supervisor sea igual a id con una restricción CHECK. Detectar y impedir relaciones indirectas circulares quedará para la siguiente fase, cuando exista lógica completa de persistencia y consulta del conjunto de empleados.

#### 30/11/2026 - Periodos independientes para las funciones
empleado_funcion guarda una asignación por empleado y tipo de función, con su fecha de inicio, su fecha de fin opcional y sus condiciones específicas. Una asignación puede estar activa sin fecha de fin y una persona puede recuperarla después creando un nuevo registro. Las restricciones SQLite obligan a que fecha_fin no sea anterior a fecha_inicio y a que cada tipo tenga únicamente sus campos específicos informados. La implementación completa de periodos solapados se realizará en la siguiente fase con una consulta sobre las asignaciones del mismo empleado y tipo.

#### 30/11/2026 - Pagos parciales y estado de la venta
Pagos conserva los cobros anteriores y añade las relaciones id_venta, hora y medio_pago. Los registros antiguos de repostaje mantienen id_venta, hora y medio_pago nulos, mientras que un cobro de tienda usa id_venta y guarda los datos nuevos sin conservar litros ni combustible. La clase Venta mantiene PENDIENTE_COBRO hasta que el importe acumulado iguale el importe calculado por sus líneas; un pago que supere el importe no se acepta. El estado y la suma de pagos completos se cerrarán en conjunto en la siguiente fase.

#### 30/11/2026 - Restricciones acumuladas de devoluciones
Una Devolucion solo se puede registrar sobre una linea de una venta con estado PAGADA. SQLite comprueba la modalidad, calcula el reintegro con el precio aplicado de la línea y impide que cantidades o importes acumulados superen la compra original. Las devoluciones no pueden modificarse ni eliminarse después de registrarse. Las operaciones simultáneas seguirán necesitando una comprobación transaccional completa en la siguiente fase.

#### 30/11/2026 - Cambios pendientes para la siguiente fase
Los ciclos de supervisión, los periodos solapados de una misma función y las devoluciones acumuladas no pueden quedar garantizados únicamente por claves foráneas o valores únicos. Se abordarán mediante operaciones transaccionales, consultas sobre el conjunto relacionado y validaciones Java antes de confirmar el alta o el cambio. Las altas conjuntas de estación y configuración, surtidores, proveedores y suministros también se confirmarán como una sola operación cuando se implemente la persistencia completa.

#### 30/11/2026 - Diseño actual de base de datos en SQLite
La práctica usa SQLite como persistencia local disponible para desarrollar y probar el modelo relacional. Los datos y triggers se expresan en 01-esquema.sql y 02-datos.sql; las referencias y restricciones tienen el significado indicado por el enunciado. La migración definitiva a MySQL/InnoDB queda pendiente, pero el trigger obligatorio de cambios de precio deberá conservar su semántica también dentro de las transacciones MySQL.

#### 30/11/2026 - Scripts SQL separados por responsabilidad
Los scripts se reorganizan en cuatro archivos con nombres de ejecución predecible: 01_esquema.sql contiene las tablas y restricciones, 02_triggers.sql contiene las reglas automáticas, 03_datos.sql carga ejemplos coherentes y 04_comprobaciones.sql consulta y verifica el diseño. Se separan así la creación inicial de las comprobaciones deliberadamente incorrectas o que generan cambios temporales.

#### 30/11/2026 - Operaciones futuras JDBC documentadas
Se eligen tres operaciones para la siguiente fase: alta conjunta de estación con su configuración y surtidores, registro de una venta con líneas y cobros, y registro de una devolución parcial acumulada. Se describen en OPERACIONES_FUTURAS_JDBC.md con sus datos de entrada, secuencia JDBC y reglas que deben respetar. No se implementan métodos JDBC en esta fase.

#### 30/11/2026 - Auditoría de intervenciones de IA
Se documentan cuatro casos reales en AUDITORIA_IA.md y AUDITORIA_IA.odt: dos intervenciones correctas (jerarquía de funciones del empleado y trigger de historial de precios) y dos incorrectas (claves primarias compuestas en tres tablas y cabecera de pagos desajustada tras ampliar el formato). Los dos errores se corrigieron después y se comprobaron; el detalle está en la entrada siguiente.

#### 30/11/2026 - Corrección de claves compuestas y cabecera de pagos
Las tablas producto_envasado, producto_granel y participacion_campana pasan a tener un id entero autoincremental como clave primaria, y sus claves anteriores quedan como UNIQUE. ParticipacionCampana incorpora su id en Java. La cabecera de listaPagos se ajusta a las nueve columnas de Pagos.FORMATO. Los cuatro scripts SQL se validaron sobre una base SQLite vacía en memoria y el proyecto compila con javac sin errores.
