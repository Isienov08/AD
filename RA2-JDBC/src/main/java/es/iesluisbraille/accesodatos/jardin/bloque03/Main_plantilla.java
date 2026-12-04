package es.iesluisbraille.accesodatos.jardin.bloque03;

// Esta clase se configura con argumentos de main porque los datos de conexión
// no deben quedar escritos dentro del código. Se usa MySQL.
// Orden de los argumentos: 1) URL JDBC, 2) usuario y 3) contraseña.
// Ejemplo completo:
// java -cp CLASSPATH es.iesluisbraille.accesodatos.jardin.bloque03.Main
// "jdbc:mysql://localhost:3306/ra2_botanico" usuario contraseña
//
// Tres formas habituales de proporcionar la configuración de una conexión:
// 1. Argumentos de main(String[] args): se pasan al ejecutar el programa.
// 2. Variables de entorno: se leen con System.getenv("NOMBRE_VARIABLE").
// 3. Datos escritos directamente en el código: no se recomienda por seguridad.
// En esta práctica se debe usar los argumentos de main; no se deben fijar

import es.iesluisbraille.accesodatos.Arbol;

import java.sql.*;

public class Main_plantilla {

    public static void main(String[] args) {
        // BLOQUE 1: COMPROBAR LOS ARGUMENTOS
        // Debe haber exactamente tres argumentos:
        // 1. URL JDBC de MySQL.
        // 2. Usuario de la base de datos.
        // 3. Contraseña.
        //
        // Si faltan argumentos, muestra por consola cómo ejecutar el programa
        // y termina sin intentar conectarse.
        String url;
        String usuario;
        String clave;

        if (args != null && args.length == 3){
            url=args[0];
            usuario = args[1];
            clave = args[2];
        }else {
            System.err.println("Uso: Main <URL_JDBC> <usuario> <contraseña>");
            return;
        }


        // BLOQUE 2: CONECTARSE A MYSQL
        // Usa DriverManager.getConnection() con la URL, el usuario y la clave.
        // También debes crear un Statement.
        // Utiliza try-with-resources para que Connection y Statement se cierren
        // automáticamente al terminar o producirse un error SQL.
        try (Connection conexion = DriverManager.getConnection(url, usuario, clave);
             Statement sentencia = conexion.createStatement()) {
            // BLOQUE 3: CONSULTA 1 - ÁRBOLES ADULTOS
            // Antes de mostrar las filas, imprime un título claro.
            // Ejecuta un SELECT con ResultSet.
            // Filtra edad >= 20, ordena edad DESC y id ASC, y limita a 10.
            // Muestra id, nombre, especie y edad.
            // Si no hay filas, muestra un mensaje de listado vacío.
            // Lee las columnas con ResultSet y cierra el ResultSet con try-with-resources.
            System.out.println("Árboles adultos:");
            String sqlArboles ="SELECT id, nombre, especie, edad FROM arbol " +
                    "WHERE edad >=20 " +
                    "ORDER BY edad DESC, id ASC " +
                    "LIMIT 10";

            try (ResultSet filas = sentencia.executeQuery(sqlArboles)) {
                boolean hayFilas=false;

                while (filas.next()){
                    hayFilas = true;

                    int id = filas.getInt("id");
                    String nombre = filas.getString("nombre");
                    String especie = filas.getString("especie");
                    int edad = filas.getInt("edad");

                    System.out.printf("%d | %s | %s | %d años%n", id, nombre, especie, edad);
                }

                if (!hayFilas) {
                    System.out.println("No hay árboles adultos.");
                }
            }

            // BLOQUE 4: CONSULTA 2 - ÁRBOLES Y SUS PARCELAS
            // Relaciona arbol con parcela mediante:
            // arbol.parcela_id = parcela.id
            // Usa JOIN y alias SQL distintos para los nombres del árbol y de la parcela.
            // Ordena por el id del árbol y muestra los 10 primeros.
            // Muestra id del árbol, nombre del árbol y nombre de la parcela.
            // Si no hay filas, muestra un mensaje de listado vacío.
            System.out.println("Árboles y sus parcelas:");
            String sqlParcelas = "SELECT a.id AS id_arbol, " +
                    "a.nombre AS nombre_arbol, " +
                    "p.nombre AS nombre_parcela " +
                    "FROM arbol AS a " +
                    "JOIN parcela AS p ON a.parcela_id = p.id " +
                    "ORDER BY a.id ASC " +
                    "LIMIT 10";

            try (ResultSet filas = sentencia.executeQuery(sqlParcelas)) {
                boolean hayFilas = false;

                while (filas.next()) {
                    hayFilas = true;
                    int idArbol = filas.getInt("id_arbol");
                    String nombreArbol = filas.getString("nombre_arbol");
                    String nombreParcela = filas.getString("nombre_parcela");

                    System.out.printf("%d | %s | %s%n", idArbol, nombreArbol, nombreParcela);
                }

                if (!hayFilas) {
                    System.out.println("No hay árboles asociados a parcelas.");
                }
            }

            // BLOQUE 5: CONSULTA 3 - ESPECIES ABUNDANTES
            // Agrupa por especie y conserva únicamente los totales >= 100.
            System.out.println("Especies abundantes:");
            String sqlEspecies = "SELECT especie, COUNT(*) AS total " +
                    "FROM arbol " +
                    "GROUP BY especie " +
                    "HAVING COUNT(*) >= 100 " +
                    "ORDER BY total DESC, especie ASC";

            try (ResultSet filas = sentencia.executeQuery(sqlEspecies)) {
                boolean hayFilas = false;

                while (filas.next()) {
                    hayFilas = true;
                    String especie = filas.getString("especie");
                    int total = filas.getInt("total");
                    System.out.printf("%s | %d árboles%n", especie, total);
                }

                if (!hayFilas) {
                    System.out.println("No hay especies con 100 árboles o más.");
                }
            }

            // BLOQUE 6: CONSULTA 4 - ÁRBOLES POR ENCIMA DE LA MEDIA
            // La media se calcula dentro de la consulta SQL.
            System.out.println("Árboles por encima de la altura media:");
            String sqlAlturaMedia = "SELECT id, nombre, altura " +
                    "FROM arbol " +
                    "WHERE altura > (SELECT AVG(altura) FROM arbol) " +
                    "ORDER BY altura DESC, id ASC " +
                    "LIMIT 10";

            try (ResultSet filas = sentencia.executeQuery(sqlAlturaMedia)) {
                boolean hayFilas = false;

                while (filas.next()) {
                    hayFilas = true;
                    int id = filas.getInt("id");
                    String nombre = filas.getString("nombre");
                    double altura = filas.getDouble("altura");
                    System.out.printf("%d | %s | %.2f m%n", id, nombre, altura);
                }

                if (!hayFilas) {
                    System.out.println("No hay árboles por encima de la altura media.");
                }
            }

            // BLOQUE 7: CONSULTA 5 - CONVERTIR UNA FILA EN UN OBJETO ARBOL
            System.out.println("Árbol con id 4:");
            Arbol arbol = buscarArbol(conexion);
            if (arbol != null) {
                System.out.println(arbol.toString());
            } else {
                System.out.println("No se ha encontrado el árbol con id 4.");
            }

        // BLOQUE 8: GESTIÓN DE ERRORES
        // Este catch gestiona errores al conectar o ejecutar cualquiera de
        // las consultas. try-with-resources cierra los recursos abiertos.
        } catch (SQLException e) {
            System.err.println("Error SQL al conectar o ejecutar las consultas: "
                    + e.getMessage());
        }
    }

    /**
     * Busca el árbol con id = 4 y lo convierte en un objeto Arbol.
     *
     * BLOQUE 9: IMPLEMENTACIÓN DEL MÉTODO
     * - Recibe la conexión abierta desde main y no la debe cerrar.
     * - Crea su propio PreparedStatement o Statement.
     * - Ejecuta la consulta y obtiene un ResultSet.
     * - Lee id, nombre, especie, edad y altura.
     * - Usa el constructor existente:
     *   new Arbol(id, nombre, especie, edad, altura)
     * - Devuelve el nuevo objeto si existe una fila.
     * - Devuelve null si no existe.
     * - Cierra Statement y ResultSet con try-with-resources.
     */
    static Arbol buscarArbol(Connection conexion) throws SQLException {
        String sql = "SELECT id, nombre, especie, edad, altura FROM arbol WHERE id = ?";

        try (PreparedStatement sentencia = conexion.prepareStatement(sql)) {
            sentencia.setInt(1, 4);

            try (ResultSet fila = sentencia.executeQuery()) {
                if (fila.next()) {
                    int id = fila.getInt("id");
                    String nombre = fila.getString("nombre");
                    String especie = fila.getString("especie");
                    int edad = fila.getInt("edad");
                    double altura = fila.getDouble("altura");

                    return new Arbol(id, nombre, especie, edad, altura);
                }
            }
        }

        return null;
    }
}
