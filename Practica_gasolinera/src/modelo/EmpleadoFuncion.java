package modelo;

import java.time.LocalDate;

public abstract class EmpleadoFuncion {
    private int id;
    private int idEmpleado;
    private LocalDate fechaInicio;
    private LocalDate fechaFin;

    protected EmpleadoFuncion(int id, int idEmpleado, LocalDate fechaInicio, LocalDate fechaFin) {
        setId(id);
        setIdEmpleado(idEmpleado);
        setFechaInicio(fechaInicio);
        setFechaFin(fechaFin);
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        if (id < 0) {
            throw new IllegalArgumentException("El ID de la asignacion no puede ser negativo.");
        }
        this.id = id;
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

    public LocalDate getFechaInicio() {
        return fechaInicio;
    }

    public void setFechaInicio(LocalDate fechaInicio) {
        if (fechaInicio == null) {
            throw new IllegalArgumentException("La fecha de inicio no puede ser nula.");
        }
        if (fechaFin != null && fechaFin.isBefore(fechaInicio)) {
            throw new IllegalArgumentException("La fecha de inicio no puede ser posterior a la fecha de fin.");
        }
        this.fechaInicio = fechaInicio;
    }

    public LocalDate getFechaFin() {
        return fechaFin;
    }

    public void setFechaFin(LocalDate fechaFin) {
        if (fechaFin != null && fechaInicio != null && fechaFin.isBefore(fechaInicio)) {
            throw new IllegalArgumentException("La fecha de fin no puede ser anterior a la fecha de inicio.");
        }
        this.fechaFin = fechaFin;
    }

    public abstract String getTipoFuncion();
}
