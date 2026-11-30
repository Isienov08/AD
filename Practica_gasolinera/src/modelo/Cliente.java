package modelo;

public class Cliente {
    public static final String FORMATO = "%-5s%-15s%-15s%-15s%-25s%-15s";
    private int id;
    private String codigo;
    private String nombre;
    private String telefono;
    private String correoElectronico;
    private String matricula;

    public Cliente(int id, String nombre, String telefono, String matricula) {
        this.id=id;
        setCodigo("CLI-" + id);
        setNombre(nombre);
        setTelefono(telefono);
        setMatricula(matricula);
    }

    public Cliente(int id, String codigo, String nombre, String telefono, String correoElectronico,
                   String matricula) {
        setId(id);
        setCodigo(codigo);
        setNombre(nombre);
        setTelefono(telefono);
        setCorreoElectronico(correoElectronico);
        setMatricula(matricula);
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        if (id < 0) {
            throw new IllegalArgumentException("El ID no puede ser negativo");
        }
        this.id = id;
    }

    public String getCodigo() {
        return codigo;
    }

    public void setCodigo(String codigo) {
        if (codigo == null || codigo.trim().isEmpty()) {
            throw new IllegalArgumentException("El código no puede estar vacío");
        }
        this.codigo = codigo.trim();
    }

    public String getNombre() {
        return nombre;
    }

    public void setNombre(String nombre) {
        if (nombre == null || nombre.trim().isEmpty()) {
            throw new IllegalArgumentException("El nombre no puede estar vacío");
        }
        this.nombre = nombre.trim();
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

    public String getMatricula() {
        return matricula;
    }

    public void setMatricula(String matricula) {
        String matriculaLimpia = limpiarDatoOpcional(matricula);
        if (matriculaLimpia == null) {
            this.matricula = null;
        } else {
            this.matricula = matriculaLimpia.toUpperCase();
        }
    }

    private String limpiarDatoOpcional(String dato) {
        if (dato == null || dato.trim().isEmpty()) {
            return null;
        }
        return dato.trim();
    }

    @Override
    public String toString() {
        return String.format(FORMATO, id, codigo, nombre, telefono, correoElectronico, matricula);
    }
}
