package pe.edu.utp.utils;

import com.google.gson.JsonArray;
import com.google.gson.JsonObject;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.Properties;
import javax.mail.Message;
import javax.mail.MessagingException;
import javax.mail.PasswordAuthentication;
import javax.mail.Session;
import javax.mail.Transport;
import javax.mail.internet.InternetAddress;
import javax.mail.internet.MimeMessage;

public class EmailService {

    // Configuración del correo emisor se carga desde config.properties
    private static final String SENDER_EMAIL = sinEspacios(ConfigLoader.getProperty("mail.sender"));
    private static final String SENDER_PASSWORD = sinEspacios(ConfigLoader.getProperty("mail.password"));
    /** Un relay de Internet (Brevo, Mailjet, Ethereal, Gmail) pide usuario de login propio. */
    private static final String SMTP_USER = primerNoVacio(
            sinEspacios(ConfigLoader.getProperty("mail.smtp.user")), SENDER_EMAIL);
    private static final String FROM_NAME = ConfigLoader.getProperty("mail.from.name");
    /** Buzón local de pruebas (Mailpit/MailHog) trabaja sin autenticación ni TLS. */
    private static final boolean AUTH = !esFalso("mail.smtp.auth");
    private static final boolean STARTTLS = !esFalso("mail.smtp.starttls");
    /**
     * Transporte por API HTTPS. Railway no permite SMTP saliente, así que el
     * correo real se envía por HTTPS (Brevo o Resend) cuando hay proveedor y clave.
     */
    private static final String API_PROVIDER = recortar(ConfigLoader.getProperty("mail.api.provider"));
    private static final String API_KEY = sinEspacios(ConfigLoader.getProperty("mail.api.key"));

    static String recortar(String valor) {
        return valor == null ? null : valor.trim();
    }

    /** true cuando hay proveedor y clave de API: el envío deja de usar SMTP. */
    static boolean usaApi() {
        if (API_PROVIDER == null || API_PROVIDER.isEmpty() || "smtp".equalsIgnoreCase(API_PROVIDER)) return false;
        if (API_KEY == null || API_KEY.isEmpty() || API_KEY.startsWith("tu_")) return false;
        return SENDER_EMAIL != null && !SENDER_EMAIL.isEmpty() && !SENDER_EMAIL.startsWith("tu_correo");
    }

    /** Endpoint del proveedor; se puede sobrescribir con mail.api.url. */
    static String urlApi() {
        String propia = recortar(ConfigLoader.getProperty("mail.api.url"));
        if (propia != null && !propia.isEmpty()) return propia;
        return "resend".equalsIgnoreCase(API_PROVIDER)
                ? "https://api.resend.com/emails"
                : "https://api.brevo.com/v3/smtp/email";
    }

    private static String nombreRemitente() {
        return FROM_NAME == null ? "" : FROM_NAME.trim();
    }

    /** Cuerpo JSON del proveedor (sin red, para poder probarlo). */
    static String cuerpoApi(String destinatario, String asunto, String html) {
        JsonObject cuerpo = new JsonObject();
        if ("resend".equalsIgnoreCase(API_PROVIDER)) {
            String nombre = nombreRemitente();
            cuerpo.addProperty("from", nombre.isEmpty() ? SENDER_EMAIL : nombre + " <" + SENDER_EMAIL + ">");
            JsonArray para = new JsonArray();
            para.add(destinatario);
            cuerpo.add("to", para);
            cuerpo.addProperty("subject", asunto);
            cuerpo.addProperty("html", html);
            return cuerpo.toString();
        }
        JsonObject remitente = new JsonObject();
        remitente.addProperty("email", SENDER_EMAIL);
        if (!nombreRemitente().isEmpty()) remitente.addProperty("name", nombreRemitente());
        cuerpo.add("sender", remitente);
        JsonArray para = new JsonArray();
        JsonObject destino = new JsonObject();
        destino.addProperty("email", destinatario);
        para.add(destino);
        cuerpo.add("to", para);
        cuerpo.addProperty("subject", asunto);
        cuerpo.addProperty("htmlContent", html);
        return cuerpo.toString();
    }

    /** Envía por HTTPS y devuelve true solo con una respuesta 2xx del proveedor. */
    static boolean enviarPorApi(String destinatario, String asunto, String html) {
        HttpURLConnection con = null;
        try {
            con = (HttpURLConnection) new URL(urlApi()).openConnection();
            con.setRequestMethod("POST");
            con.setConnectTimeout(10000);
            con.setReadTimeout(10000);
            con.setDoOutput(true);
            con.setRequestProperty("Content-Type", "application/json");
            con.setRequestProperty("Accept", "application/json");
            if ("resend".equalsIgnoreCase(API_PROVIDER)) {
                con.setRequestProperty("Authorization", "Bearer " + API_KEY);
            } else {
                con.setRequestProperty("api-key", API_KEY);
            }
            byte[] datos = cuerpoApi(destinatario, asunto, html).getBytes(StandardCharsets.UTF_8);
            con.setFixedLengthStreamingMode(datos.length);
            try (OutputStream salida = con.getOutputStream()) {
                salida.write(datos);
            }
            int estado = con.getResponseCode();
            String respuesta = leer(estado >= 400 ? con.getErrorStream() : con.getInputStream());
            if (estado >= 200 && estado < 300) {
                System.out.println("Correo enviado por API " + API_PROVIDER + " a: " + destinatario);
                return true;
            }
            System.err.println("La API de correo respondió " + estado + ": " + resumir(respuesta));
            return false;
        } catch (IOException | RuntimeException e) {
            System.err.println("Error al enviar el correo por API a " + destinatario + ": " + e.getMessage());
            return false;
        } finally {
            if (con != null) con.disconnect();
        }
    }

    private static String leer(InputStream entrada) throws IOException {
        if (entrada == null) return "";
        try (InputStream in = entrada; ByteArrayOutputStream salida = new ByteArrayOutputStream()) {
            byte[] buffer = new byte[4096];
            int leidos;
            while ((leidos = in.read(buffer)) != -1) {
                salida.write(buffer, 0, leidos);
                if (salida.size() > 16384) break;
            }
            return new String(salida.toByteArray(), StandardCharsets.UTF_8);
        }
    }

    private static String resumir(String cuerpo) {
        if (cuerpo == null) return "";
        String limpio = cuerpo.replaceAll("\\s+", " ").trim();
        return limpio.length() > 300 ? limpio.substring(0, 300) : limpio;
    }

    /**
     * Gmail muestra la contraseña de aplicación como "xxxx xxxx xxxx xxxx"; el servidor SMTP
     * solo acepta las 16 letras sin espacios. Recortar también evita fallos por un salto de línea.
     */
    static String sinEspacios(String valor) {
        return valor == null ? null : valor.replaceAll("\\s+", "");
    }

    /** Una clave ausente conserva el comportamiento histórico (auth y TLS activos). */
    static boolean esFalso(String clave) {
        return "false".equalsIgnoreCase(String.valueOf(ConfigLoader.getProperty(clave)).trim());
    }

    static String primerNoVacio(String valor, String alternativa) {
        return valor == null || valor.isEmpty() ? alternativa : valor;
    }

    /**
     * Puerto 465 habla SSL/TLS directo; 587 y 1025 usan STARTTLS. `mail.smtp.ssl=true`
     * permite forzar el modo SSL en cualquier puerto.
     */
    static boolean usarSsl(String puerto) {
        return "true".equalsIgnoreCase(String.valueOf(ConfigLoader.getProperty("mail.smtp.ssl")).trim())
                || "465".equals(puerto);
    }

    public static boolean sendEmail(String recipientEmail, String subject, String body) {
        if (!"true".equalsIgnoreCase(ConfigLoader.getProperty("mail.enabled"))) return false;
        if (recipientEmail == null || recipientEmail.trim().isEmpty()) {
            System.err.println("Correo de destino inválido.");
            return false;
        }
        if (usaApi()) return enviarPorApi(recipientEmail, subject, getHtmlTemplate(subject, body));
        String host = ConfigLoader.getProperty("mail.smtp.host");
        if (SENDER_EMAIL == null || SENDER_EMAIL.isEmpty() || SENDER_EMAIL.startsWith("tu_correo")
                || host == null || host.trim().isEmpty()) {
            return false;
        }
        if (AUTH && (SENDER_PASSWORD == null || SENDER_PASSWORD.isEmpty() || SENDER_PASSWORD.startsWith("tu_token")
                || SMTP_USER == null || SMTP_USER.isEmpty())) {
            return false;
        }
        if (recipientEmail == null || recipientEmail.isEmpty()) {
            System.err.println("Correo de destino inválido.");
            return false;
        }

        String puerto = ConfigLoader.getProperty("mail.smtp.port");
        if (puerto == null || puerto.trim().isEmpty()) puerto = "25";
        puerto = puerto.trim();
        boolean ssl = usarSsl(puerto);
        boolean starttls = STARTTLS && !ssl;

        Properties props = new Properties();
        props.put("mail.smtp.connectiontimeout", "10000");
        props.put("mail.smtp.timeout", "10000");
        props.put("mail.smtp.writetimeout", "10000");
        props.put("mail.smtp.auth", String.valueOf(AUTH));
        props.put("mail.smtp.starttls.enable", String.valueOf(starttls));
        props.put("mail.smtp.starttls.required", String.valueOf(starttls));
        props.put("mail.smtp.host", host.trim());
        props.put("mail.smtp.port", puerto);
        if (starttls || ssl) props.put("mail.smtp.ssl.protocols", "TLSv1.2");
        if (ssl) {
            props.put("mail.smtp.ssl.enable", "true");
            props.put("mail.smtp.ssl.checkserveridentity", "true");
        }

        Session session = AUTH
                ? Session.getInstance(props, new javax.mail.Authenticator() {
                    protected PasswordAuthentication getPasswordAuthentication() {
                        return new PasswordAuthentication(SMTP_USER, SENDER_PASSWORD);
                    }
                })
                : Session.getInstance(props);

        try {
            Message message = new MimeMessage(session);
            message.setFrom(remitente());
            message.setRecipients(Message.RecipientType.TO,
                    InternetAddress.parse(recipientEmail));
            message.setSubject(subject);
            message.setContent(getHtmlTemplate(subject, body), "text/html; charset=utf-8");

            Transport.send(message);
            System.out.println("Correo enviado exitosamente a: " + recipientEmail);
            return true;

        } catch (MessagingException e) {
            System.err.println("Error al enviar el correo a " + recipientEmail);
            e.printStackTrace();
            return false;
        }
    }

    /** Nombre visible del remitente (`mail.from.name`); sin él queda solo la dirección. */
    private static InternetAddress remitente() throws MessagingException {
        String nombre = FROM_NAME == null ? "" : FROM_NAME.trim();
        try {
            return nombre.isEmpty()
                    ? new InternetAddress(SENDER_EMAIL)
                    : new InternetAddress(SENDER_EMAIL, nombre, "UTF-8");
        } catch (java.io.UnsupportedEncodingException e) {
            return new InternetAddress(SENDER_EMAIL);
        }
    }

    static String getHtmlTemplate(String subject, String bodyText) {
        String asunto = SecurityUtils.escaparHtml(subject);
        String cuerpo = parrafos(SecurityUtils.escaparHtml(bodyText));
        return "<!DOCTYPE html>" +
               "<html><head><meta charset='UTF-8'>" +
               "<meta name='viewport' content='width=device-width,initial-scale=1'></head>" +
               "<body style='margin:0;padding:0;background-color:#eef3f7;-webkit-text-size-adjust:100%;'>" +
               "<table role='presentation' width='100%' cellpadding='0' cellspacing='0' " +
               "style='background-color:#eef3f7;padding:24px 12px;'><tr><td align='center'>" +
               "<table role='presentation' width='600' cellpadding='0' cellspacing='0' " +
               "style='width:100%;max-width:600px;background:#ffffff;border-radius:12px;overflow:hidden;" +
               "font-family:Arial,Helvetica,sans-serif;'>" +
               "<tr><td style='background-color:#0288d1;padding:26px 30px;text-align:center;color:#ffffff;'>" +
               "<div style='font-size:12px;letter-spacing:2px;text-transform:uppercase;color:#e1f5fe;'>Consultorio Odontol&oacute;gico</div>" +
               "<div style='font-size:24px;font-weight:bold;margin-top:6px;'>Art Dent</div>" +
               "</td></tr>" +
               "<tr><td style='padding:32px 30px 10px 30px;color:#2b3a42;font-size:16px;line-height:1.6;'>" +
               "<h1 style='margin:0 0 18px 0;font-size:20px;line-height:1.35;color:#0277bd;'>" + asunto + "</h1>" +
               cuerpo +
               "</td></tr>" +
               "<tr><td style='padding:10px 30px 30px 30px;'>" +
               "<div style='border-top:1px solid #e3ebf1;padding-top:16px;font-size:13px;line-height:1.6;color:#607d8b;'>" +
               "<div>&copy; " + java.time.Year.now().getValue() + " Art Dent. Todos los derechos reservados.</div>" +
               "<div style='margin-top:6px;'>Este es un mensaje autom&aacute;tico, por favor no responda a este correo.</div>" +
               "</div></td></tr>" +
               "</table></td></tr></table>" +
               "</body></html>";
    }

    /** Cada salto de línea del mensaje se convierte en un párrafo separado. */
    static String parrafos(String texto) {
        StringBuilder html = new StringBuilder();
        for (String linea : texto.split("\\r?\\n")) {
            if (linea.trim().isEmpty()) continue;
            html.append("<p style='margin:0 0 14px 0;'>").append(linea.trim()).append("</p>");
        }
        return html.length() == 0 ? "<p style='margin:0 0 14px 0;'>&nbsp;</p>" : html.toString();
    }
}
