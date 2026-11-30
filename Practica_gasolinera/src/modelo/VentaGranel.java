package modelo;

public class VentaGranel implements ModalidadVenta {
    private int decimalesPesada;

    public VentaGranel(int decimalesPesada) {
        setDecimalesPesada(decimalesPesada);
    }

    public int getDecimalesPesada() {
        return decimalesPesada;
    }

    public void setDecimalesPesada(int decimalesPesada) {
        if (decimalesPesada < 0 || decimalesPesada > 6) {
            throw new IllegalArgumentException("La precision debe estar entre 0 y 6 decimales.");
        }
        this.decimalesPesada = decimalesPesada;
    }

    @Override
    public void validarCantidad(double cantidad) {
        if (Double.isNaN(cantidad) || Double.isInfinite(cantidad) || cantidad <= 0) {
            throw new IllegalArgumentException("La cantidad debe ser un numero positivo.");
        }

        double factor = Math.pow(10.0, decimalesPesada);
        double cantidadRedondeada = Math.round(cantidad * factor) / factor;
        if (Math.abs(cantidad - cantidadRedondeada) > 0.000000001) {
            throw new IllegalArgumentException("La cantidad supera la precision de pesada permitida.");
        }
    }

    @Override
    public double calcularImporte(double precio, double cantidad) {
        validarCantidad(cantidad);
        double importe = precio * cantidad;
        return Math.round(importe * 100.0) / 100.0;
    }

    @Override
    public String getNombre() {
        return "GRANEL";
    }

    @Override
    public String toString() {
        return "GRANEL - Precision: " + decimalesPesada + " decimales";
    }
}
