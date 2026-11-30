package modelo;

public class DemoProductos {
    public static void main(String[] args) {
        Producto productoEnvasado = new Producto(
            1, "ENV-001", "Cacahuetes", 2.50, "ACTIVO",
            new VentaEnvasada("Bolsa de 500 g"));
        Producto productoGranel = new Producto(
            2, "GRA-001", "Almendras", 8.40, "ACTIVO",
            new VentaGranel(2));

        mostrarVenta(productoEnvasado, 3);
        mostrarVenta(productoGranel, 1.5);
        mostrarVenta(productoEnvasado, 1.5);
        mostrarVenta(productoGranel, 1.234);
    }

    private static void mostrarVenta(Producto producto, double cantidad) {
        try {
            double importe = producto.calcularImporte(cantidad);
            System.out.println(producto.getDescripcion()
                + " (" + producto.getModalidadVenta().getNombre() + ")"
                + ": cantidad " + cantidad
                + ", importe " + importe + " euros");
        } catch (IllegalArgumentException error) {
            System.out.println(producto.getDescripcion()
                + ": cantidad " + cantidad + " no valida. "
                + error.getMessage());
        }
    }
}
