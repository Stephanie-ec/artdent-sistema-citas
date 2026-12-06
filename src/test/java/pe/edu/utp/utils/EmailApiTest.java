package pe.edu.utp.utils;

import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import org.junit.Test;
import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;

/**
 * Prioridad 1 / punto 1: el correo real sale por API HTTPS porque Railway no
 * permite SMTP saliente. El cuerpo JSON se construye sin red y debe escapar
 * asuntos con comillas o saltos de línea.
 */
public class EmailApiTest {

    @Test
    public void cuerpoDelProveedorLlevaDestinatarioAsuntoYHtmlEscapado() {
        String json = EmailService.cuerpoApi("paciente@example.test",
                "Cita \"confirmada\"\nArtDent", "<p>Hola &amp; bienvenido</p>");
        JsonObject objeto = JsonParser.parseString(json).getAsJsonObject();
        JsonObject destino = objeto.getAsJsonArray("to").get(0).getAsJsonObject();
        assertEquals("paciente@example.test", destino.get("email").getAsString());
        assertEquals("Cita \"confirmada\"\nArtDent", objeto.get("subject").getAsString());
        assertEquals("<p>Hola &amp; bienvenido</p>", objeto.get("htmlContent").getAsString());
    }

    @Test
    public void sinProveedorConfiguradoSeSigueUsandoSmtp() {
        assertFalse(EmailService.usaApi());
    }

    @Test
    public void elEndpointPorDefectoEsElDeBrevo() {
        assertEquals("https://api.brevo.com/v3/smtp/email", EmailService.urlApi());
    }
}
