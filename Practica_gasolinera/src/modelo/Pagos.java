package modelo;

import java.time.LocalDate;
import java.time.LocalTime;

public class Pagos {
    public static final String FORMATO = "%-5s%-15s%-14s%-12s%-10s%-15s%-12s%-12s%-15s";
    private int id;
    private Integer idCliente;
    private LocalDate fecha;
    private double importe;
    private Double litros;
    private String combustible;
    private Integer idVenta;
    private LocalTime hora;
    private String medioPago;

    public Pagos(int id, int idCliente, LocalDate fecha, double importe, double litros, String combustible) {
        this.id = id;
        setIdCliente(idCliente);
        setFecha(fecha);
        setImporte(importe);
        setLitros(litros);
        setCombustible(combustible);
        this.idVenta = null;
        this.hora = null;
        this.medioPago = null;
    }

    public Pagos(int id, Integer idCliente, LocalDate fecha, LocalTime hora, double importe,
                 int idVenta, String medioPago) {
        setId(id);
        setIdCliente(idCliente);
        setFecha(fecha);
        setHora(hora);
        setImporte(importe);
        setIdVenta(idVenta);
        setMedioPago(medioPago);
        this.litros = null;
        this.combustible = null;
    }

    // Getters y Setters con validaciones centralizadas
    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public Integer getIdCliente() {
        return idCliente;
    }

    public void setIdCliente(Integer idCliente) {
        if (idCliente != null && idCliente <= 0) {
            throw new IllegalArgumentException("El ID del cliente debe ser un entero positivo.");
        }
        this.idCliente = idCliente;
    }

    public LocalDate getFecha() {
        return fecha;
    }

    public void setFecha(LocalDate fecha) {
        if (fecha == null) {
            throw new IllegalArgumentException("La fecha no puede ser nula.");
        }
        this.fecha = fecha;
    }

    public double getImporte() {
        return importe;
    }

    public void setImporte(double importe) {
        // Validar positivo y máximo 2 decimales
        if (importe <= 0) {
            throw new IllegalArgumentException("El importe debe ser mayor que cero.");
        }
        if (Math.round(importe * 100.0) != importe * 100.0) {
            throw new IllegalArgumentException("El importe debe tener como máximo dos decimales.");
        }
        this.importe = importe;
    }

    public Double getLitros() {
        return litros;
    }

    public void setLitros(Double litros) {
        if (litros != null && litros <= 0) {
            throw new IllegalArgumentException("Los litros deben ser mayores que cero.");
        }
        if (litros != null && Math.round(litros * 100.0) != litros * 100.0) {
            throw new IllegalArgumentException("Los litros deben tener como máximo dos decimales.");
        }
        this.litros = litros;
    }

    public String getCombustible() {
        return combustible;
    }

    public void setCombustible(String combustible) {
        if (combustible != null && combustible.trim().isEmpty()) {
            throw new IllegalArgumentException("El combustible no puede estar vacío.");
        }
        this.combustible = combustible == null ? null : combustible.trim();
    }

    public Integer getIdVenta() {
        return idVenta;
    }

    public void setIdVenta(Integer idVenta) {
        if (idVenta != null && idVenta <= 0) {
            throw new IllegalArgumentException("El ID de la venta debe ser positivo.");
        }
        this.idVenta = idVenta;
    }

    public LocalTime getHora() {
        return hora;
    }

    public void setHora(LocalTime hora) {
        this.hora = hora;
    }

    public String getMedioPago() {
        return medioPago;
    }

    public void setMedioPago(String medioPago) {
        if (medioPago == null || medioPago.trim().isEmpty()) {
            throw new IllegalArgumentException("El medio de pago no puede estar vacío.");
        }
        this.medioPago = medioPago.trim();
    }

    @Override
    public String toString() {
        return String.format(FORMATO, id, idCliente, fecha, importe, litros,
                combustible, idVenta, hora, medioPago);
    }
}