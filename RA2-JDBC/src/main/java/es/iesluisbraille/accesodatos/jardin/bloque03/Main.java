package es.iesluisbraille.accesodatos.jardin.bloque03;

import es.iesluisbraille.accesodatos.Arbol;

import java.sql.*;

public class Main {

    public static void main(String[] args) {
        String url;
        String usuario;
        String clave;

        if (args != null && args.length == 3) {
            url = args[0];
            usuario = args[1];
            clave = args[2];
        } else {
            System.err.println("Uso: Main <URL_JDBC> <usuario> <contraseña>");
            return;
        }

        try (Connection conexion = DriverManager.getConnection(url, usuario, clave);
             Statement sentencia = conexion.createStatement()) {
            System.out.println("Árboles adultos:");
            String sqlArboles = "SELECT id, nombre, especie, edad FROM arbol " +
                    "WHERE edad >= 20 " +
                    "ORDER BY edad DESC, id ASC " +
                    "LIMIT 10";

            try (ResultSet filas = sentencia.executeQuery(sqlArboles)) {
                boolean hayFilas = false;

                while (filas.next()) {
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

            System.out.println("Árbol con id 4:");
            Arbol arbol = buscarArbol(conexion);
            if (arbol != null) {
                System.out.println(arbol.toString());
            } else {
                System.out.println("No se ha encontrado el árbol con id 4.");
            }
        } catch (SQLException e) {
            System.err.println("Error SQL al conectar o ejecutar las consultas: "
                    + e.getMessage());
        }
    }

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
