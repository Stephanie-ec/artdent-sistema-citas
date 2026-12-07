package pe.edu.utp.controller;

import java.io.IOException;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.UUID;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import pe.edu.utp.dao.PagoDao;
import pe.edu.utp.daoImpl.PagoDaoImpl;
import pe.edu.utp.entity.Comprobante;
import pe.edu.utp.entity.Pago;

@WebServlet("/PagoController")
public class PagoController extends HttpServlet {

    private final PagoDao pagoDao;
    public PagoController(){this(new PagoDaoImpl());}
    PagoController(PagoDao dao){this.pagoDao=dao;}

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if (action == null) {
            action = "verBoleta";
        }

        if ("verBoleta".equalsIgnoreCase(action)) {
            verBoleta(request, response);
        } else if ("consultar".equalsIgnoreCase(action)) {
            consultarReserva(request, response);
        } else {
            response.sendRedirect("index.jsp");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        if (action == null) {
            action = "";
        }

        switch (action) {
            case "registrarPagoEfectivo":
                registrarPagoEfectivo(request, response);
                break;
            default:
                response.sendRedirect("index.jsp");
                break;
        }
    }

    private void registrarPagoEfectivo(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int idCita = Integer.parseInt(request.getParameter("idCita"));
            Integer estado=pagoDao.obtenerEstadoCita(idCita);
            if(estado==null||estado==5||estado==6) {
                // R-15: un pago rechazado por estado no válido queda registrado
                pe.edu.utp.utils.EventoService.advertencia("Pagos", "Pago rechazado para la cita " + idCita + " (estado no permite cobro)");
                response.setStatus(409);request.setAttribute("error","No se puede pagar una cita cancelada, rechazada o inexistente.");
                request.getRequestDispatcher("error.jsp").forward(request,response);return;
            }
            // D-11: el monto se calcula en el servidor desde Servicio.Costo, no se toma del formulario
            Double costo = pagoDao.obtenerCostoServicioPorCita(idCita);
            if (costo == null) {
                request.setAttribute("error", "No se encontró la cita indicada.");
                request.getRequestDispatcher("error.jsp").forward(request, response);
                return;
            }
            double monto = costo;
            String nombreCliente = request.getParameter("nombreCliente");
            String dniCliente = request.getParameter("dniCliente");

            if (nombreCliente != null) nombreCliente = nombreCliente.trim();
            if (dniCliente != null) dniCliente = dniCliente.trim();

            // Datos del titular obligatorios y con formato válido para el registro del pago
            if (nombreCliente == null || !nombreCliente.matches("^[A-Za-zÁÉÍÓÚÜÑáéíóúüñ' -]{3,60}$")
                    || dniCliente == null || !dniCliente.matches("\\d{8}")) {
                request.setAttribute("error", "Datos del titular no válidos: ingrese su nombre y un DNI de 8 dígitos.");
                request.getRequestDispatcher("error.jsp").forward(request, response);
                return;
            }

            String timeStamp = new SimpleDateFormat("yyyyMMddHHmmss").format(new Date());
            String medio = request.getParameter("medio");
            medio = medio == null ? "EFECTIVO" : medio.trim().toUpperCase(java.util.Locale.ROOT);
            String operacion = request.getParameter("operacion");
            operacion = operacion == null ? "" : operacion.trim();
            String codTransaccion;
            if ("EFECTIVO".equals(medio)) {
                codTransaccion = "EFEC-" + timeStamp;
            } else if ("POS".equals(medio) && operacion.matches("\\d{4,12}")) {
                codTransaccion = "POS:" + operacion;
            } else if (("YAPE".equals(medio) || "PLIN".equals(medio)) && operacion.matches("\\d{6}")) {
                codTransaccion = medio + ":" + operacion;
            } else {
                request.setAttribute("error", "Indique el medio de pago y un número de operación válido (Yape/Plin: 6 dígitos; POS: 4 a 12 dígitos).");
                request.getRequestDispatcher("error.jsp").forward(request, response);
                return;
            }

            Pago pago = new Pago();
            pago.setCita_idCita(idCita);
            pago.setMonto(monto);
            pago.setMetodoPago_idMetodo(2); // 2 = Efectivo (MetodoPago)
            pago.setCodigoTransaccion(codTransaccion);

            Comprobante comp = new Comprobante();
            comp.setSerie("B001");
            comp.setNombreCliente(nombreCliente);
            comp.setDniCliente(dniCliente);

            boolean exito = pagoDao.registrarPagoYComprobante(pago, comp);

            if (exito) {
                pagoDao.confirmarSiEnEspera(idCita);
                response.sendRedirect("ReservaController?accion=listar&msg=pagoEfectivoOk&boleta=" 
                        + comp.getCodigoBoletaCompleto());
            } else {
                request.setAttribute("error", "No se pudo registrar el pago en efectivo o la cita ya cuenta con un pago asociado.");
                request.getRequestDispatcher("error.jsp").forward(request, response);
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "No se pudo procesar el pago en efectivo. Verifique los datos e intente nuevamente.");
            request.getRequestDispatcher("error.jsp").forward(request, response);
        }
    }

    private void verBoleta(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String idPagoStr = request.getParameter("idPago");
            String idCitaStr = request.getParameter("idCita");
            String idCompStr = request.getParameter("idComprobante");

            Comprobante comp = null;
            if (idPagoStr != null && !idPagoStr.isEmpty()) {
                comp = pagoDao.obtenerComprobantePorPago(Integer.parseInt(idPagoStr));
            } else if (idCitaStr != null && !idCitaStr.isEmpty()) {
                comp = pagoDao.obtenerComprobantePorCita(Integer.parseInt(idCitaStr));
            } else if (idCompStr != null && !idCompStr.isEmpty()) {
                comp = pagoDao.obtenerComprobantePorId(Integer.parseInt(idCompStr));
            }

            // Ley 29733: un visitante solo ve boletas de sus propias reservas (pagadas o consultadas con código y DNI)
            if (comp != null && request.getSession().getAttribute("TipoRol") == null
                    && !citaPermitida(request, comp.getIdCita())) {
                response.sendRedirect("consultareserva.jsp?error=permiso");
                return;
            }
            if (comp != null) {
                request.setAttribute("comprobante", comp);
                request.setAttribute("yaPagado", "1".equals(request.getParameter("yaPagado")));
                request.setAttribute("codigoReserva", request.getParameter("codigoReserva"));
                request.getRequestDispatcher("boleta.jsp").forward(request, response);
            } else {
                request.setAttribute("error", "No se encontró el comprobante solicitado.");
                request.getRequestDispatcher("error.jsp").forward(request, response);
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Error al cargar el comprobante: " + e.getMessage());
            request.getRequestDispatcher("error.jsp").forward(request, response);
        }
    }

    /** Busca una reserva con su código (ART-RES-00018 o 18) y el DNI del paciente. */
    private void consultarReserva(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String codigo = request.getParameter("codigo") == null ? "" : request.getParameter("codigo").trim().toUpperCase();
        String dni = request.getParameter("dni") == null ? "" : request.getParameter("dni").trim();
        String numero = codigo.replaceAll("[^0-9]", "");
        if (numero.isEmpty() || !dni.matches("\\d{8}")) {
            response.sendRedirect("consultareserva.jsp?error=datos");
            return;
        }
        int idCita;
        try {
            idCita = Integer.parseInt(numero);
        } catch (NumberFormatException e) {
            response.sendRedirect("consultareserva.jsp?error=datos");
            return;
        }
        java.util.Map<String, Object> r = pagoDao.consultarReserva(idCita, dni);
        if (r == null) {
            response.sendRedirect("consultareserva.jsp?error=noexiste");
            return;
        }
        permitirCita(request, idCita);
        // R-10: el DNI validado queda en sesión; el formulario no lo puede alterar
        request.getSession().setAttribute("reservaDni:" + idCita, dni);
        request.setAttribute("formToken", pe.edu.utp.utils.FormToken.obtener(request));

        request.setAttribute("reserva", r);
        request.setAttribute("codigo", String.format("ART-RES-%05d", idCita));
        request.getRequestDispatcher("consultareserva.jsp").forward(request, response);
    }

    @SuppressWarnings("unchecked")
    private static void permitirCita(HttpServletRequest request, int idCita) {
        javax.servlet.http.HttpSession s = request.getSession();
        java.util.Set<Integer> ids = (java.util.Set<Integer>) s.getAttribute("citasPropias");
        if (ids == null) {
            ids = new java.util.HashSet<>();
            s.setAttribute("citasPropias", ids);
        }
        ids.add(idCita);
    }

    @SuppressWarnings("unchecked")
    private static boolean citaPermitida(HttpServletRequest request, int idCita) {
        Object ids = request.getSession().getAttribute("citasPropias");
        if(ids instanceof java.util.Set && ((java.util.Set<Integer>)ids).contains(idCita))return true;
        Object creada=request.getSession().getAttribute("reservaIdCita");
        return creada!=null && String.valueOf(idCita).equals(creada.toString());
    }

}
