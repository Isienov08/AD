package modelo;

public interface ModalidadVenta {
    void validarCantidad(double cantidad);

    double calcularImporte(double precio, double cantidad);

    String getNombre();
}
