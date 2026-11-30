package modelo;

import java.util.ArrayList;
import java.util.List;

public class LineaVenta {
    public static final String FORMATO = "%-5s%-10s%-10s%-12s%-12s%-12s%-12s";
    private int id;
    private int idVenta;
    private int numeroOrden;
    private Producto producto;
    private double cantidad;
    private double precioAplicado;
    private double importe;
    private final List<Devolucion> devoluciones;

    public LineaVenta(int id, int idVenta, int numeroOrden, Producto producto,
                      double cantidad, double precioAplicado) {
        setId(id);
        setIdVenta(idVenta);
        setNumeroOrden(numeroOrden);
        setProducto(producto);
        setCantidad(cantidad);
        setPrecioAplicado(precioAplicado);
        this.importe = Math.round(precioAplicado * cantidad * 100.0) / 100.0;
        this.devoluciones = new ArrayList<>();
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

    public int getIdVenta() {
        return idVenta;
    }

    public void setIdVenta(int idVenta) {
        if (idVenta <= 0) {
            throw new IllegalArgumentException("El ID de la venta debe ser positivo.");
        }
        this.idVenta = idVenta;
    }

    public int getNumeroOrden() {
        return numeroOrden;
    }

    public void setNumeroOrden(int numeroOrden) {
        if (numeroOrden <= 0) {
            throw new IllegalArgumentException("El numero de orden debe ser positivo.");
        }
        this.numeroOrden = numeroOrden;
    }

    public Producto getProducto() {
        return producto;
    }

    public void setProducto(Producto producto) {
        if (producto == null) {
            throw new IllegalArgumentException("La linea debe tener un producto.");
        }
        this.producto = producto;
    }

    public double getCantidad() {
        return cantidad;
    }

    public void setCantidad(double cantidad) {
        if (producto == null) {
            throw new IllegalArgumentException("Debe asignarse el producto antes de validar la cantidad.");
        }
        producto.validarCantidad(cantidad);
        this.cantidad = cantidad;
    }

    public double getPrecioAplicado() {
        return precioAplicado;
    }

    public void setPrecioAplicado(double precioAplicado) {
        if (Double.isNaN(precioAplicado) || Double.isInfinite(precioAplicado) || precioAplicado <= 0) {
            throw new IllegalArgumentException("El precio aplicado debe ser mayor que cero.");
        }
        if (Math.abs(precioAplicado * 100.0 - Math.round(precioAplicado * 100.0)) > 0.000000001) {
            throw new IllegalArgumentException("El precio aplicado debe tener como maximo dos decimales.");
        }
        this.precioAplicado = precioAplicado;
    }

    public double getImporte() {
        return importe;
    }

    public List<Devolucion> getDevoluciones() {
        return new ArrayList<>(devoluciones);
    }

    public double calcularCantidadDevuelta() {
        double cantidadDevuelta = 0.0;
        for (Devolucion devolucion : devoluciones) {
            cantidadDevuelta = cantidadDevuelta + devolucion.getCantidad();
        }
        return cantidadDevuelta;
    }

    public double calcularImporteReintegrado() {
        double importeReintegrado = 0.0;
        for (Devolucion devolucion : devoluciones) {
            importeReintegrado = importeReintegrado + devolucion.getImporteReintegrado();
        }
        return Math.round(importeReintegrado * 100.0) / 100.0;
    }

    public void agregarDevolucion(Devolucion devolucion) {
        if (devolucion == null) {
            throw new IllegalArgumentException("La devolucion no puede ser nula.");
        }
        devolucion.validarConLinea(this);

        double cantidadDevuelta = calcularCantidadDevuelta() + devolucion.getCantidad();
        double importeReintegrado =
            calcularImporteReintegrado() + devolucion.getImporteReintegrado();
        double importeRedondeado =
            Math.round(importeReintegrado * 100.0) / 100.0;

        if (cantidadDevuelta > cantidad) {
            throw new IllegalArgumentException(
                "La cantidad devuelta no puede superar la cantidad comprada.");
        }
        if (importeRedondeado > importe) {
            throw new IllegalArgumentException(
                "El importe reintegrado no puede superar el importe de la linea.");
        }

        devoluciones.add(devolucion);
    }

    @Override
    public String toString() {
        return String.format(FORMATO, id, idVenta, numeroOrden, producto.getReferencia(),
                cantidad, precioAplicado, importe);
    }
}
