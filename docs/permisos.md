# Permisos por perfil (PROP-13 · Semana 10 · PROP-14: dos administradores)

> **Autenticación** (¿quién eres?): usuario y contraseña en Supabase Auth.
> **Autorización** (¿qué puedes hacer?): el perfil de la tabla `perfiles`, que la base verifica en cada lectura y escritura.
> **Regla general: negar por defecto.** Sin sesión no se lee ni se escribe nada. Cada permiso de esta matriz está concedido de forma explícita.

## 1. Perfiles

| Perfil (permiso) | Tipos de cuenta | Cuentas creadas |
|---|---|---|
| **Admin-Taller** (administra y escribe) | `admin_taller` | `admintaller01` (antes `admin`) |
| **Admin-TI** (administra, no edita neumáticos) | `admin_ti` | `adminti01` |
| **Técnico** (escritura) | `tecnico`, `planificador`, `despachador` | `tecnico01`–`10`, `planificador01`–`04`, `despachador01`–`08` |
| **Solo lectura** | `ejecutivo`, `observador` | `ejecutivo01`–`03`, `observador01`–`20` |

El permiso **se deduce del tipo** (columna calculada `perfiles.rol`): no existe un observador con permiso de escritura. Para dar escritura, un administrador (Taller o TI) **cambia el perfil** y el nombre de usuario cambia con él (ej. `observador04` pasa a ser `tecnico11`). El cambio queda en la auditoría y un nombre usado no se reasigna: cada nombre del historial apunta a una sola persona.

**PROP-14:** el Admin-Taller entiende la app y además conoce los neumáticos y los CAEX; el Admin-TI es solo informático. Los perfiles de administrador **no se asignan ni se cambian desde la app** (solo con `scripts/crear-cuentas.mjs`): nadie puede subirse a sí mismo a administrador ni pasar de Admin-TI a Admin-Taller.

## 2. Matriz de permisos

| Acción | Admin-Taller | Admin-TI | Técnico | Solo lectura | Sin sesión |
|---|---|---|---|---|---|
| Ver tablero, camiones, neumáticos, órdenes, datos y modelos | Sí | Sí | Sí | Sí | No |
| Leer el historial de anotaciones de cada orden | Sí | Sí | Sí | Sí | No |
| Tomar la edición de un neumático («Editar») | Sí | **No** | Sí | No | No |
| Agendar, modificar, anular y marcar como ejecutada una orden | Sí, con la edición | **No** | Sí, con la edición | No | No |
| Corregir la clasificación de daño (con motivo) | Sí, con la edición | **No** | Sí, con la edición | No | No |
| Avisar a despacho (simulado) | Sí | **No** | Sí | No | No |
| Registrar una pasada del pórtico (simulador) | Sí | **No** | Sí | No | No |
| Pedir la edición a quien la tiene | Sí | No | Sí | No | No |
| Quitar un bloqueo a la fuerza | Sí | Sí | No | No | No |
| Cambiar el perfil de una cuenta (dar o quitar escritura) | Sí | Sí | No | No | No |
| Cambiar la contraseña de cualquier cuenta (incluida la del otro administrador) | Sí | Sí | No | No | No |
| Ver el historial de todas las acciones | Sí | Sí | No | No | No |
| Leer la Ayuda (manual) | Sí | Sí | Sí | Sí | Sí |

## 3. Dónde se aplica cada permiso (3 niveles)

| Nivel | Qué hace | Dónde |
|---|---|---|
| **Pantalla** | Oculta o deshabilita lo que el perfil no puede hacer y explica por qué | `src/index.html` (`puedeEscribir`, `puedeEditar`, `esAdmin`, barra de edición) |
| **Servidor** (backend = Supabase) | Funciones de Postgres que verifican la sesión y el perfil antes de actuar; triggers que exigen el bloqueo y ponen el autor desde la sesión. `es_admin()` vale para los dos administradores; `puede_escribir()` solo para Admin-Taller y Técnico | `docs/migraciones/2026-12-05_PROP-13_perfiles_y_bloqueo.sql` y `2026-12-09_PROP-14_dos_administradores.sql`: `tomar_bloqueo`, `exigir_bloqueo`, `cambiar_perfil`, `cambiar_contrasena`, `historial_unificado`… |
| **Base (RLS)** | Lectura solo con sesión; inserción solo si `puede_escribir()`; tablas de cuentas, bloqueos y auditoría sin acceso directo | Misma migración, parte 2 |

Aunque alguien salte la pantalla y llame a la API con su sesión, la base rechaza lo que su perfil no permite (prueba en `docs/pruebas-rotura.md`).

## 4. Bloqueo de edición por neumático

| Regla | Valor | Dónde se aplica |
|---|---|---|
| Un solo editor por neumático | El primero que pulsa «Editar» | `tomar_bloqueo` (sin carreras: un solo `INSERT … ON CONFLICT`) |
| Aviso de inactividad | 5 min sin acciones | Pantalla |
| Cierre por inactividad | 3 min después del aviso: guarda lo que cumple las reglas y libera | Pantalla |
| Vencimiento sin conexión | 8 min desde la última actividad | Base (`estado_bloqueo`, `renovar_bloqueo`, `exigir_bloqueo`) |
| Solicitud de edición | Vence a los 2 min sin respuesta | Base (`solicitar_edicion`, `responder_solicitud`) |
| Quitar a la fuerza | Solo un administrador (Taller o TI); queda en la auditoría | Base (`forzar_liberacion`) |

Al cerrar por inactividad o al ceder solo se guardan cambios reversibles (modificar una orden, corregir un daño). Emitir, anular y marcar como ejecutada requieren la confirmación de la persona.

## 5. Datos personales y secretos

- Las cuentas usan un **email interno ficticio** (`tecnico01@caex.local`): no se guardan emails ni nombres de personas. El nombre de usuario es lo que queda en el historial.
- Las contraseñas se guardan cifradas (bcrypt) en Supabase Auth; nunca en la auditoría, el código ni GitHub. La lista inicial se genera **fuera del repositorio** (`scripts/crear-cuentas.mjs`).
- La clave secreta (`service_role`) solo vive en `.env` local; el navegador usa la clave pública, limitada por estas reglas.
- Los emails registrados antes de PROP-13 (PROP-08) se conservan abreviados en las vistas y se eliminan el 31-12-2026, como indica `docs/etica.md`.

## 6. Limitaciones declaradas (prototipo académico)

- Contraseñas simples (palabra + 3 dígitos) y sin segundo factor: aceptable con datos de demostración, no en producción.
- El cambio de contraseña lo hace una función de la base que escribe en `auth.users` (forma no oficial de Supabase; la oficial es una Edge Function con la clave secreta). Se eligió para no publicar otro servicio.
- El ingreso consulta qué email interno corresponde a un usuario: permite saber si un nombre de usuario existe.
- Quien administra contraseñas puede, en la práctica, entrar con la cuenta de otra persona: un Admin-TI podría cambiar la contraseña de un técnico o del Admin-Taller y escribir con ella. Por decisión del propietario (09-12-2026) los dos administradores cambian todas las contraseñas; el cambio queda en la auditoría a su nombre y el dueño de la cuenta nota que su contraseña ya no sirve.
- El aviso de inactividad depende de que la pestaña siga abierta; si se cierra, el bloqueo se libera al cerrar o vence a los 8 minutos.
