package modelo;

import java.time.LocalDate;

public class Cajero extends EmpleadoFuncion {
    public static final String TIPO_FUNCION = "CAJERO";
    public static final String FORMATO = "%-5s%-10s%-12s%-12s%-15s%-20s";
    private double limiteDevoluciones;

    public Cajero(int id, int idEmpleado, LocalDate fechaInicio, LocalDate fechaFin, double limiteDevoluciones) {
        super(id, idEmpleado, fechaInicio, fechaFin);
        setLimiteDevoluciones(limiteDevoluciones);
    }

    public double getLimiteDevoluciones() {
        return limiteDevoluciones;
    }

    public void setLimiteDevoluciones(double limiteDevoluciones) {
        if (limiteDevoluciones < 0 || Double.isNaN(limiteDevoluciones) || Double.isInfinite(limiteDevoluciones)) {
            throw new IllegalArgumentException("El limite de devoluciones no puede ser negativo ni no valido.");
        }
        this.limiteDevoluciones = limiteDevoluciones;
    }

    @Override
    public String getTipoFuncion() {
        return TIPO_FUNCION;
    }

    @Override
    public String toString() {
        return String.format(FORMATO, getId(), getIdEmpleado(), getTipoFuncion(),
                getFechaInicio(), getFechaFin(), limiteDevoluciones);
    }
}
