package modelo;

import java.time.LocalDate;

public class ParticipacionCampana {
    public static final String FORMATO = "%-5s%-12s%-12s%-20s";
    private int id;
    private int idCampana;
    private int idCliente;
    private LocalDate fechaInscripcion;

    public ParticipacionCampana(int id, int idCampana, int idCliente, LocalDate fechaInscripcion) {
        setId(id);
        setIdCampana(idCampana);
        setIdCliente(idCliente);
        setFechaInscripcion(fechaInscripcion);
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

    public int getIdCampana() {
        return idCampana;
    }

    public void setIdCampana(int idCampana) {
        if (idCampana <= 0) {
            throw new IllegalArgumentException("El ID de la campana debe ser positivo.");
        }
        this.idCampana = idCampana;
    }

    public int getIdCliente() {
        return idCliente;
    }

    public void setIdCliente(int idCliente) {
        if (idCliente <= 0) {
            throw new IllegalArgumentException("El ID del cliente debe ser positivo.");
        }
        this.idCliente = idCliente;
    }

    public LocalDate getFechaInscripcion() {
        return fechaInscripcion;
    }

    public void setFechaInscripcion(LocalDate fechaInscripcion) {
        if (fechaInscripcion == null) {
            throw new IllegalArgumentException("La fecha de inscripcion no puede ser nula.");
        }
        this.fechaInscripcion = fechaInscripcion;
    }

    @Override
    public String toString() {
        return String.format(FORMATO, id, idCampana, idCliente, fechaInscripcion);
    }
}
