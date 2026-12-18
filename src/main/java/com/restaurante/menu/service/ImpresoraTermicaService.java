package com.restaurante.menu.service;

import java.io.BufferedOutputStream;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.OutputStream;
import java.net.InetSocketAddress;
import java.net.Socket;
import java.nio.charset.StandardCharsets;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import com.restaurante.menu.config.ImpresoraTermicaConfig;
import com.restaurante.menu.dto.PedidoCompleto;
import com.restaurante.menu.entity.Pedido;

/**
 * Impresora térmica de cocina/caja.
 *
 * Genera el ticket en formato ESC/POS (estándar de impresoras térmicas) y lo envía:
 * - Por socket TCP a la impresora de red (modo producción).
 * - A un archivo de texto en {@code carpetaTickets} (modo desarrollo / sin impresora física).
 *
 * Si la impresora no está disponible, la aplicación sigue funcionando: solo se registra el error.
 */
@Service
public class ImpresoraTermicaService {

    private static final Logger log = LoggerFactory.getLogger(ImpresoraTermicaService.class);

    private static final byte ESC = 0x1B;
    private static final byte GS = 0x1D;
    private static final byte LF = 0x0A;
    private static final byte HT = 0x09;

    private final ImpresoraTermicaConfig config;

    public ImpresoraTermicaService(ImpresoraTermicaConfig config) {
        this.config = config;
    }

    /**
     * Imprime el ticket de un pedido recién creado. Nunca lanza excepción: si falla,
     * solo se registra en log para no impedir que el pedido se guarde.
     */
    public void imprimirPedido(PedidoCompleto pedido) {
        if (!config.habilitado()) {
            return;
        }

        byte[] ticket = construirTicket(pedido);

        try {
            if ("archivo".equalsIgnoreCase(config.host())) {
                guardarEnArchivo(pedido.pedido().getId(), ticket);
            } else {
                enviarPorRed(ticket);
            }
            log.info("Ticket del pedido {} enviado a la impresora térmica", pedido.pedido().getId());
        } catch (Exception e) {
            log.warn("No se pudo imprimir el ticket del pedido {}: {}", pedido.pedido().getId(), e.getMessage());
        }
    }

    // ------------------------------------------------------------------
    // Construcción del ticket ESC/POS
    // ------------------------------------------------------------------

    private byte[] construirTicket(PedidoCompleto pedido) {
        StringBuilder sb = new StringBuilder();

        sb.append(centrar("=============================="));
        sb.append(linea());
        sb.append(centrar(config.nombreRestaurante()));
        if (config.direccionRestaurante() != null && !config.direccionRestaurante().isBlank()) {
            sb.append(centrar(config.direccionRestaurante()));
        }
        if (config.telefonoRestaurante() != null && !config.telefonoRestaurante().isBlank()) {
            sb.append(centrar("Tel: " + config.telefonoRestaurante()));
        }
        sb.append(linea());
        sb.append(centrar("TICKET DE PEDIDO"));
        sb.append(linea());

        Pedido p = pedido.pedido();
        LocalDateTime fecha = p.getFechaHora() == null
                ? LocalDateTime.now()
                : p.getFechaHora();
        DateTimeFormatter fmt = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

        sb.append(izquierda("Fecha: ") + derecha(fmt.format(fecha)) + linea());
        sb.append(izquierda("Pedido #: ") + derecha(String.valueOf(p.getId())) + linea());
        sb.append(izquierda("Tipo: ") + derecha(p.getTipoPedido() == null ? "MESA" : p.getTipoPedido()) + linea());

        if (p.getMesaId() != null && pedido.mesaNumero() != null) {
            sb.append(izquierda("Mesa: ") + derecha("" + pedido.mesaNumero()) + linea());
        }
        if (p.getNombreCliente() != null && !p.getNombreCliente().isBlank()) {
            sb.append(izquierda("Cliente: ") + derecha(p.getNombreCliente()) + linea());
        }
        if (p.getTelefono() != null && !p.getTelefono().isBlank()) {
            sb.append(izquierda("Tel: ") + derecha(p.getTelefono()) + linea());
        }

        sb.append(linea());
        sb.append(centrar("------------------------------"));
        sb.append(centrar("PRODUCTOS"));
        sb.append(centrar("------------------------------"));
        sb.append(encabezadoLinea());

        for (PedidoCompleto.Linea linea : pedido.lineas()) {
            String nombre = linea.productoNombre() == null ? "" : linea.productoNombre();
            if (linea.varianteNombre() != null && !linea.varianteNombre().isBlank()) {
                nombre = nombre + " (" + linea.varianteNombre() + ")";
            }
            int cantidad = linea.detalle().getCantidad() == null ? 1 : linea.detalle().getCantidad();
            String precioUnit = formatearMoneda(linea.detalle().getPrecioUnitario());
            String subtotal = formatearMoneda(
                    linea.detalle().getPrecioUnitario().multiply(java.math.BigDecimal.valueOf(cantidad)));

            sb.append(izquierda(cantidad + "x " + recortar(nombre, 22)));
            sb.append(derecha(precioUnit) + " " + derecha(subtotal) + linea());

            if (linea.detalle().getObservacion() != null && !linea.detalle().getObservacion().isBlank()) {
                sb.append(izquierda("   Obs: " + linea.detalle().getObservacion()) + linea());
            }

            for (PedidoCompleto.AdicionalLinea ad : linea.adicionales()) {
                String nomAdicional = ad.nombre() == null ? "" : ad.nombre();
                sb.append(izquierda("      + " + recortar(nomAdicional, 20)));
                sb.append(derecha(formatearMoneda(ad.precio())) + linea());
            }
        }

        sb.append(centrar("------------------------------"));
        sb.append(izquierda("TOTAL: ") + derecha(formatearMoneda(p.getTotal())) + linea());
        sb.append(linea());

        if (p.getObservaciones() != null && !p.getObservaciones().isBlank()) {
            sb.append(centrar("OBSERVACIONES: " + p.getObservaciones()));
            sb.append(linea());
        }

        sb.append(centrar("¡Gracias por su compra!"));
        sb.append(linea());
        sb.append(linea());
        sb.append(linea());

        // Corte de papel
        sb.append(cortarPapel());

        return sb.toString().getBytes(StandardCharsets.UTF_8);
    }

    private String encabezadoLinea() {
        return izquierda("Producto") + derecha("Subtotal") + linea();
    }

    private String recortar(String texto, int max) {
        if (texto == null) {
            return "";
        }
        return texto.length() > max ? texto.substring(0, max) : texto;
    }

    private String izquierda(String texto) {
        return texto;
    }

    private String derecha(String texto) {
        int ancho = config.anchoPapel();
        if (texto.length() >= ancho) {
            return texto;
        }
        return " ".repeat(ancho - texto.length()) + texto;
    }

    private String centrar(String texto) {
        if (texto == null) {
            return "";
        }
        int ancho = config.anchoPapel();
        if (texto.length() >= ancho) {
            return texto;
        }
        int espacios = (ancho - texto.length()) / 2;
        return " ".repeat(Math.max(0, espacios)) + texto;
    }

    private String linea() {
        return "\n";
    }

    private String formatearMoneda(java.math.BigDecimal valor) {
        if (valor == null) {
            valor = java.math.BigDecimal.ZERO;
        }
        return String.format("$%,.0f", valor);
    }

    private String cortarPapel() {
        // ESC/POS: GS V 66  -> cortar papel parcialmente
        return new String(new byte[] { GS, 0x56, 0x01 }, StandardCharsets.US_ASCII);
    }

    // ------------------------------------------------------------------
    // Envío
    // ------------------------------------------------------------------

    private void enviarPorRed(byte[] ticket) throws IOException {
        try (Socket socket = new Socket()) {
            socket.connect(new InetSocketAddress(config.host(), config.puerto()), 5000);
            socket.setSoTimeout(5000);
            try (OutputStream out = new BufferedOutputStream(socket.getOutputStream())) {
                out.write(ticket);
                out.flush();
            }
        }
    }

    private void guardarEnArchivo(Integer pedidoId, byte[] ticket) throws IOException {
        File carpeta = new File(config.carpetaTickets());
        if (!carpeta.exists()) {
            carpeta.mkdirs();
        }
        File archivo = new File(carpeta, "pedido-" + pedidoId + ".txt");
        try (OutputStream out = new BufferedOutputStream(new FileOutputStream(archivo))) {
            out.write(ticket);
        }
        log.info("Ticket guardado en desarrollo: {}", archivo.getAbsolutePath());
    }
}
