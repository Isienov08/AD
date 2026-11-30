package modelo;

import java.time.LocalDate;

public class Empleado {
    public static final String FORMATO = "%-5s%-15s%-20s%-20s%-15s%-25s%-15s%-12s%-15s";
    private int id;
    private int numeroInterno;
    private String documentoIdentidad;
    private String nombre;
    private String telefono;
    private String correoElectronico;
    private LocalDate fechaIncorporacion;
    private int idEstacion;
    private Integer idSupervisor;

    public Empleado(int id, int numeroInterno, String documentoIdentidad, String nombre, String telefono,
                    String correoElectronico, LocalDate fechaIncorporacion, int idEstacion, Integer idSupervisor) {
        setId(id);
        setNumeroInterno(numeroInterno);
        setDocumentoIdentidad(documentoIdentidad);
        setNombre(nombre);
        setTelefono(telefono);
        setCorreoElectronico(correoElectronico);
        setFechaIncorporacion(fechaIncorporacion);
        setIdEstacion(idEstacion);
        setIdSupervisor(idSupervisor);
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        if (id < 0) {
            throw new IllegalArgumentException("El ID del empleado no puede ser negativo.");
        }
        if (idSupervisor != null && id == idSupervisor) {
            throw new IllegalArgumentException("Un empleado no puede supervisarse a si mismo.");
        }
        this.id = id;
    }

    public int getNumeroInterno() {
        return numeroInterno;
    }

    public void setNumeroInterno(int numeroInterno) {
        if (numeroInterno <= 0) {
            throw new IllegalArgumentException("El numero interno debe ser positivo.");
        }
        this.numeroInterno = numeroInterno;
    }

    public String getDocumentoIdentidad() {
        return documentoIdentidad;
    }

    public void setDocumentoIdentidad(String documentoIdentidad) {
        String documentoLimpio = documentoIdentidad.trim();

        if (documentoLimpio.isEmpty()) {
            throw new IllegalArgumentException("El documento de identidad no puede estar vacio.");
        }
        this.documentoIdentidad = documentoLimpio;
    }

    public String getNombre() {
        return nombre;
    }

    public void setNombre(String nombre) {
        String nombreLimpio = nombre.trim();

        if (nombreLimpio.isEmpty()) {
            throw new IllegalArgumentException("El nombre no puede estar vacio.");
        }
        this.nombre = nombreLimpio;
    }

    public String getTelefono() {
        return telefono;
    }

    public void setTelefono(String telefono) {
        String telefonoLimpio = telefono.trim();

        if (telefonoLimpio.isEmpty()) {
            throw new IllegalArgumentException("El telefono no puede estar vacio.");
        }
        this.telefono = telefonoLimpio;
    }

    public String getCorreoElectronico() {
        return correoElectronico;
    }

    public void setCorreoElectronico(String correoElectronico) {
        String correoLimpio = correoElectronico.trim();

        if (correoLimpio.isEmpty()) {
            throw new IllegalArgumentException("El correo electronico no puede estar vacio.");
        }
        this.correoElectronico = correoLimpio;
    }

    public LocalDate getFechaIncorporacion() {
        return fechaIncorporacion;
    }

    public void setFechaIncorporacion(LocalDate fechaIncorporacion) {
        if (fechaIncorporacion == null) {
            throw new IllegalArgumentException("La fecha de incorporacion no puede ser nula.");
        }
        this.fechaIncorporacion = fechaIncorporacion;
    }

    public int getIdEstacion() {
        return idEstacion;
    }

    public void setIdEstacion(int idEstacion) {
        if (idEstacion <= 0) {
            throw new IllegalArgumentException("El ID de la estacion debe ser positivo.");
        }
        this.idEstacion = idEstacion;
    }

    public Integer getIdSupervisor() {
        return idSupervisor;
    }

    public void setIdSupervisor(Integer idSupervisor) {
        if (idSupervisor != null && idSupervisor <= 0) {
            throw new IllegalArgumentException("El ID del supervisor debe ser positivo.");
        }
        if (idSupervisor != null && idSupervisor == id) {
            throw new IllegalArgumentException("Un empleado no puede supervisarse a si mismo.");
        }
        this.idSupervisor = idSupervisor;
    }

    @Override
    public String toString() {
        return String.format(FORMATO, id, numeroInterno, documentoIdentidad, nombre, telefono,
                correoElectronico, fechaIncorporacion, idEstacion, idSupervisor);
    }
}
