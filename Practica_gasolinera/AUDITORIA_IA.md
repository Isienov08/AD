# Auditoría de intervenciones de IA

## 1. Para qué sirve este documento

Este documento reúne cuatro casos concretos en los que la IA intervino en la práctica de la gasolinera. Dos salieron bien y dos salieron mal. Los dos errores se corrigieron después; en cada caso se indica qué se cambió y cómo se comprobó.

No se reproducen conversaciones completas. Las evidencias son archivos del repositorio y comprobaciones que se pueden repetir.

## 2. Caso 1 (bien): funciones del empleado

### Qué pedí

Representar las cuatro funciones del personal (cajero, expendedor, responsable de tienda y jefe de estación) sin crear cuatro tablas casi iguales, conservando el historial de periodos y los datos propios de cada función.

### Qué propuso la IA

En Java, una clase abstracta `EmpleadoFuncion` con los datos comunes y cuatro subclases: `Cajero`, `Expendedor`, `ResponsableTienda` y `JefeEstacion`. En SQLite, una sola tabla `empleado_funcion` con la columna `tipo_funcion` y una restricción `CHECK` que obliga a informar solo los campos de ese tipo.

También propuso que una persona pudiera tener varias asignaciones simultáneas, que pudiera recuperar una función creando una fila nueva y que una asignación pudiera quedar abierta sin fecha de fin.

### Qué acepté o cambié

Acepté la propuesta. Añadí que los ciclos de supervisión y los periodos solapados no se resuelven en esta fase y deben quedar documentados como pendientes.

### Cómo lo verifiqué

- Revisé que la tabla `empleado_funcion` tiene un `CHECK` distinto por cada tipo y que rechaza mezclar campos de dos tipos.
- Revisé que las cuatro subclases existen en `src/modelo` y que comparten la clase abstracta.
- Comprobé en los datos de ejemplo que el empleado 2 tiene dos funciones simultáneas y que el empleado 3 recupera una función después de un periodo cerrado.
- La consulta correspondiente está en `sql/04_comprobaciones.sql`.

### Por qué está bien

Los datos comunes se guardan una sola vez, los datos específicos no se mezclan y el historial no se pierde al cambiar de función. La base de datos y Java aplican la misma idea.

## 3. Caso 2 (bien): trigger del historial de precios

### Qué pedí

Un registro automático de los cambios de precio hecho en la base de datos, no en Java, que guarde el precio anterior, el nuevo y la fecha, y que no genere ruido cuando el precio no cambia.

### Qué propuso la IA

Un trigger `registrar_cambio_precio_producto` de tipo `AFTER UPDATE OF precio_venta`, con la condición `NEW.precio_venta <> OLD.precio_venta`. Inserta en `historial_precio_producto` el identificador, la referencia comercial, el precio anterior, el nuevo y la fecha. La referencia se conserva aunque el producto se elimine después.

### Qué acepté o cambié

Acepté el diseño. La implementación quedó en SQLite porque el proyecto todavía usa SQLite, y anoté en `DECISIONS.md` que la versión MySQL/InnoDB sigue pendiente.

### Cómo lo verifiqué

El bloque de `sql/04_comprobaciones.sql` hace tres pruebas dentro de una transacción:

1. Cambia el precio y comprueba que aparece una entrada nueva.
2. Vuelve a guardar el mismo precio y comprueba que no aparece otra entrada.
3. Cambia solo la descripción y comprueba que tampoco aparece.
4. Deshace el bloque con `ROLLBACK` y comprueba que el precio vuelve al valor original y que el historial no conserva las entradas de prueba.

El resultado esperado está escrito en los comentarios del propio script.

### Por qué está bien

El trigger registra hechos reales, no cualquier `UPDATE`, y la prueba demuestra también que el `ROLLBACK` deja la base de datos como estaba.

### Limitación detectada

La prueba se ejecuta sobre SQLite. La versión MySQL del trigger y su comportamiento dentro de una transacción InnoDB todavía no están demostrados. No se debe presentar esta prueba como si ya cubriera MySQL.

## 4. Caso 3 (mal, corregido): claves primarias compuestas

### Qué pedí

Un modelo relacional en el que todas las tablas, incluidas las de asociación e historial, tuvieran una clave primaria formada por un único entero autoincremental, tal como exige el enunciado.

### Qué hizo la IA

Dejó tres tablas con clave primaria compuesta o con una clave de negocio como clave primaria:

- `producto_envasado`: `id_producto` es la clave primaria.
- `producto_granel`: `id_producto` es la clave primaria.
- `participacion_campana`: la clave primaria es `(id_campana, id_cliente)`.

### Por qué está mal

El enunciado pide expresamente un único entero autoincremental en todas las tablas. Estas tres soluciones mezclan la clave de negocio con la clave técnica y hacen que unas tablas tengan `id` generado y otras no. Además, la clase `ParticipacionCampana` no tiene identificador propio, así que no se corresponde con una tabla que sí debería tenerlo.

### Cómo lo detecté

Comparé `sql/01_esquema.sql` con el apartado del enunciado sobre el modelo relacional. El script se ejecuta sin errores, pero eso no demuestra que cumpla el requisito: es el ejemplo de que "funciona" no es lo mismo que "es correcto".

### Corrección aplicada

Se añadió `id INTEGER PRIMARY KEY AUTOINCREMENT` a `producto_envasado`, `producto_granel` y `participacion_campana`. La antigua clave pasó a `UNIQUE`: `id_producto` en las dos tablas de producto y `(id_campana, id_cliente)` en la participación. En Java, `ParticipacionCampana` incorporó su `id`, su getter, su setter validado y el `id` en el `FORMATO` y en `toString`. También se actualizó el diccionario de `MODELO_RELACIONAL.md` y el comentario de la prueba de clave duplicada de `04_comprobaciones.sql`.

### Cómo se comprobó la corrección

Se ejecutaron los cuatro scripts sobre una base SQLite vacía en memoria. El esquema, los triggers y los datos se cargan sin errores, y la inserción repetida de la campaña 1 con el cliente 1 sigue fallando, ahora por la restricción `UNIQUE`. La comprobación en memoria no modifica la base de datos del proyecto.

### Lección

Antes de aceptar un script hay que contrastarlo con el enunciado, no solo ejecutarlo. Una clave compuesta puede ser válida en otro diseño, pero aquí incumple una regla explícita.

## 5. Caso 4 (mal, corregido): formato de la lista de pagos

### Qué pedí

Ampliar `Pagos` para representar también los cobros de la tienda, añadiendo la venta, la hora y el medio de pago, sin romper la consulta de pagos que ya existía.

### Qué hizo la IA

Amplió la constante `Pagos.FORMATO` de 6 a 9 columnas y añadió los campos y un constructor nuevo. Sin embargo, la cabecera de `ControladorMenu.listaPagos` siguió imprimiendo solo 6 títulos: ID, CLIENTE, FECHA, IMPORTE, LITROS y COMBUSTIBLE.

### Por qué está mal

La cadena de formato espera nueve valores y la llamada solo le pasa seis. Java lanza `MissingFormatArgumentException` al formatear la cabecera, por lo que la opción de consultar pagos falla antes de mostrar la lista. Aunque no fallara, las tres columnas nuevas quedarían sin título y desalineadas.

### Cómo lo detecté

Comparé la línea de `Pagos.FORMATO` con la llamada a `System.out.printf` de `ControladorMenu.listaPagos`. El compilador no avisa porque `printf` recibe un número variable de argumentos; el fallo solo aparece al ejecutar.

### Corrección aplicada

La cabecera de `listaPagos` imprime ahora los nueve títulos: ID, CLIENTE, FECHA, IMPORTE, LITROS, COMBUSTIBLE, VENTA, HORA y MEDIO. El `toString` de `Pagos` ya pasaba nueve valores, así que ambos lados del formato coinciden. No se separaron dos formatos porque el listado es común y los campos que no aplican se muestran como `null`.

### Cómo se comprobó la corrección

Se comparó el número de conversiones de `Pagos.FORMATO` (nueve) con los argumentos de la cabecera (nueve) y con los argumentos de `toString` (nueve). Después se compiló todo el proyecto con `javac` y terminó sin errores. Queda pendiente ejecutar la opción del menú para verla en consola con datos.

### Lección

Cuando cambia una constante de formato hay que revisar todas las llamadas que la usan. Compilar no garantiza que la salida por consola sea correcta.

## 6. Resumen

| Caso | Tipo | Resultado | Evidencia |
|---|---|---|---|
| Funciones del empleado | Diseño | Bien | Clase abstracta, subclases, tabla única y `CHECK` por tipo |
| Historial de precios | Comportamiento | Bien, solo en SQLite | Trigger y bloque de pruebas con `ROLLBACK` |
| Claves primarias compuestas | Diseño | Mal, corregido | Las tres tablas ya usan `id` autoincremental y `UNIQUE` |
| Cabecera de pagos | Comportamiento | Mal, corregido | Formato y cabecera tienen ya nueve columnas |

## 7. Conclusión

La IA fue útil para proponer estructuras y para escribir comprobaciones repetibles, pero también introdujo dos errores que un script que compila o se ejecuta no revela. La revisión humana se centró en tres preguntas: ¿cumple el enunciado?, ¿coinciden Java y la base de datos?, ¿qué pasa al ejecutarlo con datos reales? Los dos errores ya están corregidos: el esquema se ejecutó de nuevo sobre una base vacía, la cabecera se ajustó a las nueve columnas y el proyecto compila sin errores.
