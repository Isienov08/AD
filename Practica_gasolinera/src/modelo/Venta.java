package modelo;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

public class Venta {
    public static final String FORMATO = "%-5s%-18s%-22s%-12s%-12s%-12s%-15s";
    private int id;
    private String referenciaTicket;
    private LocalDateTime fechaHora;
    private int idEstacion;
    private int idEmpleado;
    private Integer idCliente;
    private String estadoPago;
    private final List<LineaVenta> lineas;

    public Venta(int id, String referenciaTicket, LocalDateTime fechaHora,
                 int idEstacion, int idEmpleado, Integer idCliente) {
        setId(id);
        setReferenciaTicket(referenciaTicket);
        setFechaHora(fechaHora);
        setIdEstacion(idEstacion);
        setIdEmpleado(idEmpleado);
        setIdCliente(idCliente);
        this.estadoPago = "PENDIENTE_COBRO";
        this.lineas = new ArrayList<>();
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

    public String getReferenciaTicket() {
        return referenciaTicket;
    }

    public void setReferenciaTicket(String referenciaTicket) {
        if (referenciaTicket == null || referenciaTicket.trim().isEmpty()) {
            throw new IllegalArgumentException("La referencia del ticket no puede estar vacia.");
        }
        this.referenciaTicket = referenciaTicket.trim();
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

    public int getIdEstacion() {
        return idEstacion;
    }

    public void setIdEstacion(int idEstacion) {
        if (idEstacion <= 0) {
            throw new IllegalArgumentException("El ID de la estacion debe ser positivo.");
        }
        this.idEstacion = idEstacion;
    }

    public int getIdEmpleado() {
        return idEmpleado;
    }

    public void setIdEmpleado(int idEmpleado) {
        if (idEmpleado <= 0) {
            throw new IllegalArgumentException("El ID del empleado debe ser positivo.");
        }
        this.idEmpleado = idEmpleado;
    }

    public Integer getIdCliente() {
        return idCliente;
    }

    public void setIdCliente(Integer idCliente) {
        if (idCliente != null && idCliente <= 0) {
            throw new IllegalArgumentException("El ID del cliente debe ser positivo.");
        }
        this.idCliente = idCliente;
    }

    public String getEstadoPago() {
        return estadoPago;
    }

    public List<LineaVenta> getLineas() {
        return new ArrayList<>(lineas);
    }

    public void agregarLinea(LineaVenta linea) {
        if (linea == null) {
            throw new IllegalArgumentException("La linea no puede ser nula.");
        }
        if (linea.getIdVenta() != id) {
            throw new IllegalArgumentException("La linea debe pertenecer a esta venta.");
        }
        for (LineaVenta lineaExistente : lineas) {
            if (lineaExistente.getNumeroOrden() == linea.getNumeroOrden()) {
                throw new IllegalArgumentException("El numero de orden no puede repetirse en una venta.");
            }
        }
        lineas.add(linea);
    }

    public double calcularImporte() {
        double importe = 0.0;
        for (LineaVenta linea : lineas) {
            importe = importe + linea.getImporte();
        }
        return Math.round(importe * 100.0) / 100.0;
    }

    public void actualizarEstadoPago(double importePagado) {
        if (lineas.isEmpty()) {
            throw new IllegalStateException("La venta debe tener al menos una linea.");
        }
        double importeVenta = calcularImporte();
        if (importePagado < 0) {
            throw new IllegalArgumentException("El importe pagado no puede ser negativo.");
        }
        if (importePagado > importeVenta) {
            throw new IllegalArgumentException("Los pagos no pueden superar el importe de la venta.");
        }
        if (importePagado == importeVenta) {
            estadoPago = "PAGADA";
        } else {
            estadoPago = "PENDIENTE_COBRO";
        }
    }

    @Override
    public String toString() {
        return String.format(FORMATO, id, referenciaTicket, fechaHora, idEstacion,
                idEmpleado, idCliente, estadoPago);
    }
}
