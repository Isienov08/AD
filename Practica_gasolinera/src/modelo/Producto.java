package modelo;

public class Producto {
    public static final String FORMATO = "%-5s%-15s%-25s%-12s%-15s%-12s";
    private int id;
    private String referencia;
    private String descripcion;
    private double precioVenta;
    private String estadoComercializacion;
    private final ModalidadVenta modalidadVenta;

    public Producto(int id, String referencia, String descripcion, double precioVenta,
                    String estadoComercializacion, ModalidadVenta modalidadVenta) {
        setId(id);
        setReferencia(referencia);
        setDescripcion(descripcion);
        setPrecioVenta(precioVenta);
        setEstadoComercializacion(estadoComercializacion);
        if (modalidadVenta == null) {
            throw new IllegalArgumentException("El producto debe tener una modalidad de venta.");
        }
        this.modalidadVenta = modalidadVenta;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        if (id < 0) {
            throw new IllegalArgumentException("El ID no puede ser negativo.");
        }
        this.id = id;
    }

    public String getReferencia() {
        return referencia;
    }

    public void setReferencia(String referencia) {
        if (referencia == null || referencia.trim().isEmpty()) {
            throw new IllegalArgumentException("La referencia no puede estar vacia.");
        }
        this.referencia = referencia.trim();
    }

    public String getDescripcion() {
        return descripcion;
    }

    public void setDescripcion(String descripcion) {
        if (descripcion == null || descripcion.trim().isEmpty()) {
            throw new IllegalArgumentException("La descripcion no puede estar vacia.");
        }
        this.descripcion = descripcion.trim();
    }

    public double getPrecioVenta() {
        return precioVenta;
    }

    public void setPrecioVenta(double precioVenta) {
        if (Double.isNaN(precioVenta) || Double.isInfinite(precioVenta) || precioVenta <= 0) {
            throw new IllegalArgumentException("El precio debe ser un numero mayor que cero.");
        }
        if (Math.abs(precioVenta * 100.0 - Math.round(precioVenta * 100.0)) > 0.000000001) {
            throw new IllegalArgumentException("El precio debe tener como maximo dos decimales.");
        }
        this.precioVenta = precioVenta;
    }

    public String getEstadoComercializacion() {
        return estadoComercializacion;
    }

    public void setEstadoComercializacion(String estadoComercializacion) {
        if (estadoComercializacion == null || estadoComercializacion.trim().isEmpty()) {
            throw new IllegalArgumentException("El estado de comercializacion no puede estar vacio.");
        }
        this.estadoComercializacion = estadoComercializacion.trim();
    }

    public ModalidadVenta getModalidadVenta() {
        return modalidadVenta;
    }

    public void validarCantidad(double cantidad) {
        modalidadVenta.validarCantidad(cantidad);
    }

    public double calcularImporte(double cantidad) {
        return modalidadVenta.calcularImporte(precioVenta, cantidad);
    }

    public double calcularImporte(double precio, double cantidad) {
        return modalidadVenta.calcularImporte(precio, cantidad);
    }

    @Override
    public String toString() {
        return String.format(FORMATO, id, referencia, descripcion, precioVenta,
            estadoComercializacion, modalidadVenta.getNombre());
    }
}
