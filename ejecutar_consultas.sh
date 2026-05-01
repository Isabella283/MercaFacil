#!/bin/bash

# =========================================================
# SCRIPT PARA EJECUTAR SUBCONSULTAS EN MYSQL
# MercaFacil Database
# =========================================================

# CONFIGURACIÓN DE CONEXIÓN
DB_HOST="localhost"
DB_USER="root"
DB_PASSWORD="your_password"  # Reemplaza con tu contraseña
DB_NAME="MercaFacil"
DB_PORT="3306"

echo "========================================="
echo "Ejecutando Consultas en MercaFacil"
echo "========================================="
echo ""

# CONSULTA 1: Dashboard General
echo "➤ CONSULTA 1: Dashboard General del Sistema"
echo "==========================================="
mysql -h $DB_HOST -u $DB_USER -p$DB_PASSWORD -P $DB_PORT $DB_NAME << 'EOF'
SELECT 
    (SELECT COUNT(*) FROM Cliente) AS total_clientes,
    (SELECT COUNT(*) FROM Producto) AS total_productos,
    (SELECT COUNT(*) FROM Almacen) AS total_almacenes,
    (SELECT SUM(total_venta) FROM Venta WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)) AS ventas_30_dias,
    (SELECT AVG(total_venta) FROM Venta WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)) AS ticket_promedio;
EOF
echo ""
echo ""

# CONSULTA 2: Top 10 Productos Más Vendidos
echo "➤ CONSULTA 2: Top 10 Productos Más Vendidos (Últimos 3 meses)"
echo "=============================================================="
mysql -h $DB_HOST -u $DB_USER -p$DB_PASSWORD -P $DB_PORT $DB_NAME << 'EOF'
SELECT 
    p.producto_id,
    p.nombre,
    p.codigo,
    SUM(dv.cantidad) AS total_vendido,
    COUNT(DISTINCT dv.venta_id) AS num_transacciones,
    ROUND(AVG(dv.precio_unitario), 2) AS precio_promedio
FROM Producto p
INNER JOIN DetalleVenta dv ON p.producto_id = dv.producto_id
WHERE dv.venta_id IN (
    SELECT venta_id 
    FROM Venta 
    WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 3 MONTH)
)
GROUP BY p.producto_id, p.codigo, p.nombre
ORDER BY total_vendido DESC
LIMIT 10;
EOF
echo ""
echo ""

# CONSULTA 3: Clientes Activos
echo "➤ CONSULTA 3: Top 15 Clientes Activos (Último Mes)"
echo "==================================================="
mysql -h $DB_HOST -u $DB_USER -p$DB_PASSWORD -P $DB_PORT $DB_NAME << 'EOF'
SELECT 
    c.cliente_id,
    c.nombre,
    c.tipo_cliente,
    (SELECT COUNT(*) FROM Venta WHERE cliente_id = c.cliente_id AND fecha >= DATE_SUB(CURDATE(), INTERVAL 1 MONTH)) AS compras_mes,
    (SELECT SUM(total_venta) FROM Venta WHERE cliente_id = c.cliente_id AND fecha >= DATE_SUB(CURDATE(), INTERVAL 1 MONTH)) AS gasto_mes,
    (SELECT MAX(fecha) FROM Venta WHERE cliente_id = c.cliente_id) AS ultima_compra
FROM Cliente c
WHERE EXISTS (
    SELECT 1 FROM Venta v 
    WHERE v.cliente_id = c.cliente_id 
    AND v.fecha >= DATE_SUB(CURDATE(), INTERVAL 1 MONTH)
)
ORDER BY gasto_mes DESC
LIMIT 15;
EOF
echo ""
echo ""

# CONSULTA 4: Análisis de Inventario
echo "➤ CONSULTA 4: Análisis de Inventario por Almacén"
echo "=================================================="
mysql -h $DB_HOST -u $DB_USER -p$DB_PASSWORD -P $DB_PORT $DB_NAME << 'EOF'
SELECT 
    a.almacen_id,
    a.nombre AS nombre_almacen,
    COUNT(i.inventario_id) AS total_productos,
    IFNULL(SUM(i.stock_actual), 0) AS stock_total,
    ROUND(IFNULL(AVG(CAST(i.stock_actual AS FLOAT)), 0), 2) AS stock_promedio,
    COUNT(CASE WHEN i.stock_actual = 0 THEN 1 END) AS productos_sin_stock
FROM Almacen a
LEFT JOIN Inventario i ON a.almacen_id = i.almacen_id
GROUP BY a.almacen_id, a.nombre
ORDER BY stock_total DESC;
EOF
echo ""
echo ""

# CONSULTA 5: Performance de Proveedores
echo "➤ CONSULTA 5: Top 10 Proveedores por Monto de Compra"
echo "====================================================="
mysql -h $DB_HOST -u $DB_USER -p$DB_PASSWORD -P $DB_PORT $DB_NAME << 'EOF'
SELECT 
    pr.proveedor_id,
    pr.nombre,
    (
        SELECT COUNT(DISTINCT compra_id) 
        FROM Compra 
        WHERE proveedor_id = pr.proveedor_id 
        AND fecha >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH)
    ) AS compras_semestre,
    (
        SELECT SUM(total_compra) 
        FROM Compra 
        WHERE proveedor_id = pr.proveedor_id 
        AND fecha >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH)
    ) AS monto_semestre,
    (
        SELECT MAX(fecha) FROM Compra 
        WHERE proveedor_id = pr.proveedor_id
    ) AS ultima_compra
FROM Proveedor pr
WHERE pr.estado = 'ACTIVO'
AND pr.proveedor_id IN (
    SELECT DISTINCT proveedor_id FROM Compra 
    WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 1 YEAR)
)
ORDER BY monto_semestre DESC
LIMIT 10;
EOF
echo ""
echo ""

echo "========================================="
echo "✅ Todas las consultas completadas"
echo "========================================="
