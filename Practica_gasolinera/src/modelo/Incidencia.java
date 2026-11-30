package modelo;

import java.time.LocalDate;
import java.time.LocalTime;

public class Incidencia {
    public static final String FORMATO = "%-5s%-15s%-20s%-12s%-12s%-12s%-15s";
    private int id;
    private String referencia;
    private String descripcion;
    private LocalDate fechaApertura;
    private LocalTime horaApertura;
    private String estado;
    private int idEstacion;
    private Integer idEmpleadoResponsable;

    public Incidencia(int id, String referencia, String descripcion, LocalDate fechaApertura,
                      LocalTime horaApertura, String estado, int idEstacion,
                      Integer idEmpleadoResponsable) {
        setId(id);
        setReferencia(referencia);
        setDescripcion(descripcion);
        setFechaApertura(fechaApertura);
        setHoraApertura(horaApertura);
        setEstado(estado);
        setIdEstacion(idEstacion);
        setIdEmpleadoResponsable(idEmpleadoResponsable);
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        if (id < 0) {
            throw new IllegalArgumentException("El ID de la incidencia no puede ser negativo.");
        }
        this.id = id;
    }

    public String getReferencia() {
        return referencia;
    }

    public void setReferencia(String referencia) {
        String referenciaLimpia = referencia.trim();
        if (referenciaLimpia.isEmpty()) {
            throw new IllegalArgumentException("La referencia no puede estar vacia.");
        }
        this.referencia = referenciaLimpia;
    }

    public String getDescripcion() {
        return descripcion;
    }

    public void setDescripcion(String descripcion) {
        String descripcionLimpia = descripcion.trim();
        if (descripcionLimpia.isEmpty()) {
            throw new IllegalArgumentException("La descripcion no puede estar vacia.");
        }
        this.descripcion = descripcionLimpia;
    }

    public LocalDate getFechaApertura() {
        return fechaApertura;
    }

    public void setFechaApertura(LocalDate fechaApertura) {
        if (fechaApertura == null) {
            throw new IllegalArgumentException("La fecha de apertura no puede ser nula.");
        }
        this.fechaApertura = fechaApertura;
    }

    public LocalTime getHoraApertura() {
        return horaApertura;
    }

    public void setHoraApertura(LocalTime horaApertura) {
        if (horaApertura == null) {
            throw new IllegalArgumentException("La hora de apertura no puede ser nula.");
        }
        this.horaApertura = horaApertura;
    }

    public String getEstado() {
        return estado;
    }

    public void setEstado(String estado) {
        if (estado == null
                || (!estado.equals("ABIERTA")
                && !estado.equals("EN_PROCESO")
                && !estado.equals("RESUELTA")
                && !estado.equals("CERRADA"))) {
            throw new IllegalArgumentException("El estado de la incidencia no es valido.");
        }
        this.estado = estado;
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

    public Integer getIdEmpleadoResponsable() {
        return idEmpleadoResponsable;
    }

    public void setIdEmpleadoResponsable(Integer idEmpleadoResponsable) {
        if (idEmpleadoResponsable != null && idEmpleadoResponsable <= 0) {
            throw new IllegalArgumentException("El ID del responsable debe ser positivo.");
        }
        this.idEmpleadoResponsable = idEmpleadoResponsable;
    }

    @Override
    public String toString() {
        return String.format(FORMATO, id, referencia, descripcion, fechaApertura,
                horaApertura, estado, idEmpleadoResponsable);
    }
}
