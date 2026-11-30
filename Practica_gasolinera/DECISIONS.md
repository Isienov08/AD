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

#### 28/11/2026 - Subtipos de asignacion de funcion del empleado
Empleado representa a la persona y empleado_funcion representa cada periodo en que desempeña una funcion, con sus fechas y condiciones. Cajero, Expendedor, ResponsableTienda y JefeEstacion son subtipos de empleado_funcion y contienen los datos especificos de cada funcion. La especializacion de empleado_funcion es total y excluyente: cada asignacion corresponde a una sola funcion. Un empleado puede tener varias asignaciones simultaneas o ninguna, y puede volver a una funcion mediante una nueva asignacion sin alterar su historial.
