// Recorrido completo del sistema como lo haría el profesor en la exposición.
// Cada paso guarda una captura en e2e/capturas/ (sirven como evidencia para el informe).
const { test, expect } = require('@playwright/test');
const fs = require('fs');
const path = require('path');

const CAP = path.join(__dirname, 'capturas');
fs.mkdirSync(CAP, { recursive: true });
let n = 0;
const foto = (page, nombre) => page.screenshot({ path: path.join(CAP, `${String(++n).padStart(2, '0')}-${nombre}.png`), fullPage: true });

// Datos de la corrida: DNIs nuevos cada vez (nunca se repiten entre corridas)
const sufijo = String(Date.now()).slice(-5);
const ODO = { dni: '61' + sufijo + '1', nombre: 'Carla', apellido: 'Mendoza Ríos' };
const SEC = { dni: '61' + sufijo + '2', nombre: 'Patricia', apellido: 'Salas Vega', clave: 'Secretaria2026' };
const PAC = { dni: '61' + sufijo + '3', nombre: 'Sofía', apellido: 'Ramírez Cueva', telefono: '987654321', correo: 'sofia.demo@gmail.com' };
const ADMIN = { dni: '48223344', clave: '123' };

function proximoLunes() {
  const d = new Date(); d.setDate(d.getDate() + ((8 - d.getDay()) % 7 || 7) + 7);
  return d.toISOString().slice(0, 10);
}
const FECHA = proximoLunes();
let codigoReserva = '';

// Elige la opción de un <select> cuyo texto contiene "texto"
async function elegir(page, selector, texto) {
  const valor = await page.locator(`${selector} option`, { hasText: texto }).first().getAttribute('value');
  await page.selectOption(selector, valor);
}

async function login(page, dni, clave) {
  await page.goto('iniciosesion.jsp');
  await page.fill('#document', dni);
  await page.fill('#password', clave);
  await page.click('form[action="InicioSesionController"] button[type="submit"]');
}
// Primer ingreso: entra con la clave temporal y la cambia (obligatorio)
async function primerIngreso(page, dni, temporal, nueva) {
  await login(page, dni, temporal);
  await page.waitForURL(/CambiarClaveController/);
  await page.fill('#actual', temporal);
  await page.fill('#nueva', nueva);
  await page.fill('#repetir', nueva);
  await page.click('form[action="CambiarClaveController"] button[type="submit"]');
  await page.waitForURL(u => !/CambiarClaveController/.test(String(u)));
}
async function salir(page) {
  await page.goto('CerrarSesionController');
}

test.describe.serial('Recorrido Art Dent', () => {

  test('1. Administrador crea un odontólogo y una secretaria', async ({ page }) => {
    await login(page, ADMIN.dni, ADMIN.clave);
    await page.goto('UsuarioController?action=list');
    await foto(page, 'admin-usuarios');

    for (const [u, rol, clave] of [[ODO, 'Odontologo', 'Odonto2026'], [SEC, 'Secretaria', SEC.clave]]) {
      await page.goto('UsuarioController?action=list');
      await page.click('[data-bs-target="#addUserModal"]');
      await expect(page.locator('#addUserModal #nombre')).toBeVisible();
      await page.fill('#nombre', u.nombre);
      await page.fill('#apellido', u.apellido);
      await page.fill('#dni', u.dni);
      await page.fill('#telefono', '9' + u.dni);
      await page.fill('#email', `${u.nombre.toLowerCase()}.${u.dni}@artdent.com`);
      await page.fill('#direccion', 'Jr. Chiclayo 268');
      await page.fill('#fechanacimiento', '1990-05-10');
      await elegir(page, '#rol', rol);
      if (rol === 'Odontologo') await page.fill('#cop', sufijo + '1');
      await page.click('form[action="UsuarioController?action=add"] button[type="submit"]');
      await expect(page.locator('body')).toContainText(u.apellido);
      u.temporal = (await page.locator('.alert .badge.font-monospace').first().innerText()).trim();
      u.clave = clave;
      await foto(page, 'admin-clave-temporal-' + rol.toLowerCase());
    }
    await foto(page, 'admin-usuarios-creados');
    await salir(page);
    for (const u of [ODO, SEC]) {
      await primerIngreso(page, u.dni, u.temporal, u.clave);
      await salir(page);
    }
  });

  test('2. Administrador asigna horario y servicio al odontólogo nuevo', async ({ page }) => {
    await login(page, ADMIN.dni, ADMIN.clave);
    await page.goto('UsuarioController?action=disponibilidad');
    await elegir(page, '#selectOdontologo', ODO.apellido);
    await page.waitForLoadState('networkidle');
    for (const cb of await page.locator('input[name="horarios"]').all()) await cb.check();
    await page.locator('label', { hasText: /Limpieza/i }).first().click();
    await foto(page, 'admin-disponibilidad');
    await page.click('form[action="UsuarioController?action=guardarDisponibilidad"] button[type="submit"]');
    await page.waitForLoadState('networkidle');
    await foto(page, 'admin-disponibilidad-guardada');
    await salir(page);
  });

  test('3. Paciente reserva y ve al odontólogo nuevo', async ({ page }) => {
    await page.goto('ServicioController?action=formreservaa');
    await page.fill('#nombre', PAC.nombre);
    await page.fill('#apellido', PAC.apellido);
    await page.fill('#dni', PAC.dni);
    await page.fill('#telefono', PAC.telefono);
    await page.fill('#correo', PAC.correo);
    await elegir(page, '#motivo', 'Limpieza');
    await page.fill('#fecha', FECHA);
    await page.dispatchEvent('#fecha', 'change');
    await page.selectOption('#hora', '10:00');
    await expect(page.locator('#medico option', { hasText: ODO.apellido })).toHaveCount(1, { timeout: 15000 });
    await elegir(page, '#medico', ODO.apellido);
    await page.check('#consentimiento');
    await foto(page, 'paciente-reserva');
    await page.click('#btnConfirmarReserva');
    await expect(page.locator('body')).toContainText('ART-RES-');
    codigoReserva = (await page.locator('body').innerText()).match(/ART-RES-\d{5}/)[0];
    await foto(page, 'paciente-codigo-reserva');
  });

  test('4. Paciente envía su comprobante Yape/Plin', async ({ page, context }) => {
    // Misma sesión del navegador: la reserva es "propia"
    await page.goto('ServicioController?action=formreservaa');
    await page.fill('#nombre', PAC.nombre); await page.fill('#apellido', PAC.apellido); await page.fill('#dni', PAC.dni);
    await page.fill('#telefono', PAC.telefono); await page.fill('#correo', PAC.correo);
    await elegir(page, '#motivo', 'Limpieza');
    await page.fill('#fecha', FECHA); await page.dispatchEvent('#fecha', 'change');
    await page.selectOption('#hora', '11:00');
    await expect(page.locator('#medico option', { hasText: ODO.apellido })).toHaveCount(1, { timeout: 15000 });
    await elegir(page, '#medico', ODO.apellido);
    await page.check('#consentimiento');
    await page.click('#btnConfirmarReserva');
    await expect(page.locator('body')).toContainText('ART-RES-');
    codigoReserva = (await page.locator('body').innerText()).match(/ART-RES-\d{5}/)[0];

    await page.click('a:has-text("Enviar comprobante")');
    await expect(page.locator('#codigo')).toBeVisible();
    await page.selectOption('#canal', 'YAPE');
    await page.fill('#codigo', String(100000 + Math.floor(Math.random() * 899999)));
    await page.fill('#nombre', `${PAC.nombre} ${PAC.apellido}`);
    await page.fill('#dni', PAC.dni);
    // Comprobante de prueba: imagen PNG generada en el navegador
    const png = await page.evaluate(() => {
      const c = document.createElement('canvas'); c.width = 400; c.height = 300;
      const g = c.getContext('2d'); g.fillStyle = '#742284'; g.fillRect(0, 0, 400, 300);
      g.fillStyle = '#fff'; g.font = '28px sans-serif'; g.fillText('Yapeaste S/ 40.00', 60, 150);
      return c.toDataURL('image/png').split(',')[1];
    });
    await page.setInputFiles('input[type="file"]', { name: 'yape.png', mimeType: 'image/png', buffer: Buffer.from(png, 'base64') });
    await foto(page, 'paciente-comprobante');
    await page.click('form[enctype="multipart/form-data"] button');
    await expect(page.locator('.alert-success')).toBeVisible();
    await foto(page, 'paciente-comprobante-enviado');
  });

  test('5. Secretaria nueva verifica el pago y aprueba la reserva', async ({ page }) => {
    await login(page, SEC.dni, SEC.clave);
    await page.goto('PagoManualController');
    await foto(page, 'secretaria-pagos-pendientes');
    const fila = page.locator('form:has(button:has-text("Aprobar pago"))').first();
    await fila.locator('input[name="verificado"]').check();
    await fila.locator('button:has-text("Aprobar pago")').click();
    await expect(page.locator('.alert-success')).toBeVisible();
    await foto(page, 'secretaria-pago-aprobado');

    await page.goto('ReservaController?accion=listar');
    // Al aprobar el pago Yape/Plin el sistema confirma la reserva solo (PagoManualDao).
    // La paciente tiene dos reservas (paso 3 sin pago, paso 4 pagada): se revisa la pagada.
    const tr = page.locator('tr', { hasText: PAC.apellido }).filter({ hasText: 'Pagado' }).first();
    await expect(tr).toBeVisible();
    await expect(tr).toContainText('Confirmado');
    await expect(tr).toContainText('B001');
    await foto(page, 'secretaria-reserva-aprobada');
    await salir(page);
  });

  test('6. Paciente consulta "Mi reserva" y ve su boleta', async ({ page }) => {
    await page.goto('consultareserva.jsp');
    await page.fill('#codigo', codigoReserva);
    await page.fill('#dni', PAC.dni);
    await page.click('form[action="PagoController"] button[type="submit"]');
    await expect(page.locator('body')).toContainText('Pagado');
    await foto(page, 'paciente-mi-reserva');
    // La boleta se abre desde el enlace de la consulta
    await page.click('a:has-text("Ver / Descargar comprobante")');
    await expect(page.locator('.boleta-numero')).toContainText('B001');
    await foto(page, 'paciente-boleta');
  });

  test('7. DNI repetido con otro nombre: aviso inmediato', async ({ page }) => {
    await page.goto('ServicioController?action=formreservaa');
    await page.fill('#nombre', 'Otro'); await page.fill('#apellido', 'Nombre Distinto');
    await page.fill('#dni', PAC.dni);
    await page.dispatchEvent('#dni', 'change');
    await expect(page.locator('#avisoDni')).toBeVisible();
    await expect(page.locator('#avisoDni')).toHaveClass(/alert-danger/);
    await foto(page, 'paciente-dni-repetido');
  });

  test('8. Seguridad: la secretaria no entra al panel del administrador', async ({ page }) => {
    await login(page, SEC.dni, SEC.clave);
    await page.goto('ADMPUsuarios.jsp');
    await expect(page.locator('body')).toContainText(/denegado/i);
    await foto(page, 'seguridad-acceso-denegado');
    await salir(page);
  });

  test('9. Odontólogo nuevo inicia sesión y ve su agenda', async ({ page }) => {
    await login(page, ODO.dni, 'Odonto2026');
    await expect(page).not.toHaveURL(/iniciosesion/);
    await foto(page, 'odontologo-agenda');
    await salir(page);
  });

  test('10. Asistente virtual responde solo temas de la clínica', async ({ page }) => {
    await page.goto('index.jsp');
    await page.click('#chatHeader');
    await page.fill('#pregunta', 'me duele la muela al tomar frío');
    await page.click('.chat-input button');
    await expect(page.locator('#chat-body')).toContainText(/endodoncia|caries|evaluación/i, { timeout: 20000 });
    await page.fill('#pregunta', 'cómo cocino arroz');
    await page.click('.chat-input button');
    await expect(page.locator('#chat-body')).toContainText(/salud bucal|dental/i, { timeout: 20000 });
    await foto(page, 'asistente-virtual');
  });

  test('11. Monitoreo: /salud responde sin datos personales', async ({ request }) => {
    const r = await request.get('salud');
    expect(r.status()).toBe(200);
    const cuerpo = await r.text();
    expect(cuerpo).not.toMatch(/@|DNI|Paciente/i);
  });

  test('12. Administrador registra y elimina un bloqueo de agenda', async ({ page }) => {
    await login(page, ADMIN.dni, ADMIN.clave);
    await page.goto('Bloqueos');
    await expect(page.locator('h3')).toContainText(/Bloqueos de agenda/i);
    const d = new Date(FECHA + 'T00:00:00');
    d.setDate(d.getDate() + 30);
    const desde = d.toISOString().slice(0, 10);
    await page.fill('#desde', desde);
    await page.fill('#motivo', 'Feriado de prueba E2E');
    await page.click('form[action="Bloqueos"] button[type="submit"]');
    const fila = page.locator('tr', { hasText: 'Feriado de prueba E2E' });
    await expect(fila).toBeVisible();
    await foto(page, 'bloqueo-agenda');
    page.once('dialog', (d) => d.accept());
    await fila.locator('button[type="submit"]').click();
    await expect(page.locator('tr', { hasText: 'Feriado de prueba E2E' })).toHaveCount(0);
  });

  test('13. Reportes se descargan en CSV', async ({ page }) => {
    await login(page, ADMIN.dni, ADMIN.clave);
    await page.goto('PDCReportes.jsp');
    const descarga = page.waitForEvent('download');
    await page.click('a[href="ReporteController?accion=csv"]');
    const archivo = await descarga;
    expect(archivo.suggestedFilename()).toBe('reportes_artdent.csv');
    await foto(page, 'reportes-csv');
  });

  test('14. Mi reserva permite cancelar o reprogramar con código y DNI', async ({ page }) => {
    test.skip(!codigoReserva, 'la corrida anterior no generó una reserva web');
    await page.goto(`PagoController?action=consultar&codigo=${codigoReserva}&dni=${PAC.dni}`);
    await expect(page.locator('body')).toContainText(/Cancelar mi cita/i);
    await expect(page.locator('form[action="MiReserva"] input[name="formToken"]').first()).toHaveAttribute('value', /\w+/);
    await foto(page, 'mi-reserva-acciones');
  });

  test('15. Seguridad: el administrador ve las acciones de desbloqueo', async ({ page }) => {
    await login(page, ADMIN.dni, ADMIN.clave);
    await page.goto('UsuarioController?action=list');
    await expect(page.locator('button[title^="Desbloquear"]').first()).toBeVisible();
    await expect(page.locator('button[title^="Restablecer"]').first()).toBeVisible();
  });
});
