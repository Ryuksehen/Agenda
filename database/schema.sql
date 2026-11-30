-- ============================================================================
-- Gestor de Agenda - Esquema DDL y datos iniciales para Neon (PostgreSQL)
-- Fase 1 (v0.1.0) · Rol 2: Backend & Data Engineer
-- ============================================================================

CREATE TABLE IF NOT EXISTS usuarios (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_usuarios_nombre_no_vacio CHECK (char_length(trim(nombre)) > 0),
    CONSTRAINT chk_usuarios_email_formato CHECK (email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$')
);

CREATE TABLE IF NOT EXISTS categorias (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    color_hex VARCHAR(7) NOT NULL,
    usuario_id INTEGER NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
    CONSTRAINT chk_categorias_nombre_no_vacio CHECK (char_length(trim(nombre)) > 0),
    CONSTRAINT chk_categorias_color_hex CHECK (color_hex ~ '^#[0-9A-Fa-f]{6}$')
);

CREATE TABLE IF NOT EXISTS eventos (
    id SERIAL PRIMARY KEY,
    titulo VARCHAR(150) NOT NULL,
    descripcion TEXT,
    fecha_inicio TIMESTAMP NOT NULL,
    fecha_fin TIMESTAMP,
    prioridad VARCHAR(10) NOT NULL DEFAULT 'media',
    estado VARCHAR(12) NOT NULL DEFAULT 'pendiente',
    usuario_id INTEGER NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
    categoria_id INTEGER REFERENCES categorias(id) ON DELETE SET NULL,
    creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    actualizado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_eventos_titulo_no_vacio CHECK (char_length(trim(titulo)) > 0),
    CONSTRAINT chk_eventos_rango_fechas CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio),
    CONSTRAINT chk_eventos_prioridad CHECK (prioridad IN ('baja', 'media', 'alta')),
    CONSTRAINT chk_eventos_estado CHECK (estado IN ('pendiente', 'completado'))
);

CREATE INDEX IF NOT EXISTS idx_categorias_usuario_id
    ON categorias (usuario_id);

CREATE INDEX IF NOT EXISTS idx_eventos_usuario_fecha
    ON eventos (usuario_id, fecha_inicio);

CREATE INDEX IF NOT EXISTS idx_eventos_categoria_id
    ON eventos (categoria_id);

-- ============================================================================
-- Datos iniciales (idempotentes para re-ejecución segura en Neon)
-- ============================================================================

INSERT INTO usuarios (nombre, email)
VALUES
    ('Ana Pérez', 'ana@example.com'),
    ('Carlos Gómez', 'carlos@example.com')
ON CONFLICT (email) DO NOTHING;

INSERT INTO categorias (nombre, color_hex, usuario_id)
SELECT v.nombre, v.color_hex, u.id
FROM (
    VALUES
        ('Trabajo', '#1E88E5', 'ana@example.com'),
        ('Personal', '#43A047', 'ana@example.com'),
        ('Estudio', '#FB8C00', 'ana@example.com'),
        ('Proyectos', '#8E24AA', 'carlos@example.com'),
        ('Salud', '#E53935', 'carlos@example.com')
) AS v(nombre, color_hex, email)
JOIN usuarios u ON u.email = v.email
WHERE NOT EXISTS (
    SELECT 1
    FROM categorias c
    WHERE c.usuario_id = u.id
      AND c.nombre = v.nombre
);

INSERT INTO eventos (
    titulo,
    descripcion,
    fecha_inicio,
    fecha_fin,
    prioridad,
    estado,
    usuario_id,
    categoria_id
)
SELECT
    v.titulo,
    v.descripcion,
    v.fecha_inicio,
    v.fecha_fin,
    v.prioridad,
    v.estado,
    u.id,
    c.id
FROM (
    VALUES
        (
            'Reunión de planificación',
            'Revisión semanal de objetivos de la agenda',
            TIMESTAMP '2026-12-01 14:00:00',
            TIMESTAMP '2026-12-01 15:00:00',
            'alta',
            'completado',
            'ana@example.com',
            'Trabajo'
        ),
        (
            'Control médico general',
            'Chequeo semestral en clínica central',
            TIMESTAMP '2026-12-03 13:30:00',
            TIMESTAMP '2026-12-03 14:30:00',
            'media',
            'pendiente',
            'ana@example.com',
            'Personal'
        ),
        (
            'Taller Clean Architecture',
            'Repaso de entidades, casos de uso y repositorios',
            TIMESTAMP '2026-12-07 18:00:00',
            TIMESTAMP '2026-12-07 20:00:00',
            'alta',
            'pendiente',
            'ana@example.com',
            'Estudio'
        ),
        (
            'Recordatorio sin categoría ni hora fin',
            NULL,
            TIMESTAMP '2026-12-10 12:00:00',
            CAST(NULL AS TIMESTAMP),
            'baja',
            'pendiente',
            'ana@example.com',
            NULL
        ),
        (
            'Entrega prototipo API',
            'Validación de endpoints y documentación',
            TIMESTAMP '2026-12-12 16:00:00',
            TIMESTAMP '2026-12-12 17:30:00',
            'alta',
            'pendiente',
            'carlos@example.com',
            'Proyectos'
        ),
        (
            'Entrenamiento matutino',
            'Sesión cardiovascular de 45 minutos',
            TIMESTAMP '2026-12-14 11:00:00',
            TIMESTAMP '2026-12-14 11:45:00',
            'media',
            'pendiente',
            'carlos@example.com',
            'Salud'
        )
) AS v(
    titulo,
    descripcion,
    fecha_inicio,
    fecha_fin,
    prioridad,
    estado,
    email,
    categoria_nombre
)
JOIN usuarios u ON u.email = v.email
LEFT JOIN categorias c
    ON c.usuario_id = u.id
   AND c.nombre = v.categoria_nombre
WHERE NOT EXISTS (
    SELECT 1
    FROM eventos e
    WHERE e.usuario_id = u.id
      AND e.titulo = v.titulo
      AND e.fecha_inicio = v.fecha_inicio
);
