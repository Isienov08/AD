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
