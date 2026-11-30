package modelo;

import java.time.LocalDate;

public class JefeEstacion extends EmpleadoFuncion {
    public static final String TIPO_FUNCION = "JEFE_ESTACION";
    public static final String FORMATO = "%-5s%-10s%-12s%-12s%-15s%-25s";
    private String nivelAutorizacion;

    public JefeEstacion(int id, int idEmpleado, LocalDate fechaInicio, LocalDate fechaFin,
                        String nivelAutorizacion) {
        super(id, idEmpleado, fechaInicio, fechaFin);
        setNivelAutorizacion(nivelAutorizacion);
    }

    public String getNivelAutorizacion() {
        return nivelAutorizacion;
    }

    public void setNivelAutorizacion(String nivelAutorizacion) {
        String nivelLimpio = nivelAutorizacion.trim();

        if (nivelLimpio.isEmpty()) {
            throw new IllegalArgumentException("El nivel de autorizacion no puede estar vacio.");
        }
        this.nivelAutorizacion = nivelLimpio;
    }

    @Override
    public String getTipoFuncion() {
        return TIPO_FUNCION;
    }

    @Override
    public String toString() {
        return String.format(FORMATO, getId(), getIdEmpleado(), getTipoFuncion(),
                getFechaInicio(), getFechaFin(), nivelAutorizacion);
    }
}
