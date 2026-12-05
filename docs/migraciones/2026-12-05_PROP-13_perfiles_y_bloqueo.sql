-- =============================================================================
-- PROP-13 · Perfiles de usuario, inicio de sesión y bloqueo de edición (Semana 10)
-- Control Predictivo de Neumáticos CAEX · Equipo 3 USACH · 05-12-2026
--
-- ORDEN DE EJECUCIÓN (SQL Editor de Supabase):
--   PARTE 1: ANTES de fusionar. Compatible con la app publicada: la clave pública sigue funcionando
--            igual (las reglas nuevas solo se aplican a quien inició sesión).
--   Después:  crear las cuentas con  node scripts/crear-cuentas.mjs  (usa la clave secreta de .env).
--   PARTE 2: DESPUÉS de fusionar y de que Vercel publique la versión nueva. Cierra el acceso sin sesión.
--   REVERSA: al final del archivo.
--
-- Perfiles (PROP-13): administrador · técnico (técnico, planificador, despachador) · lectura (ejecutivo,
-- observador). El permiso se deduce del perfil: para dar escritura a un observador hay que cambiarle
-- el perfil, y su nombre de usuario cambia con él (ej. observador04 pasa a ser tecnico11), con registro.
-- =============================================================================

-- ----------------------------- PARTE 1 ---------------------------------------
-- (a) Respaldo de lo que cambia (daños: se agrega la columna motivo)
CREATE SCHEMA IF NOT EXISTS respaldo;
REVOKE ALL ON SCHEMA respaldo FROM anon, authenticated;
CREATE TABLE IF NOT EXISTS respaldo.danos_neumaticos_20261205 AS TABLE danos_neumaticos;

-- (b) Perfiles: una fila por cuenta de Supabase Auth. El permiso (rol) se calcula desde el tipo.
CREATE TABLE IF NOT EXISTS perfiles (
    user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    usuario VARCHAR(30) NOT NULL UNIQUE CHECK (usuario ~ '^(admin|[a-z]+[0-9]{2,3})$'),
    tipo VARCHAR(20) NOT NULL CHECK (tipo IN ('administrador','tecnico','planificador','despachador','ejecutivo','observador')),
    rol VARCHAR(20) GENERATED ALWAYS AS (
        CASE WHEN tipo = 'administrador' THEN 'administrador'
             WHEN tipo IN ('tecnico','planificador','despachador') THEN 'tecnico'
             ELSE 'lectura' END) STORED,
    creado_en TIMESTAMPTZ NOT NULL DEFAULT now(),
    actualizado_en TIMESTAMPTZ NOT NULL DEFAULT now()
);
ALTER TABLE perfiles ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS perfiles_lectura ON perfiles;
CREATE POLICY perfiles_lectura ON perfiles FOR SELECT TO authenticated USING (true);
REVOKE ALL ON perfiles FROM anon, authenticated;
GRANT SELECT ON perfiles TO authenticated;

-- (c) Registro de acciones de cuentas y bloqueos (cambio de perfil, de contraseña, bloqueo quitado o cedido)
CREATE TABLE IF NOT EXISTS auditoria (
    id BIGSERIAL PRIMARY KEY,
    fecha TIMESTAMPTZ NOT NULL DEFAULT now(),
    autor VARCHAR(30) NOT NULL,
    accion VARCHAR(40) NOT NULL,
    objeto VARCHAR(60),
    detalle TEXT NOT NULL
);
ALTER TABLE auditoria ENABLE ROW LEVEL SECURITY;          -- sin políticas: solo se lee con historial_unificado()
REVOKE ALL ON auditoria FROM anon, authenticated;

-- (d) Bloqueo de edición por neumático y solicitudes de edición
CREATE TABLE IF NOT EXISTS bloqueos_neumatico (
    neumatico_id UUID PRIMARY KEY REFERENCES neumaticos(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    usuario VARCHAR(30) NOT NULL,
    tomado_en TIMESTAMPTZ NOT NULL DEFAULT now(),
    ultima_actividad TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS solicitudes_edicion (
    id BIGSERIAL PRIMARY KEY,
    neumatico_id UUID NOT NULL REFERENCES neumaticos(id) ON DELETE CASCADE,
    solicitante_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    solicitante VARCHAR(30) NOT NULL,
    titular_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    titular VARCHAR(30) NOT NULL,
    creada_en TIMESTAMPTZ NOT NULL DEFAULT now(),
    estado VARCHAR(12) NOT NULL DEFAULT 'pendiente' CHECK (estado IN ('pendiente','cedida','rechazada','vencida')),
    respondida_en TIMESTAMPTZ
);
ALTER TABLE bloqueos_neumatico ENABLE ROW LEVEL SECURITY;   -- sin políticas: se usan solo con las funciones
ALTER TABLE solicitudes_edicion ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON bloqueos_neumatico, solicitudes_edicion FROM anon, authenticated;

-- (e) Corrección de daño con motivo (observación de QA, Semana 10). NOT VALID: no exige motivo a filas antiguas.
ALTER TABLE danos_neumaticos ADD COLUMN IF NOT EXISTS motivo TEXT;
ALTER TABLE danos_neumaticos DROP CONSTRAINT IF EXISTS chk_dano_motivo_largo;
ALTER TABLE danos_neumaticos ADD CONSTRAINT chk_dano_motivo_largo
  CHECK (motivo IS NULL OR char_length(btrim(motivo)) BETWEEN 3 AND 500) NOT VALID;   -- REGLAS.motivo
GRANT SELECT (motivo) ON danos_neumaticos TO authenticated;

CREATE OR REPLACE VIEW vista_danos_neumaticos AS
SELECT d.id, n.serial, m.codigo_medicion, d.severidad, d.descripcion, d.confianza_ia, d.validado_por_humano,
       CASE WHEN position('@' IN d.usuario_validador) > 1
            THEN left(d.usuario_validador, 2) || '***@' || split_part(d.usuario_validador, '@', 2)
            ELSE d.usuario_validador
       END AS usuario_validador,
       d.fecha_registro, d.neumatico_id, d.medicion_id, d.motivo
FROM danos_neumaticos d
JOIN neumaticos n ON n.id = d.neumatico_id
LEFT JOIN mediciones m ON m.id = d.medicion_id;

-- (f) Quién soy: perfil de la sesión (auth.uid() es NULL con la clave pública o la clave secreta)
CREATE OR REPLACE FUNCTION mi_usuario() RETURNS TEXT
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
    SELECT usuario FROM perfiles WHERE user_id = auth.uid()
$$;
CREATE OR REPLACE FUNCTION mi_rol() RETURNS TEXT
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
    SELECT rol FROM perfiles WHERE user_id = auth.uid()
$$;
CREATE OR REPLACE FUNCTION puede_escribir() RETURNS BOOLEAN
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
    SELECT coalesce((SELECT rol IN ('administrador','tecnico') FROM perfiles WHERE user_id = auth.uid()), false)
$$;
CREATE OR REPLACE FUNCTION es_admin() RETURNS BOOLEAN
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
    SELECT coalesce((SELECT rol = 'administrador' FROM perfiles WHERE user_id = auth.uid()), false)
$$;

-- (g) Ingreso con nombre de usuario: devuelve el email interno (ficticio, @caex.local) para iniciar sesión.
--     El nombre visible puede cambiar (cambio de perfil); el email interno no.
CREATE OR REPLACE FUNCTION correo_de_usuario(p_usuario TEXT) RETURNS TEXT
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
    SELECT u.email::text FROM perfiles p JOIN auth.users u ON u.id = p.user_id
    WHERE p.usuario = lower(btrim(p_usuario))
$$;

-- (h) Bloqueo: vence a los 8 minutos de la última actividad (5 min sin acciones + 3 min de aviso).
CREATE OR REPLACE FUNCTION estado_bloqueo(p_neumatico UUID) RETURNS JSON
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
    SELECT json_build_object('usuario', usuario, 'mio', user_id = auth.uid(),
                             'ultima_actividad', ultima_actividad,
                             'segundos_restantes', greatest(0, floor(extract(epoch FROM ultima_actividad + interval '8 minutes' - now())))::int)
    FROM bloqueos_neumatico
    WHERE neumatico_id = p_neumatico AND ultima_actividad > now() - interval '8 minutes'
$$;

CREATE OR REPLACE FUNCTION tomar_bloqueo(p_neumatico UUID) RETURNS JSON
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    u TEXT := mi_usuario();
    titular TEXT;
BEGIN
    IF u IS NULL OR NOT puede_escribir() THEN
        RAISE EXCEPTION 'Su perfil es de solo lectura.' USING ERRCODE = 'P0001', HINT = 'sin_permiso';
    END IF;
    INSERT INTO bloqueos_neumatico AS b (neumatico_id, user_id, usuario, tomado_en, ultima_actividad)
    VALUES (p_neumatico, auth.uid(), u, now(), now())
    ON CONFLICT (neumatico_id) DO UPDATE
        SET user_id = EXCLUDED.user_id, usuario = EXCLUDED.usuario, ultima_actividad = now(),
            tomado_en = CASE WHEN b.user_id = EXCLUDED.user_id THEN b.tomado_en ELSE now() END
        WHERE b.user_id = EXCLUDED.user_id OR b.ultima_actividad <= now() - interval '8 minutes';
    IF NOT FOUND THEN   -- lo tiene otra persona y no ha vencido (también resuelve dos clics simultáneos)
        SELECT usuario INTO titular FROM bloqueos_neumatico WHERE neumatico_id = p_neumatico;
        RAISE EXCEPTION 'En edición por %.', titular USING ERRCODE = 'P0001', HINT = 'bloqueado';
    END IF;
    RETURN estado_bloqueo(p_neumatico);
END;
$$;

CREATE OR REPLACE FUNCTION renovar_bloqueo(p_neumatico UUID) RETURNS JSON
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    UPDATE bloqueos_neumatico SET ultima_actividad = now()
    WHERE neumatico_id = p_neumatico AND user_id = auth.uid() AND ultima_actividad > now() - interval '8 minutes';
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Perdió el permiso de edición de este neumático.' USING ERRCODE = 'P0001', HINT = 'bloqueo_perdido';
    END IF;
    RETURN estado_bloqueo(p_neumatico);
END;
$$;

CREATE OR REPLACE FUNCTION liberar_bloqueo(p_neumatico UUID) RETURNS VOID
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
    DELETE FROM bloqueos_neumatico WHERE neumatico_id = p_neumatico AND user_id = auth.uid();
    UPDATE solicitudes_edicion SET estado = 'vencida', respondida_en = now()
    WHERE neumatico_id = p_neumatico AND titular_id = auth.uid() AND estado = 'pendiente';
END;
$$;

CREATE OR REPLACE FUNCTION forzar_liberacion(p_neumatico UUID) RETURNS VOID
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    titular TEXT;
BEGIN
    IF NOT es_admin() THEN
        RAISE EXCEPTION 'Solo el administrador puede quitar un bloqueo.' USING ERRCODE = 'P0001', HINT = 'sin_permiso';
    END IF;
    DELETE FROM bloqueos_neumatico WHERE neumatico_id = p_neumatico RETURNING usuario INTO titular;
    IF titular IS NOT NULL THEN
        UPDATE solicitudes_edicion SET estado = 'vencida', respondida_en = now()
        WHERE neumatico_id = p_neumatico AND estado = 'pendiente';
        INSERT INTO auditoria (autor, accion, objeto, detalle)
        SELECT mi_usuario(), 'bloqueo_quitado', n.serial, format('Quitó a la fuerza el bloqueo de %s', titular)
        FROM neumaticos n WHERE n.id = p_neumatico;
    END IF;
END;
$$;

-- (i) Solicitud de edición: vence a los 2 minutos sin respuesta
CREATE OR REPLACE FUNCTION solicitar_edicion(p_neumatico UUID) RETURNS BIGINT
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    b bloqueos_neumatico%ROWTYPE;
    nueva BIGINT;
BEGIN
    IF NOT puede_escribir() THEN
        RAISE EXCEPTION 'Su perfil es de solo lectura.' USING ERRCODE = 'P0001', HINT = 'sin_permiso';
    END IF;
    SELECT * INTO b FROM bloqueos_neumatico
    WHERE neumatico_id = p_neumatico AND ultima_actividad > now() - interval '8 minutes';
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Nadie está editando este neumático: presione «Editar».' USING ERRCODE = 'P0001', HINT = 'libre';
    END IF;
    IF b.user_id = auth.uid() THEN
        RAISE EXCEPTION 'Usted ya tiene el permiso de edición.' USING ERRCODE = 'P0001', HINT = 'ya_es_mio';
    END IF;
    SELECT id INTO nueva FROM solicitudes_edicion
    WHERE neumatico_id = p_neumatico AND solicitante_id = auth.uid() AND estado = 'pendiente'
      AND creada_en > now() - interval '2 minutes';
    IF FOUND THEN RETURN nueva; END IF;
    INSERT INTO solicitudes_edicion (neumatico_id, solicitante_id, solicitante, titular_id, titular)
    VALUES (p_neumatico, auth.uid(), mi_usuario(), b.user_id, b.usuario)
    RETURNING id INTO nueva;
    RETURN nueva;
END;
$$;

CREATE OR REPLACE FUNCTION estado_solicitud(p_id BIGINT) RETURNS JSON
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
    SELECT json_build_object('estado', CASE WHEN estado = 'pendiente' AND creada_en <= now() - interval '2 minutes'
                                            THEN 'vencida' ELSE estado END,
                             'titular', titular,
                             'segundos_restantes', greatest(0, floor(extract(epoch FROM creada_en + interval '2 minutes' - now())))::int)
    FROM solicitudes_edicion WHERE id = p_id AND solicitante_id = auth.uid()
$$;

CREATE OR REPLACE FUNCTION solicitudes_pendientes() RETURNS JSON
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
    SELECT coalesce(json_agg(json_build_object('id', s.id, 'solicitante', s.solicitante, 'serial', n.serial,
                    'segundos_restantes', greatest(0, floor(extract(epoch FROM s.creada_en + interval '2 minutes' - now())))::int)
                    ORDER BY s.creada_en), '[]'::json)
    FROM solicitudes_edicion s JOIN neumaticos n ON n.id = s.neumatico_id
    WHERE s.titular_id = auth.uid() AND s.estado = 'pendiente' AND s.creada_en > now() - interval '2 minutes'
$$;

CREATE OR REPLACE FUNCTION responder_solicitud(p_id BIGINT, p_ceder BOOLEAN) RETURNS VOID
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    s solicitudes_edicion%ROWTYPE;
BEGIN
    SELECT * INTO s FROM solicitudes_edicion WHERE id = p_id AND titular_id = auth.uid() FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'La solicitud no existe.' USING ERRCODE = 'P0001', HINT = 'no_existe';
    END IF;
    IF s.estado <> 'pendiente' OR s.creada_en <= now() - interval '2 minutes' THEN
        UPDATE solicitudes_edicion SET estado = 'vencida' WHERE id = p_id AND estado = 'pendiente';
        RAISE EXCEPTION 'La solicitud ya venció.' USING ERRCODE = 'P0001', HINT = 'solicitud_vencida';
    END IF;
    IF p_ceder THEN
        UPDATE bloqueos_neumatico
        SET user_id = s.solicitante_id, usuario = s.solicitante, tomado_en = now(), ultima_actividad = now()
        WHERE neumatico_id = s.neumatico_id AND user_id = auth.uid();
        IF NOT FOUND THEN
            RAISE EXCEPTION 'Perdió el permiso de edición de este neumático.' USING ERRCODE = 'P0001', HINT = 'bloqueo_perdido';
        END IF;
        INSERT INTO auditoria (autor, accion, objeto, detalle)
        SELECT mi_usuario(), 'bloqueo_cedido', n.serial, format('Cedió la edición a %s', s.solicitante)
        FROM neumaticos n WHERE n.id = s.neumatico_id;
    END IF;
    UPDATE solicitudes_edicion SET estado = CASE WHEN p_ceder THEN 'cedida' ELSE 'rechazada' END, respondida_en = now()
    WHERE id = p_id;
END;
$$;

-- (j) La base exige el bloqueo y pone el autor desde la sesión (no lo escribe la pantalla).
--     Con la clave pública (auth.uid() NULL) no se exige: así la app publicada sigue funcionando
--     hasta la parte 2, que le quita todo acceso a la clave pública.
CREATE OR REPLACE FUNCTION exigir_bloqueo() RETURNS TRIGGER
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    u TEXT;
    n UUID;
BEGIN
    IF auth.uid() IS NULL THEN
        RETURN NEW;
    END IF;
    u := mi_usuario();
    IF u IS NULL OR NOT puede_escribir() THEN
        RAISE EXCEPTION 'Su perfil es de solo lectura.' USING ERRCODE = 'P0001', HINT = 'sin_permiso';
    END IF;
    IF TG_TABLE_NAME = 'historial_ordenes' THEN
        SELECT neumatico_id INTO n FROM ordenes_trabajo WHERE id = NEW.orden_id;
        NEW.autor := u;
    ELSIF TG_TABLE_NAME = 'danos_neumaticos' THEN
        n := NEW.neumatico_id;
        NEW.usuario_validador := u;
        IF NEW.validado_por_humano AND NEW.motivo IS NULL THEN
            RAISE EXCEPTION 'La corrección de daño necesita un motivo.' USING ERRCODE = '23514', HINT = 'motivo';
        END IF;
    ELSE
        n := NEW.neumatico_id;
    END IF;
    UPDATE bloqueos_neumatico SET ultima_actividad = now()
    WHERE neumatico_id = n AND user_id = auth.uid() AND ultima_actividad > now() - interval '8 minutes';
    IF NOT FOUND THEN
        RAISE EXCEPTION 'No tiene el permiso de edición de este neumático: presione «Editar».' USING ERRCODE = 'P0001', HINT = 'sin_bloqueo';
    END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_0_exigir_bloqueo ON ordenes_trabajo;
CREATE TRIGGER trg_0_exigir_bloqueo BEFORE INSERT ON ordenes_trabajo FOR EACH ROW EXECUTE FUNCTION exigir_bloqueo();
DROP TRIGGER IF EXISTS trg_0_exigir_bloqueo ON historial_ordenes;
CREATE TRIGGER trg_0_exigir_bloqueo BEFORE INSERT ON historial_ordenes FOR EACH ROW EXECUTE FUNCTION exigir_bloqueo();
DROP TRIGGER IF EXISTS trg_0_exigir_bloqueo ON danos_neumaticos;
CREATE TRIGGER trg_0_exigir_bloqueo BEFORE INSERT ON danos_neumaticos FOR EACH ROW EXECUTE FUNCTION exigir_bloqueo();

-- (k) Administración: cuentas, perfiles, contraseñas, bloqueos vigentes e historial de todas las acciones
CREATE OR REPLACE FUNCTION listar_cuentas() RETURNS JSON
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public AS $$
BEGIN
    IF NOT es_admin() THEN
        RAISE EXCEPTION 'Solo el administrador ve las cuentas.' USING ERRCODE = 'P0001', HINT = 'sin_permiso';
    END IF;
    RETURN (SELECT coalesce(json_agg(json_build_object('user_id', p.user_id, 'usuario', p.usuario, 'tipo', p.tipo, 'rol', p.rol,
                    'actualizado_en', p.actualizado_en, 'ultimo_ingreso', u.last_sign_in_at)
                    ORDER BY p.rol, p.tipo, p.usuario), '[]'::json)
            FROM perfiles p JOIN auth.users u ON u.id = p.user_id);
END;
$$;

CREATE OR REPLACE FUNCTION cambiar_perfil(p_user UUID, p_tipo TEXT) RETURNS TEXT
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    p perfiles%ROWTYPE;
    nuevo TEXT;
    rol_nuevo TEXT;
BEGIN
    IF NOT es_admin() THEN
        RAISE EXCEPTION 'Solo el administrador cambia perfiles.' USING ERRCODE = 'P0001', HINT = 'sin_permiso';
    END IF;
    IF p_tipo NOT IN ('tecnico','planificador','despachador','ejecutivo','observador') THEN
        RAISE EXCEPTION 'Perfil no válido: %.', p_tipo USING ERRCODE = 'P0001', HINT = 'perfil_invalido';
    END IF;
    SELECT * INTO p FROM perfiles WHERE user_id = p_user FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'La cuenta no existe.' USING ERRCODE = 'P0001', HINT = 'no_existe';
    END IF;
    IF p.tipo = 'administrador' THEN
        RAISE EXCEPTION 'El perfil del administrador no se cambia.' USING ERRCODE = 'P0001', HINT = 'perfil_invalido';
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

-- La contraseña se guarda cifrada (bcrypt) en Supabase Auth; nunca queda en la auditoría.
CREATE OR REPLACE FUNCTION cambiar_contrasena(p_user UUID, p_clave TEXT) RETURNS VOID
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions AS $$
DECLARE
    nombre TEXT;
BEGIN
    IF NOT es_admin() THEN
        RAISE EXCEPTION 'Solo el administrador cambia contraseñas.' USING ERRCODE = 'P0001', HINT = 'sin_permiso';
    END IF;
    IF p_clave !~ '^[A-Za-z]{4,20}[0-9]{3}$' THEN
        RAISE EXCEPTION 'La contraseña debe ser una palabra (4 a 20 letras, sin tildes) seguida de 3 dígitos.' USING ERRCODE = '23514', HINT = 'clave';
    END IF;
    SELECT usuario INTO nombre FROM perfiles WHERE user_id = p_user;
    IF nombre IS NULL THEN
        RAISE EXCEPTION 'La cuenta no existe.' USING ERRCODE = 'P0001', HINT = 'no_existe';
    END IF;
    UPDATE auth.users SET encrypted_password = crypt(p_clave, gen_salt('bf', 10)), updated_at = now() WHERE id = p_user;
    INSERT INTO auditoria (autor, accion, objeto, detalle)
    VALUES (mi_usuario(), 'cambio_contrasena', nombre, format('Cambió la contraseña de %s', nombre));
END;
$$;

CREATE OR REPLACE FUNCTION listar_bloqueos() RETURNS JSON
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public AS $$
BEGIN
    IF NOT es_admin() THEN
        RAISE EXCEPTION 'Solo el administrador ve los bloqueos.' USING ERRCODE = 'P0001', HINT = 'sin_permiso';
    END IF;
    RETURN (SELECT coalesce(json_agg(json_build_object('serial', n.serial, 'usuario', b.usuario, 'tomado_en', b.tomado_en,
                    'ultima_actividad', b.ultima_actividad) ORDER BY b.tomado_en), '[]'::json)
            FROM bloqueos_neumatico b JOIN neumaticos n ON n.id = b.neumatico_id
            WHERE b.ultima_actividad > now() - interval '8 minutes');
END;
$$;

CREATE OR REPLACE FUNCTION historial_unificado(p_limite INT DEFAULT 3000) RETURNS JSON
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public AS $$
BEGIN
    IF NOT es_admin() THEN
        RAISE EXCEPTION 'Solo el administrador ve el historial de todas las acciones.' USING ERRCODE = 'P0001', HINT = 'sin_permiso';
    END IF;
    RETURN (SELECT coalesce(json_agg(x ORDER BY x.fecha DESC), '[]'::json) FROM (
        SELECT * FROM (
            SELECT h.fecha_evento AS fecha, h.autor, 'Orden' AS tipo, h.accion, o.codigo AS objeto, h.motivo AS detalle
            FROM historial_ordenes h JOIN ordenes_trabajo o ON o.id = h.orden_id
            UNION ALL
            SELECT d.fecha_registro, coalesce(d.usuario_validador, '—'), 'Daño', 'corrección', n.serial,
                   'nivel ' || d.severidad || coalesce(' · motivo: ' || d.motivo, '')
            FROM danos_neumaticos d JOIN neumaticos n ON n.id = d.neumatico_id
            WHERE d.validado_por_humano
            UNION ALL
            SELECT a.fecha, a.autor, CASE WHEN a.accion LIKE 'bloqueo%' THEN 'Bloqueo' ELSE 'Cuenta' END,
                   replace(a.accion, '_', ' '), a.objeto, a.detalle
            FROM auditoria a
        ) t ORDER BY fecha DESC LIMIT p_limite
    ) x);
END;
$$;

-- (l) Quién puede llamar cada función
REVOKE EXECUTE ON FUNCTION mi_usuario(), mi_rol(), puede_escribir(), es_admin(), estado_bloqueo(UUID), tomar_bloqueo(UUID),
    renovar_bloqueo(UUID), liberar_bloqueo(UUID), forzar_liberacion(UUID), solicitar_edicion(UUID), estado_solicitud(BIGINT),
    solicitudes_pendientes(), responder_solicitud(BIGINT, BOOLEAN), listar_cuentas(), cambiar_perfil(UUID, TEXT),
    cambiar_contrasena(UUID, TEXT), listar_bloqueos(), historial_unificado(INT), correo_de_usuario(TEXT), exigir_bloqueo()
    FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION mi_usuario(), mi_rol(), puede_escribir(), es_admin(), estado_bloqueo(UUID), tomar_bloqueo(UUID),
    renovar_bloqueo(UUID), liberar_bloqueo(UUID), forzar_liberacion(UUID), solicitar_edicion(UUID), estado_solicitud(BIGINT),
    solicitudes_pendientes(), responder_solicitud(BIGINT, BOOLEAN), listar_cuentas(), cambiar_perfil(UUID, TEXT),
    cambiar_contrasena(UUID, TEXT), listar_bloqueos(), historial_unificado(INT)
    TO authenticated;
GRANT EXECUTE ON FUNCTION correo_de_usuario(TEXT) TO anon, authenticated;   -- se usa antes de iniciar sesión

-- Verificación de la parte 1 (debe mostrar: respaldo con filas, 4 tablas nuevas, 3 triggers, 1 regla, 0 cuentas
-- antes del script y 46 después):
SELECT 'respaldo daños' AS item, count(*)::text AS valor FROM respaldo.danos_neumaticos_20261205
UNION ALL SELECT 'tablas nuevas', count(*)::text FROM pg_tables
  WHERE schemaname = 'public' AND tablename IN ('perfiles','auditoria','bloqueos_neumatico','solicitudes_edicion')
UNION ALL SELECT 'triggers de bloqueo', count(*)::text FROM pg_trigger WHERE tgname = 'trg_0_exigir_bloqueo'
UNION ALL SELECT 'regla motivo de daño', count(*)::text FROM pg_constraint WHERE conname = 'chk_dano_motivo_largo'
UNION ALL SELECT 'cuentas con perfil', count(*)::text FROM perfiles
UNION ALL SELECT 'anon puede leer perfiles', has_table_privilege('anon', 'perfiles', 'SELECT')::text;


-- ----------------------------- PARTE 2 ---------------------------------------
-- Ejecutar DESPUÉS de fusionar y de que Vercel publique la versión con inicio de sesión.
-- Nadie lee sin iniciar sesión; solo los perfiles Técnico y Administrador escriben.
/*
DO $$
DECLARE t TEXT;
BEGIN
    FOREACH t IN ARRAY ARRAY['camiones','neumaticos','mediciones','danos_neumaticos','ventanas_taller','ordenes_trabajo',
                             'historial_ordenes','ciclos_operacion','modelo_versiones','predicciones_modelo',
                             'alertas_tpms','eventos_velocidad','riesgo_versiones','riesgo_posiciones'] LOOP
        EXECUTE format('DROP POLICY IF EXISTS prototipo_lectura ON %I', t);
        EXECUTE format('DROP POLICY IF EXISTS lectura_con_sesion ON %I', t);
        EXECUTE format('CREATE POLICY lectura_con_sesion ON %I FOR SELECT TO authenticated USING (true)', t);
        EXECUTE format('REVOKE ALL ON %I FROM anon', t);
    END LOOP;
    FOREACH t IN ARRAY ARRAY['mediciones','danos_neumaticos','ordenes_trabajo','historial_ordenes'] LOOP
        EXECUTE format('DROP POLICY IF EXISTS prototipo_insercion ON %I', t);
        EXECUTE format('DROP POLICY IF EXISTS escritura_por_perfil ON %I', t);
        EXECUTE format('CREATE POLICY escritura_por_perfil ON %I FOR INSERT TO authenticated WITH CHECK (puede_escribir())', t);
    END LOOP;
    FOREACH t IN ARRAY ARRAY['vista_tablero_turno','vista_historial_ordenes','vista_danos_neumaticos',
                             'vista_ultimo_ciclo','vista_prediccion_actual'] LOOP
        EXECUTE format('REVOKE ALL ON %I FROM anon', t);
    END LOOP;
END $$;

-- Verificación de la parte 2 (todo debe dar false):
SELECT has_table_privilege('anon', 'neumaticos', 'SELECT')             AS anon_lee_neumaticos,
       has_table_privilege('anon', 'vista_historial_ordenes', 'SELECT') AS anon_lee_historial,
       has_table_privilege('anon', 'historial_ordenes', 'INSERT')       AS anon_escribe_historial,
       has_table_privilege('anon', 'ordenes_trabajo', 'INSERT')         AS anon_emite_ordenes;
*/


-- ----------------------------- REVERSA ---------------------------------------
-- Parte 2 (devuelve el acceso de prototipo a la clave pública):
-- DO $$ DECLARE t TEXT; BEGIN
--   FOREACH t IN ARRAY ARRAY['camiones','neumaticos','mediciones','danos_neumaticos','ventanas_taller','ordenes_trabajo',
--     'historial_ordenes','ciclos_operacion','modelo_versiones','predicciones_modelo','alertas_tpms','eventos_velocidad',
--     'riesgo_versiones','riesgo_posiciones'] LOOP
--     EXECUTE format('GRANT SELECT ON %I TO anon', t);
--     EXECUTE format('CREATE POLICY prototipo_lectura ON %I FOR SELECT TO anon, authenticated USING (true)', t);
--   END LOOP;
--   FOREACH t IN ARRAY ARRAY['mediciones','danos_neumaticos','ordenes_trabajo','historial_ordenes'] LOOP
--     EXECUTE format('GRANT INSERT ON %I TO anon', t);
--     EXECUTE format('CREATE POLICY prototipo_insercion ON %I FOR INSERT TO anon, authenticated WITH CHECK (true)', t);
--   END LOOP;
-- END $$;
-- (las columnas de historial_ordenes y danos_neumaticos se vuelven a otorgar como en docs/schema.sql, PROP-08 y PROP-11)
-- Parte 1:
-- DROP TRIGGER IF EXISTS trg_0_exigir_bloqueo ON ordenes_trabajo;
-- DROP TRIGGER IF EXISTS trg_0_exigir_bloqueo ON historial_ordenes;
-- DROP TRIGGER IF EXISTS trg_0_exigir_bloqueo ON danos_neumaticos;
-- DROP TABLE IF EXISTS solicitudes_edicion, bloqueos_neumatico, auditoria, perfiles;
-- ALTER TABLE danos_neumaticos DROP CONSTRAINT IF EXISTS chk_dano_motivo_largo;
-- (la columna danos_neumaticos.motivo se conserva: no estorba y guarda los motivos ya escritos)
