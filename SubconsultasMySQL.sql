/* =========================================================
   MERCA FACIL - SUBCONSULTAS EN MYSQL
   Ejemplos ejecutables de subconsultas
   ========================================================= */

-- ============================================================
-- 1. SUBCONSULTA ESCALAR - Obtener categoría de un producto
-- ============================================================
SELECT 
    producto_id,
    nombre,
    (SELECT nombre FROM Categoria WHERE categoria_id = 1) AS categoria
FROM Producto
WHERE categoria_id = 1
LIMIT 5;


-- ============================================================
-- 2. SUBCONSULTA EN CLÁUSULA WHERE - Productos más caros que el promedio
-- ============================================================
SELECT 
    p.producto_id,
    p.nombre,
    p.codigo,
    (SELECT AVG(precio_unitario) FROM DetalleVenta) AS precio_promedio_sistema
FROM Producto p
WHERE p.producto_id IN (
    SELECT DISTINCT producto_id 
    FROM DetalleVenta 
    WHERE precio_unitario > (
        SELECT AVG(precio_unitario) FROM DetalleVenta
    )
)
LIMIT 10;


-- ============================================================
-- 3. SUBCONSULTA CORRELACIONADA - Compara cada venta con su almacén
-- ============================================================
SELECT 
    v.venta_id,
    v.numero_factura,
    v.total_venta,
    v.almacen_id,
    (SELECT AVG(total_venta) FROM Venta v2 WHERE v2.almacen_id = v.almacen_id) AS promedio_almacen,
    ROUND(v.total_venta - (SELECT AVG(total_venta) FROM Venta v2 WHERE v2.almacen_id = v.almacen_id), 2) AS diferencia
FROM Venta v
WHERE v.fecha >= DATE_SUB(CURDATE(), INTERVAL 3 MONTH)
ORDER BY v.total_venta DESC
LIMIT 20;


-- ============================================================
-- 4. SUBCONSULTA CON EXISTS - Clientes que han comprado
-- ============================================================
SELECT 
    c.cliente_id,
    c.nombre,
    c.documento,
    c.tipo_cliente,
    (SELECT COUNT(*) FROM Venta WHERE cliente_id = c.cliente_id) AS total_compras
FROM Cliente c
WHERE EXISTS (
    SELECT 1 FROM Venta v 
    WHERE v.cliente_id = c.cliente_id 
    AND v.fecha >= DATE_SUB(CURDATE(), INTERVAL 1 MONTH)
)
ORDER BY (SELECT COUNT(*) FROM Venta WHERE cliente_id = c.cliente_id) DESC
LIMIT 15;


-- ============================================================
-- 5. SUBCONSULTA EN FROM (Tabla Derivada) - Top productos
-- ============================================================
SELECT 
    producto_id,
    nombre,
    total_vendido,
    num_transacciones,
    ROUND(total_vendido / num_transacciones, 2) AS promedio_por_transaccion
FROM (
    SELECT 
        p.producto_id,
        p.nombre,
        SUM(dv.cantidad) AS total_vendido,
        COUNT(DISTINCT dv.venta_id) AS num_transacciones
    FROM Producto p
    INNER JOIN DetalleVenta dv ON p.producto_id = dv.producto_id
    WHERE dv.venta_id IN (
        SELECT venta_id FROM Venta WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 3 MONTH)
    )
    GROUP BY p.producto_id, p.nombre
) AS top_productos
WHERE total_vendido > (
    SELECT AVG(cantidad_promedio) FROM (
        SELECT SUM(cantidad) AS cantidad_promedio
        FROM DetalleVenta
        GROUP BY producto_id
    ) AS promedios
)
ORDER BY total_vendido DESC
LIMIT 10;


-- ============================================================
-- 6. SUBCONSULTA ANIDADA - Análisis de inventario
-- ============================================================
SELECT 
    a.almacen_id,
    a.nombre,
    (
        SELECT COUNT(*) FROM Inventario 
        WHERE almacen_id = a.almacen_id 
        AND stock_actual > 0
    ) AS productos_con_stock,
    (
        SELECT COUNT(*) FROM Inventario 
        WHERE almacen_id = a.almacen_id 
        AND stock_actual = 0
    ) AS productos_sin_stock,
    (
        SELECT SUM(stock_actual) FROM Inventario 
        WHERE almacen_id = a.almacen_id
    ) AS stock_total
FROM Almacen a
WHERE a.almacen_id IN (
    SELECT DISTINCT almacen_id FROM Inventario
)
ORDER BY stock_total DESC;


-- ============================================================
-- 7. SUBCONSULTA CON NOT IN - Productos nunca vendidos
-- ============================================================
SELECT 
    p.producto_id,
    p.nombre,
    p.codigo,
    c.nombre AS categoria,
    p.estado
FROM Producto p
LEFT JOIN Categoria c ON p.categoria_id = c.categoria_id
WHERE p.producto_id NOT IN (
    SELECT DISTINCT producto_id FROM DetalleVenta
)
AND p.estado = 'ACTIVO'
LIMIT 20;


-- ============================================================
-- 8. SUBCONSULTA MÚLTIPLE - Reporte de proveedores activos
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
LIMIT 20;


-- ============================================================
-- 9. SUBCONSULTA CON CASE - Clasificación de clientes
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
-- 10. SUBCONSULTA COMPLEJA - Dashboard ejecutivo
-- ============================================================
SELECT 
    'Datos Generales' AS reporte,
    (SELECT COUNT(*) FROM Cliente) AS total_clientes,
    (SELECT COUNT(*) FROM Producto) AS total_productos,
    (SELECT COUNT(*) FROM Almacen) AS total_almacenes,
    (SELECT SUM(total_venta) FROM Venta WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)) AS ventas_30_dias,
    (SELECT AVG(total_venta) FROM Venta WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)) AS ticket_promedio,
    (SELECT COUNT(*) FROM Venta WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 1 DAY)) AS ventas_hoy;
