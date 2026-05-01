# 📊 Instrucciones para Ejecutar Subconsultas - MercaFacil

## ✅ Métodos para ejecutar las consultas

### OPCIÓN 1: Usar cliente MySQL directamente (Recomendado)
1. Abre **MySQL Workbench**, **DBeaver**, o cualquier cliente MySQL
2. Conéctate a tu base de datos con:
   - Host: `localhost`
   - Usuario: `root`
   - Puerto: `3306`
   - Base de datos: `MercaFacil`

3. Abre el archivo: **EjecutarConsultasMySQL.sql**
4. Ejecuta cada consulta haciendo clic en "Execute" o presionando `Ctrl+Enter`

---

### OPCIÓN 2: Usar script batch (Windows)
1. Abre **Command Prompt** (Cmd)
2. Navega a: `C:\Users\isabe\OneDrive\Desktop\Merca_facil.SQL\Scripts\`
3. Escribe: `ejecutar_consultas.bat`
4. Presiona Enter

**ANTES de ejecutar, edita el archivo y reemplaza:**
```
set DB_PASSWORD=your_password
```
Con tu contraseña real de MySQL.

---

### OPCIÓN 3: Usar script bash (Linux/Mac)
1. Abre **Terminal**
2. Navega a: `~/Desktop/Merca_facil.SQL/Scripts/`
3. Dale permisos: `chmod +x ejecutar_consultas.sh`
4. Ejecuta: `./ejecutar_consultas.sh`

**ANTES de ejecutar, edita el archivo y reemplaza:**
```
DB_PASSWORD="your_password"
```
Con tu contraseña real de MySQL.

---

### OPCIÓN 4: Ejecutar consultas individuales desde terminal
```bash
# Conectarse a MySQL
mysql -u root -p -D MercaFacil

# Dentro de MySQL, ejecuta una consulta:
SELECT 
    (SELECT COUNT(*) FROM Cliente) AS total_clientes,
    (SELECT COUNT(*) FROM Producto) AS total_productos;
```

---

## 📋 Consultas Incluidas

| # | Nombre | Descripción |
|---|--------|-----------|
| 1 | Dashboard General | Resumen de clientes, productos, almacenes y ventas |
| 2 | Top 10 Productos | Productos más vendidos en últimos 3 meses |
| 3 | Clientes Activos | Top 15 clientes por gasto en último mes |
| 4 | Inventario | Análisis de stock por almacén |
| 5 | Proveedores | Top 10 proveedores por monto de compra |
| 6 | Segmentación | Clasificación de clientes (VIP, Regular, etc) |
| 7 | Reorden | Productos por debajo de stock mínimo |
| 8 | Tendencias | Ventas por mes (últimos 12 meses) |
| 9 | Correlacionada | Ventas vs promedio de almacén |
| 10 | KPIs | Resumen ejecutivo de indicadores |

---

## 🔧 Solución de Problemas

### ❌ Error: "Access denied for user"
**Solución:** Verifica tu contraseña en el script

### ❌ Error: "Unknown database 'MercaFacil'"
**Solución:** Asegúrate de haber creado la base de datos con las tablas maestras

### ❌ Error: "mysql not found"
**Solución:** Instala MySQL o agrega MySQL bin a tu PATH:
- Windows: `C:\Program Files\MySQL\MySQL Server 8.0\bin`
- macOS: `/usr/local/bin`

---

## 📝 Archivos Generados

- `EjecutarConsultasMySQL.sql` - Consultas para copiar/pegar
- `SubconsultasMySQL.sql` - Ejemplos de subconsultas
- `SubconsultasSQLServer.sql` - Ejemplos para SQL Server
- `SubconsultasPostgreSQL.sql` - Ejemplos para PostgreSQL
- `QueryNueva.sql` - Consultas INSERT/UPDATE/DELETE
- `ejecutar_consultas.bat` - Script automático (Windows)
- `ejecutar_consultas.sh` - Script automático (Linux/Mac)

---

## 💡 Tips Útiles

1. **Guardar resultados en CSV:**
   ```mysql
   SELECT * INTO OUTFILE '/tmp/resultados.csv' 
   FIELDS TERMINATED BY ',' 
   FROM Venta;
   ```

2. **Ver ejecución paso a paso:**
   ```bash
   mysql -u root -p -D MercaFacil --verbose < EjecutarConsultasMySQL.sql
   ```

3. **Exportar todas las consultas:**
   ```bash
   mysql -u root -p -D MercaFacil < EjecutarConsultasMySQL.sql > resultados.txt
   ```

---

## ✨ Próximos Pasos

- Modifica las fechas en las consultas según tus necesidades
- Crea vistas (VIEW) con estas consultas para acceso rápido
- Agenda estas consultas con `cron` (Linux) o `Task Scheduler` (Windows)
- Integra los resultados con dashboards como Tableau o Power BI

---

**Última actualización:** 30 de Abril de 2026
