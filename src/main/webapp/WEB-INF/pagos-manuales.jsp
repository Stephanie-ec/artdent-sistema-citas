<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!doctype html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title>Pagos Yape / Plin — ArtDent</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=20261107">
</head>
<body class="bg-light">
<%@include file="/header.jsp"%>
<main class="container py-4" style="max-width:960px">
    <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
        <h1 class="h3 mb-0 text-brand-dark"><i class="bi bi-phone text-brand-primary me-2"></i>Pagos Yape / Plin</h1>
        <c:choose>
            <c:when test="${personalPagos}"><a class="btn btn-outline-secondary" href="${pageContext.request.contextPath}/ReservaController?accion=listarReservasPorDia"><i class="bi bi-arrow-left me-1"></i>Volver al calendario</a></c:when>
            <c:otherwise><a class="btn btn-outline-secondary" href="${pageContext.request.contextPath}/consultareserva.jsp"><i class="bi bi-arrow-left me-1"></i>Volver a Mi reserva</a></c:otherwise>
        </c:choose>
    </div>
    <c:choose>
        <c:when test="${param.guardado == 'aprobado'}"><p class="alert alert-success" role="status"><i class="bi bi-check-circle me-1"></i>Pago aprobado. La reserva quedó confirmada y se emitió la boleta.</p></c:when>
        <c:when test="${param.guardado == 'rechazado'}"><p class="alert alert-warning" role="status"><i class="bi bi-x-circle me-1"></i>Comprobante rechazado. Se avisó al paciente con el motivo.</p></c:when>
        <c:when test="${param.guardado == 'devuelto'}"><p class="alert alert-success" role="status"><i class="bi bi-check-circle me-1"></i>Devolución registrada.</p></c:when>
        <c:when test="${param.guardado == '1'}"><p class="alert alert-success" role="status"><i class="bi bi-check-circle me-1"></i>Comprobante enviado. La clínica lo revisará; mientras esté pendiente todavía no cuenta como pago.</p></c:when>
    </c:choose>
    <c:if test="${not personalPagos && not empty citaPago}">
        <section class="card border-0 shadow-sm p-4 my-3">
            <h2 class="h5">Comprobantes de la reserva <c:out value="${citaPago}"/></h2>
            <c:choose>
                <c:when test="${permiteSolicitud}">
                    <p>Importe completo: S/ <strong><c:out value="${importePago}"/></strong>. La clínica verificará el movimiento antes de confirmar el pago.</p>
                    <c:if test="${pagoEnLineaDisponible}">
                        <div class="p-3 bg-white border rounded-3 mb-3">
                            <h3 class="h6"><i class="bi bi-credit-card text-brand-primary me-1"></i>Pagar ahora con tarjeta</h3>
                            <p class="small text-muted mb-2">Será redirigido al checkout seguro de Mercado Pago. El pago se registra automáticamente al aprobarse.</p>
                            <form action="${pageContext.request.contextPath}/PagoEnLinea" method="post">
                                <input type="hidden" name="accion" value="crear"><input type="hidden" name="cita" value="${citaPago}"><input type="hidden" name="formToken" value="${sessionScope.formToken}">
                                <button class="btn btn-primary"><i class="bi bi-credit-card me-1"></i>Pagar S/ <c:out value="${importePago}"/> en línea</button>
                            </form>
                        </div>
                    </c:if>
                    <c:choose>
                        <c:when test="${canalConfigurado}">
                            <p class="p-3 bg-brand-light rounded-3">Titular: <strong><c:out value="${titularPago}"/></strong> · Número: <strong><c:out value="${numeroPago}"/></strong></p>
                            <form action="${pageContext.request.contextPath}/PagoManualController" method="post" enctype="multipart/form-data">
                                <input type="hidden" name="accion" value="solicitar"><input type="hidden" name="cita" value="${citaPago}"><input type="hidden" name="formToken" value="${sessionScope.formToken}">
                                <label class="form-label" for="canal">Canal</label><select class="form-select mb-2" name="canal" id="canal"><option value="YAPE">Yape</option><option value="PLIN">Plin</option></select>
                                <label class="form-label" for="codigo">Código de operación</label><input class="form-control mb-2" name="codigo" id="codigo" required minlength="6" maxlength="6" pattern="[0-9]{6}" inputmode="numeric" title="Exactamente 6 números, como aparece en Yape o Plin">
                                <label class="form-label" for="nombre">Nombre del titular del comprobante</label><input class="form-control mb-2" name="nombre" id="nombre" required minlength="3" maxlength="100">
                                <label class="form-label" for="dni">DNI del titular</label><input class="form-control mb-2" name="dni" id="dni" required pattern="[0-9]{8}" maxlength="8" inputmode="numeric">
                                <label class="form-label" for="comprobante">Comprobante JPEG o PNG (máximo 5 MB y 12 megapíxeles)</label><input class="form-control mb-3" type="file" name="comprobante" id="comprobante" accept="image/png,image/jpeg" required>
                                <button class="btn btn-primary"><i class="bi bi-upload me-1"></i>Enviar para verificación</button>
                            </form>
                        </c:when>
                        <c:otherwise><p class="alert alert-info mb-0">Yape/Plin está pendiente de configuración. Puede pagar en ventanilla.</p></c:otherwise>
                    </c:choose>
                </c:when>
                <c:otherwise><p class="alert alert-info mb-0">No envíe otro pago mientras la cita esté pagada, anulada o tenga un comprobante pendiente. Revise el estado de sus solicitudes y devoluciones.</p></c:otherwise>
            </c:choose>
        </section>
    </c:if>
    <c:set var="nPend" value="0"/><c:set var="nHist" value="0"/><c:set var="nDev" value="0"/>
    <c:forEach var="x" items="${solicitudes}"><c:choose><c:when test="${x.estado == 'PENDIENTE'}"><c:set var="nPend" value="${nPend + 1}"/></c:when><c:otherwise><c:set var="nHist" value="${nHist + 1}"/></c:otherwise></c:choose></c:forEach>
    <c:forEach var="x" items="${devoluciones}"><c:if test="${x.estado == 'PENDIENTE'}"><c:set var="nDev" value="${nDev + 1}"/></c:if></c:forEach>
    <ul class="nav nav-tabs mt-4" role="tablist">
        <li class="nav-item" role="presentation"><button class="nav-link active" data-bs-toggle="tab" data-bs-target="#tabPend" type="button" role="tab">Por verificar <span class="badge bg-warning text-dark">${nPend}</span></button></li>
        <li class="nav-item" role="presentation"><button class="nav-link" data-bs-toggle="tab" data-bs-target="#tabDev" type="button" role="tab">Devoluciones <span class="badge ${nDev > 0 ? 'bg-danger' : 'bg-secondary'}">${nDev}</span></button></li>
        <li class="nav-item" role="presentation"><button class="nav-link" data-bs-toggle="tab" data-bs-target="#tabHist" type="button" role="tab">Historial <span class="badge bg-secondary">${nHist}</span></button></li>
    </ul>
    <div class="tab-content border border-top-0 rounded-bottom p-3 bg-white">
    <div class="tab-pane fade show active" id="tabPend" role="tabpanel">
    <c:set var="hayPend" value="false"/>
    <c:forEach var="s" items="${solicitudes}"><c:if test="${s.estado == 'PENDIENTE'}"><c:set var="hayPend" value="true"/>
        <section class="card border-0 shadow-sm p-3 mb-3">
            <h3 class="h6">Reserva <c:out value="${s.cita}"/> · <c:out value="${s.canal}"/> · S/ <c:out value="${s.monto}"/></h3>
            <p class="mb-1">Operación <c:out value="${s.codigo}"/> · <span class="badge ${s.estado == 'APROBADA' ? 'bg-success' : (s.estado == 'RECHAZADA' ? 'bg-danger' : 'bg-warning text-dark')}"><c:out value="${s.estado}"/></span> · <c:out value="${s.creada}"/></p>
            <p class="mb-1 small">Paciente: <strong><c:out value="${s.paciente}"/></strong> (DNI <c:out value="${s.dniPaciente}"/>) · Titular del pago: <strong><c:out value="${s.titular}"/></strong> (DNI <c:out value="${s.dniTitular}"/>)
                <c:choose><c:when test="${s.dniPaciente == s.dniTitular}"><span class="badge bg-success-subtle text-success-emphasis ms-1">Mismo DNI</span></c:when><c:otherwise><span class="badge bg-warning-subtle text-warning-emphasis ms-1">Pagó otra persona: verificar</span></c:otherwise></c:choose></p>
            <c:if test="${not empty s.motivo}"><p class="text-danger small">Motivo: <c:out value="${s.motivo}"/></p></c:if>
            <a href="${pageContext.request.contextPath}/PagoManualController?accion=adjunto&amp;id=${s.id}" target="_blank" rel="noopener">Ver comprobante adjunto</a>
            <c:if test="${personalPagos && s.estado == 'PENDIENTE'}">
                <form action="${pageContext.request.contextPath}/PagoManualController" method="post" class="mt-3">
                    <input type="hidden" name="id" value="${s.id}"><input type="hidden" name="formToken" value="${sessionScope.formToken}"><input type="hidden" name="accion" value="aprobar">
                    <label class="small d-block"><input type="checkbox" name="verificado" value="si" required> Verifiqué canal, código, titular e importe en el movimiento bancario.</label>
                    <button class="btn btn-success btn-sm mt-2">Aprobar pago</button>
                </form>
                <form action="${pageContext.request.contextPath}/PagoManualController" method="post" class="mt-2">
                    <input type="hidden" name="id" value="${s.id}"><input type="hidden" name="formToken" value="${sessionScope.formToken}"><input type="hidden" name="accion" value="rechazar">
                    <label for="motivo${s.id}" class="form-label small">Motivo del rechazo</label>
                    <input class="form-control mb-2" name="motivo" id="motivo${s.id}" maxlength="300" required>
                    <button class="btn btn-outline-danger btn-sm">Rechazar comprobante</button>
                </form>
            </c:if>
        </section>
    </c:if></c:forEach>
    <c:if test="${not hayPend}"><p class="text-muted">No hay comprobantes por verificar.</p></c:if>
    </div>
    <div class="tab-pane fade" id="tabDev" role="tabpanel">
    <c:if test="${empty devoluciones}"><p class="text-muted">No hay devoluciones.</p></c:if>
    <c:forEach var="d" items="${devoluciones}">
        <section class="card border-0 shadow-sm p-3 mb-3">
            <p>Reserva <c:out value="${d.cita}"/> · S/ <c:out value="${d.monto}"/> · <strong><c:out value="${d.estado}"/></strong></p>
            <c:if test="${d.estado == 'REALIZADA'}"><p class="small">Referencia: <c:out value="${d.referencia}"/> · <c:out value="${d.realizada}"/></p></c:if>
            <c:if test="${personalPagos && d.estado == 'PENDIENTE'}">
                <form action="${pageContext.request.contextPath}/PagoManualController" method="post">
                    <input type="hidden" name="accion" value="devolver"><input type="hidden" name="pago" value="${d.pago}"><input type="hidden" name="formToken" value="${sessionScope.formToken}">
                    <label for="ref${d.pago}" class="form-label small">Referencia de la devolución efectuada por el importe completo</label>
                    <input class="form-control mb-2" name="referencia" id="ref${d.pago}" required maxlength="100">
                    <button class="btn btn-primary btn-sm">Registrar devolución realizada</button>
                </form>
            </c:if>
        </section>
    </c:forEach>
    </div>
    <div class="tab-pane fade" id="tabHist" role="tabpanel">
    <c:set var="hayHist" value="false"/>
    <c:forEach var="s" items="${solicitudes}"><c:if test="${s.estado != 'PENDIENTE'}"><c:set var="hayHist" value="true"/>
        <section class="card border-0 bg-light p-3 mb-2 opacity-75">
            <h3 class="h6">Reserva <c:out value="${s.cita}"/> · <c:out value="${s.canal}"/> · S/ <c:out value="${s.monto}"/></h3>
            <p class="mb-1">Operación <c:out value="${s.codigo}"/> · <span class="badge ${s.estado == 'APROBADA' ? 'bg-success' : (s.estado == 'RECHAZADA' ? 'bg-danger' : 'bg-warning text-dark')}"><c:out value="${s.estado}"/></span> · <c:out value="${s.creada}"/></p>
            <p class="mb-1 small">Paciente: <strong><c:out value="${s.paciente}"/></strong> (DNI <c:out value="${s.dniPaciente}"/>) · Titular del pago: <strong><c:out value="${s.titular}"/></strong> (DNI <c:out value="${s.dniTitular}"/>)
                <c:choose><c:when test="${s.dniPaciente == s.dniTitular}"><span class="badge bg-success-subtle text-success-emphasis ms-1">Mismo DNI</span></c:when><c:otherwise><span class="badge bg-warning-subtle text-warning-emphasis ms-1">Pagó otra persona: verificar</span></c:otherwise></c:choose></p>
            <c:if test="${not empty s.motivo}"><p class="text-danger small">Motivo: <c:out value="${s.motivo}"/></p></c:if>
            <a href="${pageContext.request.contextPath}/PagoManualController?accion=adjunto&amp;id=${s.id}" target="_blank" rel="noopener">Ver comprobante adjunto</a>
            <c:if test="${personalPagos && s.estado == 'PENDIENTE'}">
                <form action="${pageContext.request.contextPath}/PagoManualController" method="post" class="mt-3">
                    <input type="hidden" name="id" value="${s.id}"><input type="hidden" name="formToken" value="${sessionScope.formToken}"><input type="hidden" name="accion" value="aprobar">
                    <label class="small d-block"><input type="checkbox" name="verificado" value="si" required> Verifiqué canal, código, titular e importe en el movimiento bancario.</label>
                    <button class="btn btn-success btn-sm mt-2">Aprobar pago</button>
                </form>
                <form action="${pageContext.request.contextPath}/PagoManualController" method="post" class="mt-2">
                    <input type="hidden" name="id" value="${s.id}"><input type="hidden" name="formToken" value="${sessionScope.formToken}"><input type="hidden" name="accion" value="rechazar">
                    <label for="motivo${s.id}" class="form-label small">Motivo del rechazo</label>
                    <input class="form-control mb-2" name="motivo" id="motivo${s.id}" maxlength="300" required>
                    <button class="btn btn-outline-danger btn-sm">Rechazar comprobante</button>
                </form>
            </c:if>
        </section>
    </c:if></c:forEach>
    <c:if test="${not hayHist}"><p class="text-muted">Sin historial.</p></c:if>
    </div>
    </div>
    <p class="text-muted small">Se muestran hasta 100 registros recientes.</p>
</main>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
