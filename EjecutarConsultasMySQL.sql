-- =========================================================
-- MERCA FACIL - EJECUTAR SUBCONSULTAS EN MYSQL
-- Script SQL para ejecutar directamente
-- =========================================================

-- Ejecuta las siguientes consultas una por una en tu cliente MySQL

-- PASO 1: Seleccionar la base de datos
USE MercaFacil;

-- ============================================================
-- CONSULTA 1: Dashboard General del Sistema
-- ============================================================
SELECT 
    (SELECT COUNT(*) FROM Cliente) AS total_clientes,
    (SELECT COUNT(*) FROM Producto) AS total_productos,
    (SELECT COUNT(*) FROM Almacen) AS total_almacenes,
    (SELECT SUM(total_venta) FROM Venta WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)) AS ventas_30_dias,
    (SELECT AVG(total_venta) FROM Venta WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)) AS ticket_promedio;

-- ============================================================
-- CONSULTA 2: Top 10 Productos Más Vendidos (Últimos 3 meses)
-- ============================================================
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

-- ============================================================
-- CONSULTA 3: Top 15 Clientes Activos (Último Mes)
-- ============================================================
SELECT 
    c.cliente_id,
    c.nombre,
    c.documento,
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

-- ============================================================
-- CONSULTA 4: Análisis de Inventario por Almacén
-- ============================================================
SELECT 
    a.almacen_id,
    a.nombre AS nombre_almacen,
    COUNT(i.inventario_id) AS total_productos,
    IFNULL(SUM(i.stock_actual), 0) AS stock_total,
    ROUND(IFNULL(AVG(CAST(i.stock_actual AS FLOAT)), 0), 2) AS stock_promedio,
    COUNT(CASE WHEN i.stock_actual = 0 THEN 1 END) AS productos_sin_stock,
    SUM(CASE WHEN i.stock_actual < (SELECT stock_minimo FROM Producto WHERE producto_id = i.producto_id) THEN 1 ELSE 0 END) AS bajo_stock
FROM Almacen a
LEFT JOIN Inventario i ON a.almacen_id = i.almacen_id
GROUP BY a.almacen_id, a.nombre
ORDER BY stock_total DESC;

-- ============================================================
-- CONSULTA 5: Top 10 Proveedores por Monto de Compra
-- ============================================================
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
    ) AS ultima_compra,
    (
        SELECT COUNT(DISTINCT producto_id) 
        FROM DetalleCompra dc
        WHERE dc.compra_id IN (
            SELECT compra_id FROM Compra WHERE proveedor_id = pr.proveedor_id
        )
    ) AS variedad_productos
FROM Proveedor pr
WHERE pr.estado = 'ACTIVO'
AND pr.proveedor_id IN (
    SELECT DISTINCT proveedor_id FROM Compra 
    WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 1 YEAR)
)
ORDER BY monto_semestre DESC
LIMIT 10;

-- ============================================================
-- CONSULTA 6: Segmentación de Clientes por Gasto Total
-- ============================================================
SELECT 
    c.cliente_id,
    c.nombre,
    c.tipo_cliente,
    (
        SELECT SUM(total_venta) 
        FROM Venta 
        WHERE cliente_id = c.cliente_id
    ) AS total_gastado,
    CASE
        WHEN (SELECT SUM(total_venta) FROM Venta WHERE cliente_id = c.cliente_id) > 50000 
            THEN 'VIP'
        WHEN (SELECT SUM(total_venta) FROM Venta WHERE cliente_id = c.cliente_id) > 10000 
            THEN 'Preferencial'
        WHEN (SELECT SUM(total_venta) FROM Venta WHERE cliente_id = c.cliente_id) > 0 
            THEN 'Regular'
        ELSE 'Sin Compras'
    END AS categoria_cliente
FROM Cliente c
WHERE EXISTS (
    SELECT 1 FROM Venta WHERE cliente_id = c.cliente_id
)
ORDER BY total_gastado DESC
LIMIT 25;

-- ============================================================
-- CONSULTA 7: Productos Que Requieren Reorden
-- ============================================================
SELECT 
    p.producto_id,
    p.nombre,
    p.codigo,
    p.stock_minimo,
    p.stock_maximo,
    IFNULL(SUM(i.stock_actual), 0) AS stock_actual_total,
    ROUND(IFNULL(AVG(dv.cantidad), 0), 2) AS venta_promedio,
    DATEDIFF(CURDATE(), IFNULL(MAX(v.fecha), CURDATE())) AS dias_sin_venta
FROM Producto p
LEFT JOIN Inventario i ON p.producto_id = i.producto_id
LEFT JOIN DetalleVenta dv ON p.producto_id = dv.producto_id
LEFT JOIN Venta v ON dv.venta_id = v.venta_id
WHERE p.estado = 'ACTIVO'
GROUP BY p.producto_id, p.nombre, p.codigo, p.stock_minimo, p.stock_maximo
HAVING IFNULL(SUM(i.stock_actual), 0) < p.stock_minimo
ORDER BY stock_actual_total ASC
LIMIT 20;

-- ============================================================
-- CONSULTA 8: Tendencia de Ventas por Mes
-- ============================================================
SELECT 
    YEAR(v.fecha) AS año,
    MONTH(v.fecha) AS mes,
    MONTHNAME(v.fecha) AS nombre_mes,
    COUNT(DISTINCT v.venta_id) AS total_transacciones,
    SUM(v.total_venta) AS ventas_mes,
    ROUND(AVG(v.total_venta), 2) AS ticket_promedio,
    COUNT(DISTINCT v.cliente_id) AS clientes_unicos,
    COUNT(DISTINCT CASE WHEN v.tipo_pago = 'CREDITO' THEN v.venta_id END) AS ventas_credito
FROM Venta v
WHERE v.fecha >= DATE_SUB(CURDATE(), INTERVAL 12 MONTH)
GROUP BY YEAR(v.fecha), MONTH(v.fecha), MONTHNAME(v.fecha)
ORDER BY año DESC, mes DESC;

-- ============================================================
-- CONSULTA 9: Ventas vs Promedio del Almacén (Correlacionada)
-- ============================================================
SELECT 
    v.venta_id,
    v.numero_factura,
    v.fecha,
    v.total_venta,
    (SELECT nombre FROM Almacen WHERE almacen_id = v.almacen_id) AS almacen,
    (SELECT nombre FROM Cliente WHERE cliente_id = v.cliente_id) AS cliente,
    ROUND(v.total_venta - (
        SELECT AVG(total_venta)
        FROM Venta v2
        WHERE v2.almacen_id = v.almacen_id
        AND v2.fecha >= DATE_SUB(CURDATE(), INTERVAL 3 MONTH)
    ), 2) AS diferencia_promedio,
    CASE 
        WHEN v.total_venta > (
            SELECT AVG(total_venta)
            FROM Venta v2
            WHERE v2.almacen_id = v.almacen_id
        ) THEN 'Por Encima'
        ELSE 'Por Debajo'
    END AS comparacion
FROM Venta v
WHERE v.fecha >= DATE_SUB(CURDATE(), INTERVAL 1 MONTH)
ORDER BY v.total_venta DESC
LIMIT 20;

-- ============================================================
-- CONSULTA 10: Resumen General KPIs
-- ============================================================
SELECT 
    'MercaFacil - KPIs' AS reporte,
    (SELECT COUNT(*) FROM Cliente) AS total_clientes,
    (SELECT COUNT(*) FROM Producto) AS total_productos,
    (SELECT COUNT(*) FROM Almacen) AS total_almacenes,
    (SELECT COUNT(*) FROM Proveedor WHERE estado = 'ACTIVO') AS proveedores_activos,
    (SELECT SUM(total_venta) FROM Venta) AS ventas_totales_histórico,
    (SELECT SUM(total_venta) FROM Venta WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)) AS ventas_mes,
    (SELECT COUNT(*) FROM Venta WHERE fecha = CURDATE()) AS transacciones_hoy;
