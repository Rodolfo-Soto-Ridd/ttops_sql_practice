-- ============================================================================
-- SISTEMA DE E-COMMERCE - ESQUEMA DE BASE DE DATOS
-- Base de datos normalizada en Tercera Forma Normal (3NF)
-- Compatible con MySQL 8.0+
-- ============================================================================

-- Crear y usar la base de datos
CREATE DATABASE IF NOT EXISTS ecommerce_system;
USE ecommerce_system;

-- Eliminar tablas si existen (para poder ejecutar el script múltiples veces)
DROP TABLE IF EXISTS resenas;
DROP TABLE IF EXISTS detalles_pedidos;
DROP TABLE IF EXISTS pedidos;
DROP TABLE IF EXISTS metodos_pago_usuarios;
DROP TABLE IF EXISTS metodos_pago;
DROP TABLE IF EXISTS direcciones_envio;
DROP TABLE IF EXISTS productos;
DROP TABLE IF EXISTS categorias;
DROP TABLE IF EXISTS usuarios;

-- ============================================================================
-- TABLA: usuarios
-- Almacena información de los clientes registrados
-- ============================================================================
CREATE TABLE usuarios (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    telefono VARCHAR(20),
    fecha_nacimiento DATE,
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ultima_conexion TIMESTAMP NULL,
    activo BOOLEAN DEFAULT TRUE,
    verificado BOOLEAN DEFAULT FALSE,
    
    INDEX idx_email (email),
    INDEX idx_activo (activo),
    INDEX idx_fecha_registro (fecha_registro)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- TABLA: categorias
-- Categorías de productos con estructura jerárquica
-- ============================================================================
CREATE TABLE categorias (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    descripcion TEXT,
    categoria_padre_id INT NULL,
    imagen_url VARCHAR(255),
    activa BOOLEAN DEFAULT TRUE,
    orden_visualizacion INT DEFAULT 0,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (categoria_padre_id) REFERENCES categorias(id) ON DELETE SET NULL,
    
    INDEX idx_nombre (nombre),
    INDEX idx_activa (activa),
    INDEX idx_categoria_padre (categoria_padre_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- TABLA: productos
-- Catálogo de productos disponibles
-- ============================================================================
CREATE TABLE productos (
    id INT PRIMARY KEY AUTO_INCREMENT,
    sku VARCHAR(50) UNIQUE NOT NULL,
    nombre VARCHAR(200) NOT NULL,
    descripcion TEXT,
    descripcion_corta VARCHAR(500),
    categoria_id INT NOT NULL,
    precio DECIMAL(10,2) NOT NULL CHECK (precio >= 0),
    precio_oferta DECIMAL(10,2) NULL CHECK (precio_oferta >= 0),
    costo DECIMAL(10,2) NOT NULL CHECK (costo >= 0),
    stock INT NOT NULL DEFAULT 0 CHECK (stock >= 0),
    stock_minimo INT DEFAULT 5,
    peso_kg DECIMAL(8,3),
    dimensiones VARCHAR(50), -- formato: "largo x ancho x alto"
    marca VARCHAR(100),
    modelo VARCHAR(100),
    imagen_principal VARCHAR(255),
    activo BOOLEAN DEFAULT TRUE,
    destacado BOOLEAN DEFAULT FALSE,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (categoria_id) REFERENCES categorias(id) ON DELETE RESTRICT,
    
    INDEX idx_sku (sku),
    INDEX idx_nombre (nombre),
    INDEX idx_categoria (categoria_id),
    INDEX idx_precio (precio),
    INDEX idx_activo (activo),
    INDEX idx_destacado (destacado),
    INDEX idx_stock (stock),
    FULLTEXT idx_busqueda (nombre, descripcion, marca)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- TABLA: direcciones_envio
-- Direcciones de envío de los usuarios
-- ============================================================================
CREATE TABLE direcciones_envio (
    id INT PRIMARY KEY AUTO_INCREMENT,
    usuario_id INT NOT NULL,
    alias VARCHAR(50), -- ej: "Casa", "Oficina", "Casa de mis padres"
    nombre_destinatario VARCHAR(150) NOT NULL,
    telefono_contacto VARCHAR(20) NOT NULL,
    calle VARCHAR(200) NOT NULL,
    numero_exterior VARCHAR(20) NOT NULL,
    numero_interior VARCHAR(20),
    colonia VARCHAR(100) NOT NULL,
    ciudad VARCHAR(100) NOT NULL,
    estado VARCHAR(100) NOT NULL,
    codigo_postal VARCHAR(10) NOT NULL,
    pais VARCHAR(50) NOT NULL DEFAULT 'México',
    referencias TEXT,
    es_principal BOOLEAN DEFAULT FALSE,
    activa BOOLEAN DEFAULT TRUE,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE,
    
    INDEX idx_usuario (usuario_id),
    INDEX idx_principal (es_principal),
    INDEX idx_codigo_postal (codigo_postal)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- TABLA: metodos_pago
-- Catálogo de métodos de pago disponibles
-- ============================================================================
CREATE TABLE metodos_pago (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(50) NOT NULL UNIQUE,
    descripcion TEXT,
    tipo ENUM('tarjeta_credito', 'tarjeta_debito', 'transferencia', 'paypal', 'oxxo', 'efectivo') NOT NULL,
    requiere_validacion BOOLEAN DEFAULT FALSE,
    comision_porcentaje DECIMAL(5,2) DEFAULT 0.00,
    activo BOOLEAN DEFAULT TRUE,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_tipo (tipo),
    INDEX idx_activo (activo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- TABLA: metodos_pago_usuarios
-- Métodos de pago guardados por cada usuario
-- ============================================================================
CREATE TABLE metodos_pago_usuarios (
    id INT PRIMARY KEY AUTO_INCREMENT,
    usuario_id INT NOT NULL,
    metodo_pago_id INT NOT NULL,
    alias VARCHAR(50), -- ej: "Visa principal", "Mastercard backup"
    -- Información tokenizada (nunca almacenar datos reales de tarjetas)
    token_pasarela VARCHAR(255), -- Token del proveedor de pago
    ultimos_4_digitos VARCHAR(4),
    nombre_titular VARCHAR(150),
    fecha_expiracion DATE,
    es_principal BOOLEAN DEFAULT FALSE,
    activo BOOLEAN DEFAULT TRUE,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE,
    FOREIGN KEY (metodo_pago_id) REFERENCES metodos_pago(id) ON DELETE RESTRICT,
    
    INDEX idx_usuario (usuario_id),
    INDEX idx_principal (es_principal),
    INDEX idx_activo (activo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- TABLA: pedidos
-- Pedidos realizados por los usuarios
-- ============================================================================
CREATE TABLE pedidos (
    id INT PRIMARY KEY AUTO_INCREMENT,
    numero_pedido VARCHAR(20) UNIQUE NOT NULL,
    usuario_id INT NOT NULL,
    direccion_envio_id INT NOT NULL,
    metodo_pago_usuario_id INT NOT NULL,
    
    -- Montos
    subtotal DECIMAL(10,2) NOT NULL CHECK (subtotal >= 0),
    descuento DECIMAL(10,2) DEFAULT 0.00 CHECK (descuento >= 0),
    impuestos DECIMAL(10,2) NOT NULL CHECK (impuestos >= 0),
    costo_envio DECIMAL(10,2) NOT NULL CHECK (costo_envio >= 0),
    total DECIMAL(10,2) NOT NULL CHECK (total >= 0),
    
    -- Estado y tracking
    estado ENUM(
        'pendiente_pago',
        'pagado',
        'procesando',
        'enviado',
        'en_transito',
        'entregado',
        'cancelado',
        'reembolsado'
    ) NOT NULL DEFAULT 'pendiente_pago',
    
    numero_guia VARCHAR(100),
    paqueteria VARCHAR(100),
    
    -- Fechas
    fecha_pedido TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_pago TIMESTAMP NULL,
    fecha_envio TIMESTAMP NULL,
    fecha_entrega_estimada DATE NULL,
    fecha_entrega_real TIMESTAMP NULL,
    fecha_cancelacion TIMESTAMP NULL,
    
    -- Información adicional
    notas_cliente TEXT,
    notas_internas TEXT,
    ip_origen VARCHAR(45),
    
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE RESTRICT,
    FOREIGN KEY (direccion_envio_id) REFERENCES direcciones_envio(id) ON DELETE RESTRICT,
    FOREIGN KEY (metodo_pago_usuario_id) REFERENCES metodos_pago_usuarios(id) ON DELETE RESTRICT,
    
    INDEX idx_numero_pedido (numero_pedido),
    INDEX idx_usuario (usuario_id),
    INDEX idx_estado (estado),
    INDEX idx_fecha_pedido (fecha_pedido),
    INDEX idx_fecha_entrega_estimada (fecha_entrega_estimada)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- TABLA: detalles_pedidos
-- Líneas de productos en cada pedido
-- ============================================================================
CREATE TABLE detalles_pedidos (
    id INT PRIMARY KEY AUTO_INCREMENT,
    pedido_id INT NOT NULL,
    producto_id INT NOT NULL,
    cantidad INT NOT NULL CHECK (cantidad > 0),
    precio_unitario DECIMAL(10,2) NOT NULL CHECK (precio_unitario >= 0),
    descuento_unitario DECIMAL(10,2) DEFAULT 0.00 CHECK (descuento_unitario >= 0),
    subtotal DECIMAL(10,2) NOT NULL CHECK (subtotal >= 0),
    impuestos DECIMAL(10,2) NOT NULL CHECK (impuestos >= 0),
    total DECIMAL(10,2) NOT NULL CHECK (total >= 0),
    
    -- Snapshot de información del producto al momento de la compra
    nombre_producto VARCHAR(200) NOT NULL,
    sku_producto VARCHAR(50) NOT NULL,
    
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (pedido_id) REFERENCES pedidos(id) ON DELETE CASCADE,
    FOREIGN KEY (producto_id) REFERENCES productos(id) ON DELETE RESTRICT,
    
    INDEX idx_pedido (pedido_id),
    INDEX idx_producto (producto_id),
    
    -- Evitar duplicados de productos en el mismo pedido
    UNIQUE KEY unique_pedido_producto (pedido_id, producto_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- TABLA: resenas
-- Reseñas y calificaciones de productos
-- ============================================================================
CREATE TABLE resenas (
    id INT PRIMARY KEY AUTO_INCREMENT,
    producto_id INT NOT NULL,
    usuario_id INT NOT NULL,
    pedido_id INT NULL, -- Permite verificar compra verificada
    calificacion TINYINT NOT NULL CHECK (calificacion BETWEEN 1 AND 5),
    titulo VARCHAR(200),
    comentario TEXT,
    verificada BOOLEAN DEFAULT FALSE, -- Si el usuario compró el producto
    util_positivo INT DEFAULT 0 CHECK (util_positivo >= 0),
    util_negativo INT DEFAULT 0 CHECK (util_negativo >= 0),
    visible BOOLEAN DEFAULT TRUE,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (producto_id) REFERENCES productos(id) ON DELETE CASCADE,
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE,
    FOREIGN KEY (pedido_id) REFERENCES pedidos(id) ON DELETE SET NULL,
    
    INDEX idx_producto (producto_id),
    INDEX idx_usuario (usuario_id),
    INDEX idx_calificacion (calificacion),
    INDEX idx_verificada (verificada),
    INDEX idx_visible (visible),
    INDEX idx_fecha (fecha_creacion),
    
    -- Un usuario solo puede reseñar un producto una vez
    UNIQUE KEY unique_usuario_producto (usuario_id, producto_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- INSERCIÓN DE DATOS DE EJEMPLO
-- ============================================================================

-- Insertar métodos de pago
INSERT INTO metodos_pago (nombre, descripcion, tipo, comision_porcentaje) VALUES
('Tarjeta de Crédito Visa', 'Pago con tarjeta de crédito Visa', 'tarjeta_credito', 2.50),
('Tarjeta de Crédito Mastercard', 'Pago con tarjeta de crédito Mastercard', 'tarjeta_credito', 2.50),
('Tarjeta de Débito', 'Pago con tarjeta de débito', 'tarjeta_debito', 1.50),
('PayPal', 'Pago a través de PayPal', 'paypal', 3.50),
('Transferencia Bancaria', 'Transferencia o depósito bancario', 'transferencia', 0.00),
('OXXO', 'Pago en efectivo en tiendas OXXO', 'oxxo', 1.00);

-- Insertar categorías
INSERT INTO categorias (nombre, descripcion, categoria_padre_id) VALUES
('Electrónica', 'Productos electrónicos y tecnología', NULL),
('Computadoras', 'Laptops, desktops y accesorios', 1),
('Smartphones', 'Teléfonos inteligentes y accesorios', 1),
('Audio', 'Auriculares, bocinas y equipos de audio', 1),
('Ropa', 'Ropa y accesorios', NULL),
('Ropa Hombre', 'Ropa para caballero', 5),
('Ropa Mujer', 'Ropa para dama', 5),
('Hogar', 'Artículos para el hogar', NULL),
('Muebles', 'Muebles y decoración', 8),
('Cocina', 'Utensilios y electrodomésticos de cocina', 8);

-- Insertar usuarios de ejemplo
INSERT INTO usuarios (nombre, apellido, email, password_hash, telefono, fecha_nacimiento, verificado) VALUES
('Juan', 'Pérez', 'juan.perez@email.com', '$2y$10$abcdefghijklmnopqrstuvwxyz123456789', '+52 55 1234 5678', '1990-05-15', TRUE),
('María', 'González', 'maria.gonzalez@email.com', '$2y$10$abcdefghijklmnopqrstuvwxyz123456789', '+52 55 2345 6789', '1985-08-22', TRUE),
('Carlos', 'Rodríguez', 'carlos.rodriguez@email.com', '$2y$10$abcdefghijklmnopqrstuvwxyz123456789', '+52 55 3456 7890', '1992-03-10', TRUE),
('Ana', 'Martínez', 'ana.martinez@email.com', '$2y$10$abcdefghijklmnopqrstuvwxyz123456789', '+52 55 4567 8901', '1988-11-30', FALSE);

-- Insertar productos
INSERT INTO productos (sku, nombre, descripcion_corta, categoria_id, precio, precio_oferta, costo, stock, marca, modelo, activo, destacado) VALUES
('COMP-LAP-001', 'Laptop HP Pavilion 15', 'Laptop con procesador Intel Core i5, 8GB RAM, 256GB SSD', 2, 12999.00, 11499.00, 9500.00, 15, 'HP', 'Pavilion 15', TRUE, TRUE),
('COMP-LAP-002', 'MacBook Air M2', 'MacBook Air con chip M2, 8GB RAM, 256GB SSD', 2, 24999.00, NULL, 19000.00, 8, 'Apple', 'MacBook Air 2023', TRUE, TRUE),
('PHONE-SM-001', 'iPhone 14 Pro', 'iPhone 14 Pro 128GB - Space Black', 3, 27999.00, 25999.00, 20000.00, 12, 'Apple', 'iPhone 14 Pro', TRUE, TRUE),
('PHONE-SM-002', 'Samsung Galaxy S23', 'Samsung Galaxy S23 128GB - Phantom Black', 3, 19999.00, NULL, 15000.00, 20, 'Samsung', 'Galaxy S23', TRUE, FALSE),
('AUDIO-AUR-001', 'AirPods Pro 2da Gen', 'Audífonos inalámbricos con cancelación de ruido', 4, 5999.00, NULL, 4200.00, 30, 'Apple', 'AirPods Pro 2', TRUE, TRUE),
('AUDIO-BOC-001', 'JBL Flip 6', 'Bocina Bluetooth portátil resistente al agua', 4, 2499.00, 2199.00, 1600.00, 25, 'JBL', 'Flip 6', TRUE, FALSE),
('ROPA-HOM-001', 'Playera Nike Dri-FIT', 'Playera deportiva para hombre, tela que absorbe sudor', 6, 599.00, NULL, 300.00, 50, 'Nike', 'Dri-FIT Classic', TRUE, FALSE),
('ROPA-MUJ-001', 'Jeans Levis 501', 'Jeans clásicos de mezclilla para mujer', 7, 1299.00, 999.00, 650.00, 40, 'Levis', '501 Original', TRUE, FALSE),
('HOGAR-COC-001', 'Licuadora Oster 10 velocidades', 'Licuadora de alta potencia con jarra de vidrio', 10, 899.00, NULL, 550.00, 18, 'Oster', 'BLSTMG-W00', TRUE, FALSE),
('HOGAR-MUE-001', 'Silla Gamer Ergonómica', 'Silla gaming con soporte lumbar y reposabrazos ajustables', 9, 3499.00, 2999.00, 2000.00, 10, 'Cougar', 'Armor One', TRUE, TRUE);

-- Insertar direcciones de envío
INSERT INTO direcciones_envio (usuario_id, alias, nombre_destinatario, telefono_contacto, calle, numero_exterior, colonia, ciudad, estado, codigo_postal, es_principal) VALUES
(1, 'Casa', 'Juan Pérez', '+52 55 1234 5678', 'Av. Insurgentes Sur', '1234', 'Del Valle', 'Ciudad de México', 'CDMX', '03100', TRUE),
(1, 'Oficina', 'Juan Pérez', '+52 55 1234 5678', 'Paseo de la Reforma', '500', 'Juárez', 'Ciudad de México', 'CDMX', '06600', FALSE),
(2, 'Casa', 'María González', '+52 55 2345 6789', 'Calle Madero', '45', 'Centro', 'Guadalajara', 'Jalisco', '44100', TRUE),
(3, 'Casa', 'Carlos Rodríguez', '+52 55 3456 7890', 'Av. Universidad', '789', 'Santa María', 'Monterrey', 'Nuevo León', '64650', TRUE);

-- Insertar métodos de pago de usuarios
INSERT INTO metodos_pago_usuarios (usuario_id, metodo_pago_id, alias, ultimos_4_digitos, nombre_titular, fecha_expiracion, es_principal) VALUES
(1, 1, 'Visa Principal', '4532', 'Juan Pérez', '2026-12-31', TRUE),
(1, 4, 'PayPal', NULL, 'Juan Pérez', NULL, FALSE),
(2, 2, 'Mastercard', '5412', 'María González', '2025-08-31', TRUE),
(3, 3, 'Débito Santander', '4152', 'Carlos Rodríguez', '2027-03-31', TRUE);

-- Insertar pedidos
INSERT INTO pedidos (numero_pedido, usuario_id, direccion_envio_id, metodo_pago_usuario_id, subtotal, descuento, impuestos, costo_envio, total, estado, fecha_pago, numero_guia, paqueteria) VALUES
('PED-2024-00001', 1, 1, 1, 11499.00, 1500.00, 1839.84, 199.00, 11037.84, 'entregado', '2024-11-15 14:30:00', 'FEDEX123456789', 'FedEx'),
('PED-2024-00002', 2, 3, 3, 5999.00, 0.00, 959.84, 149.00, 7107.84, 'en_transito', '2024-12-10 10:15:00', 'DHL987654321', 'DHL'),
('PED-2024-00003', 1, 1, 1, 2499.00, 300.00, 351.84, 99.00, 2649.84, 'procesando', '2024-12-13 16:45:00', NULL, NULL),
('PED-2024-00004', 3, 4, 4, 27999.00, 2000.00, 4159.84, 0.00, 30158.84, 'pagado', '2024-12-14 09:20:00', NULL, NULL);

-- Insertar detalles de pedidos
INSERT INTO detalles_pedidos (pedido_id, producto_id, cantidad, precio_unitario, descuento_unitario, subtotal, impuestos, total, nombre_producto, sku_producto) VALUES
(1, 1, 1, 12999.00, 1500.00, 11499.00, 1839.84, 13338.84, 'Laptop HP Pavilion 15', 'COMP-LAP-001'),
(2, 5, 1, 5999.00, 0.00, 5999.00, 959.84, 6958.84, 'AirPods Pro 2da Gen', 'AUDIO-AUR-001'),
(3, 6, 1, 2499.00, 300.00, 2199.00, 351.84, 2550.84, 'JBL Flip 6', 'AUDIO-BOC-001'),
(4, 3, 1, 27999.00, 2000.00, 25999.00, 4159.84, 30158.84, 'iPhone 14 Pro', 'PHONE-SM-001');

-- Insertar reseñas
INSERT INTO resenas (producto_id, usuario_id, pedido_id, calificacion, titulo, comentario, verificada, util_positivo, util_negativo) VALUES
(1, 1, 1, 5, 'Excelente laptop para trabajo', 'La laptop llegó en perfecto estado. Es rápida y cumple perfectamente para trabajo de oficina y programación ligera. La batería dura todo el día.', TRUE, 15, 2),
(1, 2, NULL, 4, 'Buena relación calidad-precio', 'Es una buena laptop por el precio. La pantalla es nítida aunque los parlantes podrían ser mejores.', FALSE, 8, 1),
(5, 2, 2, 5, '¡Los mejores audífonos!', 'La cancelación de ruido es impresionante. Perfectos para trabajar desde casa o viajar.', TRUE, 22, 0),
(6, 1, 3, 4, 'Buena bocina portátil', 'Sonido potente y clara. Es resistente al agua como prometen. Solo le falta un poco más de graves.', TRUE, 10, 3);

-- ============================================================================
-- CONSULTAS ÚTILES PARA EL SISTEMA
-- ============================================================================

-- Vista: Productos con información completa
CREATE OR REPLACE VIEW vista_productos_completos AS
SELECT 
    p.id,
    p.sku,
    p.nombre,
    p.descripcion_corta,
    c.nombre AS categoria,
    p.precio,
    p.precio_oferta,
    COALESCE(p.precio_oferta, p.precio) AS precio_final,
    CASE 
        WHEN p.precio_oferta IS NOT NULL 
        THEN ROUND(((p.precio - p.precio_oferta) / p.precio) * 100, 2)
        ELSE 0
    END AS porcentaje_descuento,
    p.stock,
    p.marca,
    p.modelo,
    p.activo,
    p.destacado,
    COALESCE(AVG(r.calificacion), 0) AS calificacion_promedio,
    COUNT(DISTINCT r.id) AS total_resenas,
    p.fecha_creacion
FROM productos p
LEFT JOIN categorias c ON p.categoria_id = c.id
LEFT JOIN resenas r ON p.id = r.producto_id AND r.visible = TRUE
GROUP BY p.id;

-- Vista: Pedidos con información completa
CREATE OR REPLACE VIEW vista_pedidos_completos AS
SELECT 
    pe.id,
    pe.numero_pedido,
    CONCAT(u.nombre, ' ', u.apellido) AS cliente,
    u.email AS email_cliente,
    pe.total,
    pe.estado,
    pe.numero_guia,
    pe.paqueteria,
    COUNT(dp.id) AS total_productos,
    SUM(dp.cantidad) AS total_articulos,
    CONCAT(de.calle, ' ', de.numero_exterior, ', ', de.colonia, ', ', de.ciudad) AS direccion_envio,
    pe.fecha_pedido,
    pe.fecha_entrega_estimada
FROM pedidos pe
JOIN usuarios u ON pe.usuario_id = u.id
JOIN direcciones_envio de ON pe.direccion_envio_id = de.id
LEFT JOIN detalles_pedidos dp ON pe.id = dp.pedido_id
GROUP BY pe.id;

-- Vista: Top productos más vendidos
CREATE OR REPLACE VIEW vista_productos_mas_vendidos AS
SELECT 
    p.id,
    p.sku,
    p.nombre,
    p.marca,
    p.precio,
    SUM(dp.cantidad) AS total_vendido,
    SUM(dp.total) AS ingresos_totales,
    COUNT(DISTINCT dp.pedido_id) AS numero_pedidos
FROM productos p
JOIN detalles_pedidos dp ON p.id = dp.producto_id
JOIN pedidos pe ON dp.pedido_id = pe.id
WHERE pe.estado NOT IN ('cancelado', 'reembolsado')
GROUP BY p.id
ORDER BY total_vendido DESC;

-- ============================================================================
-- CONSULTAS DE EJEMPLO
-- ============================================================================

-- Consulta 1: Listado de productos con stock bajo
SELECT 
    sku,
    nombre,
    marca,
    stock,
    stock_minimo,
    (stock_minimo - stock) AS unidades_faltantes
FROM productos
WHERE stock < stock_minimo
    AND activo = TRUE
ORDER BY unidades_faltantes DESC;

-- Consulta 2: Historial de compras de un usuario
SELECT 
    pe.numero_pedido,
    pe.fecha_pedido,
    pe.estado,
    pe.total,
    GROUP_CONCAT(
        CONCAT(dp.cantidad, 'x ', dp.nombre_producto) 
        SEPARATOR ', '
    ) AS productos
FROM pedidos pe
JOIN detalles_pedidos dp ON pe.id = dp.pedido_id
WHERE pe.usuario_id = 1
GROUP BY pe.id
ORDER BY pe.fecha_pedido DESC;

-- Consulta 3: Reporte de ventas por categoría
SELECT 
    c.nombre AS categoria,
    COUNT(DISTINCT p.id) AS productos_activos,
    COUNT(DISTINCT dp.pedido_id) AS pedidos,
    SUM(dp.cantidad) AS unidades_vendidas,
    SUM(dp.total) AS ingresos_totales,
    AVG(dp.precio_unitario) AS precio_promedio
FROM categorias c
JOIN productos p ON c.id = p.categoria_id
LEFT JOIN detalles_pedidos dp ON p.id = dp.producto_id
LEFT JOIN pedidos pe ON dp.pedido_id = pe.id 
    AND pe.estado NOT IN ('cancelado', 'reembolsado')
GROUP BY c.id
ORDER BY ingresos_totales DESC;

-- Consulta 4: Productos mejor calificados
SELECT 
    p.nombre,
    p.marca,
    p.precio,
    AVG(r.calificacion) AS calificacion_promedio,
    COUNT(r.id) AS total_resenas,
    SUM(CASE WHEN r.verificada = TRUE THEN 1 ELSE 0 END) AS resenas_verificadas
FROM productos p
JOIN resenas r ON p.id = r.producto_id
WHERE r.visible = TRUE
    AND p.activo = TRUE
GROUP BY p.id
HAVING total_resenas >= 3
ORDER BY calificacion_promedio DESC, total_resenas DESC
LIMIT 10;

-- Consulta 5: Análisis de métodos de pago más utilizados
SELECT 
    mp.nombre AS metodo_pago,
    COUNT(DISTINCT pe.id) AS total_pedidos,
    SUM(pe.total) AS monto_total,
    AVG(pe.total) AS ticket_promedio,
    mp.comision_porcentaje,
    SUM(pe.total * mp.comision_porcentaje / 100) AS comisiones_totales
FROM pedidos pe
JOIN metodos_pago_usuarios mpu ON pe.metodo_pago_usuario_id = mpu.id
JOIN metodos_pago mp ON mpu.metodo_pago_id = mp.id
WHERE pe.estado NOT IN ('cancelado', 'reembolsado')
GROUP BY mp.id
ORDER BY total_pedidos DESC;

-- ============================================================================
-- FIN DEL SCRIPT
-- ============================================================================

-- Para verificar que todo se creó correctamente:
SHOW TABLES;

SELECT 'Base de datos e-commerce creada exitosamente!' AS Mensaje;