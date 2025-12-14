# Sistema de E-Commerce - Base de Datos

Esquema completo de base de datos para un sistema de comercio electrónico normalizado en **Tercera Forma Normal (3NF)**.

## 📋 Tabla de Contenidos

1. [Características del Sistema](#características-del-sistema)
2. [Instalación en Windows](#instalación-en-windows)
3. [Ejecución en Visual Studio Code](#ejecución-en-visual-studio-code)
4. [Estructura de la Base de Datos](#estructura-de-la-base-de-datos)
5. [Consultas de Ejemplo](#consultas-de-ejemplo)

---

## ✨ Características del Sistema

### Tablas Principales:
- **Usuarios**: Gestión de clientes registrados
- **Productos**: Catálogo de productos con SKU, stock, precios
- **Categorías**: Estructura jerárquica de categorías
- **Pedidos**: Gestión completa de órdenes de compra
- **Detalles de Pedidos**: Líneas de productos por pedido
- **Direcciones de Envío**: Múltiples direcciones por usuario
- **Métodos de Pago**: Catálogo de formas de pago
- **Métodos de Pago por Usuario**: Tarjetas/métodos guardados
- **Reseñas**: Calificaciones y comentarios de productos

### Características Técnicas:
✅ Normalizada en 3NF (Tercera Forma Normal)
✅ Integridad referencial con Foreign Keys
✅ Índices optimizados para búsquedas rápidas
✅ Validaciones con CHECK constraints
✅ Timestamps automáticos
✅ Vistas predefinidas para reportes
✅ Datos de ejemplo incluidos

---

## 🖥️ Instalación en Windows

### Opción 1: MySQL (Recomendado)

#### Paso 1: Descargar MySQL

1. Ve a: https://dev.mysql.com/downloads/installer/
2. Descarga **MySQL Installer** (el archivo Community más grande, ~400MB)
3. Ejecuta el instalador

#### Paso 2: Configurar la Instalación

Durante la instalación, selecciona:
- ✅ MySQL Server 8.0 (o la versión más reciente)
- ✅ MySQL Workbench (interfaz gráfica)
- ✅ MySQL Shell (opcional, pero recomendado)

Configuración importante:
- **Config Type**: Development Computer
- **Port**: 3306 (default)
- **Root Password**: Crea una contraseña segura y **anótala**
- **Windows Service**: Sí, iniciar al arrancar Windows

#### Paso 3: Agregar MySQL al PATH

1. Presiona `Win + R` y escribe: `sysdm.cpl`
2. Ve a la pestaña **"Opciones avanzadas"**
3. Haz clic en **"Variables de entorno"**
4. En "Variables del sistema", busca **Path** y haz clic en **Editar**
5. Haz clic en **Nuevo** y agrega:
   ```
   C:\Program Files\MySQL\MySQL Server 8.0\bin
   ```
6. Haz clic en **Aceptar** en todas las ventanas
7. **IMPORTANTE**: Reinicia Visual Studio Code completamente

#### Paso 4: Verificar Instalación

Abre una nueva terminal de PowerShell o CMD y ejecuta:
```bash
mysql --version
```

Deberías ver algo como: `mysql  Ver 8.0.35 for Win64`

---

## 🚀 Ejecución en Visual Studio Code

### Método 1: Desde la Terminal Integrada (Más rápido)

#### 1. Abrir VS Code

- Abre la carpeta donde guardaste el archivo `ecommerce_schema.sql`
- Presiona `Ctrl + Ñ` para abrir la terminal integrada

#### 2. Conectar a MySQL

```bash
mysql -u root -p
```

Te pedirá la contraseña que configuraste durante la instalación.

#### 3. Ejecutar el Archivo SQL

Una vez dentro de MySQL, ejecuta:

```sql
source ecommerce_schema.sql
```

O si prefieres ejecutar desde fuera de MySQL:

```bash
mysql -u root -p < ecommerce_schema.sql
```

#### 4. Verificar la Instalación

```bash
mysql -u root -p
```

Dentro de MySQL:
```sql
USE ecommerce_system;
SHOW TABLES;
```

Deberías ver 9 tablas:
```
+-----------------------------+
| Tables_in_ecommerce_system  |
+-----------------------------+
| categorias                  |
| detalles_pedidos            |
| direcciones_envio           |
| metodos_pago                |
| metodos_pago_usuarios       |
| pedidos                     |
| productos                   |
| resenas                     |
| usuarios                    |
+-----------------------------+
```

---

### Método 2: Usar Extensión SQLTools (Recomendado para desarrollo)

#### 1. Instalar Extensiones

En VS Code, instala:
1. **SQLTools** (por Matheus Teixeira)
2. **SQLTools MySQL/MariaDB**

#### 2. Configurar Conexión

1. Haz clic en el ícono de SQLTools en la barra lateral (ícono de base de datos)
2. Haz clic en "Add New Connection"
3. Selecciona **MySQL**
4. Configura:
   ```
   Connection name: MySQL Local
   Server: localhost
   Port: 3306
   Database: ecommerce_system (déjalo vacío primero)
   Username: root
   Password: tu_contraseña
   ```
5. Haz clic en "Save Connection"
6. Haz clic en "Connect Now"

#### 3. Ejecutar el Script

1. Abre el archivo `ecommerce_schema.sql`
2. Haz clic derecho en cualquier parte del código
3. Selecciona **"Run on active connection"**
4. O presiona `Ctrl + E` y luego `Ctrl + E`

#### 4. Explorar la Base de Datos

Desde el panel de SQLTools puedes:
- Ver todas las tablas
- Explorar la estructura
- Ejecutar consultas
- Ver datos

---

### Método 3: MySQL Workbench (Interfaz Gráfica)

#### 1. Abrir MySQL Workbench

- Busca "MySQL Workbench" en el menú de Windows
- Ábrelo

#### 2. Conectar

- Haz clic en la conexión "Local instance MySQL80"
- Ingresa tu contraseña

#### 3. Ejecutar el Script

1. Ve a **File → Open SQL Script**
2. Selecciona `ecommerce_schema.sql`
3. Haz clic en el ícono del rayo ⚡ (Execute)
4. O presiona `Ctrl + Shift + Enter`

---

## 📊 Estructura de la Base de Datos

### Diagrama de Relaciones (Simplificado)

```
USUARIOS (1) ──→ (N) DIRECCIONES_ENVIO
    │
    └──→ (N) METODOS_PAGO_USUARIOS ──→ (1) METODOS_PAGO
    │
    └──→ (N) PEDIDOS ──→ (N) DETALLES_PEDIDOS ──→ (1) PRODUCTOS
    │                                                    │
    └──→ (N) RESENAS ─────────────────────────────────→ ┘
                                                         │
                                                         └──→ (1) CATEGORIAS
```

### Descripción de Tablas

| Tabla | Descripción | Registros Ejemplo |
|-------|-------------|-------------------|
| **usuarios** | Clientes registrados | 4 usuarios |
| **categorias** | Categorías de productos (jerárquicas) | 10 categorías |
| **productos** | Catálogo de productos | 10 productos |
| **direcciones_envio** | Direcciones de entrega | 4 direcciones |
| **metodos_pago** | Catálogo de formas de pago | 6 métodos |
| **metodos_pago_usuarios** | Tarjetas guardadas por usuario | 4 registros |
| **pedidos** | Órdenes de compra | 4 pedidos |
| **detalles_pedidos** | Productos en cada pedido | 4 líneas |
| **resenas** | Calificaciones de productos | 4 reseñas |

---

## 🔍 Consultas de Ejemplo

### 1. Ver Todos los Productos con su Categoría

```sql
USE ecommerce_system;

SELECT 
    p.sku,
    p.nombre,
    p.marca,
    c.nombre AS categoria,
    p.precio,
    p.precio_oferta,
    p.stock
FROM productos p
LEFT JOIN categorias c ON p.categoria_id = c.id
WHERE p.activo = TRUE
ORDER BY p.nombre;
```

### 2. Productos con Descuento Activo

```sql
SELECT 
    nombre,
    marca,
    precio AS precio_original,
    precio_oferta,
    ROUND((precio - precio_oferta) / precio * 100, 2) AS porcentaje_descuento,
    stock
FROM productos
WHERE precio_oferta IS NOT NULL
    AND activo = TRUE
ORDER BY porcentaje_descuento DESC;
```

### 3. Historial de Pedidos de un Cliente

```sql
SELECT 
    pe.numero_pedido,
    pe.fecha_pedido,
    pe.estado,
    pe.total,
    GROUP_CONCAT(
        CONCAT(dp.cantidad, 'x ', dp.nombre_producto, ' ($', dp.precio_unitario, ')') 
        SEPARATOR ' | '
    ) AS productos
FROM pedidos pe
JOIN usuarios u ON pe.usuario_id = u.id
JOIN detalles_pedidos dp ON pe.id = dp.pedido_id
WHERE u.email = 'juan.perez@email.com'
GROUP BY pe.id
ORDER BY pe.fecha_pedido DESC;
```

### 4. Top 5 Productos Más Vendidos

```sql
SELECT 
    p.nombre,
    p.marca,
    p.precio,
    SUM(dp.cantidad) AS total_vendido,
    COUNT(DISTINCT dp.pedido_id) AS numero_pedidos,
    SUM(dp.total) AS ingresos_generados
FROM productos p
JOIN detalles_pedidos dp ON p.id = dp.producto_id
JOIN pedidos pe ON dp.pedido_id = pe.id
WHERE pe.estado NOT IN ('cancelado', 'reembolsado')
GROUP BY p.id
ORDER BY total_vendido DESC
LIMIT 5;
```

### 5. Productos con Mejor Calificación

```sql
SELECT 
    p.nombre,
    p.marca,
    AVG(r.calificacion) AS calificacion_promedio,
    COUNT(r.id) AS total_resenas,
    SUM(CASE WHEN r.verificada = TRUE THEN 1 ELSE 0 END) AS resenas_verificadas
FROM productos p
JOIN resenas r ON p.id = r.producto_id
WHERE r.visible = TRUE
GROUP BY p.id
HAVING total_resenas >= 2
ORDER BY calificacion_promedio DESC, total_resenas DESC;
```

### 6. Inventario con Stock Bajo

```sql
SELECT 
    sku,
    nombre,
    marca,
    stock,
    stock_minimo,
    (stock_minimo - stock) AS unidades_faltantes,
    CASE 
        WHEN stock = 0 THEN 'SIN STOCK'
        WHEN stock < stock_minimo THEN 'CRÍTICO'
        ELSE 'OK'
    END AS estado_inventario
FROM productos
WHERE stock <= stock_minimo
    AND activo = TRUE
ORDER BY unidades_faltantes DESC;
```

### 7. Reporte de Ventas por Categoría

```sql
SELECT 
    c.nombre AS categoria,
    COUNT(DISTINCT p.id) AS productos_activos,
    COUNT(DISTINCT dp.pedido_id) AS pedidos_realizados,
    SUM(dp.cantidad) AS unidades_vendidas,
    CONCAT('$', FORMAT(SUM(dp.total), 2)) AS ingresos_totales,
    CONCAT('$', FORMAT(AVG(dp.precio_unitario), 2)) AS precio_promedio
FROM categorias c
JOIN productos p ON c.id = p.categoria_id
LEFT JOIN detalles_pedidos dp ON p.id = dp.producto_id
LEFT JOIN pedidos pe ON dp.pedido_id = pe.id 
    AND pe.estado NOT IN ('cancelado', 'reembolsado')
WHERE c.categoria_padre_id IS NOT NULL  -- Solo subcategorías
GROUP BY c.id
ORDER BY SUM(dp.total) DESC;
```

### 8. Análisis de Clientes Más Activos

```sql
SELECT 
    CONCAT(u.nombre, ' ', u.apellido) AS cliente,
    u.email,
    COUNT(DISTINCT pe.id) AS total_pedidos,
    SUM(pe.total) AS gasto_total,
    AVG(pe.total) AS ticket_promedio,
    MAX(pe.fecha_pedido) AS ultima_compra
FROM usuarios u
JOIN pedidos pe ON u.id = pe.usuario_id
WHERE pe.estado NOT IN ('cancelado')
GROUP BY u.id
ORDER BY gasto_total DESC;
```

---

## 🎯 Consultas con las Vistas Predefinidas

El sistema incluye 3 vistas que simplifican consultas complejas:

### Vista: Productos Completos

```sql
SELECT * FROM vista_productos_completos
WHERE activo = TRUE
ORDER BY calificacion_promedio DESC
LIMIT 10;
```

### Vista: Pedidos Completos

```sql
SELECT * FROM vista_pedidos_completos
WHERE estado IN ('procesando', 'enviado')
ORDER BY fecha_pedido DESC;
```

### Vista: Top Productos Más Vendidos

```sql
SELECT * FROM vista_productos_mas_vendidos
LIMIT 20;
```

---

## 🔧 Comandos Útiles de MySQL

### Comandos Básicos

```sql
-- Ver bases de datos
SHOW DATABASES;

-- Seleccionar base de datos
USE ecommerce_system;

-- Ver tablas
SHOW TABLES;

-- Ver estructura de una tabla
DESCRIBE productos;
-- o
SHOW CREATE TABLE productos;

-- Ver índices de una tabla
SHOW INDEX FROM productos;

-- Ver vistas
SHOW FULL TABLES WHERE table_type = 'VIEW';
```

### Gestión de Datos

```sql
-- Contar registros
SELECT COUNT(*) FROM productos;

-- Ver primeros 10 productos
SELECT * FROM productos LIMIT 10;

-- Buscar productos
SELECT * FROM productos 
WHERE nombre LIKE '%laptop%' 
   OR descripcion_corta LIKE '%laptop%';

-- Ver pedidos recientes
SELECT * FROM pedidos 
ORDER BY fecha_pedido DESC 
LIMIT 5;
```

### Comandos de Terminal MySQL

```bash
# Conectar a MySQL
mysql -u root -p

# Ejecutar script SQL
mysql -u root -p < ecommerce_schema.sql

# Ejecutar SQL y exportar resultados
mysql -u root -p ecommerce_system -e "SELECT * FROM productos" > productos.txt

# Crear respaldo de la base de datos
mysqldump -u root -p ecommerce_system > backup_ecommerce.sql

# Restaurar desde respaldo
mysql -u root -p ecommerce_system < backup_ecommerce.sql

# Salir de MySQL
exit;
# o
quit;
# o
\q
```

---

## 🐛 Solución de Problemas Comunes

### Error: "mysql no se reconoce como comando"

**Solución:**
1. Verifica que MySQL esté en el PATH (ver Paso 3 de instalación)
2. Reinicia completamente VS Code
3. Abre una nueva terminal

### Error: "Access denied for user 'root'@'localhost'"

**Solución:**
- Verifica que estás usando la contraseña correcta
- Prueba: `mysql -u root -p` y escribe la contraseña cuando te la pida

### Error: "Can't connect to MySQL server on 'localhost'"

**Solución:**
1. Verifica que MySQL esté corriendo:
   - Abre "Servicios" (services.msc)
   - Busca "MySQL80"
   - Debe estar "En ejecución"
2. Si no está corriendo, haz clic derecho → Iniciar

### Error al ejecutar el script: "Database exists"

**Solución:**
El script ya se ejecutó antes. Para recrear la base de datos:

```sql
DROP DATABASE IF EXISTS ecommerce_system;
source ecommerce_schema.sql
```

---

## 📚 Recursos Adicionales

### Documentación Oficial
- [MySQL Documentation](https://dev.mysql.com/doc/)
- [MySQL Tutorial](https://www.mysqltutorial.org/)

### Extensiones Recomendadas para VS Code
- **SQLTools** - Gestión de bases de datos
- **MySQL Syntax** - Resaltado de sintaxis mejorado
- **Database Client** - Cliente visual de BD

### Herramientas Gráficas
- **MySQL Workbench** - Incluida con MySQL
- **DBeaver** - Cliente universal gratuito
- **HeidiSQL** - Ligero y potente

---

## 💡 Próximos Pasos

1. **Explora los datos de ejemplo**
   ```sql
   SELECT * FROM productos;
   SELECT * FROM pedidos;
   ```

2. **Modifica los datos**
   ```sql
   UPDATE productos 
   SET precio_oferta = precio * 0.8 
   WHERE categoria_id = 1;
   ```

3. **Agrega tus propios productos**
   ```sql
   INSERT INTO productos (sku, nombre, categoria_id, precio, costo, stock)
   VALUES ('TU-SKU-001', 'Tu Producto', 1, 999.00, 500.00, 10);
   ```

4. **Crea tus propias consultas y reportes**

---

## 📝 Notas Importantes

- ⚠️ **Seguridad**: Los passwords en los datos de ejemplo son solo hashes simulados. En producción, usa bcrypt o Argon2.
- 🔒 **Tokens de pago**: Nunca almacenes datos reales de tarjetas. Usa servicios como Stripe, PayPal, o Conekta.
- 📊 **Performance**: Los índices están optimizados para consultas comunes, pero ajústalos según tus necesidades.
- 🔄 **Respaldos**: Realiza backups periódicos de tu base de datos.

---

## ✅ Checklist de Verificación

Después de ejecutar el script, verifica:

- [ ] 9 tablas creadas correctamente
- [ ] 3 vistas creadas (vista_productos_completos, vista_pedidos_completos, vista_productos_mas_vendidos)
- [ ] Datos de ejemplo insertados (4 usuarios, 10 productos, 4 pedidos)
- [ ] Foreign keys configuradas
- [ ] Índices creados
- [ ] Consultas de ejemplo funcionan correctamente

---

**¿Necesitas ayuda?** Revisa la sección de "Solución de Problemas" o consulta la documentación oficial de MySQL.

**¡Feliz codificación! 🚀**