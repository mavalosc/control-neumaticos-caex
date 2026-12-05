# Pruebas de rotura · orden de trabajo (PROP-12)

> Evidencia de la Semana 9. Cada intento se registra **dos veces**: **antes** de PROP-12 (sitio publicado sin cambios) y **después** (sitio con PROP-12 y SQL aplicado). En cada momento se anota lo que se ve en **pantalla** y lo que quedó en la **base**.
>
> **Regla:** un resultado solo se escribe si la prueba se **ejecutó**, con fecha y captura. Lo que no se ha probado dice «pendiente». Las pruebas automáticas de `tests/` usan una base simulada: respaldan, pero **no reemplazan**, la prueba en el sitio.
>
> **Órdenes de prueba:** las pruebas 2 y 4 crean órdenes reales. Cada una se anula al terminar con «Otro motivo: PRUEBA DE ROTURA» y se anota su número aquí.

## 1. Los 5 intentos del profesor

| # | Intento | Cómo se hace | Antes · pantalla | Antes · base | Después · pantalla | Después · base |
|---|---|---|---|---|---|---|
| T1 | Campo vacío | Modificar una orden: dejar el motivo vacío o con solo espacios y presionar Guardar | **Pasa** (22-11): el botón queda deshabilitado | **Falla** (22-11, por el esquema): `motivo` acepta texto vacío; no hay regla de largo | pendiente | **Pasa** (04-12, por la API): un motivo de solo espacios se rechaza (`chk_historial_motivo_largo`) y la orden no cambia |
| T2 | Enviar dos veces | Doble clic rápido en «Confirmar y emitir orden»; repetir en «Guardar Modificaciones» y en «Sí, anular» | **Pasa** (27-11 23:52): un solo aviso por botón | **Pasa**: una sola orden (ot-0073) y una línea de historial por acción (creación, modificación y anulación) | pendiente | pendiente |
| T3 | Texto larguísimo | Pegar 5.000 caracteres en el motivo | **Falla** (22-11): lo acepta y Guardar queda habilitado, pero no guarda | pendiente | pendiente | pendiente |
| T4 | Cortar la conexión y enviar | En el navegador: F12 → Red → «Sin conexión»; emitir una orden | **Falla** (28-11 00:16): aviso rojo técnico «No se pudo guardar en Supabase: TypeError: Failed to fetch», pero la lista muestra la orden ot-0075 como programada (9 programadas) y sigue ahí a los 15 s: orden fantasma | No quedó nada: al recargar con conexión, ot-0075 no existe (8 programadas). El error es de la pantalla | pendiente | pendiente |
| T5 | Abrir un registro que no existe | Escribir en la dirección `#/e/ot-9999` | **Falla** (22-11): vuelve a Órdenes sin explicar | No aplica | pendiente | No aplica |

## 2. Pruebas agregadas por la revisión del equipo

| # | Intento | Cómo se hace | Antes · pantalla | Antes · base | Después · pantalla | Después · base |
|---|---|---|---|---|---|---|
| R1 | Orden anulada abierta por su dirección | Escribir `#/e/ot-0072` (anulada en la sesión 1) | **Falla** (22-11): se abre el formulario de modificar | pendiente (28-11: no se pudo realizar; sin motivo anotado). R7 muestra lo mismo por otra vía: la base acepta una modificación sobre una orden anulada | pendiente | pendiente |
| R2 | Contadores | Comparar los contadores de Órdenes con la lista filtrada | **Falla** (22-11): Ejecutadas 55 y Anuladas 10, con 1 y 3 en la lista | No aplica | pendiente | No aplica |
| R3 | Pantalla de carga | Recargar la app con la red en «3G lenta» | **Falla** (22-11): pantalla en blanco | No aplica | pendiente | No aplica |
| R4 | Base caída al abrir | F12 → Red → clic derecho en una solicitud a `supabase.co` → «Bloquear dominio de la solicitud»; recargar y emitir una orden | **Falla** (28-11 00:40): avisa «Sin conexión a Supabase… Se usan los datos locales», pasa a «modo local» y al emitir dice «Orden ot-0075 emitida…» (éxito falso; 9 programadas) | No quedó nada: tras quitar el bloqueo, ot-0075 no existe (8 programadas) | pendiente | pendiente |
| R5 | Agendar un neumático que no existe | Escribir `#/a/NO-EXISTE` y `#/n/NO-EXISTE` | **Falla** (28-11 00:45 aprox.): `#/a/NO-EXISTE` abre Camiones con ese texto en el buscador y dice «No se encontraron camiones con ese criterio»; `#/n/NO-EXISTE` vuelve al Tablero sin aviso | No aplica | pendiente | No aplica |
| R6 | Historial sin ERP | Abrir una orden nueva y leer su historial | **Falla** (22-11): «sincronizada con ERP» | **Falla**: el texto queda en la base | pendiente | pendiente |
| R7 | Dos pestañas | Abrir la misma orden en dos pestañas; anular en una y modificar en la otra | **Falla** (28-11 00:51): la pestaña A anula ot-0075; la B, sin recargar, dice «Orden ot-0075 actualizada correctamente» (éxito falso) | **Falla**: la orden sigue anulada y en la misma ventana, pero la base aceptó la escritura: el historial registra «modificación · prueba de rotura» 38 s después de la anulación y la fecha de actualización de la orden cambió | pendiente | **Pasa** (04-12, por la API): escribir en el historial de ot-0073 (anulada) se rechaza con «La orden ot-0073 está anulada y no admite cambios»; el cambio directo a la orden se rechaza por permisos (42501). La orden y su historial no cambiaron |
| R8 | Llamada directa a la API | Insertar un evento con motivo vacío usando la clave pública, sin pasar por la pantalla | No aplica | No realizada: la parte 1 del SQL ya estaba aplicada | No aplica | **Pasa** (04-12): motivo de solo espacios sobre ot-0074 (programada) → rechazado por `chk_historial_motivo_largo`; sobre ot-0073 (anulada) → rechazado por `orden_cerrada`. Nada quedó escrito |

## 3. Pruebas automáticas (base simulada)

| Archivo | Qué cubre | Resultado (23-11-2026) |
|---|---|---|
| `tests/reglas.test.js` | Los números del SQL coinciden con `src/reglas.js`; mensajes de T1 y T3 | 9 de 9 |
| `tests/pantalla-prop12.test.js` | Carga, error al abrir y Reintentar; contadores y estado vacío; T1 a T5; R1, R2, R4, R5 y R7; anular con «PRUEBA DE ROTURA»; marcar como ejecutada; corrección de daño sin red | 35 de 35 |
| Pruebas de PROP-11 (modo local) | Sin regresiones en Tablero, Camiones, Ficha, Agendar, Modificar y Datos | 25 de 25 |

## 4. Órdenes de prueba creadas en la base real

En el sitio antes de PROP-12, al anular no se puede escribir texto: la marca «prueba de rotura» queda en el motivo de una **modificación**, y luego se anula.

| Orden | Creada (hora de Chile) | Prueba | Estado y marca en el historial |
|---|---|---|---|
| ot-0073 | 27-11 23:52 | T2 | Anulada («El neumático ya se rotó»); modificación «prueba de rotura» |
| ot-0074 | 28-11 00:14 | Sin asignar: la creó el mismo integrante, sobre el mismo neumático, 2 min antes de T4 | Anulada el 05-12 00:09 por el equipo con «PRUEBA DE ROTURA» (la prueba nunca la modificó) |
| ot-0075 | 28-11 00:50 | R7 | Anulada («Otro motivo»); modificación «prueba de rotura» desde la segunda pestaña |
| ot-0075 (fantasma) | 28-11 00:16 y 00:40 | T4 y R4 | Nunca llegó a la base: el número se repitió porque la pantalla lo asignó sin guardar |

### Órdenes de pruebas de usuario (no son pruebas de rotura)

Creadas por un integrante del equipo el 02-12 en el sitio con PROP-12; se dejan como evidencia de prueba de usuario.

| Orden | Creada (hora de Chile) | Ventana | Estado y observación |
|---|---|---|---|
| ot-0076 | 02-12 23:17 | 3 | Programada; una modificación con motivo de texto al azar (63 caracteres, dentro de la regla de 3 a 500) |
| ot-0077 | 02-12 23:23 | 3 | Programada |
| ot-0078 | 02-12 23:24 | 3 | Programada |

**Fuentes:** capturas en `pruebas/prueba.pptx` e informe `pruebas/pruebas-rotura-antes.docx` (fuera del repositorio). La columna «Antes · base» de T2 y R7 y el origen de ot-0074 se verificaron el 28-11-2026 leyendo la base con la clave pública (vista del historial), sin escribir nada.
