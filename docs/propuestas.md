# Registro de propuestas

**Metodología acordada (24-10-2026):**
1. **Conversación:** se plantea la necesidad; se puede analizar el proyecto, sin modificar nada.
2. **Propuesta:** código **PROP-NN · nombre corto**, con qué, por qué, archivos o plataformas afectados, riesgos y cómo se verifica.
3. **Revisión:** se ajusta las veces necesarias (v1, v2…).
4. **Aprobación explícita** del equipo («apruebo PROP-NN»).
5. **Implementación** en la rama `dev`; cada commit lleva el código de la propuesta.
6. **Revisión del resultado** con evidencias, antes de publicar.
7. **Publicación:** Pull Request de `dev` a `main`, aprobación de Héctor y despliegue en Vercel.

**Excepción: corrección de errores en un cambio ya aprobado (criterio del equipo, 21-11-2026).** Si un cambio aprobado quedó con un error introducido al implementarlo o en una modificación intermedia, la corrección se publica **directo en `main`, sin esperar la revisión de Héctor**, siempre que:
- **devuelva lo que ya estaba aprobado**, sin agregar funciones ni cambiar el alcance (ejemplos: una clase de estilo mal escrita o el orden de las sentencias de un SQL);
- **no** sea una función nueva, un cambio de diseño ni un ajuste pedido: esos siguen la metodología completa;
- quede **registrada** en el historial de la propuesta y en las «Notas de publicación», con el commit y la frase «corrección de un error en un cambio aprobado», para que Héctor pueda revisarla después.

## Estado

| Código | Nombre | Estado | Versión | Propuesta | Implementación |
|---|---|---|---|---|---|
| PROP-01 | Experiencia de usuario y especificaciones | **Publicada** (PR #6, 24-10-2026) | v1 | 24-10-2026 | 24-10-2026 |
| PROP-02 | Terminología: «neumático» en lugar de «goma» | **Publicada** (PR #6, 24-10-2026) · SQL ejecutado en Supabase | v1 | 24-10-2026 | 24-10-2026 |
| PROP-03 | Manual de uso dentro de la app | **Publicada** (PR #6, 24-10-2026) | v1 | 24-10-2026 | 24-10-2026 |
| PROP-04 | (Reservada) Revisión del PR #5 de Héctor: wireframes en el README | **Fusionado sin propuesta formal** (PR #5, 11-11-2026) | — | — | — |
| PROP-05 | Respaldo bibliográfico y corrección de afirmaciones | **Publicada** (PR #7, 26-10-2026) | v1 | 24-10-2026 | 25-10-2026 |
| PROP-06 | Datos de terreno simulados, Gradient Boosting y SHAP en Supabase | **Publicada** (PR #8, 26-10-2026) | v2 | 24-10-2026 | 25-10-2026 |
| PROP-07 | Datos reales de TPMS y velocidad (anonimizados) y modelo de riesgo | **Publicada** (PR #9, 09-11-2026) | v1 | 28-10-2026 | 29-10-2026 a 07-11-2026 |
| PROP-08 | Análisis ético y de sostenibilidad, e ingreso con email | **Publicada** (PR #10, 12-11-2026) · SQL partes 1 y 2 ejecutadas · ajuste v2 publicado (PR #11, 14-11-2026) | v2 | 12-11-2026 | 12-11-2026 |
| PROP-09 | Diseño de la prueba con usuarios y pauta de validación | **Publicada** (PR #10, 12-11-2026) | v1 | 12-11-2026 | 12-11-2026 |
| PROP-10 | Resultados de la sesión 1 con usuario (P1) | **Publicada** (PR #12 y PR #13, 14-11-2026; PR #16, 21-11-2026) | v3 | 14-11-2026 | 14-11-2026 |
| PROP-11 | Cambios de la app tras la sesión 1 con usuario | **Publicada** (PR #14, 14-11-2026, sin revisión previa de QA) · SQL partes 1 y 2 | v1 | 14-11-2026 | 14-11-2026 |
| PROP-12 | Avance funcional robustecido (Semana 9) | **Publicada** (PR #17) · SQL partes 1 y 2 ejecutadas y verificadas (04-12-2026) | v2 | 22-11-2026 | 23-11-2026 |
| PROP-13 | Perfiles de usuario, inicio de sesión y bloqueo de edición (Semana 10) | **Publicada** (PR #18 · SQL partes 1 y 2, 05-12-2026) · v1.2 tras la prueba de Héctor · revisa Héctor | v1.2 | 05-12-2026 | 05-12-2026 |
| PROP-14 | Dos administradores: Taller y TI | **Publicada** (PR #22 · SQL partes 1 y 2, 09-12-2026) | v1 | 09-12-2026 | 12-12-2026 |

---

## PROP-01 · Experiencia de usuario y especificaciones
- **Qué:** documento con los usuarios, el mapa de experiencia del planificador, el flujo de pantallas, el recorrido de la pasada a la decisión, puntos de dolor y especificaciones con identificador y estado.
- **Por qué:** reunir en un solo lugar quién usa la herramienta, cómo la recorre y qué debe cumplir; base para la prueba con el planificador (Semana 7) y el MVP.
- **Archivos:** `docs/experiencia-usuario.md` (nuevo), `README.md` (enlace).
- **Riesgos:** los puntajes del mapa de experiencia son una hipótesis del equipo; los umbrales de 85 °C y 102 psi son supuestos.
- **Verificación:** los 3 diagramas Mermaid se renderizan sin errores; cada especificación indica su estado real.
- **Historial:**
  - 24-10-2026 · v1 creada antes de acordar la metodología; tratada como primera propuesta. Aprobada para implementar con la indicación de **no publicar aún**.
  - 24-10-2026 · se agregaron ESP-F-16 y ESP-F-17 (manual y ayuda contextual, PROP-03) y el perfil «Profesor y evaluadores».
  - 24-10-2026 · revisión aprobada; publicada en `main` con el PR #6.

## PROP-02 · Terminología: «neumático» en lugar de «goma»
- **Qué:** reemplazar «goma» por «neumático» en la interfaz, los documentos, los datos de demostración y las 2 órdenes guardadas en Supabase.
- **Por qué:** el equipo usa solo el término «neumático».
- **Archivos:** `src/index.html`, `docs/seed.sql`, `docs/historias.md`, `docs/modelo.md`, `docs/migraciones/2026-10-24_PROP-02_terminologia.sql` (nuevo).
- **Fuera de alcance:** `frontend/` y `docs/historico/` (versiones antiguas que se conservan tal cual); tarjetas de Notion (sin acceso de edición: corrección manual).
- **Riesgos:** bajo. Las notas de ot-0068 y ot-0052 en Supabase se corrigen con el script de migración, que ejecuta el equipo.
- **Verificación:** 0 apariciones de «goma» en `src/` y `docs/` (fuera de `historico/`); el script termina con una consulta que debe devolver 0.
- **Historial:** 24-10-2026 · v1 propuesta, aprobada e implementada en `dev`; publicada con el PR #6; script ejecutado en Supabase (resultado 0).

## PROP-03 · Manual de uso dentro de la app
- **Qué:** manual escrito una sola vez (`src/manual.md`) que se lee en la app (`#/ayuda`), en GitHub y en PDF; botón **?** de ayuda contextual en cada pantalla.
- **Para:** planificador, operador del pórtico, profesor y evaluadores.
- **Decisiones:** alternativa A (un solo archivo Markdown mostrado con la librería `marked`); ayuda contextual incluida; PDF descargable desde la página de ayuda.
- **Archivos:** `src/manual.md` (nuevo), `src/index.html` (botón Ayuda, ruta `#/ayuda`, botón **?**), `src/assets/manual/` (9 capturas y PDF), `scripts/manual/` (generador de capturas y PDF).
- **Riesgos:** que el manual quede desactualizado cuando cambie la interfaz. Mitigación: `bash scripts/manual/generar.sh` regenera capturas y PDF; toda propuesta que cambie la interfaz debe actualizar el manual. Dependencia de la librería `marked` por CDN (versión fija 12.0.2).
- **Verificación:** el botón **?** abre la sección correcta desde Tablero, Camiones, Órdenes, Simulador y Datos; el índice muestra 16 secciones; las 9 capturas y el PDF cargan; sin errores de consola.
- **Historial:** 24-10-2026 · v1 propuesta, aprobada e implementada en `dev`; publicada en `main` con el PR #6.


## PROP-05 · Respaldo bibliográfico y corrección de afirmaciones
- **Qué:** llevar al repositorio la matriz de respaldo bibliográfico y las citas APA de Nicolás Echeverría (`docs/respaldo-bibliografico.md`), corregir el DOI de Roberts et al. (2017), enlazarla desde la página Modelos y `docs/modelo.md`, y corregir 5 afirmaciones sin respaldo.
- **Por qué:** la revisión de Nicolás mostró que el prototipo presentaba como hechos valores que son supuestos o requisitos propuestos.
- **Correcciones:** (1) «umbral de retiro seguro de 20 mm» → umbral de retiro de 20 mm por **criterio experto de taller** (Héctor Medina), configurable; (2) 85/95 °C → umbrales de alerta no validados; (3) zonas 200/500 h y meta de 200 h → requisitos propuestos; (4) «±200 h» → se aclara que es error de estimación, no anticipación; (5) «~30 % de fallas» → dato de una operación (Lindeque, 2016).
- **Archivos:** `docs/respaldo-bibliografico.md` (nuevo), `docs/modelo.md`, `docs/experiencia-usuario.md`, `docs/ARQUITECTURA.md`, `README.md`, `src/manual.md`, `src/index.html` (Ficha y Modelos), `modelo/entrenar.py` y `modelo/resultados/REPORTE.md`, capturas y PDF del manual.
- **Fuera de alcance:** la tarjeta de Notion con el DOI incorrecto (sin acceso de edición; corrección manual del equipo).
- **Verificación:** 0 apariciones de «retiro seguro» fuera del documento de respaldo; los resultados del modelo no cambian (semilla fija).
- **Historial:** 24-10-2026 · propuesta. 25-10-2026 · aprobada («ejecuta y publica PROP-05») e implementada en `dev`.

## PROP-06 · Datos de terreno simulados, Gradient Boosting y SHAP en Supabase
- **Qué:** (1) tres tablas nuevas en Supabase con la marca `origen = 'simulado'`, solo lectura para la app; (2) generador de terreno que simula ciclos de operación de los 402 neumáticos montados; (3) entrenamiento de Gradient Boosting y SHAP que lee y escribe en Supabase, con marca «Simulado»; (4) ejecución automática diaria con GitHub Actions, con la clave `service_role` solo en los Secrets de GitHub; (5) la Ficha muestra la predicción del modelo y sus 3 causas SHAP como «Modelo entrenado con datos de terreno simulados».
- **Decisiones del equipo (25-10-2026):** el generador **no** escribe en `mediciones`; el Tablero muestra **ambas** horas remanentes en columnas separadas (fórmula y modelo); ejecución **diaria**.
- **Riesgo declarado:** el modelo aprende las reglas del simulador; demuestra que la cadena completa funciona, no el comportamiento real de los neumáticos.
- **Archivos:** `docs/migraciones/2026-10-25_PROP-06_terreno_simulado.sql` y `docs/schema.sql`; `modelo/terreno/` (generador, entrenamiento y cliente de Supabase); `.github/workflows/terreno-diario.yml`; `src/db.js` y `src/index.html` (Tablero, Ficha, Datos, Modelos); `docs/datos.md`, `docs/modelo.md`, `src/manual.md`, `docs/experiencia-usuario.md`.
- **Verificación (25-10-2026):** tablas creadas por el equipo con RLS activado; primera carga de 60.300 ciclos y 402 predicciones (versión `gb-terreno-20261025`, error de tasa 0,138 mm/100 h en camiones no vistos, contra 0,654 del promedio de flota); segunda ejecución sin duplicados (0 ciclos nuevos); la clave pública de la app no puede escribir (error 42501); Tablero y Ficha muestran las predicciones sin errores de consola.
- **Historial:** 24-10-2026 · v1 propuesta. 25-10-2026 · v2 con las decisiones del equipo; aprobada para implementar y publicar; implementada y verificada con datos en Supabase. 26-10-2026 · publicada con el PR #8, aprobado por Héctor.

## PROP-07 · Datos reales de TPMS y velocidad (anonimizados) y modelo de riesgo
- **Qué:** (1) dos tablas con datos **reales** de una faena, `alertas_tpms` (30.382 alertas de presión y temperatura, 2024-2026) y `eventos_velocidad` (11.352 excesos, julio a octubre de 2026), con `origen = 'real'`; (2) un script de carga que descarta duplicados y equipos de prueba y **anonimiza** equipos y sensores; (3) un modelo Gradient Boosting + SHAP entrenado con datos reales que estima el riesgo de una alerta crítica del TPMS en los próximos 7 días por equipo y posición (`riesgo_versiones`, `riesgo_posiciones`); (4) la sección «Datos reales» en la página Modelos y 4 pestañas nuevas en Datos; (5) calibración de la presión nominal del simulador TPMS y del generador de terreno: de 102 a 110 psi.
- **Por qué:** el equipo recibió datos de terreno (Héctor Medina). Al revisarlos se vio que son **alertas** (el TPMS solo registra excesos) y no traen profundidad de banda, horas ni motivos de baja: no sirven para entrenar el modelo de horas remanentes, pero sí para calibrar umbrales y para un modelo de riesgo con datos reales.
- **Decisión del equipo (28-10-2026):** opción (b): mostrar los datos **sin nombres de faena ni de empresas**, porque el repositorio y la app son públicos y algunos documentos fuente son de uso interno. Los archivos originales (Excel, cartas técnicas, estándares y presentaciones) **no entran al repositorio**; la tabla de equivalencias queda solo en el computador del equipo (`modelo/datos/reales/`, ignorada por git).
- **Hallazgos de calibración:** presión nominal en frío de 110 psi con alertas a ±5, ±7 y ±10 %; temperatura interna del TPMS con alertas a 75, 80 y 85 °C en camiones; límites de velocidad de 50 km/h en ruta y de 20 o 15 km/h en curvas. Un fabricante de neumáticos OTR define el desgaste total con una banda remanente de 15 mm o menos y recomienda rotar del eje delantero al trasero con 1/3 de la vida; el umbral del prototipo sigue en 20 mm (criterio experto).
- **Notion (edición manual del equipo, agregada a pedido el 29-10-2026):** subsección «Datos reales» dentro de «9. Modelo predictivo», tarjetas de PROP-07 en el Kanban y nota en [META-01] del Roadmap. Sin nombres de faena ni de empresas, porque el sitio de Notion también es público.
- **Fuera de alcance:** cambiar los umbrales de temperatura del flanco (85/95 °C; la termografía del pórtico no es la misma medición que el sensor interno del TPMS); modelar la rotación de neumáticos en el simulador; reentrenar el modelo de horas remanentes con datos reales (faltan profundidad, horas y motivos de baja).
- **Archivos:** `docs/migraciones/2026-10-29_PROP-07_datos_reales.sql` y `docs/schema.sql`; `modelo/real/` (carga y modelo de riesgo); `modelo/requirements.txt` (`openpyxl`); `modelo/terreno/generar_terreno.py` (110 psi); `src/db.js` y `src/index.html` (Modelos, Datos, Simulador); `docs/datos.md`, `docs/modelo.md`, `docs/respaldo-bibliografico.md`, `docs/experiencia-usuario.md`, `src/manual.md`.
- **Riesgos:** (1) una alerta crítica no es una falla del neumático; (2) si un sensor deja de transmitir, la falta de alertas se lee como «sin riesgo»; (3) los cargadores tienen otros umbrales y pocos datos; (4) el cambio de 102 a 110 psi crea un salto en la columna `presion_psi` de los ciclos simulados (el modelo usa la desviación en %, que no cambia).
- **Verificación:** 0 nombres de faena, empresa o códigos originales de equipo en Supabase, en el repositorio y en la app; modelo evaluado con corte por fecha (entrena antes del 01-04-2026 y prueba después) contra una regla simple.
- **Historial:** 28-10-2026 · v1 propuesta, con la opción (b) de anonimización elegida por el equipo. 29-10-2026 · aprobada («avanza con PROP-07») e implementada en la rama `feature/prop-07`. 07-11-2026 · tablas creadas por el equipo con RLS; carga de 30.382 alertas y 11.352 excesos; modelo `gb-riesgo-20261107` publicado (AUC 0,82 vs 0,75; 4 de 80 posiciones a vigilar al 27-10-2026); la clave pública no puede escribir (42501).

---

## PROP-08 · Análisis ético y de sostenibilidad, e ingreso con email
- **Qué:** (1) `docs/etica.md` con los cuatro componentes de la Semana 6: mapa de impacto y exclusión, ficha de tratamiento de datos personales, sesgo, transparencia y revisión preliminar de accesibilidad WCAG 2.2, y sostenibilidad con matriz de riesgos; (2) **pantalla de ingreso**: la persona escribe su email antes de usar la app y ese email queda como autor en `historial_ordenes` cuando emite, modifica o anula una orden del taller.
- **Por qué:** entregable de la Semana 6; el equipo pidió además dejar registro de quién modifica la planificación del taller.
- **Decisiones (12-11-2026):** solo se pide el email (sin contraseña: no verifica identidad, se declara en la pantalla); se puede usar un código en vez del email personal. Al implementarlo se vio que la clave pública de la app puede leer `historial_ordenes` completa: para no exponer emails, la app los muestra **abreviados** (`ma***@usach.cl`) a través de `vista_historial_ordenes` y, después de publicar, la clave pública deja de poder leer la columna `autor`. Los emails se eliminan el 31-12-2026. La ayuda (`#/ayuda`) se puede leer sin identificarse.
- **Archivos:** `docs/etica.md` (nuevo); `docs/migraciones/2026-11-12_PROP-08_identificacion_por_email.sql` (3 partes) y `docs/schema.sql`; `src/index.html` (pantalla de ingreso, usuario en el encabezado) y `src/db.js` (autor y lectura del historial abreviado); `src/manual.md`, `docs/experiencia-usuario.md`, `docs/datos.md`, `README.md`.
- **Riesgos:** cualquiera puede escribir el email de otra persona (aceptado hasta la Semana 10); si la parte 2 de la migración no se ejecuta, los emails siguen legibles con la clave pública; la app publicada antes de ejecutar la parte 1 sigue funcionando porque lee la tabla si la vista no existe.
- **Fuera de alcance:** autenticación real y permisos por rol (Semana 10); correcciones de accesibilidad detectadas (Semana 9).
- **Verificación:** sin email no se accede a ninguna pantalla salvo la ayuda; un email inválido muestra el error; las órdenes nuevas quedan con el email como autor; la vista devuelve el autor abreviado; después de la parte 2, `has_column_privilege('anon', 'historial_ordenes', 'autor', 'SELECT')` es falso.
- **Historial:** 12-11-2026 · v1 propuesta; aprobada con el agregado del ingreso por email; implementada, ingreso probado en local por el equipo; `docs/etica.md` revisado y aprobado por el equipo; publicada con el PR #10, aprobado por Héctor. Partes 1 y 2 del SQL ejecutadas: la clave pública ya no puede leer el email completo (error 42501) y la vista abreviada funciona. 13-11-2026 · v2: a pedido del equipo, se quitan de la pantalla de ingreso los textos «Para qué se usa su email…» y «Es un prototipo: no verifica su identidad»; la explicación queda en la Ayuda, enlazada desde el ingreso. Bajo el campo, «No es una contraseña. Sirve para…» pasa a «Este dato sirve para que quede registrado quién emite, modifica o anula órdenes del taller.»

## PROP-09 · Diseño de la prueba con usuarios y pauta de validación
- **Qué:** `docs/prueba-usuarios.md` (qué se valida y qué no, hipótesis H1 a H5 con umbrales fijados antes de probar, perfiles, plan de levantamiento y regla de severidad) y `docs/pauta-validacion.md` (checklist, consentimiento, preguntas *The Mom Test*, tareas T1 a T6, cuestionario SUS y planilla de observaciones).
- **Por qué:** entregable de las Semanas 7-8: pasar de la prueba de concepto al MVP con evidencia de uso.
- **Decisiones del equipo (12-11-2026):** Nicolás Echeverría consigue al voluntario y cumple los tres roles (facilita, registra a partir de la grabación y resguarda la evidencia); sesión por **Google Meet grabada** (pantalla y voz) y grabación compartida en una carpeta de Drive restringida; plazo 21-11-2026.
- **Riesgos:** con un solo participante los resultados son indicios, no tasas; si el voluntario no es planificador, el perfil es aproximado; las órdenes de la prueba quedan en la base y se anulan con motivo.
- **Historial:** 12-11-2026 · v1 propuesta y aprobada.

## PROP-10 · Resultados de la sesión 1 con usuario (P1)
- **Qué:** (1) resultados anonimizados de la sesión del 13-11-2026 en la sección 6 de `docs/prueba-usuarios.md`: hipótesis como indicios, 13 hallazgos con severidad y decisión, y sesgos declarados; (2) pauta v2 en `docs/pauta-validacion.md`; (3) restaurar en Supabase los datos de partida; (4) anotar los cambios a la app para la Semana 9, sin implementarlos.
- **Por qué:** entregable de las Semanas 7-8. Un hallazgo sin decisión es una anécdota.
- **Fuentes:** transcripción y análisis de la grabación hechos con Gemini (dos entregas), contrastados por Claude Code con los registros de Supabase. El SUS de la IA externa (60) estaba mal calculado; el correcto es 70.
- **Decisiones:** el voluntario es «P1» y la faena, «gran minería»; el voluntario lo consiguió Francisco (conocido, sesgo declarado); desde la sesión 2, un planificador sin vínculo con el equipo y el consentimiento menciona el uso de Gemini; los umbrales de las hipótesis no se cambian.
- **Datos restaurados (14-11-2026):** ot-0072 anulada con el motivo «prueba de usuarios P1» (el cupo volvió a la ventana); daño del P3 del CAEX-102 restaurado a «3 · corte profundo en flanco», con un registro «restauración PROP-10».
- **Cambios anotados para la Semana 9 (requieren su propia propuesta):** advertencia de ventana tardía que se confirma, también al modificar; causas SHAP redactadas como «reduce o aumenta el desgaste»; conservar la justificación original de la orden y un solo campo de motivo; confirmación de guardado de la corrección de daño; conservar la descripción detectada; ordenar por severidad y profundidad; horas acumuladas del neumático; email del autor en las correcciones de daño.
- **Archivos:** `docs/prueba-usuarios.md`, `docs/pauta-validacion.md`, `docs/etica.md` (R3 y R11), `docs/propuestas.md`, `CHANGELOG.md`, `docs/bitacora-ia.md`.
- **Riesgos:** con una sola sesión los resultados son indicios; dos tareas tenían datos de partida inconsistentes; la grabación pasó por una herramienta de IA externa que no estaba en el consentimiento (R11).
- **Cerrado (21-11-2026):** el ítem 3 del SUS se confirmó en la grabación (minuto 17:27): P1 respondió 1 y el SUS queda en 70. La grabación se subió a Drive el 20-11-2026; el 21-11 se detectó que la carpeta del curso estaba compartida con «cualquier persona con el enlace», y el equipo la dejó restringida al equipo y al profesor antes de publicar el enlace.
- **Historial:** 14-11-2026 · v1 propuesta tras la primera entrega de la IA externa (solo audio); v2 con la segunda entrega (pantalla) y los datos de Supabase; aprobada («sí apruebo prop-10») e implementada en la rama `feature/prop-10-resultados-p1`. Ajuste a pedido del equipo: Gemini nombrado en R11 y en la bitácora, perfil de la sesión 2 y uso de IA en el consentimiento. Presentación de avance para la clase hecha con Gemini y revisada (fuera del repositorio). Publicada con el PR #12, aprobado por Héctor. 14-11-2026 · v3: aprobada («hazlo»); anexo `docs/sesiones/sesion-1-P1.md` con las tablas de la pauta completadas para la sesión 1 (la pauta queda en blanco para la sesión 2).

## PROP-11 · Cambios de la app tras la sesión 1 con usuario
- **Qué:** los 9 cambios que salieron de la sesión 1 (`prueba-usuarios.md`, sección 6):
  1. advertencia de ventana tardía que **se confirma** al emitir; si ninguna ventana con cupo llega a tiempo, se ofrece avisar a despacho;
  2. la misma validación **al modificar** una orden;
  3. causas SHAP redactadas con su efecto: «▲ aumenta el desgaste» o «▼ reduce el desgaste»;
  4. la **justificación original** de la orden no se edita y queda un solo campo de **motivo**;
  5. **avisos al centro de la pantalla**, grandes y de alto contraste, y confirmación de guardado junto a los botones de corrección;
  6. la corrección de daño **conserva la descripción** detectada y cambia solo el nivel;
  7. **ordenar y filtrar** desde cada encabezado en el Tablero, en Camiones (nueva vista tabla) y en Datos;
  8. el **email** de quien corrige un daño queda en `danos_neumaticos.usuario_validador`, abreviado en la app;
  9. **horas de uso** del neumático junto a las horas remanentes (Tablero, Ficha y Camiones).
- **Decisiones del equipo (14-11-2026):** todo en una sola propuesta; Camiones incluido; horas de uso con la opción A (horómetro al montaje en la base, dato sintético); aviso centrado y de alto contraste; actualizar el manual.
- **Riesgo encontrado al implementar:** guardar el email en las correcciones lo dejaba legible con la clave pública. Se resolvió como en PROP-08: vista abreviada y permisos por columna, en una migración de tres partes.
- **Archivos:** `src/index.html`, `src/db.js`, `src/manual.md`; `docs/migraciones/2026-11-14_PROP-11_horas_uso_y_correcciones.sql` y `docs/schema.sql`; `docs/datos.md`, `docs/etica.md`, `docs/experiencia-usuario.md`, `CHANGELOG.md`, `docs/bitacora-ia.md`.
- **Riesgos:** las horas de uso son sintéticas; si la parte 1 del SQL no se ejecuta, la app las estima desde el desgaste y lee los daños desde la tabla (no se rompe); si la parte 2 no se ejecuta, los emails de las correcciones quedan legibles con la clave pública.
- **Verificación:** 25 pruebas automáticas en modo local (sin escribir en la base): columnas y filtros del Tablero, Camiones y Datos; aviso centrado; corrección que conserva la descripción; emisión y modificación que exigen confirmar el riesgo y lo registran; justificación sin cambios. Lectura real desde Supabase antes de la migración sin errores (402 neumáticos). Sintaxis de `index.html` y `db.js` verificada con Node.
- **Pendiente:** capturas del manual (el arnés con usuario de ejemplo sigue bloqueado por permisos); restaurar el daño del P3 del CAEX-102, cambiado a Leve el 14-11 a las 16:12, antes de la sesión 2.
- **Historial:** 14-11-2026 · v1 propuesta tras la sesión 1; aprobada con las respuestas del equipo (Camiones sí, opción A, incluir 1, 2, 3, 6 y 8, actualizar el manual) e implementada en la rama `feature/prop-11-cambios-sesion1`. 21-11-2026 · corrección: en 3 clases de estilo faltaba un espacio (`w-fulltext-left`, `w-fullbg-blue-600`), por lo que las tarjetas de ventana al agendar y los botones «Confirmar y emitir orden» y «Guardar modificaciones» se veían sin color; lo detectó el agente que armó la presentación de PROP-11.

## PROP-12 · Avance funcional robustecido (Semana 9)
- **Qué pide el curso:** CRUD de la orden de trabajo con borrado lógico; reglas campo por campo en 3 capas (navegador, servidor y base) que vivan en un solo archivo; mensajes propios que no borren lo escrito; 4 estados (carga, éxito, error y vacío); y una tabla con 5 intentos de rotura (campo vacío, enviar dos veces, texto larguísimo, cortar la conexión y enviar, abrir un registro que no existe).
- **Qué cambia (v2):**
  1. **Nada se ve guardado si no lo está.** Emitir, modificar, anular, marcar como ejecutada y corregir un daño escriben primero en la base; el aviso de éxito llega solo cuando la base confirma. Mientras tanto el botón dice «Guardando…» y no acepta otro clic. Si falla, nada cambia y lo escrito se conserva. Esto elimina la orden fantasma sin conexión.
  2. **Sin «modo local» falso.** Si la base no responde al abrir, la app lo dice y ofrece «Reintentar» (antes pasaba a modo local y todo decía «éxito»). Mientras carga, muestra «Cargando datos…» (antes, pantalla en blanco).
  3. **Mensajes propios** para sin conexión, base lenta, ventana sin cupo, orden cerrada en otra pestaña, número repetido y texto fuera de regla.
  4. **Contadores reales** en Órdenes (se quitan los +54 y +7 fijos) y **estado vacío** cuando ninguna orden coincide con la búsqueda.
  5. **Sin ERP inexistente:** se quitan «sincronizada con ERP», «Taller notificado» y «SAP PM» de la app, del manual y del texto automático del historial.
  6. **Reglas en un solo archivo** (`src/reglas.js`): motivo de 3 a 500 caracteres; detalle de «Otro motivo» de 3 a 300; justificación de 10 a 2.000. La pantalla muestra mensaje y contador; la base repite los números en restricciones CHECK; `tests/reglas.test.js` falla si no coinciden.
  7. **Órdenes cerradas en solo lectura:** una orden anulada o ejecutada se abre con «Ver», muestra el motivo del cierre y el historial, y no se puede modificar ni reactivar (tampoco desde la API). Una orden o un neumático que no existe muestra un aviso en vez de volver sin explicar.
  8. **Una sola escritura por cambio:** modificar, anular y marcar como ejecutada insertan un evento en `historial_ordenes` y un trigger lo aplica a la orden en la misma transacción. Antes, anular eran dos escrituras y podía quedar anulada sin motivo.
  9. **Marcar como ejecutada**, con observación obligatoria: completa el ciclo de la orden.
  10. **Evidencia:** `docs/pruebas-rotura.md`, con los 5 intentos y 8 pruebas agregadas, cada una con pantalla y base, antes y después.
- **Capa «servidor»:** el backend del prototipo es Supabase: recibe cada solicitud y aplica las reglas (CHECK y triggers de Postgres) antes de guardar. Se declara en `docs/ARQUITECTURA.md`, que ahora distingue lo implementado de la arquitectura objetivo. **Consultado al profesor (23-11-2026):** «todos tienen capa de servidor, así que todos tienen backend»; cuenta como capa servidor y no hace falta publicar el microservicio FastAPI.
- **Decisiones del equipo (23-11-2026):** se aprueba la v2 con la revisión de un integrante; contadores reales; órdenes de prueba en la base real anuladas con «PRUEBA DE ROTURA»; entrega el **sábado 28-11-2026**.
- **Archivos:** `src/index.html`, `src/db.js`, `src/reglas.js` (nuevo), `src/manual.md`; `docs/migraciones/2026-11-23_PROP-12_reglas_y_ordenes_cerradas.sql`, `docs/schema.sql`, `docs/seed.sql`; `docs/pruebas-rotura.md` (nuevo), `docs/ARQUITECTURA.md`, `README.md`, `CHANGELOG.md`, `docs/bitacora-ia.md`; `tests/reglas.test.js` y `tests/pantalla-prop12.test.js` (nuevos).
- **Riesgos:** si se fusiona sin ejecutar la parte 1 del SQL, modificar la ventana no la cambia (el trigger no existe). Por eso la parte 1 va **antes**: es compatible con la app publicada hoy. La parte 2 (quitar a la clave pública el permiso de modificar órdenes) va **después**: antes rompería la app publicada. La parte 1 respalda órdenes, historial y ventanas en un esquema que la API no expone, y el archivo trae la reversa. La clave pública todavía puede **insertar** órdenes y eventos, con las reglas aplicadas; cerrarlo requiere autenticación real.
- **Verificación:** 9 pruebas de reglas (Node), 35 de pantalla con una base simulada (jsdom) y las 25 de PROP-11 sin regresiones; sintaxis verificada. **Falta:** la línea base de T2, T4 y las pruebas agregadas en el sitio publicado **antes** de fusionar, y todas las pruebas **después**.
- **Historial:** 22-11-2026 · v1 tras leer el material del profesor; el consejo de 5 asesores descartó el plan de otra IA (pruebas marcadas «Aprobado» sin ejecutar) y recomendó probar antes y después. Presentación para el equipo (fuera del repositorio). 23-11-2026 · v2 con la revisión de un integrante: confirmó los 7 problemas de la v1 con su fuente, sumó 7 nuevos, ejecutó 3 de las 5 pruebas en el sitio y propuso registrar pantalla y base por separado y abrir las órdenes cerradas en solo lectura. Aprobada («aprobado el prop-12 v2») e implementada en la rama `feature/prop-12-robustecimiento`. En el mismo cambio se quitó una fila repetida y desactualizada de PROP-10 en la tabla de estado.

## PROP-13 · Perfiles de usuario, inicio de sesión y bloqueo de edición (Semana 10)
- **Qué pide el curso:** autenticación (quién eres) y autorización (qué puedes hacer) separadas; negar por defecto; permisos aplicados en 3 niveles (pantalla, servidor y base con RLS); matriz de permisos documentada; secretos fuera del código; y, para el MVP de la Semana 12, bloqueo pesimista: «el primero que entra escribe y los demás pueden leer no más».
- **Problema hoy:** el «ingreso» de PROP-08 es un email escrito a mano, sin contraseña; cualquiera con el enlace lee y escribe, y el autor del historial lo pone la pantalla, no la base. Dos personas pueden editar el mismo neumático a la vez (R7).
- **Qué cambia (v1):**
  1. **Inicio de sesión real** con Supabase Auth (usuario y contraseña). El usuario escribe `tecnico01`; por dentro se usa un email ficticio `tecnico01@caex.local`, así no se envían correos (sin límite de envío ni confirmación). Nadie lee sin iniciar sesión.
  2. **46 cuentas** creadas por el administrador con un script local: `admin` ×1; `tecnico01`–`10`, `planificador01`–`04`, `despachador01`–`08`; `ejecutivo01`–`03`, `observador01`–`20`. Contraseña: palabra en español + 3 dígitos, sin caracteres especiales. La lista se entrega en un archivo **fuera del repositorio**; nunca en el chat ni en GitHub.
  3. **Tres perfiles:**

     | Acción | Administrador | Técnico (técnico, planificador, despachador) | Lectura (ejecutivo, observador) |
     |---|---|---|---|
     | Ver tablero, camiones, neumáticos y órdenes | Sí | Sí | Sí |
     | Leer el historial de anotaciones | Sí | Sí | Sí |
     | Agendar, modificar, anular y ejecutar órdenes | Sí | Sí | No |
     | Evaluar neumáticos y corregir daños | Sí | Sí | No |
     | Pedir el permiso de edición a quien lo tiene | Sí | Sí | No |
     | Quitar un bloqueo a la fuerza | Sí | No | No |
     | Cambiar contraseñas y perfiles de las cuentas | Sí | No | No |
     | Ver el historial de todas las acciones | Sí | No | No |

     La matriz queda en `docs/permisos.md` y la base la aplica con RLS: sin sesión no hay acceso; el perfil se lee de una tabla que solo el administrador modifica.
  4. **El autor lo pone la base,** desde la sesión, no la pantalla. Las mediciones guardadas no se modifican.
  5. **Bloqueo de edición por neumático:** la pantalla se abre en solo lectura con un botón visible **«Editar»**; quien lo presiona primero es el único que escribe. Los demás ven «En edición por tecnico03 · última actividad 14:40». La base rechaza escrituras de quien no tiene el bloqueo.
     - **Inactividad:** a los 5 min sin acciones pregunta «¿Sigues editando?»; si no responde en 3 min, guarda lo que cumple las reglas y libera el bloqueo.
     - **Sin conexión:** el bloqueo vive en la base y vence a los 8 min de la última actividad. Si vuelve antes, sigue; si no, pasa a solo lectura, conserva el borrador en su navegador y se le avisa. Nada se pisa.
     - **Pedir el permiso:** un Técnico o Administrador en solo lectura presiona «Solicitar edición»; quien edita ve «tecnico05 pide editar: Ceder / Seguir editando». Si cede, se guarda lo válido y el bloqueo pasa al solicitante. La solicitud vence a los **2 min**; entonces puede acudir al administrador.
     - **Administrador:** puede quitar un bloqueo a la fuerza; queda en el historial.
  6. **Panel de administración:** lista de cuentas, cambio de perfil y de contraseña, neumáticos en edición (con «Quitar bloqueo»). **(v1.1)** El permiso viene con el perfil: no se puede dar escritura a un observador; se le asigna un perfil con escritura y su nombre de usuario cambia con él, con registro (ej. `observador04` pasa a ser `tecnico11`). Un nombre usado no se reasigna. **(v1.1)** El cambio de contraseña lo hace una función de la base que verifica que quien la llama es administrador (en vez de una Edge Function): no requiere publicar otro servicio ni instalar la herramienta de Supabase; se declara como forma no oficial en el README.
  7. **Historial unificado:** una vista con órdenes, daños y cambios de perfil, con filtros; el administrador ve todo.
  8. **Corrección de daño con motivo y «Guardar»** (observación de QA en la prueba de la Semana 10): hoy se guarda sola al elegir.
  9. **Corrección:** el botón «Sig ›» de Camiones no avanza de página (observación de QA).
- **Lo que se toma y lo que no del análisis de otra IA (sem 10):** se toma la matriz en `docs/permisos.md`, negar por defecto, la identidad desde una fuente confiable, minimizar datos y mediciones inmutables. Se descarta: 6 perfiles, un servidor FastAPI con JWT propio, permisos por faena, acuse de alertas y exportación para gerencia.
- **Archivos:** `src/index.html`, `src/db.js`, `src/manual.md`; `docs/migraciones/2026-12-05_PROP-13_perfiles_y_bloqueo.sql`, `docs/schema.sql`; `scripts/crear-cuentas.mjs` (local, usa la clave secreta de `.env`); `docs/permisos.md` (nuevo), `README.md`, `CHANGELOG.md`, `docs/bitacora-ia.md`, `docs/pruebas-rotura.md`; `tests/pantalla-prop13.test.js` (nuevo) y `tests/pantalla-prop12.test.js` (con sesión y bloqueo).
- **Riesgos:**
  - Al quitar el acceso sin sesión, la app publicada deja de funcionar hasta que se publique la nueva: el SQL que cierra el acceso va **después** de fusionar, como en PROP-12.
  - La clave secreta (service_role) solo vive en `.env` local y en la configuración de Supabase; nunca en el código, el chat ni GitHub.
  - Contraseñas simples: aceptable para un prototipo académico con datos simulados; se declara como limitación en el README.
  - El cambio de contraseña escribe en `auth.users` desde una función de la base: si Supabase lo restringe, la alternativa es la Edge Function de la v1.
- **Verificación:** `tests/pantalla-prop13.test.js` con una base simulada: 44 de 44 (ingreso, perfiles, Editar, solicitud rechazada, vencida y cedida, ceder guardando lo válido, inactividad a los 5 y 8 min, pérdida del permiso con el borrador en pantalla, corrección de daño con motivo, administración y paginación); PROP-12 sigue 35 de 35 y las reglas pasan. **Contra la base real (05-12-2026, tras la parte 1 y las 46 cuentas):** 22 de 22 por la API (ingreso; un solo editor; observador sin escritura ni por la API; daño sin la edición o sin motivo rechazado; solicitud y cesión; quitar bloqueo solo el administrador; cuentas e historial solo el administrador; cambio de contraseña: entra con la nueva y no con la anterior) y `src/db.js` con la librería real de Supabase (ingreso, carga, tomar, renovar y liberar). **Falta:** en el sitio, con 2 navegadores y 3 cuentas (una por perfil): un observador no puede escribir ni por la API; dos técnicos no editan a la vez; cortar la conexión y volver antes y después de 8 min.
- **Decisiones del equipo (05-12-2026):** se aprueba («apruebo PROP-13»); entrega el **05-12-2026**; revisa Héctor (QA). Al cerrar por inactividad o al ceder solo se guardan cambios reversibles (modificar una orden, corregir un daño); emitir, anular y marcar como ejecutada esperan la confirmación de la persona.
- **Historial:** 28-11 a 04-12-2026 · decisiones del propietario en conversación: cuentas generadas por el administrador; nadie lee sin sesión; bloqueo por neumático con botón «Editar» e inactividad de 5 + 3 min; historial unificado; motivo y «Guardar» en la corrección de daño; los tres perfiles leen el historial; solo se guarda lo que cumple las reglas; el administrador quita bloqueos, cambia contraseñas y perfiles; solicitud de edición con vencimiento de 2 min. 05-12-2026 · v1 redactada y aprobada; v1.1 con el ajuste del propietario (el permiso viene con el perfil y el nombre cambia con él, con registro) y el cambio de contraseña desde la base en vez de una Edge Function. Implementada el mismo día. 05-12-2026 · PR #18 fusionado y SQL partes 1 y 2 ejecutadas. 05-12-2026 · **v1.2** tras la prueba de Héctor (QA, pptx en la carpeta privada), aprobada por el propietario («sí»): (1) el aviso a despacho se declara **simulado** («AVISO SIMULADO A DESPACHO… El prototipo no está conectado a despacho») y, sin conexión, dice que **no** se avisó; (2) botón visible **«Cerrar sesión»** junto al usuario. Además, dos **correcciones de errores en un cambio aprobado**: (3) un perfil de solo lectura podía pulsar «Avisar Despacho Mina» (ahora deshabilitado y bloqueado); (4) «Sig ›» del Tablero no avanzaba de página. Pruebas: PROP-13 50 de 50 (H5, H6, J2, K1–K3 nuevas), PROP-12 35 de 35.

## PROP-14 · Dos administradores: Taller y TI
- **Pedido del propietario (09-12-2026):** separar el administrador en dos perfiles. Ambos ven la app, la mantienen, administran el acceso de los usuarios y liberan restricciones. Solo el **Admin-Taller** puede modificar reservas o reparaciones: entiende la app, la administra y además conoce los neumáticos y los CAEX. El **Admin-TI** es solo informático y no está autorizado a editar nada de neumáticos.
- **Problema hoy:** existe un solo perfil `administrador` (cuenta `admin`), que administra las cuentas y además escribe como un técnico. No se puede dar acceso a la administración de la app sin dar también acceso a los datos de neumáticos.
- **Qué cambia (v1):**
  1. **Dos tipos de cuenta de administrador:**

     | Acción | Admin-Taller | Admin-TI | Técnico | Solo lectura |
     |---|---|---|---|---|
     | Ver todo (tablero, camiones, neumáticos, órdenes e historial de cada orden) | Sí | Sí | Sí | Sí |
     | Panel de administración: cuentas, perfiles y contraseñas | Sí | Sí | No | No |
     | Dar o quitar permiso de escritura a otra cuenta (cambio de perfil) | Sí | Sí | No | No |
     | Quitar bloqueos de edición | Sí | Sí | No | No |
     | Historial de todas las acciones | Sí | Sí | No | No |
     | Tomar la edición y agendar, modificar, anular o ejecutar órdenes | Sí | **No** | Sí | No |
     | Corregir la clasificación de daño | Sí | **No** | Sí | No |
     | Avisar a despacho (simulado) y registrar pasadas del pórtico | Sí | **No** | Sí | No |

  2. **Cuentas:** la cuenta `admin` pasa a ser `admintaller01`, con registro en la auditoría; se crea `adminti01` con el script local. La contraseña de la cuenta nueva va a la lista fuera del repositorio.
  3. **Se mantiene de PROP-13:** los perfiles de administrador no se asignan ni se cambian desde la app, solo con el script local; así nadie puede subirse a sí mismo a administrador. El permiso sigue viniendo con el perfil, y un nombre usado no se reasigna.
  4. **Tres niveles, como en PROP-13:** en la base, `es_admin()` vale para los dos administradores y `puede_escribir()` solo para el Admin-Taller; el Admin-TI recibe el mismo rechazo que un observador si intenta escribir por la API. En pantalla ve el panel de administración, pero no el botón «Editar» ni los botones de despacho y pórtico.
  5. **«Mantención» de la app** = panel de administración e historial de todas las acciones (no hay otras funciones de mantención en el prototipo).
- **Archivos:** migración SQL nueva en `docs/migraciones/`, `docs/schema.sql`, `src/index.html`, `scripts/crear-cuentas.mjs`, `docs/permisos.md`, `src/manual.md`, `README.md`, `CHANGELOG.md`, `docs/bitacora-ia.md` y las pruebas de pantalla.
- **Riesgos:**
  - Renombrar `admin` cambia el nombre con que se ingresa: hay que avisar a quien la usa (Héctor, el profesor).
  - El historial anterior conserva el autor `admin`; la auditoría registra que pasó a ser `admintaller01`.
- **Verificación prevista:** pruebas de pantalla para ambos administradores; contra la base real, el Admin-TI no puede tomar la edición ni escribir órdenes o daños por la API, y sí puede cambiar perfiles, contraseñas y quitar bloqueos.
- **Decisiones del propietario (09-12-2026):** nombres `admintaller01` y `adminti01`; el Admin-TI **sí** puede dar permiso de escritura a otras cuentas; el Admin-TI **no** avisa a despacho ni registra pasadas del pórtico.
- **Decisión al implementar (09-12-2026):** se planteó impedir que el Admin-TI cambiara la contraseña del Admin-Taller (con ella podría entrar y editar neumáticos). El propietario decidió que **ambos administradores cambian todas las cuentas y contraseñas**; el riesgo queda declarado en `docs/permisos.md` y cada cambio queda en la auditoría. El script de cuentas ahora revisa los nombres de `perfiles` para no duplicar una cuenta renombrada.
- **Publicación:** (1) SQL parte 1; (2) fusionar el PR; (3) avisar que `admin` pasa a ser `admintaller01` (misma contraseña) y ejecutar la parte 2; (4) `node scripts/crear-cuentas.mjs` para crear `adminti01`; (5) prueba con la base real.
- **Historial:** 09-12-2026 · pedido del propietario y v1 redactada · aprobada por el propietario («apruebo PROP-14», entrega sábado 12-12-2026) · implementada en la rama `feature/prop-14-dos-admin` · PR #22 aprobado por Héctor (QA) · SQL parte 1 ejecutada y verificada antes de fusionar · PR fusionado y publicado en Vercel · SQL parte 2 (`admin` pasa a ser `admintaller01`, con registro) · cuenta `adminti01` creada con el script · prueba en el sitio con ambas cuentas hecha por Héctor, sin problemas.

## Notas de publicación
- **PR #22 · PROP-14 (09-12-2026):** publicado con el flujo completo: revisión y aprobación de Héctor (QA) antes de fusionar, SQL parte 1 antes y parte 2 después, y prueba en el sitio hecha por Héctor. Este cambio de estado se sube directo a `main` (solo actualiza el registro).
- **v1.2 de PROP-13 (05-12-2026):** incluye dos correcciones de errores en un cambio aprobado (observador que avisaba a despacho; «Sig ›» del Tablero) junto a los puntos 1 y 2 aprobados por el propietario. Héctor revisa el PR después.
- **PR de PROP-13 (05-12-2026):** fusionado por el propietario del repositorio **sin la aprobación previa de Héctor (QA)**, por decisión del propietario, para ejecutar la parte 2 del SQL el día de la entrega. Antes de fusionar: parte 1 ejecutada y verificada, 46 cuentas creadas y 22 pruebas contra la base real. Héctor revisa el PR después.
- **PR #6 (24-10-2026):** fusionado por el propietario del repositorio usando el **bypass** de la protección de `main`, sin la aprobación de un segundo revisor. Queda pendiente que Héctor (QA) deje su revisión en el PR para conservar la evidencia de revisión entre pares.
- **Commit 43be34f (14-11-2026):** subido directo a `main` por el propietario del repositorio, saltando la regla que exige un PR con aprobación, para que el estado de PROP-10 se viera de inmediato antes de la exposición en clase. Solo cambia el estado de PROP-10 en este registro (de «en publicación» a «Publicada»). Se pidió a Héctor (QA) que lo revise después; queda pendiente su revisión para normalizar. Esta nota también se subió directo a `main`.
- **PR #14 · PROP-11 (14-11-2026):** fusionado por el propietario del repositorio sin la aprobación previa de Héctor (QA), a pedido del equipo, para avanzar con la parte 2 del SQL. La parte 1 del SQL se ejecutó y verificó antes de fusionar (402 neumáticos con horas de uso; vista de daños abreviada). Se pidió a Héctor que revise el PR #14 y las partes 1 y 2 del SQL en conjunto.
- **PR #15 · PROP-11 (21-11-2026):** corrección de un error en un cambio aprobado (3 clases de estilo sin espacio en Agendar y Modificar orden). Fusionado sin revisión previa de Héctor, aplicando la excepción de la metodología acordada ese día.
