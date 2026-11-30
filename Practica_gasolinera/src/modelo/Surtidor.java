package modelo;

public class Surtidor {
    public static final String FORMATO = "%-5s%-15s%-15s%-15s%-15s%-15s";
    private int id;
    private int idEstacion;
    private String codigo;
    private int numeroVisible;
    private String combustible;
    private String estado;

    public Surtidor(int id, int idEstacion, String codigo, int numeroVisible, String combustible, String estado) {
        this.id = id;
        setIdEstacion(idEstacion);
        setCodigo(codigo);
        setNumeroVisible(numeroVisible);
        setCombustible(combustible);
        setEstado(estado);
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getIdEstacion() {
        return idEstacion;
    }

    public void setIdEstacion(int idEstacion) {
        if (idEstacion <= 0) {
            throw new IllegalArgumentException("El ID de la estacion debe ser un entero positivo.");
        }
        this.idEstacion = idEstacion;
    }

    public String getCodigo() {
        return codigo;
    }

    public void setCodigo(String codigo) {
        String codigoLimpio = codigo.trim();

        if (codigoLimpio.isEmpty()) {
            throw new IllegalArgumentException("El codigo no puede estar vacio.");
        }
        this.codigo = codigoLimpio;
    }

    public int getNumeroVisible() {
        return numeroVisible;
    }

    public void setNumeroVisible(int numeroVisible) {
        if (numeroVisible <= 0) {
            throw new IllegalArgumentException("El numero visible debe ser un entero positivo.");
        }
        this.numeroVisible = numeroVisible;
    }

    public String getCombustible() {
        return combustible;
    }

    public void setCombustible(String combustible) {
        String combustibleLimpio = combustible.trim();

        if (combustibleLimpio.isEmpty()) {
            throw new IllegalArgumentException("El combustible no puede estar vacio.");
        }
        this.combustible = combustibleLimpio;
    }

    public String getEstado() {
        return estado;
    }

    public void setEstado(String estado) {
        String estadoLimpio = estado.trim();

        if (estadoLimpio.isEmpty()) {
            throw new IllegalArgumentException("El estado no puede estar vacio.");
        }
        this.estado = estadoLimpio;
    }

    @Override
    public String toString() {
        return String.format(FORMATO, id, idEstacion, codigo, numeroVisible, combustible, estado);
    }
}
