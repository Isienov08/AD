package modelo;

import java.time.LocalDateTime;

public class Devolucion {
    public static final String FORMATO =
        "%-5s%-12s%-12s%-20s%-22s%-12s%-20s%-12s";
    private int id;
    private int idLineaVenta;
    private double cantidad;
    private String motivo;
    private LocalDateTime fechaHora;
    private int idEmpleado;
    private double importeReintegrado;
    private boolean aptaReventa;

    public Devolucion(int id, int idLineaVenta, double cantidad, String motivo,
                      LocalDateTime fechaHora, int idEmpleado,
                      double importeReintegrado, boolean aptaReventa) {
        setId(id);
        setIdLineaVenta(idLineaVenta);
        setCantidad(cantidad);
        setMotivo(motivo);
        setFechaHora(fechaHora);
        setIdEmpleado(idEmpleado);
        setImporteReintegrado(importeReintegrado);
        setAptaReventa(aptaReventa);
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

    public int getIdLineaVenta() {
        return idLineaVenta;
    }

    public void setIdLineaVenta(int idLineaVenta) {
        if (idLineaVenta <= 0) {
            throw new IllegalArgumentException(
                "La devolucion debe pertenecer a una linea de venta.");
        }
        this.idLineaVenta = idLineaVenta;
    }

    public double getCantidad() {
        return cantidad;
    }

    public void setCantidad(double cantidad) {
        if (Double.isNaN(cantidad) || Double.isInfinite(cantidad) || cantidad <= 0) {
            throw new IllegalArgumentException(
                "La cantidad devuelta debe ser mayor que cero.");
        }
        this.cantidad = cantidad;
    }

    public String getMotivo() {
        return motivo;
    }

    public void setMotivo(String motivo) {
        if (motivo == null || motivo.trim().isEmpty()) {
            throw new IllegalArgumentException("El motivo no puede estar vacio.");
        }
        this.motivo = motivo.trim();
    }

    public LocalDateTime getFechaHora() {
        return fechaHora;
    }

    public void setFechaHora(LocalDateTime fechaHora) {
        if (fechaHora == null) {
            throw new IllegalArgumentException("La fecha y hora no puede ser nula.");
        }
        this.fechaHora = fechaHora;
    }

    public int getIdEmpleado() {
        return idEmpleado;
    }

    public void setIdEmpleado(int idEmpleado) {
        if (idEmpleado <= 0) {
            throw new IllegalArgumentException(
                "El empleado debe tener un ID positivo.");
        }
        this.idEmpleado = idEmpleado;
    }

    public double getImporteReintegrado() {
        return importeReintegrado;
    }

    public void setImporteReintegrado(double importeReintegrado) {
        if (Double.isNaN(importeReintegrado)
            || Double.isInfinite(importeReintegrado)
            || importeReintegrado <= 0) {
            throw new IllegalArgumentException(
                "El importe reintegrado debe ser mayor que cero.");
        }
        if (Math.abs(importeReintegrado * 100.0
            - Math.round(importeReintegrado * 100.0)) > 0.000000001) {
            throw new IllegalArgumentException(
                "El importe reintegrado debe tener como maximo dos decimales.");
        }
        this.importeReintegrado = importeReintegrado;
    }

    public boolean isAptaReventa() {
        return aptaReventa;
    }

    public void setAptaReventa(boolean aptaReventa) {
        this.aptaReventa = aptaReventa;
    }

    public void validarConLinea(LineaVenta linea) {
        if (linea == null) {
            throw new IllegalArgumentException(
                "La devolucion debe tener una linea de venta.");
        }
        if (linea.getId() != idLineaVenta) {
            throw new IllegalArgumentException(
                "La devolucion debe corresponder a esta linea de venta.");
        }

        linea.getProducto().validarCantidad(cantidad);

        double importeCalculado = Math.round(
            linea.getPrecioAplicado() * cantidad * 100.0) / 100.0;
        if (Math.abs(importeReintegrado - importeCalculado) > 0.000000001) {
            throw new IllegalArgumentException(
                "El importe reintegrado debe calcularse con el precio aplicado.");
        }
    }

    @Override
    public String toString() {
        return String.format(FORMATO, id, idLineaVenta, cantidad, motivo, fechaHora,
            idEmpleado, importeReintegrado, aptaReventa ? "SI" : "NO");
    }
}
