// PROP-13 · Prueba de pantalla con una base SIMULADA (no toca Supabase): inicio de sesión, perfiles,
// bloqueo de edición por neumático (Editar, inactividad, solicitud y cesión, pérdida del permiso),
// corrección de daño con motivo, administración y paginación de Camiones.
// Requiere jsdom: npm install jsdom@24 --no-save && node tests/pantalla-prop13.test.js
const { JSDOM, VirtualConsole } = require("jsdom");
const fs = require("fs");
const raiz = require("path").join(__dirname, "../src/") + "/";
const html = fs.readFileSync(raiz + "index.html", "utf8").replace(/<script[^>]+src=[^>]+><\/script>/g, "");
const reglasSrc = fs.readFileSync(raiz + "reglas.js", "utf8");
const vc = new VirtualConsole(); vc.on("jsdomError", e => { if (!/scrollTo/.test(e.message)) console.log("JSDOM", e.message); });

let fallas = 0;
const ok = (c, m) => { console.log((c ? "OK   " : "FALLA") + " " + m); if (!c) fallas++; };
const espera = ms => new Promise(r => setTimeout(r, ms));
const clon = x => JSON.parse(JSON.stringify(x));

// --- Base simulada con cuentas, bloqueos y solicitudes ---
const CUENTAS = { admin: ["administrador", "administrador"], tecnico01: ["tecnico", "tecnico"], tecnico02: ["tecnico", "tecnico"], observador04: ["observador", "lectura"] };
const CLAVE = "cobre482";
let sesion = null;           // usuario con sesión
let bloqueo = null;          // { usuario }
let pedidos = [];            // solicitudes hacia quien edita
let miSolicitud = null;
let offlineDespacho = false;      // estado de la solicitud propia
const llamadas = [];
let base = null;
const perfilDe = u => u && CUENTAS[u] ? { usuario: u, tipo: CUENTAS[u][0], rol: CUENTAS[u][1] } : null;
const infoBloqueo = () => bloqueo ? { usuario: bloqueo.usuario, mio: bloqueo.usuario === sesion, ultima_actividad: new Date().toISOString(), segundos_restantes: 480 } : null;
const error = (m, hint) => Object.assign(new Error(m), { code: "P0001", hint });
const exigir = () => { if (!bloqueo || bloqueo.usuario !== sesion) throw error("No tiene el permiso de edición de este neumático: presione «Editar».", "sin_bloqueo"); };
const DB = {
  activo: true, fijarUsuario() {},
  async ingresar(u, c) { llamadas.push("ingresar:" + u); if (!CUENTAS[u] || c !== CLAVE) throw Object.assign(new Error("Usuario o contraseña incorrectos."), { code: "credenciales" }); sesion = u; return perfilDe(u); },
  async miPerfil() { return perfilDe(sesion); },
  async salir() { sesion = null; },
  async cargar() {
    llamadas.push("cargar");
    if (!sesion) throw new Error("sin sesión");
    return { trucks: w.eval("INITIAL_TRUCKS"), knownTires: w.eval("INITIAL_KNOWN_TIRES"), damages: w.eval("INITIAL_DAMAGES"), deteccion: {},
      orders: clon(base.orders), windows: clon(base.windows) };
  },
  async leerPredicciones() { return { predicciones: {}, modeloVersion: null }; },
  async estadoBloqueo() { return infoBloqueo(); },
  async tomarBloqueo() { llamadas.push("tomar"); if (bloqueo && bloqueo.usuario !== sesion) throw error(`En edición por ${bloqueo.usuario}.`, "bloqueado"); bloqueo = { usuario: sesion }; return infoBloqueo(); },
  async renovarBloqueo() { llamadas.push("renovar"); exigir(); return infoBloqueo(); },
  async liberarBloqueo() { llamadas.push("liberar"); if (bloqueo && bloqueo.usuario === sesion) bloqueo = null; },
  async forzarLiberacion() { llamadas.push("forzar"); bloqueo = null; },
  async solicitarEdicion() { llamadas.push("solicitar"); miSolicitud = "pendiente"; return 7; },
  async estadoSolicitud() { return { estado: miSolicitud, titular: "tecnico02", segundos_restantes: 100 }; },
  async solicitudesPendientes() { return pedidos; },
  async responderSolicitud(id, ceder) { llamadas.push("responder:" + ceder); const p = pedidos.find(x => x.id === id); pedidos = []; if (ceder) bloqueo = { usuario: p.solicitante }; },
  async emitirOrden(o) { llamadas.push("emitir"); exigir(); const win = base.windows.find(x => x.id === o.ventanaId); win.libres--;
    base.orders.unshift([o.codigo, "hoy", o.serial, o.tipo, o.nota, win.dia, win.turno, o.horas, "", o.origen, "programada", ["orden emitida"]]); },
  async modificarOrden(c, x) { llamadas.push("modificar:" + c + ":" + x.motivo); exigir(); },
  async anularOrden() { exigir(); }, async ejecutarOrden() { exigir(); },
  async registrarDano(serial, nivel, d, c, motivo) { llamadas.push("dano:" + nivel + ":" + motivo); exigir(); },
  async listarCuentas() { return Object.keys(CUENTAS).map(u => ({ user_id: "id-" + u, usuario: u, tipo: CUENTAS[u][0], rol: CUENTAS[u][1], ultimo_ingreso: null }))
    .concat(Array.from({ length: 8 }, (_, i) => ({ user_id: "id-t" + i, usuario: "tecnico" + String(i + 3).padStart(2, "0"), tipo: "tecnico", rol: "tecnico" }))); },
  async listarBloqueos() { return bloqueo ? [{ serial: "X", usuario: bloqueo.usuario, tomado_en: new Date().toISOString(), ultima_actividad: new Date().toISOString() }] : []; },
  async historialUnificado() { return [{ fecha: new Date().toISOString(), autor: "admin", tipo: "Cuenta", accion: "cambio perfil", objeto: "observador21", detalle: "observador03 pasa a ser observador21 (permiso: tecnico → lectura)" }]; },
  async cambiarPerfil(id, tipo) { llamadas.push("perfil:" + id + ":" + tipo); return "tecnico11"; },
  async cambiarContrasena(id, c) { llamadas.push("clave:" + id); }
};

const dom = new JSDOM(html, { runScripts: "dangerously", url: "http://localhost/src/index.html", pretendToBeVisual: true, virtualConsole: vc,
  beforeParse(win) { win.DB = DB; win.eval(reglasSrc); win.confirm = () => true;
    Object.defineProperty(win.navigator, "onLine", { get: () => !offlineDespacho }); } });
const w = dom.window;
const $ = () => w.document.getElementById("app");
const toast = () => w.document.getElementById("toast").textContent.trim();
const ir = async h => { w.location.hash = h; w.eval("route()"); await espera(20); };
const barra = () => (w.document.getElementById("barra-edicion") || { textContent: "" }).textContent.replace(/\s+/g, " ");
const tick = async () => { await w.eval("tickEdicion()"); await espera(10); };
const entrar = async (u, c = CLAVE) => { await w.eval(`ingresar('${u}', '${c}')`); await espera(20); };
const salirSinPreguntar = async () => { await w.eval("cambiarUsuario()"); await espera(10); };

(async () => {
  base = { orders: clon(w.eval("INITIAL_ORDERS")), windows: clon(w.eval("INITIAL_WINDOWS")) };
  await espera(30);

  // A. Nadie lee sin iniciar sesión
  ok(/Iniciar sesión/.test($().textContent) && !llamadas.includes("cargar"), "A1 sin sesión: pantalla de ingreso y no se lee ningún dato");
  await ir("#/o");
  ok(/Iniciar sesión/.test($().textContent), "A2 una dirección interna (#/o) también pide iniciar sesión");
  await entrar("tecnico01", "malaclave1");
  ok(/Usuario o contraseña incorrectos/.test($().textContent) && !llamadas.includes("cargar"), "A3 contraseña incorrecta: mensaje y sin datos");
  await entrar("tecnico01");
  ok(llamadas.includes("cargar") && /tecnico01 · Técnico/.test(w.document.getElementById("usuario-chip-texto").textContent), "A4 ingreso correcto: carga datos y muestra «tecnico01 · Técnico»");
  ok(w.document.getElementById("nav-admin").classList.contains("hidden"), "A5 el técnico no ve «Admin»");

  // B. Bloqueo: la pantalla se abre en solo lectura con «Editar»
  const serial = w.eval("getTires().find(t => t.h > 300).serial");
  await ir("#/a/" + serial);
  ok(/Para hacer cambios en este neumático presione «Editar»/.test(barra()), "B1 Agendar se abre en solo lectura con el botón «Editar»");
  ok(w.document.querySelector("fieldset[disabled]") && w.document.getElementById("btn-emitir").disabled, "B2 sin «Editar», los controles están deshabilitados");
  const win = w.eval("state.windows.find(x => x.libres > 0)");
  w.eval(`selectedWindowId=${win.id}; riesgoAceptado=true`);
  await w.eval(`emitirOrden('${serial}')`);
  ok(!llamadas.includes("emitir") && /Primero presione «Editar»/.test(toast()), "B3 emitir sin el permiso no escribe: " + toast());
  await w.eval("tomarEdicion()"); await espera(10);
  ok(/Usted está editando este neumático/.test(barra()) && !w.document.querySelector("fieldset[disabled]"), "B4 tras «Editar»: edita y los controles se habilitan");
  await w.eval(`emitirOrden('${serial}')`); await espera(20);
  ok(llamadas.includes("emitir"), "B5 con el permiso, la orden se emite");
  ok(llamadas.includes("liberar") && w.eval("ED.serial") === null, "B6 al salir de la pantalla del neumático se libera la edición");

  // C. Otra persona edita: se ve quién y se puede pedir la edición
  bloqueo = { usuario: "tecnico02" };
  await ir("#/n/" + serial);
  ok(/En edición por tecnico02/.test(barra()) && /Solicitar edición/.test(barra()) && !/Quitar bloqueo/.test(barra()), "C1 se ve «En edición por tecnico02» y «Solicitar edición» (sin «Quitar bloqueo»)");
  await w.eval("tomarEdicion()"); await espera(10);
  ok(/En edición por tecnico02/.test(toast()), "C2 «Editar» mientras otro edita: la base lo rechaza con su nombre");
  await w.eval("pedirEdicion()");
  ok(llamadas.includes("solicitar") && /Esperando respuesta de tecnico02/.test(barra()), "C3 solicitud enviada: «Esperando respuesta…»");
  miSolicitud = "rechazada"; await tick();
  ok(/tecnico02 sigue editando/.test(toast()), "C4 rechazada: " + toast());
  await w.eval("pedirEdicion()"); miSolicitud = "vencida"; await tick();
  ok(/no respondió en 2 minutos/.test(toast()) && /administrador/.test(toast()), "C5 vencida a los 2 min: sugiere pedirlo al administrador");
  await w.eval("pedirEdicion()"); miSolicitud = "cedida"; bloqueo = { usuario: "tecnico01" }; await tick();
  ok(/le cedió la edición/.test(toast()) && /Usted está editando/.test(barra()), "C6 cedida: ahora edita quien la pidió");

  // D. Quien edita recibe una solicitud: Ceder guarda lo válido y pasa la edición
  const id = w.eval("state.orders.find(o => o[10]==='programada')[0]");
  const serialOT = w.eval(`state.orders.find(o => o[0]==='${id}')[2]`);
  bloqueo = { usuario: "tecnico01" };
  await ir("#/e/" + id);
  ok(/Usted está editando/.test(barra()), "D1 la orden se abre editable para quien tiene el permiso");
  const ta = w.document.getElementById("motivo-cambio"); ta.value = "taller sin horas hombre"; ta.dispatchEvent(new w.Event("input"));
  pedidos = [{ id: 9, solicitante: "tecnico02", serial: serialOT, segundos_restantes: 110 }];
  await tick();
  ok(/tecnico02 pide editar/.test(w.document.body.textContent) && w.document.getElementById("btn-ceder"), "D2 aparece «tecnico02 pide editar: Ceder / Seguir editando»");
  await w.eval("responderPedido(true)"); await espera(20);
  ok(llamadas.includes(`modificar:${id}:taller sin horas hombre`) && llamadas.includes("responder:true"), "D3 al ceder se guarda la modificación válida y luego se cede");
  ok(/Cedió la edición a tecnico02/.test(toast()) && /En edición por tecnico02/.test(barra()), "D4 queda en solo lectura viendo a tecnico02: " + toast());

  // E. Inactividad: a los 5 min pregunta; a los 8 min guarda lo válido y libera
  bloqueo = { usuario: "tecnico01" };
  await ir("#/e/" + id); await tick();
  w.eval("ED.ultimaAccion = Date.now() - 5 * 60 * 1000 - 1000"); await tick();
  ok(/¿Sigue editando/.test(w.document.body.textContent) && w.document.getElementById("btn-sigo"), "E1 a los 5 min sin acciones: «¿Sigue editando?»");
  w.eval("sigoEditando()");
  ok(!w.document.getElementById("modal-edicion") && w.eval("ED.mio"), "E2 «Sigo editando» mantiene el permiso");
  const ta2 = w.document.getElementById("motivo-cambio"); ta2.value = "cambio por inactividad"; ta2.dispatchEvent(new w.Event("input"));
  w.eval("ED.ultimaAccion = Date.now() - 8 * 60 * 1000 - 1000"); await tick(); await espera(20);
  ok(llamadas.includes(`modificar:${id}:cambio por inactividad`) && bloqueo === null, "E3 a los 8 min: guarda lo válido y libera el neumático");
  ok(/cerrada por inactividad/.test(toast()), "E4 aviso: " + toast());

  // F. Pérdida del permiso (venció sin conexión o lo quitó el administrador): lo escrito sigue en pantalla
  bloqueo = { usuario: "tecnico01" };
  await ir("#/e/" + id); await tick();
  const ta3 = w.document.getElementById("motivo-cambio"); ta3.value = "borrador sin guardar"; ta3.dispatchEvent(new w.Event("input"));
  bloqueo = { usuario: "tecnico02" }; await tick();
  ok(/Perdió el permiso de edición/.test(toast()) && w.document.getElementById("motivo-cambio").value === "borrador sin guardar", "F1 pierde el permiso: aviso y el borrador sigue en pantalla");
  ok(w.document.querySelector("fieldset[disabled]"), "F2 la pantalla pasa a solo lectura");

  // G. Corrección de daño: elegir el nivel no guarda; pide motivo y «Guardar corrección»
  bloqueo = null;
  const tz = w.eval("getTires().find(t => t.nivel > 0)");
  await ir("#/n/" + tz.serial); await w.eval("tomarEdicion()"); await espera(10);
  const otro = tz.nivel === 1 ? 2 : 1;
  w.eval(`elegirNivelDano('${tz.serial}', ${otro})`);
  ok(!llamadas.some(x => x.startsWith("dano")) && w.document.getElementById("btn-guardar-dano").disabled, "G1 elegir un nivel no guarda; «Guardar corrección» deshabilitado sin motivo");
  const md = w.document.getElementById("motivo-dano"); md.value = "en terreno el corte es superficial"; md.dispatchEvent(new w.Event("input"));
  ok(!w.document.getElementById("btn-guardar-dano").disabled, "G2 con motivo se habilita «Guardar corrección»");
  await w.eval(`corregirClasificacion('${tz.serial}')`);
  ok(llamadas.includes(`dano:${otro}:en terreno el corte es superficial`) && /Corrección guardada/.test(toast()), "G3 se guarda con el motivo");

  // H. Perfil de solo lectura
  await ir("#/"); await salirSinPreguntar();
  ok(/Iniciar sesión/.test($().textContent), "H1 cerrar sesión vuelve al ingreso");
  await entrar("observador04");
  bloqueo = { usuario: "tecnico02" };
  await ir("#/n/" + tz.serial);
  ok(/su perfil no hace cambios/.test(barra()) && /En edición por tecnico02/.test(barra()) && !/Editar|Solicitar/.test(barra()), "H2 observador: solo lectura, ve quién edita, sin «Editar» ni «Solicitar edición»");
  w.eval(`elegirNivelDano('${tz.serial}', 0)`);
  ok(/solo lectura/.test(toast()) && !w.eval(`danoBorrador['${tz.serial}']`), "H3 observador no puede corregir daños: " + toast());
  await ir("#/admin");
  ok(/solo para el administrador/.test($().textContent), "H4 observador no entra a Administración");
  await ir("#/");
  const avisar = [...$().querySelectorAll("button")].find(b => /Avisar Despacho/i.test(b.textContent));
  ok(avisar && avisar.disabled, "H5 observador: «Avisar Despacho Mina» deshabilitado");
  w.eval("notificarDespacho('CAEX-102', 'S1')");
  ok(/solo lectura/.test(toast()), "H6 observador no avisa a despacho: " + toast());

  // I. Administrador: quitar bloqueo, cuentas, cambio de perfil con nombre nuevo
  await ir("#/"); await salirSinPreguntar(); await entrar("admin");
  ok(!w.document.getElementById("nav-admin").classList.contains("hidden"), "I1 el administrador ve «Admin»");
  await ir("#/n/" + tz.serial);
  ok(/Quitar bloqueo/.test(barra()), "I2 el administrador ve «Quitar bloqueo»");
  await w.eval("quitarBloqueo()"); await espera(10);
  ok(llamadas.includes("forzar") && /presione «Editar»/.test(barra()), "I3 bloqueo quitado: el neumático queda libre");
  await ir("#/admin"); await espera(20);
  ok(/Cuentas \(12\)/.test($().textContent) && /observador04/.test($().textContent) && /Historial de todas las acciones/.test($().textContent), "I4 Administración muestra cuentas e historial");
  ok(w.eval("nombrePropuesto('tecnico')") === "tecnico11" && w.eval("nombrePropuesto('observador')") === "observador22", "I5 nombre nuevo: tecnico11 (después de tecnico10) y observador22 (observador21 ya se usó)");
  w.eval("ADM.edicion = { userId: 'id-observador04', modo: 'perfil', tipo: 'tecnico' }; renderAdmin()");
  ok(/observador04 pasa a ser tecnico11/.test($().textContent.replace(/\s+/g, " ")), "I6 el panel muestra «observador04 pasa a ser tecnico11»");
  await w.eval("guardarPerfilCuenta('id-observador04')"); await espera(20);
  ok(llamadas.includes("perfil:id-observador04:tecnico") && /pasa a ser tecnico11/.test(toast()), "I7 cambio de perfil guardado: " + toast());
  w.eval("ADM.edicion = { userId: 'id-tecnico01', modo: 'clave', clave: 'clave' }");
  await w.eval("guardarClaveCuenta('id-tecnico01')");
  ok(!llamadas.includes("clave:id-tecnico01") && /3 dígitos/.test(toast()), "I8 contraseña fuera de regla: no se envía");
  w.eval("ADM.edicion = { userId: 'id-tecnico01', modo: 'clave', clave: 'granito735' }");
  await w.eval("guardarClaveCuenta('id-tecnico01')"); await espera(20);
  ok(llamadas.includes("clave:id-tecnico01") && /granito735/.test($().textContent), "I9 contraseña válida: se guarda y se muestra una vez al administrador");

  // K. Avisar a despacho (observaciones de QA, 05-12-2026): sin conexión no simula un envío
  w.eval("notificarDespacho('CAEX-102', 'S1')");
  ok(/AVISO SIMULADO/.test(toast()), "K1 con conexión: el aviso dice que es simulado");
  offlineDespacho = true;
  w.eval("notificarDespacho('CAEX-102', 'S1')");
  ok(/Sin conexión: NO se avisó/.test(toast()), "K2 sin conexión: no dice que avisó: " + toast());
  offlineDespacho = false;
  ok(!w.document.getElementById("btn-salir").classList.contains("hidden"), "K3 botón «Cerrar sesión» visible");

  // J. Paginación de Camiones y del Tablero (observaciones de QA)
  await ir("#/c");
  const sig = [...$().querySelectorAll("button")].find(b => /Sig ›/.test(b.textContent));
  sig.click(); await espera(10);
  ok(w.eval("trucksCurrentPage") === 2 && /2 \//.test($().textContent), "J1 «Sig ›» de Camiones avanza a la página 2");
  await ir("#/");
  [...$().querySelectorAll("button")].find(b => /Sig ›/.test(b.textContent)).click(); await espera(10);
  ok(w.eval("dashCurrentPage") === 2, "J2 «Sig ›» del Tablero avanza a la página 2");

  console.log(fallas ? `\n${fallas} falla(s)` : "\nTodas las pruebas de PROP-13 pasan");
  process.exit(fallas ? 1 : 0);
})().catch(e => { console.error("ERROR", e); process.exit(2); });
