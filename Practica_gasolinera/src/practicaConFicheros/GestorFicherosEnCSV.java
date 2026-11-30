package practicaConFicheros;

import modelo.Cliente;
import modelo.Pagos;

import java.io.BufferedWriter;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.List;
import java.util.function.Function;

import static java.nio.file.StandardOpenOption.APPEND;

public class GestorFicherosEnCSV implements GestorFichero{
    Path ruta;
    private Function<Cliente, String> serializadorCliente;
    private Function<Pagos, String> serializadorPagos;
    private Function<String, Cliente> deserializadorCliente;
    private Function<String, Pagos> deserializadorPagos;



    public GestorFicherosEnCSV(Path ruta) {
        this.ruta=ruta;
        crearFichero();
        this.serializadorCliente=cliente ->
                cliente.getId() + "," +
                        cliente.getNombre() + "," +
                        cliente.getTelefono() + "," +
                        cliente.getMatricula();
        this.serializadorPagos = pagos ->
                pagos.getId() + "," +
                        pagos.getIdCliente() + "," +
                        pagos.getFecha() + "," +
                        pagos.getImporte() + "," +
                        pagos.getLitros() + "," +
                        pagos.getCombustible();
        this.deserializadorCliente=linea -> {
            String[] campos = linea.split(",", -1);
            try {
                return new Cliente(
                        Integer.parseInt(campos[0]),
                        campos[1],
                        campos[2],
                        campos[3]);
            }catch (NumberFormatException | ArrayIndexOutOfBoundsException e) {
                throw new IllegalArgumentException("Error al deserializar la línea [" + linea + "]", e);
            }
        };
        this.deserializadorPagos = linea -> {
            String[] campos = linea.split(",", -1);
            DateTimeFormatter formateador = DateTimeFormatter.ofPattern("yyyy-MM-dd");

            Pagos pago;
            try {
                pago = new Pagos(
                        Integer.parseInt(campos[0]),
                        Integer.parseInt(campos[1]),
                        LocalDate.parse(campos[2], formateador), // Linea cambiada a LocalDate
                        Double.parseDouble(campos[3]),
                        Double.parseDouble(campos[4]),
                        campos[5]
                );
            } catch (DateTimeParseException | NumberFormatException | ArrayIndexOutOfBoundsException e) {
                throw new IllegalArgumentException("Error al deserializar la línea [" + linea + "]", e);
            }

            return pago;
        };

    }

    private void crearFichero() {
        try {
            // Se utiliza la clase Files para comprobar la existencia
            if (!Files.exists(this.ruta)) {
                // Se utiliza la clase Files para la creación física
                Files.createFile(this.ruta);
            }
        } catch (IOException e) {
            System.out.println("Ocurrió un error al crear el fichero: " + e.getMessage());
        }
    }

    @Override
    public void guardarEnFichero(Object o) {
        try (BufferedWriter bw=Files.newBufferedWriter(this.ruta, APPEND)){
                String objetoEnCSV = "";
                if (o instanceof Cliente){
                    objetoEnCSV=this.serializadorCliente.apply((Cliente) o);
                }
                if (o instanceof Pagos){
                    objetoEnCSV=this.serializadorPagos.apply((Pagos) o);
                }
                bw.write(objetoEnCSV);
                bw.newLine();

        } catch (IOException e) {
            System.out.println("Ocurrió un error al guardar el fichero: " + e.getMessage());
        }
    }

    @Override
    public List<Object> leerFichero() {
        List<Object> objetos = new ArrayList<>();
        try {
            for (String linea : Files.readAllLines(this.ruta)) {
                String[] campos = linea.split(",", -1);
                if (campos.length == 4) {
                    objetos.add(this.deserializadorCliente.apply(linea));
                } else if (campos.length == 6) {
                    objetos.add(this.deserializadorPagos.apply(linea));
                } else {
                    throw new IllegalArgumentException("Registro no interpretable: " + linea);
                }
            }
        }catch (IOException e) {
            System.out.println("Ocurrió un error al leer el fichero: " + e.getMessage());
        }

        return objetos;
    }

}
