package modelo;

public class Suministro {
    public static final String FORMATO = "%-5s%-12s%-12s%-20s%-12s%-12s";
    private int id;
    private int idProveedor;
    private int idProducto;
    private String referenciaProveedor;
    private double precioCompra;
    private int plazoEntregaDias;

    public Suministro(int id, int idProveedor, int idProducto,
                      String referenciaProveedor, double precioCompra,
                      int plazoEntregaDias) {
        setId(id);
        setIdProveedor(idProveedor);
        setIdProducto(idProducto);
        setReferenciaProveedor(referenciaProveedor);
        setPrecioCompra(precioCompra);
        setPlazoEntregaDias(plazoEntregaDias);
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

    public int getIdProveedor() {
        return idProveedor;
    }

    public void setIdProveedor(int idProveedor) {
        if (idProveedor <= 0) {
            throw new IllegalArgumentException("El proveedor debe existir.");
        }
        this.idProveedor = idProveedor;
    }

    public int getIdProducto() {
        return idProducto;
    }

    public void setIdProducto(int idProducto) {
        if (idProducto <= 0) {
            throw new IllegalArgumentException("El producto debe existir.");
        }
        this.idProducto = idProducto;
    }

    public String getReferenciaProveedor() {
        return referenciaProveedor;
    }

    public void setReferenciaProveedor(String referenciaProveedor) {
        if (referenciaProveedor == null || referenciaProveedor.trim().isEmpty()) {
            throw new IllegalArgumentException("La referencia del proveedor no puede estar vacia.");
        }
        this.referenciaProveedor = referenciaProveedor.trim();
    }

    public double getPrecioCompra() {
        return precioCompra;
    }

    public void setPrecioCompra(double precioCompra) {
        if (Double.isNaN(precioCompra) || Double.isInfinite(precioCompra) || precioCompra <= 0) {
            throw new IllegalArgumentException("El precio de compra debe ser mayor que cero.");
        }
        if (Math.abs(precioCompra * 100.0 - Math.round(precioCompra * 100.0)) > 0.000000001) {
            throw new IllegalArgumentException("El precio de compra debe tener como maximo dos decimales.");
        }
        this.precioCompra = precioCompra;
    }

    public int getPlazoEntregaDias() {
        return plazoEntregaDias;
    }

    public void setPlazoEntregaDias(int plazoEntregaDias) {
        if (plazoEntregaDias <= 0) {
            throw new IllegalArgumentException("El plazo de entrega debe ser mayor que cero.");
        }
        this.plazoEntregaDias = plazoEntregaDias;
    }

    @Override
    public String toString() {
        return String.format(FORMATO, id, idProveedor, idProducto, referenciaProveedor,
            precioCompra, plazoEntregaDias);
    }
}
