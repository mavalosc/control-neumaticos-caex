# Avances

## v0.17 (12-12-2026) · PROP-14 · Dos administradores
- [x] Perfiles Admin-Taller (`admintaller01`: administra y escribe) y Admin-TI (`adminti01`: administra, no edita neumáticos)
- [x] La base verifica los dos: `es_admin()` para ambos, `puede_escribir()` solo para Admin-Taller y Técnico
- [x] Ambos administradores cambian perfiles y contraseñas de todas las cuentas; los perfiles de administrador no se asignan desde la app
- [x] Admin-TI en pantalla: barra «administra la app, pero no edita neumáticos» con «Quitar bloqueo»; despacho y pórtico deshabilitados
- [x] `scripts/crear-cuentas.mjs` no duplica cuentas renombradas (revisa también los nombres en `perfiles`)
- [x] Pruebas de pantalla PROP-14: 28 de 28; PROP-13: 50 de 50; PROP-12: 35 de 35
- [x] SQL parte 1, publicación (PR #22), SQL parte 2, cuenta `adminti01` y prueba en el sitio (Héctor, sin problemas)

## v0.16 (05-12-2026) · PROP-13 v1.2 (prueba de Héctor)
- [x] Aviso a despacho declarado como simulado; sin conexión dice que no se avisó
- [x] Botón visible «Cerrar sesión»
- [x] Corrección: un perfil de solo lectura ya no puede «Avisar Despacho Mina»
- [x] Corrección: «Sig ›» del Tablero avanza de página
- [x] Pruebas de pantalla PROP-13: 50 de 50; PROP-12: 35 de 35

## v0.15 (05-12-2026) · PROP-13
- [x] Inicio de sesión con usuario y contraseña (Supabase Auth); nadie lee datos sin sesión
- [x] Tres perfiles: Administrador, Técnico (técnico, planificador, despachador) y Solo lectura (ejecutivo, observador); la base los verifica
- [x] Bloqueo de edición por neumático con botón «Editar», aviso a los 5 min, cierre a los 8 min, solicitud de edición (2 min) y quitar bloqueo (administrador)
- [x] Administración: cambio de perfil con nombre nuevo y registro, cambio de contraseña, neumáticos en edición e historial de todas las acciones
- [x] Corrección de daño con motivo y «Guardar»; «Sig ›» de Camiones corregido
- [x] Matriz de permisos en `docs/permisos.md`; pruebas de pantalla `tests/pantalla-prop13.test.js` (44 de 44)
- [x] SQL parte 1, cuentas, publicación (PR #18) y SQL parte 2

## v0.14 (23-11-2026) · PROP-12
- [x] Guardado sin optimismo: el éxito aparece solo cuando la base confirma; «Guardando…» y sin doble envío
- [x] Pantallas de carga y de error con Reintentar; sin cambio silencioso a modo local
- [x] Reglas en `src/reglas.js` repetidas en CHECK de Postgres; mensajes propios que no borran lo escrito
- [x] Órdenes anuladas y ejecutadas en solo lectura; aviso de orden o neumático inexistente; marcar como ejecutada
- [x] Contadores reales, estado vacío en Órdenes y sin menciones a un ERP inexistente
- [ ] Pruebas de rotura en el sitio, antes y después (`docs/pruebas-rotura.md`)

## v0.13 (14-11-2026) · PROP-11
- [x] Ventana tardía: confirmar el riesgo al agendar y al modificar; aviso para sacar el CAEX del ciclo
- [x] Ordenar y filtrar desde los encabezados (Tablero, Camiones en vista tabla y Datos)
- [x] Horas de uso del neumático junto a las remanentes (dato sintético)
- [x] Avisos al centro y de alto contraste; corrección de daño que conserva la detección y registra el email
- [x] Causas SHAP con su efecto sobre el desgaste; justificación original fija y un solo motivo al modificar

## v0.12 (14-11-2026) · PROP-10
- [x] Resultados de la sesión 1 con un usuario (P1) en `docs/prueba-usuarios.md`: hipótesis, 13 hallazgos con decisión y sesgos declarados
- [x] Pauta v2: datos de partida verificados, tareas con camión y posición, nuevas reglas para el facilitador
- [x] Datos de la prueba restaurados en Supabase (orden anulada y daño original)

## v0.11 (12-11-2026) · PROP-08 y PROP-09
- [x] `docs/etica.md`: impacto y exclusión, datos personales, sesgo, revisión WCAG 2.2, sostenibilidad y matriz de riesgos
- [x] Pantalla de ingreso con email; el autor de cada cambio en las órdenes queda registrado y se muestra abreviado
- [x] `docs/prueba-usuarios.md` y `docs/pauta-validacion.md`: hipótesis, umbrales, tareas, SUS y planilla de observaciones

## v0.10 (29-10-2026) · PROP-07
- [x] Supabase: `alertas_tpms` y `eventos_velocidad` con datos reales anonimizados de una faena (origen = real, solo lectura para la app)
- [x] Modelo de riesgo de alerta crítica en 7 días (Gradient Boosting + SHAP) entrenado con datos reales (`modelo/real/`)
- [x] Sección «Datos reales» en Modelos y 4 pestañas nuevas en Datos; presión nominal calibrada a 110 psi

## v0.9 (25-10-2026) · PROP-06
- [x] Supabase: `ciclos_operacion`, `modelo_versiones` y `predicciones_modelo` (origen = simulado, solo lectura para la app)
- [x] Generador de terreno diario y entrenamiento Gradient Boosting + SHAP (`modelo/terreno/`), ejecutados por GitHub Actions
- [x] Tablero con horas de la fórmula y del modelo; Ficha con predicción y 3 causas SHAP


## v0.8 (25-10-2026) · PROP-05
- [x] `docs/respaldo-bibliografico.md`: matriz y citas de Nicolás Echeverría, con el criterio experto de Héctor Medina
- [x] Corrección de 5 afirmaciones sin respaldo (umbral de 20 mm, temperaturas, zonas, ±200 h, 30 % de fallas)


## v0.7 (24-10-2026) · Propuestas PROP-01 a PROP-03 (aprobadas)
- [x] Metodología de propuestas y registro en `docs/propuestas.md`
- [x] PROP-01: `docs/experiencia-usuario.md` (mapa de experiencia, flujo de pantallas y especificaciones)
- [x] PROP-02: «neumático» en lugar de «goma» (+ script de migración para Supabase)
- [x] PROP-03: manual de uso en `#/ayuda`, botón **?** de ayuda contextual y PDF descargable


## v0.6 (19-10-2026) · Datos y modelos visibles en el prototipo
- [x] `#/datos`: explorador de las 8 tablas de Supabase (completas), con búsqueda, orden y descarga CSV
- [x] `#/modelos`: cómo funcionan la proyección actual y los modelos de aprendizaje, con resultados de la PoC
- [x] `modelo/entrenar.py` publica gráficos y métricas en `src/assets/modelo/`


## v0.5 (18-10-2026) · Telemetría en el simulador del pórtico (en evaluación)
- [x] Vista `#/sim`: chasis 6x4 con semáforo por posición y alertas de la pasada
- [x] Secciones TPMS (PSI/bar, estado del sensor), temperatura (flanco e interna, 3 niveles) y carga/velocidad/TKPH
- [x] Vista Operador / Ingeniería, secciones plegables y contador de datos en pantalla para evaluar densidad
- [x] Vista Operador como predeterminada: el simulador siempre parte resumido al entrar (decisión del 19-10-2026)
- [ ] Llevar TPMS, carga y TKPH al modelo de datos de Supabase si se aprueba la vista


## v0.4 (18-10-2026) · PoC del modelo de desgaste
- [x] `docs/modelo.md`: variables, fuentes de datos, TKPH, desgaste vs daño, método y plan de validación
- [x] `modelo/`: datos sintéticos con efectos conocidos, regresión, Gradient Boosting + SHAP y supervivencia (Cox)
- [x] Validación en camiones no vistos: error de horas remanentes a 30 mm de 65 h (método actual: 222 h)
- [x] Registro IA-10 en la bitácora


## v0.3.1 (17-10-2026)
- [x] Buscadores de Tablero, Camiones y Órdenes: el texto ya no se escribe al revés (cursor al final tras redibujar)
- [x] Camiones con búsqueda propia, independiente del Tablero
- [x] Hallazgo registrado en `docs/bitacora-ia.md` (IA-09)


## v0.3 (14-10-2026) · Entregas 3 y 4 según rúbrica
- [x] `docs/bitacora-ia.md`: 7 interacciones con IA (Contexto, Intención, Restricciones, Verificación)
- [x] `docs/datos.md`: diccionario de las 7 tablas, diagrama ER, reglas Tidy Data y matriz RLS
- [x] `docs/historias.md`: Gherkin válido (`Característica`/`Escenario`), flujo principal HU-07 ★, un escenario feliz y uno de excepción por historia, alineado con Notion
- [x] `docs/wireframes/W1-W5.png`: wireframes anotados [1] a [4] generados desde el prototipo real
- [x] Prototipo: motivo obligatorio al modificar una OT (HU-08), etiqueta «por confirmar» (HU-04), mensaje sin resultados en Camiones (HU-03)
- [x] `schema.sql`: `creado_en` en mediciones, daños e historial
- [x] Material reemplazado movido a `docs/historico/`; README con escala de madurez, beneficiarios y guía local


## v0.2 (14-10-2026)
- [x] Flota ampliada a 67 CAEX (402 neumáticos) con paginación en Tablero y Camiones
- [x] Prototipo conectado a Supabase (`src/config.js`, `src/db.js`): lectura de flota, ventanas y órdenes; escritura de órdenes, modificaciones, anulaciones, correcciones de daño y pasadas de pórtico
- [x] `docs/schema.sql`: políticas RLS, trigger de cambio de ventana, vista con `security_invoker`
- [x] `docs/seed.sql` generado desde el prototipo (`scripts/generar_seed.py`)
- [x] `frontend/` marcado como versión antigua; `actualizar.bat` trabaja sobre `dev`
- [x] `.env.example` sin credenciales reales


## v0.1
- [x] Wireframe de 4 pantallas definido
- [x] Prototipo frontend navegable con datos de ejemplo (`frontend/index.html`)
- [x] Backend base con datos de ejemplo: proyección lineal, semáforo, ventanas, creación de órdenes
- [x] Pruebas unitarias de proyección y semáforo

- [x] Borrador de historias de usuario, criterios de aceptación y wireframes anotados (`docs/`)

- [x] Prototipo actualizado: niveles de daño 0 a 3, alerta crítica, foto de ejemplo con daños marcados y corrección de clasificación

- [x] Historias de usuario del front end (HU-F01 a HU-F08) con las capturas de Tablero, Camiones y Órdenes

- [x] Idea de diseño y prompt para la maqueta preliminar y el wireframe anotado en Figma

- [x] Prototipo con las pantallas Tablero, Camiones (seis posiciones por CAEX), Ficha, Agendar y Órdenes de trabajo, con los datos de las capturas

- [x] Modificar y anular órdenes programadas (motivo obligatorio, historial, cupo liberado) en prototipo, historias HU-F09 y HU-F10 y API

## Pendiente
- [ ] Validar recorrido, puntos de dolor y niveles de daño con un planificador
- [ ] Conectar el frontend a la API (reemplazar los datos de ejemplo)
- [ ] Base de datos real (PostgreSQL) y migraciones
- [ ] Captura de imágenes y modelo de visión (detección, OCR del serial, profundidad, daños)
- [ ] Validación de las mediciones contra medición manual en terreno
- [ ] Integración con el ERP y notificación al taller
- [ ] Autenticación y roles (planificador, taller)
- [ ] Despliegue con Docker Compose
