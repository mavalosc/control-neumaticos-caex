# Bitácora de uso de Inteligencia Artificial
## Pórtico Dimensional Predictivo de Neumáticos CAEX · Equipo 3

Registro de las interacciones relevantes con asistentes de IA, según la pauta del Ecosistema DSD. Cada entrada tiene cuatro componentes:

1. **Contexto:** estado del código, de Supabase o del problema antes de la consulta.
2. **Intención:** el prompt que escribió el estudiante, citado textualmente.
3. **Restricciones:** condiciones técnicas impuestas a la IA.
4. **Verificación:** pruebas o revisión humana que validaron, corrigieron o descartaron lo generado.

**Herramientas usadas:** Gemini en el entorno Antigravity (11 y 12 de octubre de 2026) y Claude Code en VS Code (14 de octubre de 2026).

> **Regla del equipo:** nada generado por IA se fusiona en `main` sin que un integrante lo haya ejecutado, revisado y pueda explicarlo. La sección final indica qué debe saber explicar cada uno.

---

## IA-01 · Generar el prototipo navegable desde el código base
**Herramienta:** Gemini (Antigravity) · **Fecha:** 11-10-2026 · **Autor:** Manuel Ávalos

| Componente | Detalle |
|---|---|
| **Contexto** | El equipo tenía una SPA de un solo archivo HTML (tablero, camiones, ficha, agenda y órdenes) con 6 CAEX y datos en memoria. Hoy se conserva en `docs/historico/` y `frontend/`. |
| **Intención** | «necesito generar un prototipo, tengo el siguiente codigo fuente: [código HTML completo]» |
| **Restricciones** | Mantener la lógica de negocio: umbral de retiro de 20,0 mm; zonas roja (< 200 h), amarilla (< 500 h) y verde (> 500 h); 6 posiciones por CAEX; ventanas con 3 cupos; motivo obligatorio para modificar o anular una OT. |
| **Verificación** | El prototipo se abrió en el navegador y se revisó el flujo Tablero → Ficha → Agendar → Órdenes antes de subirlo (commit `5ddeb0d`). La IA agregó un simulador de pórtico, el esquema 6x4 y persistencia en `localStorage`. **Hallazgo:** el prototipo cargaba Tailwind desde una URL interna (`gstatic.com/antigravity/web/dev/…`), una dependencia frágil que queda registrada como deuda técnica. |

## IA-02 · Auditoría del proyecto contra las entregas 1 y 2
**Herramienta:** Gemini (Antigravity) · **Fecha:** 11-10-2026 · **Autor:** Manuel Ávalos

| Componente | Detalle |
|---|---|
| **Contexto** | Repositorio con frontend, backend FastAPI y documentos de los avances 1 y 2. No había `.gitignore`, `.env.example`, carpeta `/src` ni esquema de base de datos. |
| **Intención** | «este es el proyecto que tengo (carpeta) y las entregas 1 y 2, necesito que lo revises y encuentres los errores» (adjuntando el contexto del curso y la lista de requisitos de las entregas 3 y 4) |
| **Restricciones** | Stack definido: GitHub (`main` y `dev`), Supabase (PostgreSQL), Vercel, Notion con códigos `HU-XX`; historias INVEST con Gherkin. |
| **Verificación** | Se revisaron a mano los hallazgos en el código: en `backend/app/main.py`, `UMBRAL_MM = 30.0` en vez de 20,0; en `proyeccion.py`, zonas de 300 h y 600 h en vez de 200 h y 500 h. Ambos se corrigieron. Las 4 pruebas de `backend/tests/test_proyeccion.py` (proyección lineal, sin desgaste, tasa y semáforo 200/500 h) se ejecutaron el 14-10-2026 y pasaron. **Corrección humana:** al ejecutar `schema.sql` por segunda vez falló porque no era re-ejecutable; se corrigió en el commit `d44d78a` («hacer esquema idempotente»). |

## IA-03 · Guías para conectar GitHub, Supabase, Vercel y Notion
**Herramienta:** Gemini (Antigravity) · **Fecha:** 11 y 12-10-2026 · **Autor:** Manuel Ávalos

| Componente | Detalle |
|---|---|
| **Contexto** | Repositorio local listo, sin conexión a las plataformas. |
| **Intención** | «no entiendo como hacer el paso 1 de la seccion 4. Guía Paso a Paso para Conectar las Plataformas, necesito más detalles» y «necesito más detalles e instrucciones de como verificar que estoy haciendo lo correcto» |
| **Restricciones** | No compartir contraseñas con la IA; cada paso debe incluir cómo verificar el resultado. |
| **Verificación** | Se siguieron los pasos y se comprobó cada resultado en la plataforma: repositorio `mavalosc/control-neumaticos-caex` con ramas `main` y `dev`, 7 tablas visibles en el Table Editor de Supabase y proyecto creado en Vercel. **Error de la IA detectado después (ver IA-05):** la guía decía que las variables `VITE_SUPABASE_*` en Vercel conectaban el prototipo, pero un HTML estático sin compilación no las lee. |

## IA-04 · Ampliar la flota a 67 CAEX con paginación
**Herramienta:** Gemini (Antigravity) · **Fecha:** 12-10-2026 · **Autor:** Manuel Ávalos

| Componente | Detalle |
|---|---|
| **Contexto** | Prototipo con 6 CAEX; la faena real opera una flota mayor. |
| **Intención** | *(Prompt reconstruido: el texto exacto quedó en la sesión de Antigravity y el equipo debe completarlo.)* Ampliar la flota simulada a 67 camiones (402 neumáticos) y paginar las vistas del tablero y de camiones. |
| **Restricciones** | Conservar los neumáticos y daños conocidos de los 6 CAEX originales. |
| **Verificación** | La sesión quedó interrumpida: la flota se amplió, pero el script de paginación nunca se aplicó. La revisión de IA-05 lo detectó con `git status` y `git diff`. El script se probó primero sobre una copia y luego se aplicó. Se verificó en Chrome headless: «Mostrando 1 a 25 de 402 neumáticos (67 CAEX · 402 neumáticos)», sin errores en la consola. |

## IA-05 · Revisar lo hecho por la IA anterior y conectar el prototipo a Supabase
**Herramienta:** Claude Code (VS Code) · **Fecha:** 14-10-2026 · **Autor:** Manuel Ávalos

| Componente | Detalle |
|---|---|
| **Contexto** | El prototipo guardaba todo en `localStorage`. En Supabase, las tablas existían, pero la API devolvía 0 filas. |
| **Intención** | «te pasaré un chat que tengo con otra IA por un trabajo que estoy haciendo, necesito que lo revises, conozcas el contexto, me ayudes a seguir trabajando» y luego «Conectar de verdad el prototipo a Supabase […] con la librería supabase-js cargada desde un CDN y la URL y clave anon puestas en un config.js, sin necesidad de compilar nada […] confirma si corrió schema.sql en Supabase» |
| **Restricciones** | Sin proceso de compilación (sin npm); solo la clave **anon** en el navegador; si no hay conexión, el prototipo debe seguir funcionando en modo local; sin compartir contraseñas. |
| **Verificación** | **Diagnóstico con prueba real:** una inserción con la clave anon devolvió `42501 new row violates row-level security policy`. Así se comprobó que RLS estaba activo y sin políticas: el esquema sí había corrido, pero nada era visible. Se agregaron políticas RLS y triggers `SECURITY DEFINER` (`docs/schema.sql`), más un seed generado desde el prototipo (`scripts/generar_seed.py`). **Error de la IA corregido al ejecutarlo:** el generador convertía `08:00` dentro de textos en claves JSON y fallaba; se restringió la expresión regular. **Prueba de integración:** tras ejecutar los SQL, el conteo dio 67 · 405 · 7; una OT de prueba (`ot-9001`) movió los cupos 3→2, luego 2→1 y 3→3, y al anularla volvió a 2. El intento de `DELETE` fue rechazado. El sitio en Vercel muestra el indicador «Supabase». |

## IA-06 · Seguridad de credenciales y flujo de ramas
**Herramienta:** Claude Code · **Fecha:** 14-10-2026 · **Autor:** Manuel Ávalos

| Componente | Detalle |
|---|---|
| **Contexto** | `.env.example`, publicado en GitHub, tenía la URL y la clave anon reales. Todos los commits se hacían directo en `main`, y `actualizar.bat` subía a `main`. |
| **Intención** | «Limpiar el repositorio: borrar los scripts temporales, marca la carpeta frontend/ duplicada como versión antigua y corregir actualizar.bat para que trabaje en dev […] Hacer un commit en dev y abrir un Pull Request hacia main» |
| **Restricciones** | No exponer la clave `service_role`; todo cambio entra a `main` por Pull Request. |
| **Verificación** | Se revisó con `git check-ignore -v .env` que `.env` no se versiona. `.env.example` quedó con valores de ejemplo. El cambio se subió a `dev` y se fusionó con el **PR #1**. Vercel desplegó `main` y se comprobó en el sitio publicado que `config.js` y `db.js` responden 200. **Nota:** la clave anon queda en `src/config.js` a propósito: es pública por diseño y la protegen las políticas RLS documentadas en `docs/datos.md`. |

## IA-07 · Auditoría contra la rúbrica de las entregas 3 y 4
**Herramienta:** Claude Code · **Fecha:** 14-10-2026 · **Autor:** Manuel Ávalos

| Componente | Detalle |
|---|---|
| **Contexto** | Faltaban `docs/bitacora-ia.md` y `docs/datos.md`. Los wireframes eran la maqueta antigua y había tres numeraciones de historias (HU-01, HU-F01 y la de los wireframes). |
| **Intención** | «Te daré las instrucciones de las rubricas 3 y 4, ayudame a verificar la entrega» y luego «te dejo lo que tenemos en notion, ayudame a cumplir con la rubrica» |
| **Restricciones** | Los códigos HU deben ser idénticos a los del Roadmap de Notion. Cada escenario Gherkin debe describir lo que el prototipo **hace realmente** (sin funciones inventadas). Los wireframes deben salir del prototipo real. |
| **Verificación** | Se leyó el Roadmap de Notion: HU-01 a HU-08 coinciden en nombre con `historias.md`. Cada «Entonces» se contrastó con el texto real de la interfaz en `src/index.html`. **Defecto detectado y corregido:** HU-08 exigía un motivo obligatorio, pero el prototipo guardaba con «actualización operacional» por defecto. Ahora el botón queda deshabilitado y aparece «El motivo del cambio es obligatorio.». También se agregaron la etiqueta «por confirmar» (HU-04) y el mensaje sin resultados en Camiones (HU-03). Los wireframes W1 a W5 se generaron con Chrome headless sobre el prototipo y se revisaron visualmente: una marca [4] de W4 no apareció porque el botón se llama «Modificar» y no «Modificar o anular»; se corrigió. |

## IA-08 · Ordenar el espacio de Notion según la rúbrica
**Herramienta:** Claude Code con la API de Notion · **Fecha:** 14-10-2026 · **Autor:** Manuel Ávalos

| Componente | Detalle |
|---|---|
| **Contexto** | El Kanban "Registro de tareas" tenía las 3 tareas de ejemplo de la plantilla. Faltaban roles, problema y próximo hito; había dos repositorios enlazados y filas vacías en el Roadmap. |
| **Intención** | «Me ayudas con esto, yo no se como hacerlo, te puedo conseguir una apikey y lo haces tu? necesito que me digas como conseguir la apikey» |
| **Restricciones** | Clave de integración guardada solo en `.env` local (nunca en el chat ni en GitHub); permisos limitados a la página del grupo; no inventar roles (los no definidos quedan «por asignar»); mostrar un plan antes de aplicar cambios. |
| **Verificación** | El script corrió primero en modo plan y se revisó la lista de 45 cambios antes de aplicarlos. Después se leyó Notion de vuelta: 4 integrantes con rol, un solo repositorio y 15 tareas `[HU-XX]`/`[E3]`/`[E4]` con responsable. **Hallazgo:** la integración solo veía una copia de la página, no la publicada originalmente; el equipo la usó en un primer momento. **Decisión final:** la página oficial del equipo está en un espacio donde el integrante no tiene permiso para crear integraciones (Notion: *You don't have permission to create internal connections*). Por eso la IA generó `Kanban.csv`, `Roadmap.csv` y el texto de las secciones, y el integrante los importó y pegó a mano. Después se verificó la página publicada: tabla de roles, Kanban con 4 estados y vista de tablero, Roadmap con HU-01 a HU-08, enlaces a las entregas 3 y 4, sin Roadmap duplicado ni errores de tipeo. Finalmente, el contenido se trasladó a la página **Grupo 3 del espacio del curso (Ecosistema DSD)**, creada por el profesor, que es la página oficial y la única enlazada en el README. |

## IA-09 · Hallazgo humano: los buscadores escribían al revés
**Herramienta:** Claude Code · **Fecha:** 17-10-2026 · **Autor:** Manuel Ávalos (detección en prueba manual)

| Componente | Detalle |
|---|---|
| **Contexto** | Prototipo publicado en Vercel. Al probarlo a mano, el integrante escribió «165» en el buscador de Camiones y apareció «561». El error venía del código base original del equipo (`oninput="…; document.getElementById('q').focus();"`) y la IA lo conservó al generar el prototipo (IA-01). **Ninguna revisión con IA lo detectó** (IA-05, IA-07): las pruebas automáticas asignaban el texto completo de una vez, en lugar de teclearlo carácter por carácter como lo hace una persona. |
| **Intención** | «en el prototipo montado en vercel, el buscador de camiones, escribe de derecha a izquierda, cuando digito 165, en el formulario aparece 561» |
| **Restricciones** | Corregir la causa en todos los buscadores, no solo en el reportado; no cambiar el comportamiento de filtrado; comprobar con una prueba que reproduzca el tecleo real. |
| **Verificación** | **Causa:** cada tecla vuelve a dibujar la pantalla y `focus()` devolvía el cursor a la posición 0, así que cada carácter nuevo quedaba delante del anterior. Afectaba a los 3 buscadores (Tablero, Camiones y Órdenes). **Corrección:** nueva función `enfocarAlFinal()` que deja el cursor al final del texto. **Segundo defecto encontrado al probar:** Tablero y Camiones compartían la variable `searchQuery`, así que lo buscado en una vista aparecía en la otra; Camiones ahora usa `truckSearchQuery`. **Prueba:** página de prueba que teclea «1», «6», «5» en la posición del cursor en cada buscador. Antes daba «561»; después da «165» en los tres, sin errores de consola (commit `0c10148`). **Aprendizaje:** las pruebas de interfaz deben simular la interacción real del usuario; probar a mano el sitio publicado sigue siendo necesario. |

## IA-10 · Metodología y PoC del modelo de desgaste y vida útil remanente
**Herramienta:** Claude Code · **Fecha:** 18-10-2026 · **Autor:** Manuel Ávalos

| Componente | Detalle |
|---|---|
| **Contexto** | El equipo propuso identificar las variables que influyen en el desgaste (presión, temperatura, carga, velocidad, terreno, pendiente, posición, frenadas, entre otras) con un modelo de Deep Learning cuyos coeficientes alimentarían una regresión multivariable. No había datos ni código del modelo. |
| **Intención** | La propuesta completa del equipo («Identificación de variables que influyen en el desgaste de neumáticos… Modelo de Deep Learning para extracción de patrones… Modelo predictivo para toma de decisiones») y luego «ejecuta la opciones 1 y 3» (documento de metodología y PoC con datos sintéticos). |
| **Restricciones** | Datos sintéticos con efectos **conocidos** para comprobar si el método los recupera; modelos interpretables; separación de prueba por camión completo; comparación con el método actual del backend; resultados reproducibles con semilla fija; no presentar recomendaciones como causales. |
| **Verificación** | La IA revisó la propuesta y la ajustó: modelos interpretables con SHAP antes que Deep Learning (pocos datos), separación de desgaste y daño, censura e indicador TKPH. **Calibración humana del simulador:** la primera versión daba 58 % de fallas por daño; se recalibró a 28 %, cercano al ~30 % de la industria. **Resultados en 14 camiones no vistos:** error de horas remanentes a 30 mm de 65 h (método actual: 222 h), con 95 % de estimaciones dentro de ±200 h y 3 % optimistas (método actual: 27,5 %). **Errores corregidos antes de publicar:** la tabla mostraba el TKPH como elasticidad (confuso) y se cambió a «+10 % de TKPH»; el documento atribuía el falso efecto de las frenadas a una correlación con el terreno, pero al revisar los datos la correlación era nula y se corrigió la explicación. **Hallazgo:** SHAP pone la temperatura del neumático en tercer lugar aunque no causa desgaste, lo que confirma que importancia no es causalidad. |

## IA-11 · Telemetría TPMS, temperatura y control de densidad en el simulador del pórtico
**Herramienta:** Claude Code · **Fecha:** 18-10-2026 · **Autor:** Manuel Ávalos

| Componente | Detalle |
|---|---|
| **Contexto** | La vista `#/sim` mostraba la foto del CAEX, las 8 cámaras y la inspección fotográfica. El modelo de datos tenía una sola temperatura (termografía del flanco, `mediciones.temperatura_flanco_c`) con un único umbral crítico de 95 °C, y no existían presión, TPMS, carga ni TKPH en el prototipo. |
| **Intención** | «Necesito expandir esta pantalla integrando la telemetría completa de cada neumático y las variables del sistema según el modelo de datos existente, antes de publicar, para evaluar si la densidad de información es excesiva o si requiere filtros/colapsos.» Con secciones de TPMS por posición (presión en PSI/bar y estado del sensor) y de temperatura con niveles Normal/Advertencia/Crítico. |
| **Restricciones** | Trabajar en la rama `dev` sin abrir PR; conservar la identidad visual oscura/industrial; usar las variables y umbrales del proyecto; agregar controles para comparar la vista resumida con la detallada. |
| **Verificación** | Se revisó primero el código: la vibración no existe en el modelo y no se inventó. Se mantuvo el umbral crítico de 95 °C y se agregó un nivel de advertencia (85 °C) declarado como supuesto, igual que la presión nominal de 102 psi. Los valores TPMS, carga y TKPH son **simulados y deterministas** (no cambian entre renders). **Error de la IA corregido en la prueba:** el contador de densidad marcaba 123 datos en la vista Operador porque contaba valores dentro de secciones plegadas; corregido, muestra 23 (Operador) frente a 125 (Ingeniería). **Prueba funcional:** el sensor recorre Operativo → Sin señal → Falla sin alterar la presión de los otros neumáticos; sin consola de errores en ambas vistas. **Decisión humana (19-10-2026):** tras revisar el prototipo en local, el equipo fijó la Vista Operador como predeterminada; se verificó que el simulador vuelve a ella cada vez que se entra a `#/sim`, sin reiniciarse al guardar en Supabase. |

## IA-12 · Explorador de datos y página explicativa de los modelos
**Herramienta:** Claude Code · **Fecha:** 19-10-2026 · **Autor:** Manuel Ávalos

| Componente | Detalle |
|---|---|
| **Contexto** | Los datos de los neumáticos solo se podían ver en el Table Editor de Supabase, con acceso de administrador. La explicación de los modelos estaba solo en `docs/modelo.md`, en GitHub. |
| **Intención** | «¿Dónde puedo ver los datos que se están generando de los neumáticos? Necesito una interfase que me permita ver la tabla completa. De todos los datos. Necesito también una página que me diga cómo trabajan esos modelos predictivos y de aprendizaje.» |
| **Restricciones** | Leer con la clave anon (solo lectura según RLS); mostrar todas las filas, no una muestra; funcionar también en modo local; explicar los modelos sin jerga y dejando claro qué está en uso y qué es prueba de concepto con datos sintéticos. |
| **Verificación** | Prueba en Chrome headless contra Supabase: las 8 tablas cargan completas (por ejemplo, 414 mediciones, 405 neumáticos y 402 filas de la vista), con búsqueda, orden por columna y descarga CSV; sin errores de consola. La página de modelos lee las métricas desde `assets/modelo/metricas.json`, que `modelo/entrenar.py` actualiza en cada ejecución, para que las cifras no queden desactualizadas. **Falso error investigado:** una prueba mostró 0 filas en la vista del tablero; al aislarla, la página cargaba las 402 filas y el problema estaba en los tiempos de la prueba. **Ajuste visual:** la barra superior no cabía con los dos botones nuevos y pasaron a ser solo íconos bajo 1.536 px. |

## IA-13 · Metodología de propuestas, terminología y manual de uso (PROP-01 a PROP-03)
**Herramienta:** Claude Code · **Fecha:** 24-10-2026 · **Autor:** Manuel Ávalos

| Componente | Detalle |
|---|---|
| **Contexto** | La IA implementaba y publicaba los cambios en cuanto se pedían. El equipo acordó una metodología con propuestas nombradas (`docs/propuestas.md`). La app no tenía manual de uso y la interfaz decía «goma» en algunos textos. |
| **Intención** | «acordaremos una metodología de trabajo… no implementes nada, lo conversamos, revisamos las propuestas, le asignamos un nombre y después se publica»; «no utilices la palabra goma, acá solo usamos neumático»; «¿Es posible generar un manual de cómo utilizar esta herramienta… y agregar una sección a este manual en la APP?». Luego: «implementa PROP-01, PROP-02 y PROP-03», con manual para planificador, operador, profesor y evaluadores, ayuda contextual y PDF descargable. |
| **Restricciones** | Implementar solo lo aprobado, en `dev`, sin publicar en `main`; PROP-01 explícitamente sin publicar; usar solo «neumático»; un solo texto fuente para el manual; ningún cambio en Supabase sin que lo ejecute el equipo. |
| **Verificación** | **PROP-02:** 0 apariciones de «goma» fuera de las versiones históricas; las 2 notas en Supabase quedan en un script de migración para el equipo. **PROP-03:** el botón **?** abre la sección correcta en las 5 pantallas probadas; 16 secciones, 9 capturas y PDF de ~24 páginas. **Errores de la IA corregidos en la prueba:** (1) las capturas salían todas iguales porque Git Bash convertía la ruta `/c` en `C:\`; (2) la barra superior no cabía con el tercer ícono (faltaban 18 px); (3) el ícono de base de datos salía como un cuadro vacío en el PDF; (4) al abrir la ayuda en una sección, la vista quedaba en la sección anterior porque las capturas cargaban después del desplazamiento. |

## IA-14 · Respaldo bibliográfico y corrección de afirmaciones (PROP-05)
**Herramienta:** Claude Code · **Fecha:** 25-10-2026 · **Autor:** Manuel Ávalos · **Insumo:** matriz y citas de Nicolás Echeverría

| Componente | Detalle |
|---|---|
| **Contexto** | Nicolás preparó en el Kanban de Notion una matriz que clasifica el respaldo bibliográfico de 16 métodos y parámetros del prototipo. Héctor Medina aportó, desde su experiencia en reparación de neumáticos CAEX, el umbral de retiro de 20 mm. |
| **Intención** | «Explícame por qué solo hay un modelo implementado, revisa el trabajo de Nicolás y dime si está bien y es coherente con lo que hay en el prototipo» y luego «Ejecuta y publica PROP-05». |
| **Restricciones** | Conservar la autoría de Nicolás; no presentar como validado lo que la matriz califica como parcial o sin respaldo; usar el criterio de Héctor solo para lo que él aportó (20 mm). |
| **Verificación** | Se comprobó que los 8 DOI resuelven en doi.org: 7 existen y el de Roberts et al. estaba cortado (`ecog.0288` → `ecog.02881`). Se corrigieron 5 afirmaciones en la app, el manual y los documentos. **Corrección a una entrada anterior:** en IA-10 se describió el 28 % de fallas por daño del simulador como «cercano al ~30 % de la industria»; según la matriz, ese 30 % proviene de una sola operación estudiada (Lindeque, 2016) y no es un estándar de la industria. |

## IA-15 · Datos de terreno simulados, Gradient Boosting y SHAP en Supabase (PROP-06)
**Herramienta:** Claude Code · **Fecha:** 25-10-2026 · **Autor:** Manuel Ávalos

| Componente | Detalle |
|---|---|
| **Contexto** | El equipo no tiene acceso a mediciones en terreno. Solo la fórmula de horas remanentes estaba en uso; el Gradient Boosting existía solo como prueba de concepto fuera de la app. Héctor Medina aporta criterio experto de taller (umbral de 20 mm). |
| **Intención** | «¿Es posible iniciar un agente que genere los datos de terreno para implementar el modelo Gradient Boosting + SHAP, generar una base de datos en Supabase que almacene esos datos?» y luego la aprobación de PROP-06: tres tablas con `origen = 'simulado'`, generador, entrenamiento, GitHub Actions diario y predicción con 3 causas SHAP en la Ficha; el generador no escribe en `mediciones`; el Tablero muestra ambas horas remanentes. |
| **Restricciones** | Generador programado y reproducible en lugar de un agente de IA; la clave `service_role` solo en los Secrets de GitHub y en el `.env` local, nunca en el código ni en el chat; la app solo lee; toda fila marcada como simulada; advertir que SHAP no prueba causalidad. |
| **Verificación** | Prueba previa en modo prueba (solo lectura y CSV). Primera carga real: 60.300 ciclos, 402 predicciones, error de tasa 0,138 mm/100 h en camiones no vistos (promedio de flota 0,654). Segunda ejecución: 0 ciclos nuevos (no duplica). Escritura con la clave pública rechazada (42501). **Errores de la IA corregidos al probar:** (1) el entrenamiento intentaba convertir a número columnas de texto del CSV; (2) la unión con la tabla de la flota no generaba la columna esperada; (3) la prueba inyectaba datos en `window.state`, que no existe porque `state` es una variable de la página; (4) con la columna nueva, la tabla del Tablero partía los textos en dos líneas: se acortaron los encabezados y se fijó una sola línea por celda. **Limitación declarada:** el modelo aprende las reglas del simulador; SHAP vuelve a poner primero la temperatura del neumático, que es consecuencia y no causa. |


## IA-16 · Datos reales de TPMS y velocidad, anonimizados, y modelo de riesgo (PROP-07)
**Herramienta:** Claude Code · **Fecha:** 29-10-2026 a 07-11-2026 · **Autor:** Manuel Ávalos

| Componente | Detalle |
|---|---|
| **Contexto** | Héctor Medina consiguió datos de terreno de una faena: un Excel con el historial de alertas TPMS y de excesos de velocidad, y documentos técnicos (criterios de retiro, rotación, pareamiento, manual de neumáticos y licitación TPMS). El repositorio y la app son públicos. |
| **Intención** | «Revísalos, dime cómo implementarlos en el modelo en la sección de datos reales»; luego la decisión del equipo: opción (b), mostrar los datos sin nombres de faena ni de empresas, y «avanza con PROP-07». |
| **Restricciones** | Ningún archivo fuente entra al repositorio; equipos y sensores anonimizados (`Camión A`, `S-001`); la tabla de equivalencias solo en el computador del equipo; la app solo lee; toda fila marcada `origen = 'real'`; no presentar una alerta crítica como falla del neumático. |
| **Verificación** | La revisión de la IA mostró que el TPMS solo registra **alertas**, sin profundidad, horas ni motivos de baja: los datos **no sirven** para entrenar el modelo de horas remanentes, y así se declaró en vez de forzar un uso. Carga: 30.382 alertas y 11.352 excesos (813 duplicados exactos y 1 sensor de prueba descartados). Modelo de riesgo evaluado con corte por fecha: AUC 0,82 contra 0,75 de una regla simple. Escritura con la clave pública rechazada (42501). Búsqueda de nombres de faena y empresas en el repositorio: 0 resultados. **Errores de la IA corregidos al probar:** (1) SHAP con un explicador genérico tardaba 4 minutos y llenaba la salida: se cambió a TreeExplainer (8 s); (2) los niveles de riesgo con cortes fijos de 20 y 50 % dejaban 1 sola posición a vigilar: se fijaron en 2 y 5 veces la tasa base; (3) la causa «días desde la última alerta crítica · aumenta» era ambigua sin su valor: se agregó el valor; (4) el título pasaba «TPMS» a minúsculas. **Hallazgo de calibración:** los umbrales reales son exactamente ±5, ±7 y ±10 % de 110 psi; el prototipo usaba 102 psi. |

---

## IA-17 · Análisis ético, ingreso con email y diseño de la prueba con usuarios (PROP-08 y PROP-09)
**Herramienta:** Claude Code · **Fecha:** 12-11-2026 · **Autor:** Manuel Ávalos

| Componente | Detalle |
|---|---|
| **Contexto** | Entregables de la Semana 6 (análisis ético y de sostenibilidad) y de las Semanas 7-8 (diseño de la prueba con usuarios). La IA leyó los apuntes y presentaciones del curso (Unidades 4.1 y 5.1) y la transcripción de la clase de la Semana 8. Nicolás Echeverría consigue un voluntario y conduce la sesión; plazo 21-11-2026. |
| **Intención** | «Ayúdame con la evaluación de la experiencia de usuario para transitar desde la PoC hacia el MVP», y agregar a PROP-08 «una pantalla de inicio para que los usuarios se identifiquen […] solo debe ingresar su email, con eso quedará registro si hace alguna modificación en la planificación del taller». |
| **Restricciones** | Metodología de propuestas (aprobación explícita de PROP-08 y PROP-09); la prueba no es una demo guiada; umbrales fijados antes de ver resultados; grabación por Meet con consentimiento y fuera del repositorio; sin nombres del voluntario en las notas. |
| **Verificación** | **Hallazgo de la IA:** con la clave pública, cualquier persona podía leer `historial_ordenes` completa, así que el email del voluntario habría quedado expuesto. Se resolvió con una vista que lo abrevia y con permisos por columna, en una migración de tres partes para no romper la app publicada. Revisión WCAG 2.2 con cálculo de contraste: el tema oscuro cumple (5,8:1) y el tema claro no (textos de estado entre 1,7:1 y 2,7:1); 8 elementos clicables no son accesibles con teclado. Sintaxis de `index.html` y `db.js` verificada. **Pendiente:** las capturas automáticas con un usuario de ejemplo fueron bloqueadas por el control de permisos del entorno de la IA; se decidió consultarlo con el equipo en vez de forzarlo. |

---

## IA-18 · Resultados de la sesión 1 con usuario (PROP-10)
**Herramientas:** Gemini (transcripción y análisis de la grabación, y presentación para la clase) y Claude Code (contraste y documentación) · **Fecha:** 14-11-2026 · **Autor:** Manuel Ávalos

| Componente | Detalle |
|---|---|
| **Contexto** | Sesión de validación del 13-11-2026 con un voluntario (P1), grabada en Meet. La grabación completa se subió a Gemini, que la transcribió, la analizó y armó la presentación de avance con capturas reales. Claude Code no procesó el video: le redactó a Gemini las instrucciones (anonimizar, separar lo observado de lo interpretado, minutos y `NO CONSTA` cuando faltara un dato). |
| **Intención** | «No proceses el video, te lo pasaré escrito para IA» y «dame las instrucciones para pedirle a la otra IA lo que te falta». |
| **Restricciones** | Sin nombre del voluntario ni de la faena en el repositorio; metodología de propuestas (PROP-10 aprobada); los umbrales de las hipótesis no se cambian después de ver los resultados. |
| **Verificación** | **Hallazgos al contrastar con Supabase:** la primera entrega (solo audio) daba todas las tareas como completadas; los registros mostraron que la orden se emitió para una ventana que llegaba 36 h tarde, que el neumático de T4 ya estaba en Moderado por pruebas del equipo del 17-10 y que en T6 P1 respondió sobre otro neumático. La segunda entrega (con pantalla) coincidió con las horas de la base con 10 a 15 s de diferencia, pero **calculó mal el SUS** (60 en vez de 70). **Riesgo ético detectado:** el consentimiento no mencionaba el uso de una IA externa (R11). **Revisión de la presentación:** la primera versión de Gemini traía las hipótesis H1, H2 y H4 cambiadas y pantallas reconstruidas en vez de capturas; la segunda se corrigió con capturas reales, pero decía que el botón «Reset» restaura la base, y no es así: con Supabase solo recarga los datos. |

---

## IA-19 · Cambios de la app tras la sesión 1 con usuario (PROP-11)
**Herramienta:** Claude Code · **Fecha:** 14-11-2026 · **Autor:** Manuel Ávalos

| Componente | Detalle |
|---|---|
| **Contexto** | Los hallazgos de la sesión 1 (PROP-10) se convierten en cambios de la app. El equipo revisó la lista y decidió el alcance: todo en PROP-11, Camiones incluido, horas de uso con el horómetro al montaje (dato sintético) y el manual actualizado. |
| **Intención** | «5: […] déjalo en el centro de la pantalla con un color con contraste que se vea mucho. 7: los encabezados de la tabla de camiones y datos deben tener funciones de filtro […]. 9: agrega una celda de horas acumuladas de uso del neumático al lado de horas remanentes». |
| **Restricciones** | Metodología de propuestas; no romper la app publicada antes de ejecutar el SQL; no exponer emails; no escribir en la base durante las pruebas. |
| **Verificación** | **Hallazgo de la IA:** registrar el email en las correcciones de daño lo dejaba legible con la clave pública; se aplicó la misma solución de PROP-08 (vista abreviada y permisos por columna). Además, la vista del tablero leía `danos_neumaticos` con `SELECT *`, que fallaría al quitar el permiso de esa columna: se reescribió con columnas explícitas. 25 pruebas automáticas en modo local con jsdom, sin errores de consola, y una lectura real desde Supabase antes de la migración. |

---

## IA-20 · Avance funcional robustecido (PROP-12)
**Herramientas:** Claude Code (análisis, consejo de 5 asesores, implementación y pruebas) y revisión de un integrante del equipo · **Fecha:** 22 y 23-11-2026 · **Autor:** Manuel Ávalos

| Componente | Detalle |
|---|---|
| **Contexto** | Semana 9: CRUD de la orden con borrado lógico, reglas en 3 capas, mensajes propios, 4 estados y 5 intentos de rotura. Un plan generado por otra IA marcaba las pruebas como «Aprobado» sin ejecutarlas; se descartó por evidencia falsa. |
| **Intención** | «juzga la propuesta anterior de trabajo y promueve tu propia propuesta, usa la skill del council para evaluar las alternativas»; luego «aprobado el prop-12 v2», con entrega el sábado 28-11. |
| **Restricciones** | Metodología de propuestas; ninguna prueba se marca aprobada sin ejecutarla; la app publicada no se rompe mientras el SQL y el código no estén ambos aplicados; las órdenes de prueba en la base real se anulan con «PRUEBA DE ROTURA». |
| **Verificación** | **Aporte humano:** la revisión de un integrante confirmó los 7 problemas que la IA había encontrado leyendo el código y sumó 7 que la IA no vio (orden fantasma sin conexión, modo local con éxitos falsos, orden anulada editable por su dirección, contadores con +54 y +7 fijos, anulación en dos escrituras, pantalla en blanco al cargar y mensajes de un ERP inexistente). Además ejecutó 3 de las 5 pruebas en el sitio publicado: la primera línea base real. 9 pruebas de reglas con Node, 35 de pantalla con una base simulada (jsdom) y las 25 de PROP-11 sin regresiones. |

## IA-21 · Dos administradores: Taller y TI (PROP-14)
**Herramientas:** Claude Code (redacción de la propuesta, implementación y pruebas) · **Fecha:** 09-12-2026 · **Autor:** Manuel Ávalos

| Componente | Detalle |
|---|---|
| **Contexto** | PROP-13 dejó un solo administrador que además escribe como técnico. Se necesita dar acceso a la administración de la app a un informático sin darle acceso a los datos de neumáticos. |
| **Intención** | «hay que hacer dos tipos de admin, admin-TI admin-taller… solo el taller puede modificar reservas o modificar reparaciones… el otro admin es solo informático y no está autorizado a editar nada de neumáticos»; luego «apruebo PROP-14», con entrega el sábado 12-12. |
| **Restricciones** | Metodología de propuestas; mismo modelo de tres niveles de PROP-13 (pantalla, funciones y RLS); la app publicada sigue funcionando entre la parte 1 del SQL y la publicación; ninguna contraseña en el repositorio. |
| **Verificación** | **Aporte de la IA no pedido:** advirtió que, si el Admin-TI cambia la contraseña del Admin-Taller, puede entrar con esa cuenta y editar neumáticos; el propietario decidió mantener que ambos administradores cambien todas las contraseñas y el riesgo quedó declarado. También detectó que el script de cuentas habría creado un segundo `admintaller01` (el email interno de la cuenta renombrada sigue siendo el de `admin`). 28 pruebas de pantalla con una base simulada (jsdom), sin regresiones en las 50 de PROP-13 ni en las 35 de PROP-12. Tras publicar, Héctor probó en el sitio ambas cuentas sin problemas. |

---

## Qué debe saber explicar cada integrante

La pauta aplica **tolerancia cero**: si un integrante no puede explicar un fragmento del repositorio, el ítem se reprueba. Antes de la entrega, cada persona revisa estos puntos:

| Archivo | Qué explicar |
|---|---|
| `src/index.html` | Cómo `getTires()` arma los 402 neumáticos desde `state`; el enrutador `route()` por `#/`; la función `zona()` con sus umbrales de 200 h y 500 h. |
| `src/db.js` | `cargar()` lee `vista_tablero_turno`, `ventanas_taller` y `ordenes_trabajo` y los convierte al formato de `state`; cada escritura inserta o actualiza una tabla y agrega una fila en `historial_ordenes`. |
| `src/index.html`, función `enfocarAlFinal()` | Por qué los buscadores redibujan la pantalla en cada tecla y por qué hay que devolver el cursor al final (hallazgo IA-09). |
| `src/index.html`, función `guardarEnBase()` | Desde PROP-12, guardado **sin optimismo**: primero escribe en Supabase y solo si la base confirma muestra el éxito; mientras tanto el botón dice «Guardando…» y no acepta otro clic; si falla, no cambia nada y lo escrito se conserva. `persistir()` (optimista) queda solo para el simulador y el botón Reset. |
| `src/reglas.js` y `tests/reglas.test.js` | Por qué una regla vive en un solo archivo, cómo `validar()` arma el mensaje y cómo la prueba compara los números con el SQL. |
| `docs/migraciones/2026-11-23_PROP-12_reglas_y_ordenes_cerradas.sql` | Por qué cada cambio de una orden es **una** fila en `historial_ordenes` que un trigger aplica en la misma transacción; qué hace `proteger_orden_cerrada()`; por qué la parte 2 va después de publicar y cómo se revierte. |
| `docs/schema.sql` | Para qué sirve cada trigger de cupos; por qué las funciones son `SECURITY DEFINER`; qué permite cada política RLS y por qué no existe `DELETE`. |
| `scripts/generar_seed.py` | Lee las constantes `INITIAL_*` del prototipo y genera `docs/seed.sql`, para que la base y el modo local tengan los mismos datos. |
| `modelo/terreno/generar_terreno.py` y `entrenar_terreno.py` | Qué simula el generador cada día, por qué no duplica datos (`neumatico_id, vida, ciclo` único), cómo se calculan las horas del modelo y qué significan las 3 causas SHAP. |
| `.github/workflows/terreno-diario.yml` | Cuándo corre, dónde vive la clave `service_role` y por qué la app no puede escribir en esas tablas. |
| `modelo/generar_datos.py` | Qué efectos verdaderos usa el simulador (constantes `VERDAD_*`) y por qué la temperatura del neumático es consecuencia y no causa. |
| `modelo/entrenar.py` | Por qué se agrupa en ventanas de ~200 h, qué mide SHAP, qué es la censura en el modelo de Cox y cómo se calcula la horas remanentes (`(profundidad − 20) / tasa × 100`). |
| `backend/app/proyeccion.py` | Regresión lineal de la profundidad contra las horas de operación para proyectar el cruce del umbral de 20 mm. |
| `docs/etica.md` | Quién queda fuera (el conductor del CAEX), qué dato personal se guarda (el email), quién lo ve, cuánto se conserva y por qué la app no puede leerlo completo. |
| `src/index.html`, función `renderIngreso()` y `src/db.js`, `fijarUsuario()` | Por qué el ingreso no es una contraseña, dónde queda el email y por qué el historial se lee desde `vista_historial_ordenes`. |
| `docs/prueba-usuarios.md` y `docs/pauta-validacion.md` | Por qué la prueba busca fallas y no éxito, qué umbrales se fijaron antes, qué no debe decir el facilitador y cómo se calcula el SUS. |
| `src/index.html`, funciones `tfAplicar()`, `tfEncabezado()` y `tfPanel()` | Cómo se ordena y filtra cualquier tabla con una lista de columnas (número, categoría o texto) y por qué el panel de filtro se dibuja fuera de la tabla. |
| `src/index.html`, `renderSchedule()` y `renderEditOrder()` | Por qué una ventana tardía exige confirmar el riesgo y dónde queda registrado. |
| `docs/migraciones/2026-11-14_PROP-11_horas_uso_y_correcciones.sql` | De dónde salen las horas de uso (dato sintético), por qué la vista del tablero ya no usa `SELECT *` sobre los daños y por qué la migración tiene tres partes. |
| `docs/prueba-usuarios.md`, sección 6 | Qué indicio deja cada hipótesis en la sesión 1, por qué T3 y T4 no eran evaluables y cuál fue la desviación del facilitador que cambió un resultado. |
| `docs/migraciones/2026-12-09_PROP-14_dos_administradores.sql` | Por qué el permiso se calcula desde el tipo (columna `rol`), por qué `es_admin()` y `puede_escribir()` son funciones distintas, y qué riesgo implica que ambos administradores cambien todas las contraseñas. |
| `docs/migraciones/2026-12-05_PROP-13_perfiles_y_bloqueo.sql`, `tomar_bloqueo()` y `exigir_bloqueo()` | Por qué el bloqueo vive en la base y no en el navegador, cómo un solo `INSERT … ON CONFLICT … WHERE` evita que dos personas tomen el mismo neumático y por qué la clave pública queda fuera hasta la parte 2. |
| `src/index.html`, bloque «BLOQUEO DE EDICIÓN POR NEUMÁTICO» (`vigilarEdicion`, `tickEdicion`, `guardarPendiente`) | Qué pasa a los 5 y a los 8 minutos, qué se guarda solo y qué no (emitir, anular y ejecutar nunca), y cómo se cede la edición. |
| `docs/permisos.md` | La matriz de permisos y en cuál de los 3 niveles (pantalla, servidor, RLS) se aplica cada uno. |
