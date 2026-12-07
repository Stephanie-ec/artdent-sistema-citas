<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Solicitudes y Reservas - Art Dent</title>
    <!-- Bootstrap 5.3 & Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <!-- Google Fonts -->
    <link href="https://fonts.googleapis.com/css2?family=Open+Sans:wght@400;600;700&family=Roboto:wght@500;700;900&display=swap" rel="stylesheet">
    <!-- Hoja de Estilos Oficial de Marca Art Dent -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=20261102b">
</head>

<body class="d-flex flex-column min-vh-100 bg-brand-light">
    <%
        HttpSession misesion = request.getSession(false);
        String usuario = (misesion != null) ? (String) misesion.getAttribute("Nombre") : null;
        if (usuario == null) {
            response.sendRedirect("iniciosesionerror.jsp");
            return;
        }
    %>

    <%@include file="NavPanel.jsp" %>

    <div class="d-flex flex-grow-1">
        <%@include file="Sidebar.jsp" %>

        <!-- Contenedor Principal de Solicitudes -->
        <main class="container-fluid p-4 d-flex flex-column flex-grow-1">
            <div class="mb-4">
                <h3 class="fw-bold text-brand-dark mb-1">
                    <span class="text-brand-primary">Solicitudes de Citas</span> y Reservas Web
                </h3>
                <p class="text-muted small mb-0">Gestión de flujo de recepción: validación de reservas web, citas presenciales, cobros y emisión de comprobantes de pago</p>
            </div>

            <!-- Alertas Informativas del Sistema -->
            <c:if test="${param.msg == 'presencialOk'}">
                <div class="alert alert-artdent-mint alert-dismissible fade show d-flex align-items-center mb-3" role="alert">
                    <i class="bi bi-check-circle-fill fs-4 me-2 text-brand-accent"></i>
                    <div>
                        <strong>¡Cita presencial registrada con éxito!</strong> Código generado: <span class="badge bg-brand-primary fs-6 font-monospace">${param.codigo}</span>.
                    </div>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            </c:if>

            <c:if test="${param.error == 'sinPago'}">
                <div class="alert alert-danger alert-dismissible fade show d-flex align-items-center mb-3" role="alert">
                    <i class="bi bi-exclamation-triangle-fill fs-4 me-2 text-danger"></i>
                    <div>
                        <strong>No se puede aprobar la reserva:</strong> La aprobación de reservas web requiere un pago registrado previamente (en ventanilla o en línea). Registre el cobro en efectivo antes de confirmar.
                    </div>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            </c:if>

            <c:if test="${param.msg == 'pagoEfectivoOk'}">
                <div class="alert alert-artdent-mint alert-dismissible fade show d-flex align-items-center mb-3" role="alert">
                    <i class="bi bi-cash-coin fs-4 me-2 text-brand-accent"></i>
                    <div>
                        <strong>¡Pago en ventanilla registrado con éxito!</strong> Se emitió el comprobante de pago <span class="badge bg-brand-primary fs-6 font-monospace">${param.boleta}</span>. La reserva quedó confirmada.
                    </div>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            </c:if>

            <c:if test="${param.msg == 'aprobadoOk'}">
                <div class="alert alert-artdent-mint alert-dismissible fade show d-flex align-items-center mb-3" role="alert">
                    <i class="bi bi-check-circle-fill fs-4 me-2 text-brand-accent"></i>
                    <div>
                        <strong>¡Reserva web aprobada!</strong> La cita ha pasado a estado <strong>Confirmado</strong>.
                    </div>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            </c:if>

            <c:if test="${param.msg == 'rechazadoOk'}">
                <div class="alert alert-warning alert-dismissible fade show d-flex align-items-center mb-3" role="alert">
                    <i class="bi bi-x-circle-fill fs-4 me-2 text-warning"></i>
                    <div>
                        <strong>Reserva rechazada:</strong> Se actualizó el estado a <strong>Rechazado</strong>.
                    </div>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            </c:if>

            <c:if test="${param.msg == 'canceladoOk'}">
                <div class="alert alert-secondary alert-dismissible fade show d-flex align-items-center mb-3" role="alert">
                    <i class="bi bi-ban fs-4 me-2"></i>
                    <div>
                        <strong>Cita cancelada:</strong> el estado cambió a <strong>Cancelado</strong>.
                    </div>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            </c:if>

            <!-- Resultado real del correo (RF09) -->
            <c:if test="${param.correo == '1'}">
                <div class="alert alert-info alert-dismissible fade show d-flex align-items-center mb-3" role="alert">
                    <i class="bi bi-envelope-check-fill fs-4 me-2"></i>
                    <div>Se envió el correo de aviso al paciente.</div>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            </c:if>
            <c:if test="${param.correo == '0'}">
                <div class="alert alert-warning alert-dismissible fade show d-flex align-items-center mb-3" role="alert">
                    <i class="bi bi-envelope-exclamation-fill fs-4 me-2"></i>
                    <div><strong>El correo no se pudo enviar.</strong> La cita se actualizó correctamente; el aviso al paciente quedó registrado en Notificaciones para reenviarlo.</div>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            </c:if>

            <!-- Barra de Acciones y Filtros -->
            <div class="card p-3 mb-4 border-0 shadow-sm" style="border-radius: 12px; background: #ffffff;">
                <div class="d-flex justify-content-between align-items-center flex-wrap gap-2">
                    <a href="CitaController?accion=formPresencial" class="btn btn-success fw-semibold rounded-pill px-4 shadow-sm ${sessionScope.TipoRol == 'Odontologo' ? 'd-none' : ''}">
                        <i class="bi bi-calendar-plus me-1"></i> + Registrar Cita Presencial
                    </a>

                    <div class="d-flex gap-2">
                        <form action="ReservaController" method="get">
                            <input type="hidden" name="accion" value="listar" />
                            <button type="submit" class="btn ${tipoLista == 'reserva' ? 'btn-primary text-white shadow-sm' : 'btn-outline-primary'} rounded-pill px-4 fw-semibold">
                                <i class="bi bi-globe me-1"></i> Reservas Web
                            </button>
                        </form>
                        <form action="ReservaController" method="get">
                            <input type="hidden" name="accion" value="listarCitas" />
                            <button type="submit" class="btn ${tipoLista == 'cita' ? 'btn-primary text-white shadow-sm' : 'btn-outline-primary'} rounded-pill px-4 fw-semibold">
                                <i class="bi bi-hospital me-1"></i> Citas Presenciales
                            </button>
                        </form>
                    </div>
                </div>
            </div>

            <!-- Tabla de Registros Clínicos -->
            <div class="card border-0 shadow-sm overflow-hidden flex-grow-1" style="border-radius: 12px;">
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead>
                            <tr>
                                <th class="text-start ps-4">Paciente</th>
                                <th>Fecha y Hora</th>
                                <th>Tratamiento</th>
                                <th>Estado</th>
                                <th>Pago / Comprobante</th>
                                <th class="text-center pe-4">Acciones</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:choose>
                                <c:when test="${tipoLista == 'reserva'}">
                                    <c:forEach var="reserva" items="${VerReserva}">
                                        <tr>
                                            <td class="fw-semibold text-start ps-4">
                                                <i class="bi bi-person-fill text-brand-primary me-1"></i>
                                                ${reserva.nombrePaciente} ${reserva.apellidoPaciente}
                                            </td>
                                            <td>
                                                <span class="d-block fw-semibold text-brand-dark">${reserva.diaReserva}</span>
                                                <small class="text-muted"><i class="bi bi-clock me-1"></i>${reserva.horaReserva}</small>
                                            </td>
                                            <td>
                                                <span class="badge bg-brand-light text-brand-dark border px-2 py-1">${reserva.tipoServicio}</span>
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${reserva.estado == 'En espera'}">
                                                        <span class="badge bg-mint text-dark px-2 py-1"><i class="bi bi-clock me-1"></i>En espera</span>
                                                    </c:when>
                                                    <c:when test="${reserva.estado == 'Confirmado'}">
                                                        <span class="badge bg-brand-primary text-white px-2 py-1"><i class="bi bi-check-circle me-1"></i>Confirmado</span>
                                                    </c:when>
                                                    <c:when test="${reserva.estado == 'Completado'}">
                                                        <span class="badge bg-brand-accent text-white px-2 py-1"><i class="bi bi-check2-all me-1"></i>Completado</span>
                                                    </c:when>
                                                    <c:when test="${reserva.estado == 'Rechazado'}">
                                                        <span class="badge bg-danger text-white px-2 py-1"><i class="bi bi-x-circle me-1"></i>Rechazado</span>
                                                    </c:when>
                                                    <c:when test="${reserva.estado == 'Cancelado'}">
                                                        <span class="badge bg-secondary text-white px-2 py-1"><i class="bi bi-slash-circle me-1"></i>Cancelado</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge bg-light text-dark px-2 py-1">${reserva.estado}</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>

                                            <!-- Pago / Comprobante -->
                                            <td>
                                                <c:choose>
                                                    <c:when test="${reserva.tienePago}">
                                                        <span class="badge bg-mint text-dark px-2 py-1 d-inline-block mb-1">
                                                            <i class="bi bi-check-circle-fill text-brand-accent me-1"></i>Pagado
                                                        </span>
                                                        <div class="small font-monospace fw-bold text-brand-dark">${reserva.codigoBoleta}</div>
                                                        <c:if test="${not empty reserva.metodoPago}"><div class="small text-muted"><c:out value="${reserva.metodoPago}"/></div></c:if>
                                                        <a href="PagoController?action=verBoleta&idCita=${reserva.idReserva}" target="_blank" class="btn btn-sm btn-outline-primary mt-1 py-0 px-2 rounded-pill" title="Ver comprobante de pago">
                                                            <i class="bi bi-receipt"></i> Comprobante
                                                        </a>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <c:if test="${reserva.comprobantePendiente}">
                                                        <span class="badge bg-info text-dark px-2 py-1 d-inline-block mb-1"><i class="bi bi-phone me-1"></i>Yape/Plin por verificar</span>
                                                        <div><a href="PagoManualController" class="btn btn-sm btn-outline-primary mt-1 py-0 px-2 rounded-pill ${sessionScope.TipoRol == 'Odontologo' ? 'd-none' : ''}"><i class="bi bi-search me-1"></i>Verificar</a></div>
                                                        </c:if>
                                                        <c:if test="${not reserva.comprobantePendiente}">
                                                        <span class="badge bg-warning text-dark px-2 py-1 d-inline-block mb-1">
                                                            <i class="bi bi-hourglass-split me-1"></i>Pendiente
                                                        </span>
                                                        <c:if test="${reserva.estado == 'En espera' && sessionScope.TipoRol != 'Odontologo'}">
                                                            <div>
                                                                <button type="button" class="btn btn-sm btn-outline-success mt-1 py-0 px-2 rounded-pill" data-bs-toggle="modal" data-bs-target="#modalPagoReserva${reserva.idReserva}" title="Cobrar en Efectivo (Ventanilla)">
                                                                    <i class="bi bi-cash-coin me-1"></i>Cobrar
                                                                </button>
                                                            </div>
                                                        </c:if>
                                                        </c:if>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>

                                            <!-- Acciones -->
                                            <td class="text-center pe-4">
                                                <div class="acciones-fila">
                                                    <c:choose>
                                                        <c:when test="${reserva.estado == 'Cancelado' || reserva.estado == 'Rechazado'}">
                                                            <c:if test="${not reserva.tienePago}"><form action="ReprogramacionController" method="post" class="d-inline">
                                                                <input type="hidden" name="idReserva" value="${reserva.idReserva}" />
                                                                <input type="hidden" name="accion" value="deleteReserva" />
                                                                <button class="btn btn-accion btn-outline-danger" type="submit" title="Eliminar registro">
                                                                    <i class="bi bi-trash"></i>
                                                                </button>
                                                            </form></c:if>
                                                        </c:when>

                                                        <c:otherwise>
                                                            <c:choose>
                                                                <c:when test="${reserva.estado == 'En espera' && sessionScope.TipoRol != 'Odontologo'}">
                                                                    <c:choose>
                                                                        <c:when test="${reserva.tienePago}">
                                                                            <form action="ReprogramacionController" method="post" class="d-inline">
                                                                                <input type="hidden" name="idReserva" value="${reserva.idReserva}" />
                                                                                <input type="hidden" name="estado" value="${reserva.estado}" />
                                                                                <input type="hidden" name="accion" value="updateEstadoConfirmar" />
                                                                                <button class="btn btn-accion btn-primary" type="submit" title="Aprobar reserva web verificada">
                                                                                    <i class="bi bi-check-lg"></i>
                                                                                </button>
                                                                            </form>
                                                                        </c:when>
                                                                        <c:otherwise>
                                                                            <button class="btn btn-accion btn-secondary" type="button" data-bs-toggle="modal" data-bs-target="#modalSinPago${reserva.idReserva}" title="Bloqueado: Requiere Pago">
                                                                                <i class="bi bi-lock-fill"></i>
                                                                            </button>
                                                                        </c:otherwise>
                                                                    </c:choose>

                                                                    <button type="button" class="btn btn-accion btn-outline-danger" data-bs-toggle="modal" data-bs-target="#modalRechazoReserva${reserva.idReserva}" title="Rechazar reserva con motivo">
                                                                        <i class="bi bi-x-lg"></i>
                                                                    </button>
                                                                </c:when>



                                                                <c:when test="${(reserva.estado == 'Confirmado' || reserva.estado == 'Reprogramado') && (sessionScope.TipoRol == 'Odontologo' || sessionScope.TipoRol == 'Administrador')}">
                                                                    <form action="AtencionController" method="get" class="d-inline">
                                                                        <input type="hidden" name="cita" value="${reserva.idReserva}" />
                                                                        <button class="btn btn-accion btn-success" type="submit" title="Finalizar atención"><i class="bi bi-clipboard2-check"></i></button>
                                                                    </form>
                                                                </c:when>
                                                            </c:choose>

                                                            <!-- Reprogramar -->
                                                            <form action="ReprogramacionController" method="get" class="d-inline">
                                                                <input type="hidden" name="id" value="${reserva.idReserva}" />
                                                                <input type="hidden" name="accion" value="VerReproRe" />
                                                                <button class="btn btn-accion btn-outline-primary ${sessionScope.TipoRol == 'Odontologo' ? 'd-none' : ''}" type="submit" title="Reprogramar fecha u hora">
                                                                    <i class="bi bi-calendar2-range"></i>
                                                                </button>
                                                            </form>

                                                            <c:if test="${(reserva.estado == 'Confirmado' || reserva.estado == 'Reprogramado') && sessionScope.TipoRol != 'Odontologo'}">
                                                            <form action="ReprogramacionController" method="post" class="d-inline" onsubmit="return confirm('¿Marcar que el paciente no asistió? Solo es posible después de la hora de la cita.');">
                                                                <input type="hidden" name="idReserva" value="${reserva.idReserva}" />
                                                                <input type="hidden" name="accion" value="updateEstadoNoAsistio" />
                                                                <button class="btn btn-accion btn-outline-danger" type="submit" title="Marcar inasistencia">
                                                                    <i class="bi bi-person-x"></i>
                                                                </button>
                                                            </form>
                                                            </c:if>
                                                            <!-- Cancelar: solo citas vigentes y con confirmación -->
                                                            <c:if test="${reserva.estado == 'En espera' || reserva.estado == 'Confirmado' || reserva.estado == 'Reprogramado'}">
                                                            <form action="ReprogramacionController" method="post" class="d-inline" onsubmit="return confirm('¿Cancelar esta reserva? Se enviará un correo al paciente.');">
                                                                <input type="hidden" name="idReserva" value="${reserva.idReserva}" />
                                                                <input type="hidden" name="accion" value="updateEstadoCancelar" />
                                                                <button class="btn btn-accion btn-outline-secondary ${sessionScope.TipoRol == 'Odontologo' ? 'd-none' : ''}" type="submit" title="Cancelar reserva">
                                                                    <i class="bi bi-ban"></i>
                                                                </button>
                                                            </form>
                                                            </c:if>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </div>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </c:when>

                                <c:when test="${tipoLista == 'cita'}">
                                    <c:forEach var="cita" items="${VerCita}">
                                        <tr>
                                            <td class="fw-semibold text-start ps-4">
                                                <i class="bi bi-person-fill text-brand-primary me-1"></i>
                                                ${cita.nombrePaciente} ${cita.apellidoPaciente}
                                            </td>
                                            <td>
                                                <span class="d-block fw-semibold text-brand-dark">${cita.diaReserva}</span>
                                                <small class="text-muted"><i class="bi bi-clock me-1"></i>${cita.horaReserva}</small>
                                            </td>
                                            <td>
                                                <span class="badge bg-brand-light text-brand-dark border px-2 py-1">${cita.tipoServicio}</span>
                                            </td>
                                            <td>
                                                <span class="badge ${cita.estado == 'Confirmado' ? 'bg-brand-primary text-white' : (cita.estado == 'Completado' ? 'bg-brand-accent text-white' : 'bg-secondary text-white')} px-2 py-1">
                                                    ${cita.estado}
                                                </span>
                                            </td>

                                            <!-- Pago / Comprobante -->
                                            <td>
                                                <c:choose>
                                                    <c:when test="${cita.tienePago}">
                                                        <span class="badge bg-mint text-dark px-2 py-1 d-inline-block mb-1">
                                                            <i class="bi bi-check-circle-fill text-brand-accent me-1"></i>Pagado
                                                        </span>
                                                        <div class="small font-monospace fw-bold text-brand-dark">${cita.codigoBoleta}</div>
                                                        <c:if test="${not empty cita.metodoPago}"><div class="small text-muted"><c:out value="${cita.metodoPago}"/></div></c:if>
                                                        <a href="PagoController?action=verBoleta&idCita=${cita.idCita}" target="_blank" class="btn btn-sm btn-outline-primary mt-1 py-0 px-2 rounded-pill" title="Ver comprobante de pago">
                                                            <i class="bi bi-receipt"></i> Comprobante
                                                        </a>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <c:if test="${cita.comprobantePendiente}">
                                                        <span class="badge bg-info text-dark px-2 py-1 d-inline-block mb-1"><i class="bi bi-phone me-1"></i>Yape/Plin por verificar</span>
                                                        <div><a href="PagoManualController" class="btn btn-sm btn-outline-primary mt-1 py-0 px-2 rounded-pill ${sessionScope.TipoRol == 'Odontologo' ? 'd-none' : ''}"><i class="bi bi-search me-1"></i>Verificar</a></div>
                                                        </c:if>
                                                        <c:if test="${not cita.comprobantePendiente}">
                                                        <span class="badge bg-warning text-dark px-2 py-1 d-inline-block mb-1">
                                                            <i class="bi bi-hourglass-split me-1"></i>Pendiente
                                                        </span>
                                                        <div>
                                                            <button type="button" class="btn btn-sm btn-outline-success mt-1 py-0 px-2 rounded-pill ${sessionScope.TipoRol == 'Odontologo' ? 'd-none' : ''}" data-bs-toggle="modal" data-bs-target="#modalPagoCita${cita.idCita}" title="Cobrar en Efectivo (Ventanilla)">
                                                                <i class="bi bi-cash-coin me-1"></i>Cobrar
                                                            </button>
                                                        </div>
                                                        </c:if>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>

                                            <!-- Acciones Cita -->
                                            <td class="text-center pe-4">
                                                <div class="acciones-fila">
                                                    <c:choose>
                                                        <c:when test="${cita.estado == 'Cancelado'}">
                                                            <c:if test="${not cita.tienePago}"><form action="ReprogramacionController" method="post" class="d-inline">
                                                                <input type="hidden" name="idCita" value="${cita.idCita}" />
                                                                <input type="hidden" name="accion" value="deleteCita" />
                                                                <button class="btn btn-accion btn-outline-danger" type="submit" title="Eliminar registro"><i class="bi bi-trash"></i></button>
                                                            </form></c:if>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <c:choose>
                                                                <c:when test="${cita.estado == 'En espera' && sessionScope.TipoRol != 'Odontologo'}">
                                                                    <form action="ReprogramacionController" method="post" class="d-inline">
                                                                        <input type="hidden" name="idCita" value="${cita.idCita}" />
                                                                        <input type="hidden" name="estado" value="${cita.estado}" />
                                                                        <input type="hidden" name="accion" value="updateEstadoConfirmarCita" />
                                                                        <button class="btn btn-accion btn-primary" type="submit" title="Confirmar cita"><i class="bi bi-check-lg"></i></button>
                                                                    </form>
                                                                </c:when>
                                                                <c:when test="${(cita.estado == 'Confirmado' || cita.estado == 'Reprogramado') && (sessionScope.TipoRol == 'Odontologo' || sessionScope.TipoRol == 'Administrador')}">
                                                                    <form action="AtencionController" method="get" class="d-inline">
                                                                        <input type="hidden" name="cita" value="${cita.idCita}" />
                                                                        <button class="btn btn-accion btn-success" type="submit" title="Finalizar atención"><i class="bi bi-clipboard2-check"></i></button>
                                                                    </form>
                                                                </c:when>
                                                            </c:choose>
                                                            <form action="ReprogramacionController" method="get" class="d-inline">
                                                                <input type="hidden" name="id" value="${cita.idCita}" />
                                                                <input type="hidden" name="accion" value="VerReproCi" />
                                                                <button class="btn btn-accion btn-outline-primary ${sessionScope.TipoRol == 'Odontologo' ? 'd-none' : ''}" type="submit" title="Reprogramar fecha u hora">
                                                                    <i class="bi bi-calendar2-range"></i>
                                                                </button>
                                                            </form>
                                                            <c:if test="${cita.estado == 'Confirmado' || cita.estado == 'Reprogramado'}">
                                                            <form action="ReprogramacionController" method="post" class="d-inline" onsubmit="return confirm('¿Marcar que el paciente no asistió? Solo es posible después de la hora de la cita.');">
                                                                <input type="hidden" name="idCita" value="${cita.idCita}" />
                                                                <input type="hidden" name="accion" value="updateEstadoNoAsistioCita" />
                                                                <button class="btn btn-accion btn-outline-danger" type="submit" title="Marcar inasistencia">
                                                                    <i class="bi bi-person-x"></i>
                                                                </button>
                                                            </form>
                                                            </c:if>
                                                            <c:if test="${cita.estado == 'En espera' || cita.estado == 'Confirmado' || cita.estado == 'Reprogramado'}">
                                                            <form action="ReprogramacionController" method="post" class="d-inline" onsubmit="return confirm('¿Cancelar esta cita? Se enviará un correo al paciente.');">
                                                                <input type="hidden" name="idCita" value="${cita.idCita}" />
                                                                <input type="hidden" name="accion" value="updateEstadoCanceladoCita" />
                                                                <button class="btn btn-accion btn-outline-secondary ${sessionScope.TipoRol == 'Odontologo' ? 'd-none' : ''}" type="submit" title="Cancelar cita">
                                                                    <i class="bi bi-ban"></i>
                                                                </button>
                                                            </form>
                                                            </c:if>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </div>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </c:when>

                                <c:otherwise>
                                    <tr>
                                        <td colspan="6" class="text-center py-4 text-muted">No se registran citas ni reservas en esta bandeja.</td>
                                    </tr>
                                </c:otherwise>
                            </c:choose>
                        </tbody>
                    </table>
                </div>
                <div class="leyenda-acciones px-3 py-2 border-top">
                    Acciones:
                    <i class="bi bi-check-lg"></i>Aprobar / confirmar
                    <i class="bi bi-x-lg"></i>Rechazar
                    <i class="bi bi-clipboard2-check"></i>Completar
                    <i class="bi bi-calendar2-range"></i>Reprogramar
                    <i class="bi bi-ban"></i>Cancelar
                    <i class="bi bi-person-x"></i>No asistió
                    <i class="bi bi-trash"></i>Eliminar
                </div>
            </div>
        </main>
    </div>

    <!-- Modals de Cobro y Rechazo (con paleta de marca) -->
    <c:if test="${tipoLista == 'reserva'}">
        <c:forEach var="reserva" items="${VerReserva}">
            <!-- Modal de Pago Efectivo Reserva -->
            <div class="modal fade" id="modalPagoReserva${reserva.idReserva}" tabindex="-1" aria-hidden="true">
                <div class="modal-dialog modal-dialog-centered">
                    <div class="modal-content border-0 shadow-lg" style="border-radius: 16px; overflow: hidden;">
                        <form action="PagoController" method="post">
                            <input type="hidden" name="action" value="registrarPagoEfectivo" />
                            <input type="hidden" name="idCita" value="${reserva.idReserva}" />

                            <div class="modal-header bg-brand-primary text-white border-0 py-3">
                                <h5 class="modal-title fw-bold text-white d-flex align-items-center gap-2">
                                    <i class="bi bi-cash-coin"></i> Registrar Cobro en Ventanilla
                                </h5>
                                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                            </div>
                            <div class="modal-body p-4">
                                <p class="text-muted small mb-3">
                                    Se registrará el cobro físico y se emitirá correlativamente el <strong>Comprobante de pago (Serie B001)</strong>.
                                </p>
                                <div class="mb-3">
                                    <label class="form-label small fw-bold text-muted">Nombre del Paciente / Pagador</label>
                                    <input type="text" class="form-control" name="nombreCliente" value="${reserva.nombrePaciente} ${reserva.apellidoPaciente}" required />
                                </div>
                                <div class="mb-3">
                                    <label class="form-label small fw-bold text-muted">DNI del Pagador</label>
                                    <input type="text" class="form-control font-monospace" name="dniCliente" placeholder="DNI del pagador" maxlength="8" required />
                                </div>
                                <div class="mb-3">
                                    <label class="form-label small fw-bold text-muted">Medio de pago en ventanilla</label>
                                    <select class="form-select" name="medio" onchange="var op=this.form.querySelector('[name=operacion]');op.parentElement.classList.toggle('d-none',this.value==='EFECTIVO');op.required=this.value!=='EFECTIVO';op.pattern=(this.value==='POS'?'[0-9]{4,12}':'[0-9]{6}');">
                                        <option value="EFECTIVO">Efectivo</option>
                                        <option value="POS">Tarjeta (POS de la clínica)</option>
                                        <option value="YAPE">Yape al número de la clínica</option>
                                        <option value="PLIN">Plin al número de la clínica</option>
                                    </select>
                                </div>
                                <div class="mb-3 d-none">
                                    <label class="form-label small fw-bold text-muted">N.° de operación (voucher o Yape/Plin)</label>
                                    <input type="text" class="form-control font-monospace" name="operacion" inputmode="numeric" maxlength="12" oninput="this.value=this.value.replace(/[^0-9]/g,'')" placeholder="Ej.: 123456" />
                                </div>
                                <div class="mb-3">
                                    <label class="form-label small fw-bold text-muted">Monto del Servicio (S/)</label>
                                    <div class="input-group">
                                        <span class="input-group-text">S/</span>
                                        <input type="number" step="0.01" class="form-control font-monospace fw-bold" name="monto" value="${reserva.importe}" readonly required />
                                    </div>
                                </div>
                            </div>
                            <div class="modal-footer bg-light border-0">
                                <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Cancelar</button>
                                <button type="submit" class="btn btn-success fw-bold px-4">
                                    <i class="bi bi-check-circle me-1"></i> Confirmar Cobro
                                </button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>

            <!-- Modal Rechazo de Reserva -->
            <div class="modal fade" id="modalRechazoReserva${reserva.idReserva}" tabindex="-1" aria-hidden="true">
                <div class="modal-dialog modal-dialog-centered">
                    <div class="modal-content border-0 shadow-lg" style="border-radius: 16px; overflow: hidden;">
                        <form action="ReprogramacionController" method="post">
                            <input type="hidden" name="accion" value="rechazarReservaWeb" />
                            <input type="hidden" name="idReserva" value="${reserva.idReserva}" />

                            <div class="modal-header bg-danger text-white border-0 py-3">
                                <h5 class="modal-title fw-bold text-white d-flex align-items-center gap-2">
                                    <i class="bi bi-x-circle"></i> Rechazar Reserva Web
                                </h5>
                                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                            </div>
                            <div class="modal-body p-4">
                                <div class="alert alert-warning border-0 small mb-3">
                                    <i class="bi bi-exclamation-circle me-1"></i> La reserva pasará a estado <strong>Rechazado</strong> y el motivo será notificado por correo electrónico al paciente.
                                </div>
                                <div class="mb-3">
                                    <label class="form-label small fw-bold text-muted">Motivo del Rechazo</label>
                                    <select class="form-select" name="motivo" required>
                                        <option value="Datos falsos o incompletos del paciente">Datos falsos o incompletos del paciente</option>
                                        <option value="Cruce de horario con cita presencial">Cruce de horario con cita presencial</option>
                                        <option value="Indisponibilidad imprevista del odontólogo">Indisponibilidad imprevista del odontólogo</option>
                                        <option value="Servicio requiere evaluación previa presencial">Servicio requiere evaluación previa presencial</option>
                                        <option value="Reserva duplicada por el mismo usuario">Reserva duplicada por el mismo usuario</option>
                                        <option value="Falta de pago oportuno en ventanilla">Falta de pago oportuno en ventanilla</option>
                                    </select>
                                </div>
                            </div>
                            <div class="modal-footer bg-light border-0">
                                <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Cancelar</button>
                                <button type="submit" class="btn btn-danger fw-bold px-4">
                                    <i class="bi bi-x-lg me-1"></i> Confirmar Rechazo
                                </button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>

            <!-- Modal Aviso: la reserva aún no tiene pago verificado -->
            <div class="modal fade" id="modalSinPago${reserva.idReserva}" tabindex="-1" aria-hidden="true">
                <div class="modal-dialog modal-dialog-centered">
                    <div class="modal-content border-0 shadow-lg" style="border-radius: 16px; overflow: hidden;">
                        <div class="modal-header bg-warning-subtle border-0 py-3">
                            <h5 class="modal-title fw-bold text-dark d-flex align-items-center gap-2">
                                <i class="bi bi-lock-fill text-warning-emphasis"></i> Pago pendiente de verificación
                            </h5>
                            <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                        </div>
                        <div class="modal-body p-4">
                            <p class="mb-3">La reserva <strong>#RES-${reserva.idReserva}</strong> todavía no tiene un pago verificado registrado.</p>
                            <ul class="small text-muted mb-0 ps-3">
                                <li>Para confirmarla hoy, use el botón <strong>Cobrar</strong> de la fila y registre el cobro en ventanilla.</li>
                                <li>Si el paciente envió su comprobante Yape/Plin, espere la verificación en <strong>Pagos Yape / Plin y devoluciones</strong>.</li>
                            </ul>
                        </div>
                        <div class="modal-footer bg-light border-0">
                            <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Entendido</button>
                        </div>
                    </div>
                </div>
            </div>
        </c:forEach>
    </c:if>

    <!-- Modal Pago Efectivo Cita Presencial -->
    <c:if test="${tipoLista == 'cita'}">
        <c:forEach var="cita" items="${VerCita}">
            <div class="modal fade" id="modalPagoCita${cita.idCita}" tabindex="-1" aria-hidden="true">
                <div class="modal-dialog modal-dialog-centered">
                    <div class="modal-content border-0 shadow-lg" style="border-radius: 16px; overflow: hidden;">
                        <form action="PagoController" method="post">
                            <input type="hidden" name="action" value="registrarPagoEfectivo" />
                            <input type="hidden" name="idCita" value="${cita.idCita}" />

                            <div class="modal-header bg-brand-primary text-white border-0 py-3">
                                <h5 class="modal-title fw-bold text-white d-flex align-items-center gap-2">
                                    <i class="bi bi-cash-coin"></i> Registrar Cobro Presencial
                                </h5>
                                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                            </div>
                            <div class="modal-body p-4">
                                <p class="text-muted small mb-3">
                                    Emisión de <strong>Comprobante de pago (Serie B001)</strong> para cita en consultorio.
                                </p>
                                <div class="mb-3">
                                    <label class="form-label small fw-bold text-muted">Nombre del Paciente / Pagador</label>
                                    <input type="text" class="form-control" name="nombreCliente" value="${cita.nombrePaciente} ${cita.apellidoPaciente}" required />
                                </div>
                                <div class="mb-3">
                                    <label class="form-label small fw-bold text-muted">DNI del Pagador</label>
                                    <input type="text" class="form-control font-monospace" name="dniCliente" placeholder="DNI del pagador" maxlength="8" required />
                                </div>
                                <div class="mb-3">
                                    <label class="form-label small fw-bold text-muted">Medio de pago en ventanilla</label>
                                    <select class="form-select" name="medio" onchange="var op=this.form.querySelector('[name=operacion]');op.parentElement.classList.toggle('d-none',this.value==='EFECTIVO');op.required=this.value!=='EFECTIVO';op.pattern=(this.value==='POS'?'[0-9]{4,12}':'[0-9]{6}');">
                                        <option value="EFECTIVO">Efectivo</option>
                                        <option value="POS">Tarjeta (POS de la clínica)</option>
                                        <option value="YAPE">Yape al número de la clínica</option>
                                        <option value="PLIN">Plin al número de la clínica</option>
                                    </select>
                                </div>
                                <div class="mb-3 d-none">
                                    <label class="form-label small fw-bold text-muted">N.° de operación (voucher o Yape/Plin)</label>
                                    <input type="text" class="form-control font-monospace" name="operacion" inputmode="numeric" maxlength="12" oninput="this.value=this.value.replace(/[^0-9]/g,'')" placeholder="Ej.: 123456" />
                                </div>
                                <div class="mb-3">
                                    <label class="form-label small fw-bold text-muted">Monto del Servicio (S/)</label>
                                    <div class="input-group">
                                        <span class="input-group-text">S/</span>
                                        <input type="number" step="0.01" class="form-control font-monospace fw-bold" name="monto" value="${cita.costo}" readonly required />
                                    </div>
                                </div>
                            </div>
                            <div class="modal-footer bg-light border-0">
                                <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Cancelar</button>
                                <button type="submit" class="btn btn-success fw-bold px-4">
                                    <i class="bi bi-check-circle me-1"></i> Emitir comprobante
                                </button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </c:forEach>
    </c:if>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
