// PROP-14 · Prueba de pantalla con una base SIMULADA (no toca Supabase): dos administradores.
// Admin-Taller administra y escribe; Admin-TI administra (cuentas, perfiles, contraseñas, bloqueos, historial)
// pero no edita neumáticos, no avisa a despacho ni registra pasadas del pórtico.
// Requiere jsdom: npm install jsdom@24 --no-save && node tests/pantalla-prop14.test.js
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

// --- Base simulada: la base rechaza la escritura del Admin-TI igual que la de un observador ---
const CUENTAS = { admintaller01: ["admin_taller", "admin_taller"], adminti01: ["admin_ti", "admin_ti"], admin: ["administrador", "administrador"],
  tecnico01: ["tecnico", "tecnico"], tecnico02: ["tecnico", "tecnico"], observador04: ["observador", "lectura"] };
const ESCRIBEN = ["administrador", "admin_taller", "tecnico"];
const CLAVE = "cobre482";
let sesion = null, bloqueo = null;
const llamadas = [];
let base = null;
const rolDe = u => CUENTAS[u][1];
const perfilDe = u => u && CUENTAS[u] ? { usuario: u, tipo: CUENTAS[u][0], rol: CUENTAS[u][1] } : null;
const infoBloqueo = () => bloqueo ? { usuario: bloqueo.usuario, mio: bloqueo.usuario === sesion, ultima_actividad: new Date().toISOString(), segundos_restantes: 480 } : null;
const error = (m, hint) => Object.assign(new Error(m), { code: "P0001", hint });
const escribe = () => { if (!ESCRIBEN.includes(rolDe(sesion))) throw error("Su perfil es de solo lectura.", "sin_permiso"); };
const exigir = () => { escribe(); if (!bloqueo || bloqueo.usuario !== sesion) throw error("No tiene el permiso de edición de este neumático: presione «Editar».", "sin_bloqueo"); };
const DB = {
  activo: true, fijarUsuario() {},
  async ingresar(u, c) { if (!CUENTAS[u] || c !== CLAVE) throw Object.assign(new Error("Usuario o contraseña incorrectos."), { code: "credenciales" }); sesion = u; return perfilDe(u); },
  async miPerfil() { return perfilDe(sesion); },
  async salir() { sesion = null; },
  async cargar() {
    if (!sesion) throw new Error("sin sesión");
    return { trucks: w.eval("INITIAL_TRUCKS"), knownTires: w.eval("INITIAL_KNOWN_TIRES"), damages: w.eval("INITIAL_DAMAGES"), deteccion: {},
      orders: clon(base.orders), windows: clon(base.windows) };
  },
  async leerPredicciones() { return { predicciones: {}, modeloVersion: null }; },
  async estadoBloqueo() { return infoBloqueo(); },
  async tomarBloqueo() { llamadas.push("tomar:" + sesion); escribe(); if (bloqueo && bloqueo.usuario !== sesion) throw error(`En edición por ${bloqueo.usuario}.`, "bloqueado"); bloqueo = { usuario: sesion }; return infoBloqueo(); },
  async renovarBloqueo() { exigir(); return infoBloqueo(); },
  async liberarBloqueo() { if (bloqueo && bloqueo.usuario === sesion) bloqueo = null; },
  async forzarLiberacion() { llamadas.push("forzar:" + sesion); bloqueo = null; },
  async solicitarEdicion() { llamadas.push("solicitar:" + sesion); escribe(); return 7; },
  async estadoSolicitud() { return { estado: "pendiente", titular: "tecnico02", segundos_restantes: 100 }; },
  async solicitudesPendientes() { return []; },
  async responderSolicitud() {},
  async emitirOrden(o) { llamadas.push("emitir:" + sesion); exigir(); const win = base.windows.find(x => x.id === o.ventanaId); win.libres--;
    base.orders.unshift([o.codigo, "hoy", o.serial, o.tipo, o.nota, win.dia, win.turno, o.horas, "", o.origen, "programada", ["orden emitida"]]); },
  async modificarOrden() { exigir(); }, async anularOrden() { exigir(); }, async ejecutarOrden() { exigir(); },
  async registrarDano(serial, nivel) { llamadas.push("dano:" + sesion + ":" + nivel); exigir(); },
  async listarCuentas() { return Object.keys(CUENTAS).filter(u => u !== "admin").map(u => ({ user_id: "id-" + u, usuario: u, tipo: CUENTAS[u][0], rol: CUENTAS[u][1], ultimo_ingreso: null })); },
  async listarBloqueos() { return bloqueo ? [{ serial: "X", usuario: bloqueo.usuario, tomado_en: new Date().toISOString(), ultima_actividad: new Date().toISOString() }] : []; },
  async historialUnificado() { return [{ fecha: new Date().toISOString(), autor: "migración PROP-14", tipo: "Cuenta", accion: "cambio perfil", objeto: "admintaller01", detalle: "admin pasa a ser admintaller01 (permiso: administrador → admin_taller)" }]; },
  async cambiarPerfil(id, tipo) { llamadas.push("perfil:" + sesion + ":" + id + ":" + tipo); return "tecnico11"; },
  async cambiarContrasena(id) { llamadas.push("clave:" + sesion + ":" + id); }
};

const dom = new JSDOM(html, { runScripts: "dangerously", url: "http://localhost/src/index.html", pretendToBeVisual: true, virtualConsole: vc,
  beforeParse(win) { win.DB = DB; win.eval(reglasSrc); win.confirm = () => true; } });
const w = dom.window;
const $ = () => w.document.getElementById("app");
const texto = () => $().textContent.replace(/\s+/g, " ");
const toast = () => w.document.getElementById("toast").textContent.trim();
const chip = () => w.document.getElementById("usuario-chip-texto").textContent;
const navAdminVisible = () => !w.document.getElementById("nav-admin").classList.contains("hidden");
const ir = async h => { w.location.hash = h; w.eval("route()"); await espera(20); };
const barra = () => (w.document.getElementById("barra-edicion") || { textContent: "" }).textContent.replace(/\s+/g, " ");
const entrar = async u => { await w.eval(`ingresar('${u}', '${CLAVE}')`); await espera(20); };
const salir = async () => { await ir("#/"); await w.eval("cambiarUsuario()"); await espera(10); };
const filaDe = u => [...$().querySelectorAll("tbody tr")].find(tr => tr.querySelector("td") && tr.querySelector("td").textContent.trim() === u);
const botonesDe = u => { const f = filaDe(u); return f ? [...f.querySelectorAll("button")].map(b => b.textContent.trim()) : null; };

(async () => {
  base = { orders: clon(w.eval("INITIAL_ORDERS")), windows: clon(w.eval("INITIAL_WINDOWS")) };
  await espera(30);
  const serial = w.eval("getTires().find(t => t.h > 300).serial");

  // A. Admin-Taller: administra y además trabaja con los neumáticos
  await entrar("admintaller01");
  ok(/admintaller01 · Admin-Taller/.test(chip()) && navAdminVisible(), "A1 Admin-Taller: «admintaller01 · Admin-Taller» y ve «Admin»");
  await ir("#/a/" + serial);
  ok(/presione «Editar»/.test(barra()), "A2 Admin-Taller ve «Editar» en Agendar");
  await w.eval("tomarEdicion()"); await espera(10);
  const win = w.eval("state.windows.find(x => x.libres > 0)");
  w.eval(`selectedWindowId=${win.id}; riesgoAceptado=true`);
  await w.eval(`emitirOrden('${serial}')`); await espera(20);
  ok(llamadas.includes("emitir:admintaller01"), "A3 Admin-Taller emite una orden");
  bloqueo = { usuario: "tecnico02" };
  await ir("#/n/" + serial);
  ok(/Solicitar edición/.test(barra()) && /Quitar bloqueo/.test(barra()), "A4 Admin-Taller: «Solicitar edición» y «Quitar bloqueo»");
  await w.eval("quitarBloqueo()"); await espera(10);
  ok(llamadas.includes("forzar:admintaller01") && /Ahora puede presionar «Editar»/.test(toast()), "A5 quita el bloqueo y puede editar: " + toast());
  await ir("#/");
  const avisarT = [...$().querySelectorAll("button")].find(b => /Avisar Despacho/i.test(b.textContent));
  ok(avisarT && !avisarT.disabled, "A6 Admin-Taller: «Avisar Despacho Mina» habilitado");
  await ir("#/admin"); await espera(20);
  ok(JSON.stringify(botonesDe("admintaller01")) === '["Contraseña"]' && JSON.stringify(botonesDe("adminti01")) === '["Contraseña"]',
    "A7 cuentas de administrador: solo «Contraseña» (el perfil no se cambia desde la app)");
  ok(/Admin-TI/.test(filaDe("adminti01").textContent) && botonesDe("observador04").includes("Cambiar perfil"), "A8 la tabla muestra el perfil Admin-TI y «Cambiar perfil» para los demás");
  w.eval("ADM.edicion = { userId: 'id-adminti01', modo: 'clave', clave: 'granito735' }");
  await w.eval("guardarClaveCuenta('id-adminti01')"); await espera(20);
  ok(llamadas.includes("clave:admintaller01:id-adminti01") && /granito735/.test(texto()), "A9 Admin-Taller cambia la contraseña del Admin-TI");

  // B. Admin-TI: administra la app, pero no edita nada de neumáticos
  await salir(); await entrar("adminti01");
  ok(/adminti01 · Admin-TI/.test(chip()) && navAdminVisible(), "B1 Admin-TI: «adminti01 · Admin-TI» y ve «Admin»");
  await ir("#/a/" + serial);
  ok(/Admin-TI administra la app, pero no edita neumáticos/.test(barra()) && !/Editar|Solicitar/.test(barra()), "B2 Agendar: solo lectura, sin «Editar» ni «Solicitar edición»");
  ok(w.document.querySelector("fieldset[disabled]") && w.document.getElementById("btn-emitir").disabled, "B3 los controles de la orden están deshabilitados");
  w.eval(`selectedWindowId=${win.id}; riesgoAceptado=true`);
  await w.eval(`emitirOrden('${serial}')`);
  ok(!llamadas.includes("emitir:adminti01") && /solo lectura/.test(toast()), "B4 emitir no llega a la base: " + toast());
  await w.eval("tomarEdicion()"); await espera(10);
  ok(!bloqueo || bloqueo.usuario !== "adminti01", "B5 aunque llame a «Editar» por consola, la base no le da la edición");
  const tz = w.eval("getTires().find(t => t.nivel > 0)");
  await ir("#/n/" + tz.serial);
  w.eval(`elegirNivelDano('${tz.serial}', 0)`);
  ok(/solo lectura/.test(toast()) && !w.eval(`danoBorrador['${tz.serial}']`) && !llamadas.some(x => x.startsWith("dano:adminti01")), "B6 no corrige daños: " + toast());
  bloqueo = { usuario: "tecnico02" };
  await w.eval("tickEdicion()"); await espera(10);
  ok(/En edición por tecnico02/.test(barra()) && /Quitar bloqueo/.test(barra()) && !/Solicitar/.test(barra()), "B7 ve quién edita y puede «Quitar bloqueo» (sin «Solicitar edición»)");
  await w.eval("quitarBloqueo()"); await espera(10);
  ok(llamadas.includes("forzar:adminti01") && bloqueo === null && /tecnico02/.test(toast()) && !/Editar/.test(toast()), "B8 quita el bloqueo; el aviso no le ofrece editar: " + toast());
  await ir("#/");
  const avisar = [...$().querySelectorAll("button")].find(b => /Avisar Despacho/i.test(b.textContent));
  ok(avisar && avisar.disabled, "B9 «Avisar Despacho Mina» deshabilitado");
  w.eval("notificarDespacho('CAEX-102', 'S1')");
  ok(/solo lectura/.test(toast()), "B10 no avisa a despacho: " + toast());
  w.eval("ejecutarPasadaPortico()");
  ok(/no puede registrar pasadas/.test(toast()), "B11 no registra pasadas del pórtico: " + toast());

  // C. Admin-TI en Administración: cuentas, perfiles, contraseñas e historial
  await ir("#/admin"); await espera(20);
  ok(/Cuentas \(5\)/.test(texto()) && /Historial de todas las acciones/.test(texto()) && /admin pasa a ser admintaller01/.test(texto()), "C1 ve cuentas e historial completo (incluye el cambio de admin)");
  ok(JSON.stringify(botonesDe("admintaller01")) === '["Contraseña"]', "C2 en la fila del Admin-Taller: «Contraseña» (sin «Cambiar perfil»)");
  ok(JSON.stringify(botonesDe("adminti01")) === '["Contraseña"]', "C3 puede cambiar su propia contraseña");
  w.eval("ADM.edicion = { userId: 'id-observador04', modo: 'perfil', tipo: 'tecnico' }; renderAdmin()");
  await w.eval("guardarPerfilCuenta('id-observador04')"); await espera(20);
  ok(llamadas.includes("perfil:adminti01:id-observador04:tecnico") && /pasa a ser tecnico11/.test(toast()), "C4 da permiso de escritura a un observador (cambio de perfil): " + toast());
  w.eval("ADM.edicion = { userId: 'id-tecnico01', modo: 'clave', clave: 'cuarzo219' }");
  await w.eval("guardarClaveCuenta('id-tecnico01')"); await espera(20);
  ok(llamadas.includes("clave:adminti01:id-tecnico01") && /cuarzo219/.test(texto()), "C5 cambia la contraseña de un técnico");
  w.eval("ADM.claveNueva = null; ADM.edicion = { userId: 'id-admintaller01', modo: 'clave', clave: 'roble555' }");
  await w.eval("guardarClaveCuenta('id-admintaller01')"); await espera(20);
  ok(llamadas.includes("clave:adminti01:id-admintaller01") && /roble555/.test(texto()), "C6 cambia la contraseña del Admin-Taller (decisión del propietario)");

  // D. Cuenta admin anterior (antes de la parte 2 de la migración): sigue funcionando como Admin-Taller
  await salir(); await entrar("admin");
  ok(/admin · Admin-Taller/.test(chip()) && navAdminVisible(), "D1 «admin» (tipo antiguo) se muestra como Admin-Taller");
  await ir("#/n/" + serial);
  ok(/presione «Editar»/.test(barra()), "D2 y puede editar");

  console.log(fallas ? `\n${fallas} falla(s)` : "\nTodas las pruebas de PROP-14 pasan");
  process.exit(fallas ? 1 : 0);
})().catch(e => { console.error("ERROR", e); process.exit(2); });
