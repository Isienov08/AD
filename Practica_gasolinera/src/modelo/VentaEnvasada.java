package modelo;

public class VentaEnvasada implements ModalidadVenta {
    private String formatoEnvase;

    public VentaEnvasada(String formatoEnvase) {
        setFormatoEnvase(formatoEnvase);
    }

    public String getFormatoEnvase() {
        return formatoEnvase;
    }

    public void setFormatoEnvase(String formatoEnvase) {
        if (formatoEnvase == null || formatoEnvase.trim().isEmpty()) {
            throw new IllegalArgumentException("El formato del envase no puede estar vacio.");
        }
        this.formatoEnvase = formatoEnvase.trim();
    }

    @Override
    public void validarCantidad(double cantidad) {
        if (Double.isNaN(cantidad) || Double.isInfinite(cantidad) || cantidad <= 0) {
            throw new IllegalArgumentException("La cantidad debe ser un numero positivo.");
        }
        if (Math.round(cantidad) != cantidad) {
            throw new IllegalArgumentException("Un producto envasado se vende por unidades completas.");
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
        return "ENVASADO";
    }

    @Override
    public String toString() {
        return "ENVASADO - Formato: " + formatoEnvase;
    }
}
