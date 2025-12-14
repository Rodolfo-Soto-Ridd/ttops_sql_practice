# Guía Rápida - Instalación MySQL en Windows + VS Code

## 🚀 Inicio Rápido (15 minutos)

### Paso 1: Descargar MySQL (5 min)

1. Abre: https://dev.mysql.com/downloads/installer/
2. Descarga: **mysql-installer-community-8.0.XX.X.msi** (el archivo ~400MB)
3. Ejecuta el instalador

### Paso 2: Instalar MySQL (5 min)

1. **Tipo de instalación**: Selecciona "Developer Default"
2. **Check Requirements**: Haz clic en "Execute" para instalar dependencias
3. **Installation**: Haz clic en "Execute" para instalar
4. **Product Configuration**:
   - Config Type: **Development Computer**
   - Port: **3306** (default)
   - Root Password: **Crea una contraseña y ANÓTALA** 📝
   - MySQL User: Deja "root" como está
5. **Windows Service**: 
   - ✅ Marcar "Start MySQL Server at System Startup"
   - Service Name: **MySQL80**
6. **Apply Configuration**: Haz clic en "Execute"
7. Finalizar instalación

### Paso 3: Configurar PATH de Windows (2 min)

```powershell
# Opción A: Comando rápido (Ejecutar como Administrador)
# Abre PowerShell como Administrador y ejecuta:
setx /M PATH "%PATH%;C:\Program Files\MySQL\MySQL Server 8.0\bin"
```

**O manualmente:**

1. Presiona `Win + R` → escribe `sysdm.cpl` → Enter
2. Pestaña "Opciones avanzadas" → "Variables de entorno"
3. En "Variables del sistema" → Selecciona "Path" → "Editar"
4. Clic en "Nuevo" → Pega: `C:\Program Files\MySQL\MySQL Server 8.0\bin`
5. Aceptar todo
6. **REINICIA VS Code**

### Paso 4: Verificar Instalación (1 min)

Abre una nueva terminal (PowerShell o CMD) y ejecuta:

```powershell
mysql --version
```

✅ Deberías ver: `mysql  Ver 8.0.35 for Win64`

### Paso 5: Ejecutar el Script de E-Commerce (2 min)

#### Opción A: Desde la terminal

```bash
# 1. Conectar a MySQL
mysql -u root -p
# (Ingresa tu contraseña cuando te la pida)

# 2. Dentro de MySQL, ejecutar:
source C:/ruta/completa/a/ecommerce_schema.sql
```

#### Opción B: Ejecutar directamente

```bash
mysql -u root -p < ecommerce_schema.sql
```

#### Opción C: MySQL Workbench (Interfaz gráfica)

1. Abre MySQL Workbench
2. Conecta a "Local instance MySQL80"
3. File → Open SQL Script → Selecciona `ecommerce_schema.sql`
4. Presiona el botón ⚡ o `Ctrl + Shift + Enter`

---

## 🎯 Verificación Rápida

Ejecuta en MySQL:

```sql
-- Conectar
mysql -u root -p

-- Dentro de MySQL:
USE ecommerce_system;
SHOW TABLES;
SELECT COUNT(*) FROM productos;
SELECT COUNT(*) FROM pedidos;
```

✅ **Resultado esperado:**
- 9 tablas
- 10 productos
- 4 pedidos

---

## 🔧 Extensión para VS Code (Opcional pero Recomendado)

### Instalar SQLTools

1. En VS Code: `Ctrl + Shift + X`
2. Buscar: **SQLTools**
3. Instalar: 
   - "SQLTools" (por Matheus Teixeira)
   - "SQLTools MySQL/MariaDB"

### Configurar Conexión

1. Clic en ícono SQLTools (barra lateral)
2. "Add New Connection" → MySQL
3. Configurar:
   ```
   Name: MySQL Local
   Server: localhost
   Port: 3306
   Database: ecommerce_system
   Username: root
   Password: (tu contraseña)
   ```
4. "Test Connection" → "Save Connection"

### Usar SQLTools

- Abrir `ecommerce_schema.sql`
- Clic derecho → "Run on active connection"
- O presionar: `Ctrl + E`, `Ctrl + E`

---

## ❌ Problemas Comunes

### "mysql no se reconoce"

**Causa**: PATH no configurado o VS Code no reiniciado

**Solución**:
```powershell
# Verificar que existe:
dir "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"

# Si existe, reinicia VS Code completamente
```

### "Access denied"

**Causa**: Contraseña incorrecta

**Solución**:
```bash
# Prueba con:
mysql -u root -p
# Escribe la contraseña cuidadosamente
```

### "Can't connect to server"

**Causa**: MySQL no está corriendo

**Solución**:
1. Presiona `Win + R` → escribe `services.msc`
2. Busca "MySQL80"
3. Si está detenido: clic derecho → "Iniciar"

### Script falla con errores

**Causa**: Base de datos ya existe

**Solución**:
```sql
-- Eliminar y recrear:
DROP DATABASE IF EXISTS ecommerce_system;
source ecommerce_schema.sql
```

---

## 📝 Comandos Más Usados

```bash
# Conectar a MySQL
mysql -u root -p

# Ejecutar script SQL
mysql -u root -p < archivo.sql

# Ver bases de datos
mysql -u root -p -e "SHOW DATABASES;"

# Backup
mysqldump -u root -p ecommerce_system > backup.sql

# Restaurar backup
mysql -u root -p ecommerce_system < backup.sql

# Salir de MySQL
exit
```

---

## 🎓 Próximos Pasos

1. **Explora los datos**:
   ```sql
   USE ecommerce_system;
   SELECT * FROM productos LIMIT 5;
   ```

2. **Prueba las consultas del README.md**

3. **Modifica y experimenta**:
   ```sql
   UPDATE productos SET precio = precio * 0.9 WHERE marca = 'Apple';
   ```

4. **Aprende más SQL**:
   - https://www.mysqltutorial.org/
   - https://www.w3schools.com/sql/

---

## ✅ Todo Listo!

Si llegaste hasta aquí y:
- ✅ `mysql --version` funciona
- ✅ Puedes conectarte con `mysql -u root -p`
- ✅ El script se ejecutó sin errores
- ✅ Ves 9 tablas con `SHOW TABLES;`

**¡Estás listo para trabajar con la base de datos! 🎉**

---

## 🆘 Ayuda Adicional

**Documentación**:
- MySQL: https://dev.mysql.com/doc/
- VS Code: https://code.visualstudio.com/docs

**Videos Tutorial** (YouTube):
- "Install MySQL on Windows"
- "MySQL Workbench Tutorial"
- "VS Code SQLTools Extension"

**Comunidades**:
- Stack Overflow (tag: mysql)
- Reddit: r/mysql
- Discord: MySQL Community

---

**Última actualización**: Diciembre 2024
**Versión**: MySQL 8.0+ | VS Code 1.85+