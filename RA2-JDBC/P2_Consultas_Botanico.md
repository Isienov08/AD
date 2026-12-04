# Acceso a Datos · 2.º DAM

**RA2 · P2 · JDBC**

# P2. Cinco consultas al botánico

## Un único `Main.java` para el bloque 3

**Objetivo.** Programar una aplicación Java de consola que se conecte
mediante JDBC a la base del jardín botánico y ejecute cinco consultas.
Trabaja sobre el proyecto del botánico en el que integraste el bloque 3.
La conexión, las consultas y la salida se realizan desde el programa;
toda la interacción es por terminal.

**Entrega única:** `Main.java`, listo para incorporarlo y ejecutarlo
dentro del proyecto. Conserva el paquete:

``` java
es.iesluisbraille.accesodatos.jardin.bloque03
```

Sitúalo en la carpeta correspondiente a ese paquete, dentro de
`src/main/java/`. Puedes crear métodos auxiliares en `Main`. Reutiliza
la clase `es.iesluisbraille.accesodatos.Arbol` del proyecto.

## Conexión por argumentos y comentarios

-   Recibe la configuración mediante los argumentos de
    `main(String[] args)`.
-   Al principio del archivo, escribe un comentario propio que
    justifique por qué la conexión se configura por argumentos, en lugar
    de fijar sus datos en el código.
-   El comentario debe indicar:
    -   El gestor elegido.
    -   El orden de los argumentos.
    -   Un ejemplo completo de los valores que hay que proporcionar.
-   Si faltan argumentos, muestra por terminal cómo ejecutar el programa
    y termina de forma controlada.
-   Usa la base existente del botánico, con sus datos de clase; el
    programa no debe crear ni modificar tablas o datos.

## Funcionamiento común

-   Ejecuta las cinco consultas en el orden indicado, con un título
    antes de cada resultado.
-   Utiliza JDBC y lee los resultados con `ResultSet`.
-   Las operaciones SQL deben resolver los filtros, relaciones,
    agrupaciones y cálculos; no los sustituyas por recorridos en Java.
-   Para cada listado vacío, muestra un mensaje comprensible.
-   Gestiona los errores SQL y cierra `Connection`, `Statement` y
    `ResultSet` con `try-with-resources`.
-   No se pide menú.

## 1. Consulta sencilla: árboles adultos

**Criterios de evaluación:** `0486-RA2.h`; `0486-RA2.i`.

Muestra `id`, `nombre`, `especie` y `edad` de los árboles con 20 años o
más.

-   Ordena por edad de mayor a menor.
-   En caso de empate, ordena por `id` de menor a mayor.
-   Muestra únicamente los 10 primeros.

## 2. JOIN: ¿en qué parcela está cada árbol?

**Criterios de evaluación:** `0486-RA2.h`; `0486-RA2.i`.

Relaciona `arbol` y `parcela` mediante:

``` sql
arbol.parcela_id = parcela.id
```

-   Muestra el id del árbol, el nombre del árbol y el nombre de la
    parcela.
-   Usa un `JOIN`.
-   Ordena por id del árbol.
-   Muestra los 10 primeros.
-   Distingue los dos nombres mediante alias SQL.

## 3. GROUP BY y HAVING: especies abundantes

**Criterios de evaluación:** `0486-RA2.h`; `0486-RA2.i`.

Agrupa los árboles por especie y calcula cuántos hay de cada una.

-   Muestra únicamente las especies con 100 árboles o más, utilizando
    `GROUP BY` y `HAVING`.
-   La salida debe contener especie y total de árboles.
-   Ordena por total de mayor a menor y, en caso de empate, por especie.
-   No limites el número de grupos.

## 4. Subconsulta: árboles por encima de la media

**Criterios de evaluación:** `0486-RA2.h`; `0486-RA2.i`.

Muestra `id`, `nombre` y `altura` de los árboles cuya altura sea
superior a la altura media de todos los árboles.

-   Obtén la media mediante una subconsulta dentro de la consulta
    principal.
-   Ordena por altura de mayor a menor y, en caso de empate, por id.
-   Muestra los 10 primeros.
-   No calcules la media en Java ni mediante una consulta JDBC
    independiente.

## 5. De una fila a un objeto `Arbol`

**Criterios de evaluación:** `0486-RA2.g`; `0486-RA2.h`; `0486-RA2.i`.

Consulta el árbol de `id = 4` y recupera `id`, `nombre`, `especie`,
`edad` y `altura`.

Implementa dentro de `Main` un método con esta firma:

``` java
static Arbol buscarArbol(Connection conexion) throws SQLException
```

El método debe:

1.  Ejecutar la consulta.
2.  Crear un objeto Java nuevo con los valores leídos del `ResultSet`,
    utilizando el constructor existente.
3.  Devolver ese objeto a `main`.

Si no existe la fila, devuelve `null`.

En `main`, comprueba el resultado: muestra el objeto por terminal
mediante su `toString()` o indica que no se ha encontrado.

El método cierra sus recursos de consulta y mantiene abierta la conexión
recibida.

**Importante:** Mostrar directamente las columnas sin construir y
devolver un `Arbol` no resuelve este apartado.

> **Nota de transcripción:** el PDF incluye la frase «utilizando el
> constructor existente:», pero no aparece a continuación la firma ni el
> detalle del constructor. Por tanto, debe consultarse la clase `Arbol`
> del proyecto para conocer el constructor disponible; no se añade aquí
> una firma que no figura en el documento.

## Uso de IA y preparación del examen

Se permite utilizar IA para aprender, pero esta es una tarea que
deberías ser capaz de realizar sin IA.

En tu práctica profesional, deberías poder construir estas consultas por
ti mismo con lo que sabes.

No obstante, para esta práctica acepto consultas generadas por IA: debes
comprenderlas y ser capaz de explicar cómo funcionan.

Uno de estos ejercicios así de sencillo podría ser tipo examen. Todavía
no he decidido si os pediré construir la consulta SQL o si os la
proporcionaré yo. Ya os dije que teníais que repasar SQL.

## Antes de entregar

-   Ejecuta `Main` desde terminal con el classpath del proyecto,
    incluido el driver JDBC, y los argumentos documentados en tu
    comentario. Comprueba también qué ocurre sin argumentos.
-   Verifica que aparecen los cinco resultados, con columnas, orden y
    límites correctos; no escribas resultados fijos en el código.
-   Comprueba el caso sin coincidencia del apartado 5 cambiando
    temporalmente el id a `999999`.
-   Restaura `id = 4` antes de entregar.
-   Entrega solo `Main.java`: incluye sus imports, paquete, comentarios
    y métodos auxiliares. Debe funcionar al integrarlo con las clases y
    dependencias existentes.
-   No adjuntes el proyecto, la base de datos, capturas ni otra clase
    `Arbol`.

## Qué se evaluará

-   **RA2.c:** utilización del conector JDBC adecuado para el gestor
    elegido.
-   **RA2.d:** establecimiento de la conexión con la base de datos
    mediante los argumentos recibidos.
-   **RA2.h:** las cinco consultas ejecutadas mediante JDBC y sus
    resultados.
-   **RA2.g:** la construcción y devolución del objeto del apartado 5,
    reutilizando el modelo existente.
-   **RA2.i:** cierre de los recursos tras su uso, también si se produce
    un error. Se comprobarán además la integración, los argumentos y la
    justificación solicitada.
