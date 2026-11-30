package modelo;

public class Proveedor {
    public static final String FORMATO = "%-5s%-15s%-20s%-25s%-15s%-25s";
    private int id;
    private String codigo;
    private String identificacionFiscal;
    private String razonSocial;
    private String telefono;
    private String correoElectronico;

    public Proveedor(int id, String codigo, String identificacionFiscal, String razonSocial,
                     String telefono, String correoElectronico) {
        setId(id);
        setCodigo(codigo);
        setIdentificacionFiscal(identificacionFiscal);
        setRazonSocial(razonSocial);
        setTelefono(telefono);
        setCorreoElectronico(correoElectronico);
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

    public String getCodigo() {
        return codigo;
    }

    public void setCodigo(String codigo) {
        if (codigo == null || codigo.trim().isEmpty()) {
            throw new IllegalArgumentException("El codigo no puede estar vacio.");
        }
        this.codigo = codigo.trim();
    }

    public String getIdentificacionFiscal() {
        return identificacionFiscal;
    }

    public void setIdentificacionFiscal(String identificacionFiscal) {
        if (identificacionFiscal == null || identificacionFiscal.trim().isEmpty()) {
            throw new IllegalArgumentException("La identificacion fiscal no puede estar vacia.");
        }
        this.identificacionFiscal = identificacionFiscal.trim();
    }

    public String getRazonSocial() {
        return razonSocial;
    }

    public void setRazonSocial(String razonSocial) {
        if (razonSocial == null || razonSocial.trim().isEmpty()) {
            throw new IllegalArgumentException("La razon social no puede estar vacia.");
        }
        this.razonSocial = razonSocial.trim();
    }

    public String getTelefono() {
        return telefono;
    }

    public void setTelefono(String telefono) {
        this.telefono = limpiarDatoOpcional(telefono);
    }

    public String getCorreoElectronico() {
        return correoElectronico;
    }

    public void setCorreoElectronico(String correoElectronico) {
        this.correoElectronico = limpiarDatoOpcional(correoElectronico);
    }

    private String limpiarDatoOpcional(String dato) {
        if (dato == null || dato.trim().isEmpty()) {
            return null;
        }
        return dato.trim();
    }

    @Override
    public String toString() {
        return String.format(FORMATO, id, codigo, identificacionFiscal, razonSocial,
            telefono, correoElectronico);
    }
}
