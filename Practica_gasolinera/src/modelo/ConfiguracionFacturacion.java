package modelo;

public class ConfiguracionFacturacion {
    public static final String FORMATO = "%-5s%-15s%-20s%-15s%-15s%-30s";
    private int id;
    private int idEstacion;
    private String codigoConfiguracion;
    private String serie;
    private int siguienteNumero;
    private String textoPie;

    public ConfiguracionFacturacion(int id, int idEstacion, String codigoConfiguracion, String serie, int siguienteNumero, String textoPie) {
        this.id = id;
        setIdEstacion(idEstacion);
        setCodigoConfiguracion(codigoConfiguracion);
        setSerie(serie);
        setSiguienteNumero(siguienteNumero);
        setTextoPie(textoPie);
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

    public String getCodigoConfiguracion() {
        return codigoConfiguracion;
    }

    public void setCodigoConfiguracion(String codigoConfiguracion) {
        String codigoLimpio = codigoConfiguracion.trim();

        if (codigoLimpio.isEmpty()) {
            throw new IllegalArgumentException("El codigo de configuracion no puede estar vacio.");
        }
        this.codigoConfiguracion = codigoLimpio;
    }

    public String getSerie() {
        return serie;
    }

    public void setSerie(String serie) {
        String serieLimpia = serie.trim();

        if (serieLimpia.isEmpty()) {
            throw new IllegalArgumentException("La serie no puede estar vacia.");
        }
        this.serie = serieLimpia;
    }

    public int getSiguienteNumero() {
        return siguienteNumero;
    }

    public void setSiguienteNumero(int siguienteNumero) {
        if (siguienteNumero <= 0) {
            throw new IllegalArgumentException("El siguiente numero debe ser un entero positivo.");
        }
        this.siguienteNumero = siguienteNumero;
    }

    public String getTextoPie() {
        return textoPie;
    }

    public void setTextoPie(String textoPie) {
        String textoLimpio = textoPie.trim();

        if (textoLimpio.isEmpty()) {
            throw new IllegalArgumentException("El texto de pie no puede estar vacio.");
        }
        this.textoPie = textoLimpio;
    }

    @Override
    public String toString() {
        return String.format(FORMATO, id, idEstacion, codigoConfiguracion, serie, siguienteNumero, textoPie);
    }
}
