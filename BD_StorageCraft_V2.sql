-- ==============================================================
-- 1. BASE DE DATOS STORAGECRAFT
-- ==============================================================
DROP DATABASE IF EXISTS storagecraft_db;
CREATE DATABASE storagecraft_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE storagecraft_db;

-- ==============================================================
-- 2. TABLAS FÍSICAS (10 TABLAS NORMALIZADAS)
-- ==============================================================

-- 1. ALMACENES
CREATE TABLE ALMACENES (
    id_almacen INT AUTO_INCREMENT PRIMARY KEY,
    nombre_almacen VARCHAR(100) NOT NULL,
    coordenada_x INT NOT NULL,
    coordenada_y INT NOT NULL
);

-- 2. SECCIONES_ALMACEN
CREATE TABLE SECCIONES_ALMACEN (
    id_seccion INT AUTO_INCREMENT PRIMARY KEY,
    id_almacen INT NOT NULL,
    nombre_seccion VARCHAR(100) NOT NULL,
    CONSTRAINT fk_secciones_almacen FOREIGN KEY (id_almacen) 
        REFERENCES ALMACENES(id_almacen) ON DELETE CASCADE
);

-- 3. CATEGORIAS_ITEMS
CREATE TABLE CATEGORIAS_ITEMS (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nombre_categoria VARCHAR(100) NOT NULL,
    codigo_color VARCHAR(20) NOT NULL
);

-- 4. ITEMS (Catálogo base sin redundancias)
CREATE TABLE ITEMS (
    id_item INT AUTO_INCREMENT PRIMARY KEY,
    nombre_item VARCHAR(100) NOT NULL,
    id_categoria INT NOT NULL,
    stack_maximo INT NOT NULL DEFAULT 64,
    CONSTRAINT fk_items_categoria FOREIGN KEY (id_categoria) 
        REFERENCES CATEGORIAS_ITEMS(id_categoria)
);

-- 5. COFRES
CREATE TABLE COFRES (
    id_cofre INT AUTO_INCREMENT PRIMARY KEY,
    id_seccion INT NOT NULL,
    tipo_cofre VARCHAR(50) NOT NULL,
    capacidad_slots INT NOT NULL DEFAULT 54, -- 54 ranuras * 64 unidades = 3,456 ítems
    CONSTRAINT fk_cofres_seccion FOREIGN KEY (id_seccion) 
        REFERENCES SECCIONES_ALMACEN(id_seccion) ON DELETE CASCADE
);

-- 6. INVENTARIO_ALMACEN
CREATE TABLE INVENTARIO_ALMACEN (
    id_inventario INT AUTO_INCREMENT PRIMARY KEY,
    id_cofre INT NOT NULL,
    id_item INT NOT NULL,
    cantidad_actual INT NOT NULL DEFAULT 0,
    CONSTRAINT fk_inv_cofre FOREIGN KEY (id_cofre) 
        REFERENCES COFRES(id_cofre) ON DELETE CASCADE,
    CONSTRAINT fk_inv_item FOREIGN KEY (id_item) 
        REFERENCES ITEMS(id_item) ON DELETE CASCADE
);

-- 7. DISPOSITIVOS_REDSTONE
CREATE TABLE DISPOSITIVOS_REDSTONE (
    id_dispositivo INT AUTO_INCREMENT PRIMARY KEY,
    id_seccion INT NOT NULL,
    nombre_dispositivo VARCHAR(100) NOT NULL,
    tipo_dispositivo VARCHAR(50) NOT NULL,
    estado_operativo VARCHAR(20) NOT NULL DEFAULT 'Inactivo',
    CONSTRAINT fk_disp_seccion FOREIGN KEY (id_seccion) 
        REFERENCES SECCIONES_ALMACEN(id_seccion) ON DELETE CASCADE
);

-- 8. CONTENEDOR_DATO_LOG
CREATE TABLE CONTENEDOR_DATO_LOG (
    id_log INT AUTO_INCREMENT PRIMARY KEY,
    id_dispositivo INT NOT NULL,
    tipo_evento VARCHAR(50) NOT NULL,
    mensaje_detalle VARCHAR(255) NOT NULL,
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_log_dispositivo FOREIGN KEY (id_dispositivo) 
        REFERENCES DISPOSITIVOS_REDSTONE(id_dispositivo) ON DELETE CASCADE
);

-- 9. JUGADORES
CREATE TABLE JUGADORES (
    id_jugador INT AUTO_INCREMENT PRIMARY KEY,
    nombre_usuario VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    rango_acceso VARCHAR(30) NOT NULL
);

-- 10. TRANSACCIONES_INVENTARIO
CREATE TABLE TRANSACCIONES_INVENTARIO (
    id_transaccion INT AUTO_INCREMENT PRIMARY KEY,
    id_jugador INT NOT NULL,
    id_item INT NOT NULL,
    tipo_operacion VARCHAR(20) NOT NULL, -- 'INGRESO', 'RETIRO', 'OVERFLOW'
    cantidad INT NOT NULL,
    fecha_hora TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_trans_jugador FOREIGN KEY (id_jugador) 
        REFERENCES JUGADORES(id_jugador),
    CONSTRAINT fk_trans_item FOREIGN KEY (id_item) 
        REFERENCES ITEMS(id_item) ON DELETE CASCADE
);

-- ==============================================================
-- 3. POBLACIÓN DE DATOS INICIALES
-- ==============================================================
INSERT INTO JUGADORES (nombre_usuario, password, rango_acceso) VALUES 
('Steve', '{noop}admin123', 'ROLE_OPERADOR'),
('Alex', '{noop}user123', 'ROLE_JUGADOR');

INSERT INTO ALMACENES (nombre_almacen, coordenada_x, coordenada_y) VALUES 
('Almacén Central Cuadrante Norte', 1250, -450);

INSERT INTO SECCIONES_ALMACEN (id_almacen, nombre_seccion) VALUES 
(1, 'Pasillo A - Minerales Valiosos'),
(1, 'Pasillo B - Componentes Redstone'),
(1, 'Pasillo C - Bloques Masivos');

INSERT INTO CATEGORIAS_ITEMS (nombre_categoria, codigo_color) VALUES 
('Minerales', 'bg-primary'),
('Bloques', 'bg-secondary'),
('Redstone', 'bg-danger'),
('Herramientas', 'bg-warning');

INSERT INTO ITEMS (nombre_item, id_categoria, stack_maximo) VALUES 
('Diamante', 1, 64),
('Lingote de Hierro', 1, 64),
('Piedra Labrada', 2, 64),
('Polvo de Redstone', 3, 64);

INSERT INTO COFRES (id_seccion, tipo_cofre, capacidad_slots) VALUES 
(1, 'Cofre Doble #01', 54),
(1, 'Cofre Doble #02', 54),
(2, 'Cofre Doble #03', 54),
(3, 'Cofre Doble #04', 54);

INSERT INTO INVENTARIO_ALMACEN (id_cofre, id_item, cantidad_actual) VALUES 
(1, 1, 1280),
(2, 2, 2560),
(3, 4, 3072),
(4, 3, 1536);

INSERT INTO DISPOSITIVOS_REDSTONE (id_seccion, nombre_dispositivo, tipo_dispositivo, estado_operativo) VALUES 
(1, 'Filtro_Minerales_01', 'Comparador de Filtro', 'Activo'),
(2, 'Reloj_Tolvas_Central', 'Reloj Redstone (4 ticks)', 'Inactivo'),
(3, 'Destructor_Overflow', 'Soltador a Lava', 'Inactivo'),
(1, 'Elevador_Items_Agua', 'Dispensador + Soul Sand', 'Inactivo');

INSERT INTO CONTENEDOR_DATO_LOG (id_dispositivo, tipo_evento, mensaje_detalle) VALUES 
(1, 'Capacidad cercana al límite (85%)', 'Alerta en circuito de tolvas'),
(2, 'Flujo constante detectado', 'Sincronización periódica normal');

INSERT INTO TRANSACCIONES_INVENTARIO (id_jugador, id_item, tipo_operacion, cantidad) VALUES 
(1, 1, 'INGRESO', 64),
(2, 4, 'RETIRO', 128);

-- ==============================================================
-- 4. VISTAS SQL (VIEW) PARA SPRING BOOT / THYMELEAF
-- ==============================================================

-- Vista 1: Items e Inventario
CREATE OR REPLACE VIEW vw_items_inventario AS
SELECT 
    i.id_item AS id,
    i.nombre_item AS nombre,
    c.nombre_categoria AS categoria,
    COALESCE(inv.cantidad_actual, 0) AS cantidad,
    CONCAT(s.nombre_seccion, ' - ', cof.tipo_cofre) AS cofre_ubicacion
FROM ITEMS i
INNER JOIN CATEGORIAS_ITEMS c ON i.id_categoria = c.id_categoria
LEFT JOIN INVENTARIO_ALMACEN inv ON i.id_item = inv.id_item
LEFT JOIN COFRES cof ON inv.id_cofre = cof.id_cofre
LEFT JOIN SECCIONES_ALMACEN s ON cof.id_seccion = s.id_seccion;

-- Vista 2: Dispositivos de Redstone y telemetría
CREATE OR REPLACE VIEW vw_dispositivos_redstone AS
SELECT 
    d.id_dispositivo AS id,
    d.nombre_dispositivo AS nombre,
    d.tipo_dispositivo AS tipo,
    d.estado_operativo AS estado,
    s.nombre_seccion AS seccion,
    COALESCE(
        (SELECT l.tipo_evento 
         FROM CONTENEDOR_DATO_LOG l 
         WHERE l.id_dispositivo = d.id_dispositivo 
         ORDER BY l.fecha_registro DESC LIMIT 1), 
        'Sin alertas'
    ) AS ultimo_log
FROM DISPOSITIVOS_REDSTONE d
LEFT JOIN SECCIONES_ALMACEN s ON d.id_seccion = s.id_seccion;

-- Vista 3: Auditoría e Historial de Movimientos
CREATE OR REPLACE VIEW vw_transacciones_inventario AS
SELECT 
    t.id_transaccion AS id,
    j.nombre_usuario AS usuario,
    t.tipo_operacion AS tipo,
    i.nombre_item AS nombre_item,
    t.cantidad AS cantidad,
    DATE_FORMAT(t.fecha_hora, '%Y-%m-%d %H:%i:%s') AS fecha
FROM TRANSACCIONES_INVENTARIO t
INNER JOIN JUGADORES j ON t.id_jugador = j.id_jugador
INNER JOIN ITEMS i ON t.id_item = i.id_item;

-- ==============================================================
-- 5. PROCEDIMIENTO ALMACENADO (sp_adicionar_item)
-- ==============================================================
DROP PROCEDURE IF EXISTS sp_adicionar_item;

DELIMITER //
CREATE PROCEDURE sp_adicionar_item (
    IN p_nombre VARCHAR(100),
    IN p_categoria VARCHAR(100),
    IN p_cantidad INT,
    IN p_ubicacion VARCHAR(150),
    OUT p_resultado INT
)
BEGIN
    DECLARE v_id_cat INT;
    DECLARE v_id_item INT;
    DECLARE v_id_seccion INT;
    DECLARE v_id_cofre INT;
    DECLARE v_cantidad_actual INT DEFAULT 0;
    
    DECLARE v_nombre_seccion VARCHAR(100);
    DECLARE v_tipo_cofre VARCHAR(50);

    -- 1. Parseo de ubicación ingresada ("Pasillo / Sección" y "Cofre")
    IF p_ubicacion IS NULL OR TRIM(p_ubicacion) = '' THEN
        SET v_nombre_seccion = 'Pasillo General';
        SET v_tipo_cofre = 'Cofre Estándar';
    ELSEIF LOCATE(' - ', p_ubicacion) > 0 THEN
        SET v_nombre_seccion = TRIM(SUBSTRING_INDEX(p_ubicacion, ' - ', 1));
        SET v_tipo_cofre = TRIM(SUBSTRING(p_ubicacion, LOCATE(' - ', p_ubicacion) + 3));
    ELSE
        SET v_nombre_seccion = TRIM(p_ubicacion);
        SET v_tipo_cofre = 'Cofre Asignado';
    END IF;

    -- 2. Resolver o registrar Categoría
    SELECT id_categoria INTO v_id_cat 
    FROM CATEGORIAS_ITEMS 
    WHERE nombre_categoria = p_categoria LIMIT 1;

    IF v_id_cat IS NULL THEN
        INSERT INTO CATEGORIAS_ITEMS (nombre_categoria, codigo_color) 
        VALUES (p_categoria, 'bg-primary');
        SET v_id_cat = LAST_INSERT_ID();
    END IF;

    -- 3. Resolver o registrar Ítem en el catálogo base
    SELECT id_item INTO v_id_item 
    FROM ITEMS 
    WHERE nombre_item = p_nombre LIMIT 1;

    IF v_id_item IS NULL THEN
        INSERT INTO ITEMS (nombre_item, id_categoria, stack_maximo) 
        VALUES (p_nombre, v_id_cat, 64);
        SET v_id_item = LAST_INSERT_ID();
    END IF;

    -- 4. Resolver o registrar Sección basada en el input
    SELECT id_seccion INTO v_id_seccion 
    FROM SECCIONES_ALMACEN 
    WHERE nombre_seccion = v_nombre_seccion LIMIT 1;

    IF v_id_seccion IS NULL THEN
        INSERT INTO SECCIONES_ALMACEN (id_almacen, nombre_seccion) 
        VALUES (1, v_nombre_seccion);
        SET v_id_seccion = LAST_INSERT_ID();
    END IF;

    -- 5. Resolver o registrar Cofre basado en el input
    SELECT id_cofre INTO v_id_cofre 
    FROM COFRES 
    WHERE id_seccion = v_id_seccion AND tipo_cofre = v_tipo_cofre LIMIT 1;

    IF v_id_cofre IS NULL THEN
        INSERT INTO COFRES (id_seccion, tipo_cofre, capacidad_slots) 
        VALUES (v_id_seccion, v_tipo_cofre, 54);
        SET v_id_cofre = LAST_INSERT_ID();
    END IF;

    -- 6. Validar límite técnico del cofre (3,456 unidades = 54 slots)
    SELECT cantidad_actual INTO v_cantidad_actual 
    FROM INVENTARIO_ALMACEN 
    WHERE id_item = v_id_item AND id_cofre = v_id_cofre LIMIT 1;

    IF (IFNULL(v_cantidad_actual, 0) + p_cantidad) > 3456 THEN
        -- Desbordamiento / Capacidad excedida
        SET p_resultado = 0;
    ELSE
        IF v_cantidad_actual > 0 THEN
            UPDATE INVENTARIO_ALMACEN 
            SET cantidad_actual = cantidad_actual + p_cantidad 
            WHERE id_item = v_id_item AND id_cofre = v_id_cofre;
        ELSE
            INSERT INTO INVENTARIO_ALMACEN (id_cofre, id_item, cantidad_actual) 
            VALUES (v_id_cofre, v_id_item, p_cantidad);
        END IF;
        -- Operación exitosa
        SET p_resultado = 1;
    END IF;
END //
DELIMITER ;