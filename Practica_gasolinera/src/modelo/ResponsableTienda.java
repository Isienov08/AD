package modelo;

import java.time.LocalDate;

public class ResponsableTienda extends EmpleadoFuncion {
    public static final String TIPO_FUNCION = "RESPONSABLE_TIENDA";
    public static final String FORMATO = "%-5s%-10s%-12s%-12s%-15s%-20s";
    private double presupuestoCompras;

    public ResponsableTienda(int id, int idEmpleado, LocalDate fechaInicio, LocalDate fechaFin,
                             double presupuestoCompras) {
        super(id, idEmpleado, fechaInicio, fechaFin);
        setPresupuestoCompras(presupuestoCompras);
    }

    public double getPresupuestoCompras() {
        return presupuestoCompras;
    }

    public void setPresupuestoCompras(double presupuestoCompras) {
        if (presupuestoCompras < 0 || Double.isNaN(presupuestoCompras) || Double.isInfinite(presupuestoCompras)) {
            throw new IllegalArgumentException("El presupuesto de compras no puede ser negativo ni no valido.");
        }
        this.presupuestoCompras = presupuestoCompras;
    }

    @Override
    public String getTipoFuncion() {
        return TIPO_FUNCION;
    }

    @Override
    public String toString() {
        return String.format(FORMATO, getId(), getIdEmpleado(), getTipoFuncion(),
                getFechaInicio(), getFechaFin(), presupuestoCompras);
    }
}
