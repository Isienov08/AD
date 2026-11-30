package modelo;

import java.time.LocalDate;

public class Estacion {
    public static final String FORMATO = "%-5s%-15s%-20s%-25s%-15s%-12s";
    private int id;
    private String codigo;
    private String nombre;
    private String direccion;
    private String telefono;
    private LocalDate fechaApertura;

    public Estacion(int id, String codigo, String nombre, String direccion, String telefono, LocalDate fechaApertura) {
        this.id = id;
        setCodigo(codigo);
        setNombre(nombre);
        setDireccion(direccion);
        setTelefono(telefono);
        setFechaApertura(fechaApertura);
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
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

    public String getDireccion() {
        return direccion;
    }

    public void setDireccion(String direccion) {
        String direccionLimpia = direccion.trim();

        if (direccionLimpia.isEmpty()) {
            throw new IllegalArgumentException("La direccion no puede estar vacia.");
        }
        this.direccion = direccionLimpia;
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

    public LocalDate getFechaApertura() {
        return fechaApertura;
    }

    public void setFechaApertura(LocalDate fechaApertura) {
        if (fechaApertura == null) {
            throw new IllegalArgumentException("La fecha de apertura no puede ser nula.");
        }
        this.fechaApertura = fechaApertura;
    }

    @Override
    public String toString() {
        return String.format(FORMATO, id, codigo, nombre, direccion, telefono, fechaApertura);
    }
}
