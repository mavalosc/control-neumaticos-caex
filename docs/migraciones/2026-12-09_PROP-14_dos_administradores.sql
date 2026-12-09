-- =============================================================================
-- PROP-14 · Dos administradores: Admin-Taller y Admin-TI
-- Control Predictivo de Neumáticos CAEX · Equipo 3 USACH · 09-12-2026
--
-- ORDEN DE EJECUCIÓN (SQL Editor de Supabase):
--   PARTE 1: ANTES de fusionar. Compatible con la app publicada: la cuenta `admin` sigue igual
--            (tipo administrador = Admin-Taller) y los tipos nuevos aún no tienen cuentas.
--   PARTE 2: DESPUÉS de fusionar y de que Vercel publique la versión nueva. Renombra `admin` a
--            `admintaller01` (con registro) y deja solo los dos tipos nuevos de administrador.
--   Después:  crear `adminti01` con  node scripts/crear-cuentas.mjs  (usa la clave secreta de .env).
--   REVERSA: al final del archivo.
--
-- Perfiles (PROP-14):
--   admin_taller (rol admin_taller): administra la app y además escribe (sabe de neumáticos y CAEX).
--   admin_ti     (rol admin_ti):     administra la app (cuentas, perfiles, contraseñas, bloqueos, historial),
--                                    pero NO escribe nada de neumáticos: la base lo rechaza como a un observador.
--   tecnico / planificador / despachador (rol tecnico) · ejecutivo / observador (rol lectura): igual que PROP-13.
-- =============================================================================

-- ----------------------------- PARTE 1 ---------------------------------------
-- (a) Respaldo de los perfiles antes del cambio
CREATE SCHEMA IF NOT EXISTS respaldo;
REVOKE ALL ON SCHEMA respaldo FROM anon, authenticated;
CREATE TABLE IF NOT EXISTS respaldo.perfiles_20261209 AS TABLE perfiles;

-- (b) Tipos nuevos y permiso calculado. 'administrador' se mantiene hasta la parte 2 (cuenta admin actual).
ALTER TABLE perfiles DROP CONSTRAINT IF EXISTS perfiles_tipo_check;
ALTER TABLE perfiles ADD CONSTRAINT perfiles_tipo_check CHECK (tipo IN
    ('administrador','admin_taller','admin_ti','tecnico','planificador','despachador','ejecutivo','observador'));
ALTER TABLE perfiles DROP COLUMN rol;
ALTER TABLE perfiles ADD COLUMN rol VARCHAR(20) GENERATED ALWAYS AS (
    CASE WHEN tipo = 'administrador' THEN 'administrador'          -- solo hasta la parte 2
         WHEN tipo = 'admin_taller' THEN 'admin_taller'
         WHEN tipo = 'admin_ti' THEN 'admin_ti'
         WHEN tipo IN ('tecnico','planificador','despachador') THEN 'tecnico'
         ELSE 'lectura' END) STORED;

-- (c) Tres niveles, como en PROP-13: los dos administradores administran; solo el Admin-Taller escribe.
CREATE OR REPLACE FUNCTION puede_escribir() RETURNS BOOLEAN
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
    SELECT coalesce((SELECT rol IN ('administrador','admin_taller','tecnico') FROM perfiles WHERE user_id = auth.uid()), false)
$$;
CREATE OR REPLACE FUNCTION es_admin() RETURNS BOOLEAN
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
    SELECT coalesce((SELECT rol IN ('administrador','admin_taller','admin_ti') FROM perfiles WHERE user_id = auth.uid()), false)
$$;

-- (d) Cambio de perfil: ningún perfil de administrador se asigna ni se cambia desde la app (solo con el script).
CREATE OR REPLACE FUNCTION cambiar_perfil(p_user UUID, p_tipo TEXT) RETURNS TEXT
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    p perfiles%ROWTYPE;
    nuevo TEXT;
    rol_nuevo TEXT;
BEGIN
    IF NOT es_admin() THEN
        RAISE EXCEPTION 'Solo un administrador cambia perfiles.' USING ERRCODE = 'P0001', HINT = 'sin_permiso';
    END IF;
    IF p_tipo NOT IN ('tecnico','planificador','despachador','ejecutivo','observador') THEN
        RAISE EXCEPTION 'Perfil no válido: %.', p_tipo USING ERRCODE = 'P0001', HINT = 'perfil_invalido';
    END IF;
    SELECT * INTO p FROM perfiles WHERE user_id = p_user FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'La cuenta no existe.' USING ERRCODE = 'P0001', HINT = 'no_existe';
    END IF;
    IF p.rol NOT IN ('tecnico','lectura') THEN
        RAISE EXCEPTION 'El perfil de un administrador no se cambia desde la app.' USING ERRCODE = 'P0001', HINT = 'perfil_invalido';
    END IF;
    IF p.tipo = p_tipo THEN
        RAISE EXCEPTION '% ya tiene ese perfil.', p.usuario USING ERRCODE = 'P0001', HINT = 'perfil_invalido';
    END IF;
    -- Siguiente número del perfil nuevo. Un nombre que ya se usó (hoy o en un cambio anterior registrado
    -- en la auditoría) no se reutiliza: así cada nombre del historial apunta a una sola persona.
    SELECT p_tipo || lpad((coalesce(max(num), 0) + 1)::text, greatest(2, length((coalesce(max(num), 0) + 1)::text)), '0')
    INTO nuevo FROM (
        SELECT substring(usuario FROM '[0-9]+$')::int AS num FROM perfiles WHERE usuario ~ ('^' || p_tipo || '[0-9]+$')
        UNION ALL
        SELECT (regexp_matches(detalle, '(?:^|\s)' || p_tipo || '([0-9]+)', 'g'))[1]::int
        FROM auditoria WHERE accion = 'cambio_perfil'
    ) usados;
    UPDATE perfiles SET tipo = p_tipo, usuario = nuevo, actualizado_en = now() WHERE user_id = p_user
    RETURNING rol INTO rol_nuevo;
    IF rol_nuevo = 'lectura' THEN
        DELETE FROM bloqueos_neumatico WHERE user_id = p_user;
    ELSE
        UPDATE bloqueos_neumatico SET usuario = nuevo WHERE user_id = p_user;
    END IF;
    INSERT INTO auditoria (autor, accion, objeto, detalle)
    VALUES (mi_usuario(), 'cambio_perfil', nuevo,
            format('%s pasa a ser %s (permiso: %s → %s)', p.usuario, nuevo, p.rol, rol_nuevo));
    RETURN nuevo;
END;
$$;

-- (e) Contraseñas: sin cambios. cambiar_contrasena de PROP-13 usa es_admin(), así que los dos administradores
--     cambian la contraseña de cualquier cuenta, incluida la del otro administrador (decisión del propietario, 09-12-2026).
-- Los permisos de ejecución de PROP-13 se conservan (CREATE OR REPLACE no los cambia).

-- Verificación de la parte 1 (respaldo = cuentas actuales; admin sigue con permiso 'administrador';
-- funciones nuevas = cambiar_perfil, es_admin, puede_escribir):
SELECT 'respaldo perfiles' AS item, count(*)::text AS valor FROM respaldo.perfiles_20261209
UNION ALL SELECT 'permiso de admin', coalesce((SELECT rol FROM perfiles WHERE usuario = 'admin'), '(no existe)')
UNION ALL SELECT 'cuentas por permiso', string_agg(rol || '=' || n, ' · ' ORDER BY rol)
  FROM (SELECT rol, count(*) n FROM perfiles GROUP BY rol) t
UNION ALL SELECT 'funciones nuevas', string_agg(proname, ', ' ORDER BY proname) FROM pg_proc
  WHERE pronamespace = 'public'::regnamespace
    AND proname IN ('puede_escribir','es_admin','cambiar_perfil')
    AND (prosrc LIKE '%admin_taller%' OR prosrc LIKE '%desde la app%');


-- ----------------------------- PARTE 2 ---------------------------------------
-- Ejecutar DESPUÉS de fusionar y de que Vercel publique la versión con los dos administradores.
-- Avisar antes a quien ingresa como `admin`: desde ahora entra como `admintaller01` (misma contraseña).
/*
BEGIN;
UPDATE perfiles SET tipo = 'admin_taller', usuario = 'admintaller01', actualizado_en = now()
WHERE usuario = 'admin' AND tipo = 'administrador';
UPDATE bloqueos_neumatico SET usuario = 'admintaller01' WHERE usuario = 'admin';
UPDATE solicitudes_edicion SET titular = 'admintaller01' WHERE titular = 'admin' AND estado = 'pendiente';
INSERT INTO auditoria (autor, accion, objeto, detalle)
SELECT 'migración PROP-14', 'cambio_perfil', 'admintaller01',
       'admin pasa a ser admintaller01 (permiso: administrador → admin_taller)'
WHERE EXISTS (SELECT 1 FROM perfiles WHERE usuario = 'admintaller01');
ALTER TABLE perfiles DROP CONSTRAINT IF EXISTS perfiles_tipo_check;
ALTER TABLE perfiles ADD CONSTRAINT perfiles_tipo_check CHECK (tipo IN
    ('admin_taller','admin_ti','tecnico','planificador','despachador','ejecutivo','observador'));
COMMIT;

-- Verificación de la parte 2 (admin_taller=1, sin 'administrador'; el historial anterior conserva el autor 'admin'):
SELECT rol, count(*) FROM perfiles GROUP BY rol ORDER BY rol;
SELECT fecha, autor, detalle FROM auditoria WHERE objeto = 'admintaller01' ORDER BY fecha DESC LIMIT 3;
*/
-- Luego: node scripts/crear-cuentas.mjs  → crea adminti01 (las demás cuentas ya existen y no se tocan).
-- Prueba con la base real (iniciando sesión como adminti01): «Editar» rechazado (sin_permiso), cambiar el perfil
-- de un observador sí, contraseña de cualquier cuenta sí, quitar un bloqueo sí, historial completo sí.


-- ----------------------------- REVERSA ---------------------------------------
-- Parte 2 (devuelve el nombre admin; borre antes la cuenta adminti01 en Authentication si ya se creó):
-- BEGIN;
-- ALTER TABLE perfiles DROP CONSTRAINT IF EXISTS perfiles_tipo_check;
-- ALTER TABLE perfiles ADD CONSTRAINT perfiles_tipo_check CHECK (tipo IN
--     ('administrador','admin_taller','admin_ti','tecnico','planificador','despachador','ejecutivo','observador'));
-- UPDATE perfiles SET tipo = 'administrador', usuario = 'admin', actualizado_en = now() WHERE usuario = 'admintaller01';
-- UPDATE bloqueos_neumatico SET usuario = 'admin' WHERE usuario = 'admintaller01';
-- INSERT INTO auditoria (autor, accion, objeto, detalle)
-- VALUES ('reversa PROP-14', 'cambio_perfil', 'admin', 'admintaller01 vuelve a ser admin (permiso: admin_taller → administrador)');
-- COMMIT;
-- Parte 1: vuelva a ejecutar las secciones (b), (f) y (k) de 2026-12-05_PROP-13_perfiles_y_bloqueo.sql para
-- puede_escribir, es_admin y cambiar_perfil, y restaure el CHECK y la columna rol:
-- ALTER TABLE perfiles DROP CONSTRAINT IF EXISTS perfiles_tipo_check;
-- ALTER TABLE perfiles ADD CONSTRAINT perfiles_tipo_check CHECK (tipo IN
--     ('administrador','tecnico','planificador','despachador','ejecutivo','observador'));
-- ALTER TABLE perfiles DROP COLUMN rol;
-- ALTER TABLE perfiles ADD COLUMN rol VARCHAR(20) GENERATED ALWAYS AS (
--     CASE WHEN tipo = 'administrador' THEN 'administrador'
--          WHEN tipo IN ('tecnico','planificador','despachador') THEN 'tecnico'
--          ELSE 'lectura' END) STORED;
-- (respaldo de los perfiles en respaldo.perfiles_20261209)
