package modelo;

import java.time.LocalDate;

public class TarjetaFidelizacion {
    public static final String FORMATO = "%-5s%-30s%-15s%-15s%-15s";
    private int id;
    private String numero;
    private LocalDate fechaEmision;
    // Integer puede valer null cuando la tarjeta todavia no tiene titular.
    private Integer idCliente;
    private LocalDate fechaAsignacion;

    public TarjetaFidelizacion(int id, String numero, LocalDate fechaEmision, Integer idCliente,
                               LocalDate fechaAsignacion) {
        setId(id);
        setNumero(numero);
        setFechaEmision(fechaEmision);

        if ((idCliente == null && fechaAsignacion != null)
                || (idCliente != null && fechaAsignacion == null)) {
            throw new IllegalArgumentException("El cliente y la fecha de asignacion deben indicarse juntos.");
        }
        if (idCliente != null) {
            asignarCliente(idCliente, fechaAsignacion);
        }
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

    public String getNumero() {
        return numero;
    }

    public void setNumero(String numero) {
        if (numero == null || numero.trim().isEmpty()) {
            throw new IllegalArgumentException("El numero de tarjeta no puede estar vacio.");
        }
        this.numero = numero.trim();
    }

    public LocalDate getFechaEmision() {
        return fechaEmision;
    }

    public void setFechaEmision(LocalDate fechaEmision) {
        if (fechaEmision == null) {
            throw new IllegalArgumentException("La fecha de emision no puede ser nula.");
        }
        if (this.fechaAsignacion != null && fechaAsignacion.isBefore(fechaEmision)) {
            throw new IllegalArgumentException("La fecha de emision no puede ser posterior a la asignacion.");
        }
        this.fechaEmision = fechaEmision;
    }

    public Integer getIdCliente() {
        return idCliente;
    }

    public LocalDate getFechaAsignacion() {
        return fechaAsignacion;
    }

    // El titular y la fecha se asignan juntos para mantener coherentes ambos datos.
    public void asignarCliente(int idCliente, LocalDate fechaAsignacion) {
        if (this.idCliente != null) {
            throw new IllegalArgumentException("La tarjeta ya esta asignada a un cliente.");
        }
        if (idCliente <= 0) {
            throw new IllegalArgumentException("El ID del cliente debe ser positivo.");
        }
        if (fechaAsignacion == null) {
            throw new IllegalArgumentException("La fecha de asignacion no puede ser nula.");
        }
        if (fechaAsignacion.isBefore(fechaEmision)) {
            throw new IllegalArgumentException("La asignacion no puede ser anterior a la emision.");
        }
        this.idCliente = idCliente;
        this.fechaAsignacion = fechaAsignacion;
    }

    public void desasignarCliente() {
        idCliente = null;
        fechaAsignacion = null;
    }

    @Override
    public String toString() {
        return String.format(FORMATO, id, numero, fechaEmision, idCliente, fechaAsignacion);
    }
}
