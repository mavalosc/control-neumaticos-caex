# Manual de uso · Control Predictivo de Neumáticos CAEX

**Versión 1.3 · 12-12-2026 (dos administradores: Taller y TI, PROP-14) · Equipo 3, Ingeniería Digital USACH**
Aplicación: https://control-neumaticos-caex-frontend.vercel.app

Este manual está escrito para cuatro lectores:

| Lector | Lea primero |
|---|---|
| **Planificador de mantención de neumáticos** | [Primeros pasos](#primeros-pasos), [Tablero](#tablero), [Ficha](#ficha), [Agendar](#agendar), [Órdenes](#ordenes) |
| **Operador del pórtico** | [Primeros pasos](#primeros-pasos), [Simulador del pórtico](#simulador) |
| **Profesor y evaluadores** | [Para qué sirve](#para-que-sirve), [Para profesores y evaluadores](#evaluadores) |
| **Administrador (Taller o TI)** | [Primeros pasos](#primeros-pasos), [Administración](#administracion) |
| **Cualquier usuario con dudas** | [Indicadores](#indicadores), [Preguntas frecuentes](#preguntas-frecuentes), [Glosario](#glosario) |

En cada pantalla de la aplicación, el botón **?** (abajo a la derecha) abre la sección de este manual que corresponde a esa pantalla.

> **Importante:** es un prototipo académico. Las mediciones, órdenes y daños se guardan en una base de datos real (Supabase), pero los datos de la flota son de **demostración**, y la telemetría de presión (TPMS), carga y TKPH del simulador es **simulada**.

---

<a id="para-que-sirve"></a>
## 1. Para qué sirve

La herramienta ayuda a **retirar cada neumático antes de que falle en operación**. Para eso:

1. Un **pórtico** mide los 6 neumáticos de cada CAEX cuando pasa a 2-5 km/h: profundidad de la banda, daños y temperatura.
2. El sistema calcula las **horas remanentes**: cuántas horas de operación le quedan a cada neumático hasta llegar al **umbral de retiro de 20 mm** (criterio experto de taller; se puede ajustar según el neumático y la faena).
3. Cada neumático queda en una **zona de riesgo**:

| Zona | Horas remanentes | Qué hacer |
|---|---|---|
| 🔴 **Roja** | Menos de 200 h | Programar el retiro **ahora** |
| 🟡 **Amarilla** | Entre 200 y 500 h | Programar en la próxima ventana del taller |
| 🟢 **Verde** | 500 h o más | Operación normal |

Las zonas de 200 h y 500 h son **requisitos de planificación propuestos por el equipo**, no un estándar del fabricante.

4. El planificador agenda la intervención en una **ventana del taller con cupo** y emite la **orden de trabajo (OT)**, que queda ligada a la medición que la originó.

**Fórmula:** horas remanentes = (profundidad actual − 20 mm) ÷ tasa de desgaste (mm por cada 100 h) × 100.

---

<a id="primeros-pasos"></a>
## 2. Primeros pasos

1. Abra la aplicación en el navegador (Chrome, Edge o Firefox actualizados).
2. **Inicie sesión** con el **usuario** y la **contraseña** que le entregó el administrador (por ejemplo, `tecnico01`) y pulse **Entrar**. Sin sesión no se ve ningún dato.
   - Su usuario y su perfil aparecen arriba a la derecha (por ejemplo, *tecnico01 · Técnico*). Para **cerrar sesión**, pulse el botón rojo **Cerrar sesión** que está a su lado.
   - Su usuario queda registrado en cada orden que emita, modifique, anule o marque como ejecutada, y en cada corrección de daño.
   - La **Ayuda** se puede leer sin iniciar sesión.
   - **Perfiles:**

     | Perfil | Usuarios | Qué puede hacer |
     |---|---|---|
     | Admin-Taller | `admintaller01` (antes `admin`) | Todo lo del técnico, más cuentas, contraseñas, quitar bloqueos e historial de todas las acciones |
     | Admin-TI | `adminti01` | Cuentas, contraseñas de todas las cuentas, quitar bloqueos e historial de todas las acciones. **No edita nada de neumáticos**: no agenda ni modifica órdenes, no corrige daños, no avisa a despacho ni registra pasadas |
     | Técnico | `tecnico`, `planificador`, `despachador` | Ver todo, agendar el taller, modificar, anular y cerrar órdenes, corregir daños y registrar pasadas |
     | Solo lectura | `ejecutivo`, `observador` | Ver todo, incluido el historial de cada orden; no hace cambios |
3. Revise el **indicador de origen de datos**, arriba a la derecha:
   - **● Supabase** (verde): los datos vienen de la base y sus cambios se guardan.
   - **● cargando Supabase…** (ámbar): la pantalla dice *«Cargando datos…»* hasta que llegan los datos.
   - **● sin conexión** (rojo): la base no respondió. La pantalla lo explica y ofrece **Reintentar**; la app no muestra datos ni guarda nada mientras tanto.
   - **● modo local** (gris): solo en una copia de desarrollo sin conexión configurada; los cambios quedan en su navegador.
4. Use la **barra de navegación** superior:

| Botón | Pantalla | Para qué |
|---|---|---|
| Tablero | `#/` | Flota completa ordenada por riesgo |
| Camiones | `#/c` | Cada CAEX con sus 6 posiciones |
| Órdenes | `#/o` | Órdenes de trabajo emitidas |
| Datos (ícono de cilindro) | `#/datos` | Tablas completas de la base y descarga CSV |
| Modelos (ícono de ampolleta) | `#/modelos` | Cómo se calcula el riesgo |
| Ayuda (ícono de signo de interrogación) | `#/ayuda` | Este manual |
| Simulador Pórtico | `#/sim` | Simular la pasada de un CAEX |
| Admin (ícono de candado, solo Admin-Taller y Admin-TI) | `#/admin` | Cuentas, neumáticos en edición e historial de todas las acciones |

5. Otros controles: el ícono de luna cambia entre tema oscuro y claro; **↺ Reset** vuelve a leer los datos desde Supabase (en modo local restaura los datos de demostración).
6. **Avisos:** cada confirmación o error aparece **al centro de la pantalla**, en un recuadro de color (verde: guardado; rojo: error o alerta; ámbar: guardado con riesgo aceptado; azul: información). Se cierra solo a los 5 segundos, con un clic o con la tecla **Esc**.

---

<a id="tablero"></a>
## 3. Revisar el turno en el Tablero

![Tablero del turno](assets/manual/01-tablero.png)

**Cuándo:** al inicio de cada turno.

1. Lea las **cuatro tarjetas** de arriba: cuántos neumáticos hay en zona roja, amarilla, verde y sin proyección. Un clic en una tarjeta filtra la tabla por esa zona.
2. La **tabla** parte ordenada de **menor a mayor horas remanentes**: los primeros son los más urgentes. Hay tres columnas de horas:
   - **Horas uso:** horas que lleva el neumático desde que se montó. En el prototipo es un **dato sintético**, calculado para que sea coherente con el desgaste.
   - **Horas rem.:** la fórmula con la profundidad y la tasa medidas por el pórtico.
   - **Modelo** (etiqueta *sim*): lo que estima el modelo Gradient Boosting, entrenado con **datos de terreno simulados**. Sirve para comparar, no para decidir.
3. Para acotar la lista:
   - **Buscar:** escriba un serial, un camión (ej. `CAEX-102`) o una posición.
   - **Zona:** Todas, Rojo, Amarillo o Verde.
   - **Tasa:** observada (medida en el neumático) o nominal (valor de referencia).
4. **Ordenar y filtrar por columna:** cada encabezado tiene dos controles.
   - Un clic en el **nombre** ordena por esa columna; otro clic invierte el orden. La flecha ▲ o ▼ indica el orden actual. En las columnas numéricas, el primer clic ordena de **mayor a menor**.
   - El **embudo** abre el panel de filtro sobre la tabla:
     - columnas de **categorías** (Tipo de tasa, Condición, Severidad del daño): marque las categorías que quiere ver, por ejemplo solo *3 · Crítico* y *2 · Moderado*;
     - columnas **numéricas** (profundidad, tasa, horas, temperatura): escriba un mínimo, un máximo o ambos y presione Enter;
     - columnas de **texto** (camión, serial): escriba el texto que debe contener.
   - Los filtros activos aparecen como etiquetas azules; un clic en una etiqueta la quita y **Limpiar filtros** las quita todas.
   - Ejemplo para priorizar como un experto: ordene por **Severidad del daño** y filtre **Horas rem.** con un máximo de 200.
5. Abajo puede cambiar cuántas filas ver (25, 50, 100 o todas) y avanzar de página.
6. Un clic en **Ficha ›** abre el detalle de ese neumático.

Si la búsqueda no encuentra nada, aparece *«No se encontraron neumáticos con los filtros seleccionados»*: limpie el buscador, elija la zona **Todas** o presione **Limpiar filtros**.

---

<a id="alerta"></a>
## 4. Responder a una alerta de daño crítico

Cuando un neumático tiene **daño nivel 3** (corte profundo, sobrecalentamiento o delaminación), aparece arriba del Tablero un **banner rojo** «Alerta de Seguridad Operacional Crítica», con el camión, la posición, el daño, su certeza y la temperatura.

1. Presione **Avisar Despacho Mina** para avisar al despachador y sacar el CAEX del ciclo. Solo los perfiles con escritura pueden hacerlo; para el perfil de solo lectura el botón aparece deshabilitado.
2. Presione **Ver Ficha** para revisar el neumático y agendar su retiro.

> **El aviso es simulado:** el prototipo no está conectado a despacho. El mensaje dice «AVISO SIMULADO A DESPACHO» y no se guarda en la base. Sin conexión a internet, la aplicación indica que **no** se avisó: avise por radio.

---

<a id="camiones"></a>
## 5. Revisar un camión completo

![Vista de camiones](assets/manual/02-camiones.png)

1. Abra **Camiones**. Cada tarjeta es un CAEX con su modelo, horómetro y las 6 posiciones dibujadas como en el chasis: **P1-P2** adelante, **P3-P4** atrás a la izquierda y **P5-P6** atrás a la derecha.
2. Cada posición muestra sus horas remanentes con el color de su zona. Sirve para detectar **desgaste desigual entre ejes** y decidir rotaciones.
3. Filtre por estado (**Con Zona Roja**, **En Zona Amarilla**, **100 % Verdes**) o busque un camión.
4. Un clic en una posición abre la ficha de ese neumático.
5. **Ver como tabla:** el botón **Tabla (ordenar y filtrar)** muestra un camión por fila, con modelo, horómetro, neumáticos en zona roja y amarilla, menor horas remanentes, mayor horas de uso y peor daño. Cada encabezado ordena y filtra igual que en el Tablero. **Ver posiciones ›** vuelve a las tarjetas con ese camión. Los filtros de la tabla también se aplican a las tarjetas.

---

<a id="ficha"></a>
## 6. Revisar un neumático en su ficha

![Ficha del neumático](assets/manual/03-ficha.png)

La ficha reúne la evidencia para decidir el retiro:

| Elemento | Qué muestra |
|---|---|
| Tarjetas superiores | **Horas de uso** desde el montaje (dato sintético), horas remanentes, profundidad contra el umbral de 20 mm, tasa de desgaste y temperatura del flanco |
| Escáner 3D y cámaras | Imagen de la banda con el daño marcado y su **confianza** (%) |
| Evolución y proyección | Profundidad en las últimas pasadas y la línea punteada del umbral de retiro |
| Acción recomendada | Si conviene intervenir o seguir operando |

**Si la confianza de un daño es menor a 70 %**, aparece la etiqueta **«por confirmar»**: revíselo antes de decidir.

### Predicción del modelo
Debajo de las tarjetas aparece la **Predicción del modelo (Gradient Boosting)**, marcada como *«Modelo entrenado con datos de terreno simulados»*:
- **Horas remanentes según el modelo**, comparadas con las de la fórmula.
- **Tasa de desgaste prevista**, comparada con la medida por el pórtico.
- **Por qué:** las 3 variables que más pesan en la predicción, con su peso y su **efecto sobre el desgaste**: *▲ aumenta el desgaste* o *▼ reduce el desgaste*. Indica el efecto de la variable, no su valor: «Presión de inflado · ▼ reduce el desgaste» **no** significa que la presión esté baja.

Las causas muestran **qué variables pesan** en la predicción, **no prueban causalidad**. Si todavía no hay predicción para un neumático, aparece un aviso.

### Editar un neumático: el botón «Editar»
La ficha, **Agendar** y **Modificar orden** se abren en **solo lectura**. Para hacer cambios en un neumático, pulse **Editar** en la barra de color de arriba:
- **Azul · «Editar»:** nadie lo está editando. Al pulsarlo, usted es la **única persona** que puede hacer cambios en ese neumático (barra verde *«Usted está editando»*). Los demás lo ven en solo lectura.
- **Ámbar · «En edición por tecnico03»:** otra persona lo está editando. Puede pulsar **Solicitar edición**: a esa persona le aparece *«usted pide editar: Ceder / Seguir editando»*. Si cede, se guarda lo que ella tenía listo y usted pasa a editar. Si no responde en **2 minutos**, la solicitud vence; si es urgente, pida al administrador que libere el neumático.
- **Gris · «Solo lectura: su perfil no hace cambios»:** su perfil es de lectura.
- Al terminar, pulse **Terminar edición** o salga de la pantalla: el neumático queda libre para otros.
- **Inactividad:** a los **5 minutos** sin acciones aparece *«¿Sigue editando?»*. Si no responde en **3 minutos**, se guarda lo que cumple las reglas (una modificación de orden o una corrección de daño con su motivo) y el neumático queda libre. Emitir, anular y marcar como ejecutada **no** se hacen solos: necesitan su confirmación.
- **Sin conexión:** nada se guarda mientras no hay red y lo escrito sigue en pantalla. Si vuelve antes de 8 minutos, conserva el permiso; si no, el neumático queda libre y la app le avisa *«Perdió el permiso de edición»*, con su borrador todavía en pantalla.

### Corregir la clasificación de daño
Si el modelo de visión se equivocó, pulse **Editar** y, en **Validación del Planificador (Industria 5.0)**, elija el nivel correcto (**Sin daño**, **Leve**, **Moderado** o **Crítico**).
- Elegir el nivel **no guarda**: escriba el **motivo** (obligatorio, de 3 a 500 caracteres) y pulse **Guardar corrección**. **Cancelar** descarta el cambio. Lo confirman un aviso al centro de la pantalla y un recuadro verde: *«Guardado: Crítico → Leve · hora · su usuario · motivo»*.
- La corrección cambia **el nivel**, no lo que detectó la cámara: la **descripción** y la **confianza** siguen siendo las de la detección, y la ficha indica que el nivel lo corrigió el planificador.
- Queda registrada con su fecha, su motivo, como **validada por una persona** y a nombre de su usuario. El juicio del planificador prevalece sobre la inteligencia artificial.

### Cuándo no se puede agendar
Si el neumático está en **zona verde** y su daño es bajo, el botón **Agendar Intervención en Taller** aparece deshabilitado y la acción recomendada dice *«Neumático en condiciones óptimas para continuar operación»*.

---

<a id="administracion"></a>
## Administración (solo el administrador)
En **Admin** (`#/admin`) entran los dos administradores. El **Admin-Taller** además trabaja con los neumáticos; el **Admin-TI** administra la app, pero en las pantallas de neumáticos y órdenes ve todo en solo lectura (puede **Quitar bloqueo** desde la barra de edición).
- **Cuentas:** usuario, perfil, permiso y último ingreso.
  - **Cambiar perfil:** el permiso viene con el perfil. Para que un observador pueda escribir, cámbielo a Técnico, Planificador o Despachador; su **nombre de usuario cambia** con el perfil (por ejemplo, *observador04 pasa a ser tecnico11*) y la contraseña sigue igual. Un nombre ya usado no se vuelve a asignar. Entréguele el nombre nuevo.
  - **Contraseña:** la app sugiere una (palabra sin tildes + 3 dígitos). Se muestra **una sola vez**: anótela y entréguela en persona.
  - Los perfiles **Admin-Taller** y **Admin-TI** no se asignan ni se cambian desde la app: se crean con el script local del equipo.
- **Neumáticos en edición:** quién edita qué y desde cuándo; **Quitar bloqueo** libera un neumático (lo no guardado se pierde).
- **Historial de todas las acciones:** órdenes, correcciones de daño, cambios de cuentas y bloqueos quitados o cedidos, con filtros y descarga CSV.

Todo cambio del administrador queda registrado a su nombre.

---

<a id="agendar"></a>
## 7. Agendar una intervención y emitir la orden

![Agendar intervención](assets/manual/04-agendar.png)

1. Desde la ficha, presione **Agendar Intervención en Taller**.
2. Elija una **ventana del taller** (día y turno). Cada una muestra sus cupos libres (máximo 3).
   - Una ventana **sin cupos** aparece atenuada y no se puede elegir.
   - Si la ventana llega **antes** del cruce del umbral: *«✓ Ventana oportuna…»*, con las horas de margen.
   - Si llega **después**: *«⚠️ Advertencia de riesgo: el neumático cruzará el umbral…»*. Elija una ventana más próxima. Si igual quiere usarla, debe marcar **«Entiendo el riesgo y emito la orden igual»**: sin esa marca el botón queda deshabilitado, y la orden registra que el riesgo fue aceptado y por quién.
   - Si **ninguna ventana con cupo** llega a tiempo, aparece arriba un recuadro rojo con el botón **Avisar a despacho para sacar el CAEX del ciclo**.
3. Revise la **trazabilidad** que se escribirá en la orden: profundidad, tasa, serial de reemplazo y destino del neumático retirado.
4. Presione **Confirmar y emitir orden** (o **Confirmar con riesgo aceptado y emitir orden**, si la ventana llega tarde).

Mientras se guarda, el botón dice **«Guardando la orden…»** y no responde a un segundo clic. El aviso *«Orden ot-XXXX guardada en la base»* aparece **solo cuando la base confirmó**; recién entonces la orden queda **programada** y el cupo de la ventana baja en 1.

Si algo falla, **nada se guarda** y usted sigue en la misma pantalla, con la ventana elegida:
- *«Sin conexión con la base de datos…»*: revise la red e intente de nuevo.
- *«La ventana elegida se quedó sin cupos…»*: otra persona ocupó el último cupo justo antes; elija otra ventana.
- *«La base de datos no respondió a tiempo…»*: revise la lista de órdenes antes de reintentar, porque el cambio pudo haber quedado guardado.

---

<a id="ordenes"></a>
## 8. Consultar las órdenes de trabajo

![Órdenes de trabajo](assets/manual/05-ordenes.png)

1. Abra **Órdenes**. Arriba ve cuántas están **programadas**, **ejecutadas** y **anuladas** (son las de la lista; al hacer clic se filtra por ese estado).
2. Busque por número de OT, serial o texto de la nota, y filtre por estado.
3. Cada orden muestra el neumático, la nota, la ventana, las horas remanentes al emitirla y la **medición de origen**: esa es la trazabilidad que respalda el retiro frente al taller y al proveedor.
4. **Exportar Informe para Proveedor** descarga un CSV con las órdenes para reclamos de garantía.
5. Si ninguna orden coincide con la búsqueda, la tabla lo dice y ofrece **Ver todas las órdenes**.
6. Las órdenes **anuladas** y **ejecutadas** tienen el botón **Ver**: se abren en **solo lectura**, con el motivo del cierre y el historial. No se pueden modificar ni reactivar.

---

<a id="modificar"></a>
## 9. Modificar, anular o marcar como ejecutada una orden

![Modificar o anular una orden](assets/manual/06-modificar.png)

Solo las órdenes **programadas** se pueden cambiar. Presione **Modificar** en la orden.

**Para modificarla:**
1. En **Reasignar Ventana de Taller**, elija otra ventana con cupo (opcional). Cada ventana indica si **llega con margen** o **cuántas horas después del umbral** llega. Las ventanas sin cupo no se pueden elegir.
2. Si la nueva ventana llega tarde, marque **«Entiendo el riesgo»**; queda registrado en el historial.
3. La **justificación original** de la orden se muestra pero **no se edita**: así se conserva el respaldo técnico de la emisión.
4. Escriba el **Motivo del cambio**. Es **obligatorio** y admite entre 3 y 500 caracteres; el contador bajo el campo muestra cuántos lleva. Si el texto no cumple, el mensaje dice por qué y el botón **Guardar Modificaciones** queda deshabilitado, **sin borrar lo escrito**.
5. Guarde. El cupo de la ventana anterior se libera y el de la nueva se descuenta.

**Para marcarla como ejecutada** (cuando el taller hizo el retiro):
1. En **Marcar como ejecutada**, escriba la **observación de cierre** (obligatoria).
2. Presione **Marcar como ejecutada**. La orden queda cerrada y en solo lectura.

**Para anularla:**
1. En **Anular esta Orden**, elija un motivo. Si elige **Otro motivo**, descríbalo (obligatorio).
2. Presione **Anular Orden de Trabajo** y confirme con **Sí, anular**.

Las órdenes **nunca se borran**: quedan como *anuladas* o *ejecutadas*, con su motivo en el **Historial de Trazabilidad**. Si otra persona cerró la orden mientras usted la tenía abierta (por ejemplo, en otra pestaña), verá *«La orden … está anulada y no admite cambios»* y nada se guarda.

**Si la orden no existe** (por ejemplo, una dirección escrita a mano), la app lo dice y ofrece volver a **Órdenes**.

---

<a id="simulador"></a>
## 10. Usar el simulador del pórtico

![Simulador del pórtico, Vista Operador](assets/manual/07-simulador.png)

El simulador reproduce lo que verá el **operador del pórtico** cuando un CAEX cruza el punto de control.

1. Elija el camión en **Seleccionar Camión CAEX**.
2. Presione **Iniciar Pasada en Tránsito**. La pasada **registra 6 mediciones nuevas en la base**: úsela solo cuando quiera generar datos.
3. Lea el **Estado por posición**: cada neumático muestra presión, temperatura y profundidad, y su **borde** indica el peor estado (verde, ámbar, rojo o gris).
4. Revise las **Alertas de la pasada**, ordenadas de la más grave a la menos grave.

### Vista Operador y Vista Ingeniería
- **Vista Operador** (predeterminada): resumen para una pasada de pocos segundos, con unos 23 datos en pantalla. El simulador siempre parte en esta vista.
- **Vista Ingeniería**: abre todas las secciones (unos 125 datos), para análisis.
- **Expandir todo / Plegar todo** abre o cierra las secciones. El contador **«N datos en pantalla»** se pone ámbar sobre 60 y rojo sobre 120.

### Secciones
| Sección | Contenido |
|---|---|
| Telemetría de presión (TPMS) | Presión en psi y bar, desviación respecto de la nominal y estado del sensor: **Operativo**, **Sin señal** o **Falla / calibración** (un clic en el estado lo cambia, para practicar) |
| Medición de temperatura | Temperatura del flanco (pórtico) e interna (TPMS) y su diferencia |
| Carga, velocidad y TKPH | Carga del ciclo, velocidad de pasada y media, y TKPH por posición |
| Inspección fotográfica y dimensional | Imagen y medidas de cada neumático |
| Arreglo de cámaras del pórtico | Estado de las 8 cámaras (un clic simula una falla) |
| Registro de la pasada | Eventos de la última pasada |

---

<a id="datos"></a>
## 11. Consultar y descargar los datos

![Explorador de datos](assets/manual/08-datos.png)

1. Abra **Datos** (ícono de base de datos).
2. Elija una tabla en las pestañas. La más importante es **Mediciones**: una fila por neumático en cada pasada. Las pestañas **Ciclos de terreno (simulado)**, **Predicciones del modelo** y **Versiones del modelo** muestran los datos que se generan cada día con datos simulados; *Ciclos de terreno* es la más grande y puede tardar unos segundos. Las pestañas marcadas **(real)** traen datos reales anonimizados de una faena: **Alertas TPMS**, **Excesos de velocidad** y **Riesgo por posición**.
3. **Buscar** filtra en todas las columnas. En cada **encabezado**, un clic en el nombre ordena (otro clic invierte el orden) y el **embudo** abre el filtro de esa columna: categorías para columnas con pocos valores, mínimo y máximo para números y «contiene» para texto. **Limpiar filtros** quita todos.
4. **Descargar CSV** baja la tabla con la búsqueda y los filtros aplicados; se abre en Excel.
5. **↻ Recargar** vuelve a leer la tabla desde la base.

Los identificadores técnicos (`id`, `…_id`) aparecen al final y abreviados; pase el mouse sobre ellos para ver el valor completo.

---

<a id="modelos"></a>
## 12. Entender los modelos

![Página de modelos](assets/manual/09-modelos.png)

La página **Modelos** explica, sin necesidad de conocimientos técnicos:
1. El cálculo que usa hoy el Tablero (una recta sobre las mediciones del neumático).
2. El camino de los datos a la decisión: medir, ordenar, predecir, explicar y decidir.
3. Cada modelo, marcado como **en uso**, **prueba de concepto** o **futuro**.
4. **Datos reales (anonimizados):** qué se recibió de una faena, qué se aprendió para calibrar el prototipo y el **modelo de riesgo**, con la lista de posiciones con riesgo medio o alto de una alerta crítica del TPMS en los próximos 7 días y sus 3 causas.
5. Los resultados de la prueba de concepto con datos sintéticos.

> El modelo **Gradient Boosting** funciona todos los días con **datos de terreno simulados** y sus predicciones se muestran en el Tablero y en la Ficha, pero **no reemplaza** el cálculo de la fórmula: no está validado con datos reales. La supervivencia (Cox) sigue como prueba de concepto.
>
> El **modelo de riesgo** sí se entrena con **datos reales**, pero responde otra pregunta: si una posición tendrá una alerta crítica de presión o temperatura en 7 días. Una alerta no es una falla del neumático, y los equipos reales («Camión A»…) no son los CAEX de demostración.
>
> En los resultados, «dentro de ±200 h» mide el **error de la estimación**; no demuestra que el modelo anticipe una falla con 200 h de antelación.

La página también enlaza el **respaldo bibliográfico** de cada método y parámetro, preparado por Nicolás Echeverría.

---

<a id="indicadores"></a>
## 13. Qué significa cada indicador

| Indicador | Valores |
|---|---|
| Zona | 🔴 < 200 h · 🟡 200-500 h · 🟢 ≥ 500 h · ⚪ sin proyección |
| Nivel de daño | 0 Sin daño · 1 Leve · 2 Moderado · 3 Crítico (genera alerta) |
| Horas de uso | Horas desde el montaje del neumático (dato sintético en el prototipo) |
| Causas del modelo (SHAP) | ▲ aumenta el desgaste · ▼ reduce el desgaste (efecto, no valor de la variable) |
| Confianza del daño | Bajo 70 %: «por confirmar» |
| Temperatura del flanco | Normal < 85 °C · Advertencia 85-95 °C · Crítico > 95 °C |
| Presión (TPMS) | Nominal 110 psi · Advertencia sobre ±5 % · Crítico sobre ±10 % |
| Riesgo de alerta crítica (datos reales) | Bajo · Medio desde 15 % · Alto desde 40 % de probabilidad en 7 días |
| Sensor TPMS | Operativo · Sin señal · Falla / calibración |
| Estado de la OT | Programada · Ejecutada · Anulada |
| Velocidad de captura | 2 a 5 km/h |

Los umbrales de temperatura del flanco (85 °C y 95 °C) y las zonas de 200/500 h son **valores del prototipo** que deben confirmarse con el fabricante y la faena. La presión nominal de 110 psi viene del TPMS real de una faena. El nivel de respaldo de cada uno está en `docs/respaldo-bibliografico.md`.

---

<a id="preguntas-frecuentes"></a>
## 14. Preguntas frecuentes y problemas comunes

**No veo mis cambios.** Recargue la página con **Ctrl + F5**. Un cambio solo está guardado si vio el aviso verde *«… guardada en la base»* o *«… guardado en la base»*; si vio un aviso rojo, no se guardó.

**Aparece «No se pudo conectar con la base de datos».** Revise su conexión a internet y presione **Reintentar**. La app no trabaja sin la base, para que ningún cambio se pierda sin aviso.

**No puedo presionar «Agendar Intervención en Taller».** El neumático está en zona verde y sin daño relevante: no requiere intervención.

**No puedo elegir una ventana.** No tiene cupos libres. Elija otra o anule una orden que ya no corresponda.

**«Guardar Modificaciones» está deshabilitado.** Falta el **Motivo del Cambio**, que es obligatorio.

**No puedo borrar una orden.** Es intencional: las órdenes se anulan, no se borran, para conservar la trazabilidad.

**Al buscar no aparece nada.** Revise que la zona esté en **Todas** y que el texto no tenga errores (por ejemplo, `CAEX-102`, con guion).

---

<a id="glosario"></a>
## 15. Glosario

| Término | Significado |
|---|---|
| **CAEX** | Camión de extracción minera (Cat 793F, Cat 797F, Komatsu 930E-4) |
| **Neumático OTR** | Neumático fuera de carretera (*off-the-road*), en este caso 59/80R63 |
| **Pórtico** | Estructura con escáner 3D, cámaras, termografía y RFID que mide los neumáticos en tránsito |
| **Pasada** | Cruce de un CAEX por el pórtico; genera una medición por neumático |
| **Profundidad de banda** | Altura remanente del dibujo del neumático, en mm |
| **Tasa de desgaste** | Milímetros que pierde la banda cada 100 horas de operación |
| **Horas remanentes** | Horas de operación que quedan hasta el umbral de 20 mm |
| **Umbral de retiro** | 20 mm: bajo esa profundidad el neumático debe retirarse. Criterio experto de taller, ajustable según el neumático y la faena |
| **Ventana del taller** | Turno del taller con cupos para intervenir neumáticos |
| **OT** | Orden de trabajo para el taller; queda guardada en la base de datos del prototipo (no está conectada a un ERP) |
| **TPMS** | Sistema de monitoreo de presión de neumáticos (sensor en la válvula) |
| **TKPH** | Toneladas-kilómetro por hora: carga por neumático × velocidad media; indica el esfuerzo térmico del neumático |
| **Termografía** | Medición de temperatura por cámara infrarroja |
| **SHAP** | Método que muestra cuánto aporta cada variable a una predicción |
| **Datos censurados** | Neumáticos retirados antes de fallar: no se sabe cuánto más habrían durado |
| **Datos simulados** | Datos generados por un programa (columna `origen = simulado`), no medidos en la faena |
| **Gradient Boosting** | Modelo que combina cientos de árboles de decisión; aquí estima la tasa de desgaste |

---

<a id="evaluadores"></a>
## 16. Para profesores y evaluadores

### Arquitectura
| Capa | Tecnología | Dónde verla |
|---|---|---|
| Interfaz | HTML, JavaScript y Tailwind, sin compilación | `src/index.html` |
| Datos | Supabase (PostgreSQL) con triggers de cupos y políticas RLS | `docs/schema.sql`, `docs/datos.md` |
| Despliegue | Vercel, publicación automática desde la rama `main` | https://control-neumaticos-caex-frontend.vercel.app |
| Código y revisión | GitHub, ramas `dev` → `main` por Pull Request aprobado | https://github.com/mavalosc/control-neumaticos-caex |
| Gestión | Notion: Roadmap con HU-01 a HU-08 y Kanban | Página Grupo 3 del curso |

### Dónde está cada entregable
| Entregable | Archivo |
|---|---|
| Historias de usuario y criterios Gherkin | `docs/historias.md` |
| Wireframes anotados W1 a W5 | `docs/wireframes/` |
| Diccionario de datos y Tidy Data | `docs/datos.md` |
| Bitácora de uso de IA | `docs/bitacora-ia.md` |
| Modelo predictivo (prueba de concepto) | `docs/modelo.md`, `modelo/` |
| Respaldo bibliográfico de métodos y parámetros | `docs/respaldo-bibliografico.md` |
| Experiencia de usuario y especificaciones | `docs/experiencia-usuario.md` |
| Registro de propuestas de cambio | `docs/propuestas.md` |

### Flujo principal para evaluar en 5 minutos
1. **Tablero** → anote el neumático de la primera fila (el de menos horas remanentes).
2. **Ficha** de ese neumático → revise la curva y el daño.
3. **Agendar** → elija una ventana con cupo y emita la orden (HU-07, flujo principal).
4. **Datos** → pestaña *Órdenes de trabajo*: la orden nueva aparece con su medición de origen; pestaña *Ventanas del taller*: el cupo bajó en 1.
5. **Modificar** la orden sin motivo → el botón queda deshabilitado (excepción de HU-08).

### Qué es real y qué es simulado
| Componente | Estado |
|---|---|
| Mediciones, daños, órdenes, ventanas e historial | Guardados en Supabase |
| Flota (67 CAEX, 405 neumáticos) | Datos de demostración |
| Captura física del pórtico | Simulada (botón «Iniciar Pasada en Tránsito») |
| TPMS, carga, velocidad del ciclo y TKPH en la pantalla del simulador | Simulados en el navegador, no se guardan |
| Ciclos de terreno, predicciones y versiones del modelo | **Simulados** cada día por GitHub Actions y guardados en Supabase (`origen = simulado`) |
| Gradient Boosting + SHAP | En operación diaria, entrenado con datos de terreno **simulados** |
| Supervivencia (Cox) | Prueba de concepto con datos sintéticos |
