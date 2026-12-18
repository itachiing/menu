package com.restaurante.menu.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * Propiedades de la impresora térmica de cocina/caja.
 *
 * Se soporta conexión por red (socket TCP) a impresoras que aceptan ESC/POS
 * (por ejemplo Epson TM-T20II, TM-T82, etc.) y un modo de desarrollo que guarda
 * el ticket en un archivo de texto para probar sin impresora física.
 */
@ConfigurationProperties(prefix = "impresora.termica")
public record ImpresoraTermicaConfig(
        boolean habilitado,
        String host,
        Integer puerto,
        Integer anchoPapel,
        String nombreRestaurante,
        String direccionRestaurante,
        String telefonoRestaurante,
        String carpetaTickets
) {
    public ImpresoraTermicaConfig {
        if (host == null || host.isBlank()) {
            host = "127.0.0.1";
        }
        if (puerto == null) {
            puerto = 9100;
        }
        if (anchoPapel == null || anchoPapel <= 0) {
            anchoPapel = 48;
        }
        if (nombreRestaurante == null || nombreRestaurante.isBlank()) {
            nombreRestaurante = "Asados al Carbón";
        }
        if (direccionRestaurante == null || direccionRestaurante.isBlank()) {
            direccionRestaurante = "";
        }
        if (telefonoRestaurante == null || telefonoRestaurante.isBlank()) {
            telefonoRestaurante = "";
        }
        if (carpetaTickets == null || carpetaTickets.isBlank()) {
            carpetaTickets = "tickets";
        }
    }
}
