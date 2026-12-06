package pe.edu.utp.controller;

import java.io.IOException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import pe.edu.utp.dao.UsuarioDao;
import pe.edu.utp.daoImpl.UsuarioDaoImpl;
import pe.edu.utp.entity.Usuario;
import pe.edu.utp.utils.ClaveTemporal;
import pe.edu.utp.utils.ConfigLoader;
import pe.edu.utp.utils.EmailService;
import pe.edu.utp.utils.EventoService;
import pe.edu.utp.utils.SecurityUtils;

/**
 * P-07: recuperación de acceso desde el login.
 *
 * Genera una clave temporal, la envía al correo registrado y siempre responde
 * lo mismo: no revela si el DNI existe ni a qué correo se envió.
 */
@WebServlet("/RecuperarClaveController")
public class RecuperarClaveController extends HttpServlet {

    private final UsuarioDao usuarioDAO;

    public RecuperarClaveController() {
        this(new UsuarioDaoImpl());
    }

    RecuperarClaveController(UsuarioDao dao) {
        this.usuarioDAO = dao;
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        res.setCharacterEncoding("UTF-8");
        String dni = req.getParameter("document");
        dni = dni == null ? "" : dni.trim();

        if (!"true".equalsIgnoreCase(ConfigLoader.getProperty("mail.enabled"))) {
            res.sendRedirect("iniciosesion.jsp?recuperacion=0");
            return;
        }

        if (dni.matches("\\d{8}")) {
            Usuario usuario = usuarioDAO.obtenerPorDni(dni);
            String correo = usuario == null ? null : usuario.getCorreoElectronico();
            if (correo != null && !correo.trim().isEmpty()) {
                String temporal = ClaveTemporal.generar();
                if (usuarioDAO.restablecerClaveTemporal(usuario.getIdUsuario(),
                        SecurityUtils.hashPassword(temporal))) {
                    boolean enviado = EmailService.sendEmail(correo.trim(),
                            "Recuperación de contraseña - ArtDent", mensaje(usuario, temporal));
                    if (enviado) {
                        EventoService.info("Seguridad", "Clave temporal enviada por recuperación (usuario id "
                                + usuario.getIdUsuario() + ")");
                    } else {
                        EventoService.advertencia("Seguridad", "No se pudo enviar la clave temporal de recuperación (usuario id "
                                + usuario.getIdUsuario() + ")");
                    }
                }
            }
        }
        res.sendRedirect("iniciosesion.jsp?recuperacion=1");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws IOException {
        res.sendRedirect("iniciosesion.jsp");
    }

    private static String mensaje(Usuario usuario, String temporal) {
        return "Hola " + usuario.getNombre() + " " + usuario.getApellido() + ":\n"
                + "Recibimos una solicitud para recuperar el acceso al sistema ArtDent.\n"
                + "Usuario (DNI): " + String.format("%08d", usuario.getDni()) + "\n"
                + "Contraseña temporal: " + temporal + "\n"
                + "Al ingresar, el sistema le pedirá cambiar la contraseña.\n"
                + "Si usted no solicitó este cambio, comuníquese de inmediato con la administración de ArtDent.";
    }
}
