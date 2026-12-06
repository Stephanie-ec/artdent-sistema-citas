package pe.edu.utp.controller;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import pe.edu.utp.dao.UsuarioDao;
import pe.edu.utp.entity.Usuario;
import org.junit.After;
import org.junit.Before;
import org.junit.Test;
import static org.junit.Assert.assertEquals;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.*;

/**
 * Prioridad 2 / punto 7: "¿Olvidaste tu contraseña?".
 * La respuesta es siempre la misma para no revelar qué DNI existe.
 */
public class RecuperarClaveTest {

    private UsuarioDao dao;
    private HttpServletRequest req;
    private HttpServletResponse res;

    @Before
    public void preparar() {
        dao = mock(UsuarioDao.class);
        req = mock(HttpServletRequest.class);
        res = mock(HttpServletResponse.class);
        System.setProperty("artdent.mail.enabled", "true");
    }

    @After
    public void limpiar() {
        System.clearProperty("artdent.mail.enabled");
    }

    @Test
    public void unDniRegistradoRecibeClaveTemporalYRespuestaGenerica() throws Exception {
        Usuario usuario = new Usuario();
        usuario.setIdUsuario(7);
        usuario.setNombre("Rosa");
        usuario.setApellido("Huaman");
        usuario.setDni(41236587);
        usuario.setCorreoElectronico("rosa.huaman@example.test");
        when(req.getParameter("document")).thenReturn("41236587");
        when(dao.obtenerPorDni("41236587")).thenReturn(usuario);
        when(dao.restablecerClaveTemporal(eq(7), anyString())).thenReturn(true);

        new RecuperarClaveController(dao).doPost(req, res);

        verify(dao).restablecerClaveTemporal(eq(7), anyString());
        verify(res).sendRedirect("iniciosesion.jsp?recuperacion=1");
    }

    @Test
    public void unDniInexistenteNoCambiaNadaYRespondeIgual() throws Exception {
        when(req.getParameter("document")).thenReturn("12345678");
        when(dao.obtenerPorDni("12345678")).thenReturn(null);

        new RecuperarClaveController(dao).doPost(req, res);

        verify(dao, never()).restablecerClaveTemporal(anyInt(), anyString());
        verify(res).sendRedirect("iniciosesion.jsp?recuperacion=1");
    }

    @Test
    public void unDniConFormatoInvalidoNiSiquieraConsultaLaBase() throws Exception {
        when(req.getParameter("document")).thenReturn("abc12");

        new RecuperarClaveController(dao).doPost(req, res);

        verifyNoInteractions(dao);
        verify(res).sendRedirect("iniciosesion.jsp?recuperacion=1");
        assertEquals("abc12", req.getParameter("document"));
    }
}
