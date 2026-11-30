package modelo;

import java.time.LocalDate;

public class Expendedor extends EmpleadoFuncion {
    public static final String TIPO_FUNCION = "EXPENDEDOR";
    public static final String FORMATO = "%-5s%-10s%-12s%-12s%-15s%-20s%-15s";
    private String numeroAcreditacion;
    private LocalDate fechaCaducidad;

    public Expendedor(int id, int idEmpleado, LocalDate fechaInicio, LocalDate fechaFin,
                      String numeroAcreditacion, LocalDate fechaCaducidad) {
        super(id, idEmpleado, fechaInicio, fechaFin);
        setNumeroAcreditacion(numeroAcreditacion);
        setFechaCaducidad(fechaCaducidad);
    }

    public String getNumeroAcreditacion() {
        return numeroAcreditacion;
    }

    public void setNumeroAcreditacion(String numeroAcreditacion) {
        String numeroLimpio = numeroAcreditacion.trim();

        if (numeroLimpio.isEmpty()) {
            throw new IllegalArgumentException("El numero de acreditacion no puede estar vacio.");
        }
        this.numeroAcreditacion = numeroLimpio;
    }

    public LocalDate getFechaCaducidad() {
        return fechaCaducidad;
    }

    public void setFechaCaducidad(LocalDate fechaCaducidad) {
        if (fechaCaducidad == null) {
            throw new IllegalArgumentException("La fecha de caducidad no puede ser nula.");
        }
        this.fechaCaducidad = fechaCaducidad;
    }

    @Override
    public String getTipoFuncion() {
        return TIPO_FUNCION;
    }

    @Override
    public String toString() {
        return String.format(FORMATO, getId(), getIdEmpleado(), getTipoFuncion(),
                getFechaInicio(), getFechaFin(), numeroAcreditacion, fechaCaducidad);
    }
}
