// PROP-13 · Crea las cuentas del prototipo en Supabase Auth y su perfil (PROP-14: dos administradores, 47 cuentas).
// Uso (desde la carpeta del proyecto):  node scripts/crear-cuentas.mjs
// Requiere: la PARTE 1 de docs/migraciones/2026-12-05_PROP-13_perfiles_y_bloqueo.sql y las PARTES 1 y 2 de
//   docs/migraciones/2026-12-09_PROP-14_dos_administradores.sql ya ejecutadas, y en .env
//   SUPABASE_SERVICE_ROLE_KEY=...   (clave secreta: NUNCA en src/, en Vercel ni en GitHub)
// La lista con las contraseñas se escribe FUERA del repositorio:
//   ../control-neumaticos-caex-privado/cuentas-AAAAMMDD.csv
// El programa no muestra contraseñas ni la clave secreta en pantalla. Si una cuenta ya existe (por su email interno
// o porque su nombre de usuario ya está en perfiles, p. ej. tras un cambio de perfil), no la toca.
import fs from "node:fs";
import path from "node:path";
import crypto from "node:crypto";
import { fileURLToPath } from "node:url";

const raiz = path.join(path.dirname(fileURLToPath(import.meta.url)), "..");
const env = Object.fromEntries(fs.readFileSync(path.join(raiz, ".env"), "utf8").split(/\r?\n/)
  .map(l => l.match(/^\s*([A-Z0-9_]+)\s*=\s*(.*?)\s*$/)).filter(Boolean).map(m => [m[1], m[2].replace(/^["']|["']$/g, "")]));
const URL_BASE = (fs.readFileSync(path.join(raiz, "src/config.js"), "utf8").match(/https:\/\/[a-z0-9]+\.supabase\.co/) || [])[0];
const CLAVE = env.SUPABASE_SERVICE_ROLE_KEY;
if (!URL_BASE || !CLAVE || CLAVE.startsWith("tu-")) {
  console.error("Falta SUPABASE_SERVICE_ROLE_KEY en .env (o la URL en src/config.js). No se creó nada.");
  process.exit(1);
}
const H = { apikey: CLAVE, Authorization: `Bearer ${CLAVE}`, "Content-Type": "application/json" };

const CUENTAS = [
  ["admintaller", "admin_taller", 1], ["adminti", "admin_ti", 1],
  ["tecnico", "tecnico", 10], ["planificador", "planificador", 4], ["despachador", "despachador", 8],
  ["ejecutivo", "ejecutivo", 3], ["observador", "observador", 20]
].flatMap(([nombre, tipo, n]) => Array.from({ length: n }, (_, i) => ({ usuario: nombre + String(i + 1).padStart(2, "0"), tipo })));
const PERMISO = { admin_taller: "Admin-Taller (administra y escribe)", admin_ti: "Admin-TI (administra, no escribe)",
  tecnico: "Técnico (escritura)", planificador: "Técnico (escritura)", despachador: "Técnico (escritura)" };

// Palabras en español sin tildes ni ñ (fáciles de dictar y escribir)
const PALABRAS = ("arena bosque cerro cobre delta faena granito hierro lago marea nube oasis piedra quebrada roca " +
  "salar torre valle viento volcan cumbre camino puente rio llano mesa pampa monte lluvia trueno rayo bruma " +
  "otono verano invierno brisa cometa estrella luna sol planeta orbita metal plata oro bronce acero carbon " +
  "mineral cuarzo sendero ladera glaciar canela trigo maiz olivo pino roble ciprés").split(/\s+/)
  .filter(p => /^[a-z]{4,10}$/.test(p));
const clave = () => PALABRAS[crypto.randomInt(PALABRAS.length)] + crypto.randomInt(100, 1000);

async function pedir(ruta, opciones = {}) {
  const r = await fetch(URL_BASE + ruta, { ...opciones, headers: { ...H, ...(opciones.headers || {}) } });
  const texto = await r.text();
  if (!r.ok) throw new Error(`${r.status} ${texto.slice(0, 200)}`);
  return texto ? JSON.parse(texto) : null;
}

const existentes = new Map();
for (let pagina = 1; ; pagina++) {
  const { users } = await pedir(`/auth/v1/admin/users?page=${pagina}&per_page=200`);
  users.forEach(u => existentes.set(u.email, u.id));
  if (users.length < 200) break;
}

// Nombres de usuario ya registrados (cambian con el perfil; el email interno no)
const perfilesActuales = await pedir("/rest/v1/perfiles?select=usuario,tipo");
const usados = new Set(perfilesActuales.map(p => p.usuario));
if (perfilesActuales.some(p => p.tipo === "administrador")) {
  console.error("Todavía existe la cuenta 'admin' con el tipo antiguo: ejecute primero la PARTE 2 de PROP-14. No se creó nada.");
  process.exit(1);
}

const filas = [], resumen = { creadas: 0, yaExistian: 0, errores: 0 };
for (const c of CUENTAS) {
  const email = `${c.usuario}@caex.local`;
  try {
    let id = existentes.get(email), pass = "";
    if (!id && usados.has(c.usuario)) { resumen.yaExistian++; filas.push([c.usuario, "(ya existía: no se cambió)", c.tipo, PERMISO[c.tipo] || "Lectura"]); continue; }
    if (id) resumen.yaExistian++;
    else {
      pass = clave();
      id = (await pedir("/auth/v1/admin/users", { method: "POST",
        body: JSON.stringify({ email, password: pass, email_confirm: true, user_metadata: { usuario: c.usuario } }) })).id;
      resumen.creadas++;
    }
    await pedir("/rest/v1/perfiles?on_conflict=user_id", { method: "POST",
      headers: { Prefer: "resolution=ignore-duplicates,return=minimal" },
      body: JSON.stringify({ user_id: id, usuario: c.usuario, tipo: c.tipo }) });
    filas.push([c.usuario, pass || "(ya existía: no se cambió)", c.tipo, PERMISO[c.tipo] || "Lectura"]);
  } catch (e) {
    resumen.errores++;
    console.error(`Error con ${c.usuario}: ${e.message}`);
  }
}

const carpeta = path.join(raiz, "..", "control-neumaticos-caex-privado");
fs.mkdirSync(carpeta, { recursive: true });
const hoy = new Date().toISOString().slice(0, 10).replace(/-/g, "");
let archivo = path.join(carpeta, `cuentas-${hoy}.csv`);
if (fs.existsSync(archivo)) archivo = archivo.replace(".csv", `-${Date.now()}.csv`);   // nunca sobrescribe una lista anterior
const csv = "﻿usuario;contraseña;perfil;permiso\r\n" + filas.map(f => f.join(";")).join("\r\n") + "\r\n";
fs.writeFileSync(archivo, csv);
console.log(`Cuentas creadas: ${resumen.creadas} · ya existían: ${resumen.yaExistian} · errores: ${resumen.errores}`);
console.log(`Lista con contraseñas (fuera del repositorio): ${archivo}`);
