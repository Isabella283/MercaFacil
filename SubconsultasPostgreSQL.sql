/* =========================================================
   MERCA FACIL - SUBCONSULTAS EN POSTGRESQL
   Ejemplos ejecutables de subconsultas
   ========================================================= */

-- ============================================================
-- 1. SUBCONSULTA ESCALAR - Obtener categoría de un producto
-- ============================================================
SELECT 
    producto_id,
    nombre,
    (SELECT nombre FROM categoria WHERE categoria_id = 1) AS categoria
FROM producto
WHERE categoria_id = 1;


-- ============================================================
-- 2. SUBCONSULTA EN CLÁUSULA WHERE - Productos arriba del promedio
-- ============================================================
SELECT 
    p.producto_id,
    p.nombre,
    p.codigo,
    (SELECT AVG(precio_unitario) FROM detalle_venta) AS precio_promedio_sistema
FROM producto p
WHERE p.producto_id IN (
    SELECT DISTINCT producto_id 
    FROM detalle_venta 
    WHERE precio_unitario > (
        SELECT AVG(precio_unitario) FROM detalle_venta
    )
);


-- ============================================================
-- 3. SUBCONSULTA CORRELACIONADA - Ventas vs promedio del almacén
-- ============================================================
SELECT 
    v.venta_id,
    v.numero_factura,
    v.total_venta,
    v.almacen_id,
    (SELECT AVG(total_venta) FROM venta v2 WHERE v2.almacen_id = v.almacen_id) AS promedio_almacen,
    ROUND(CAST(v.total_venta - (SELECT AVG(total_venta) FROM venta v2 WHERE v2.almacen_id = v.almacen_id) AS NUMERIC), 2) AS diferencia
FROM venta v
WHERE v.fecha >= CURRENT_DATE - INTERVAL '3 months'
ORDER BY v.total_venta DESC
LIMIT 20;


-- ============================================================
-- 4. SUBCONSULTA CON EXISTS - Clientes activos
-- ============================================================
SELECT 
    c.cliente_id,
    c.nombre,
    c.documento,
    c.tipo_cliente,
    (SELECT COUNT(*) FROM venta WHERE cliente_id = c.cliente_id) AS total_compras
FROM cliente c
WHERE EXISTS (
    SELECT 1 FROM venta v 
    WHERE v.cliente_id = c.cliente_id 
    AND v.fecha >= CURRENT_DATE - INTERVAL '1 month'
)
ORDER BY (SELECT COUNT(*) FROM venta WHERE cliente_id = c.cliente_id) DESC
LIMIT 15;


-- ============================================================
-- 5. SUBCONSULTA EN FROM (CTE o Tabla Derivada) - Ranking de productos
-- ============================================================
SELECT 
    producto_id,
    nombre,
    total_vendido,
    num_transacciones,
    ROUND(CAST(total_vendido AS NUMERIC) / num_transacciones, 2) AS promedio_por_transaccion
FROM (
    SELECT 
        p.producto_id,
        p.nombre,
        SUM(dv.cantidad) AS total_vendido,
        COUNT(DISTINCT dv.venta_id) AS num_transacciones
    FROM producto p
    INNER JOIN detalle_venta dv ON p.producto_id = dv.producto_id
    WHERE dv.venta_id IN (
        SELECT venta_id FROM venta WHERE fecha >= CURRENT_DATE - INTERVAL '3 months'
    )
    GROUP BY p.producto_id, p.nombre
) AS top_productos
WHERE total_vendido > (
    SELECT AVG(cantidad_promedio) FROM (
        SELECT SUM(cantidad) AS cantidad_promedio
        FROM detalle_venta
        GROUP BY producto_id
    ) AS promedios
)
ORDER BY total_vendido DESC
LIMIT 10;


-- ============================================================
-- 6. SUBCONSULTA ANIDADA - Estado de inventario
-- ============================================================
SELECT 
    a.almacen_id,
    a.nombre,
    (
        SELECT COUNT(*) FROM inventario 
        WHERE almacen_id = a.almacen_id 
        AND stock_actual > 0
    ) AS productos_con_stock,
    (
        SELECT COUNT(*) FROM inventario 
        WHERE almacen_id = a.almacen_id 
        AND stock_actual = 0
    ) AS productos_sin_stock,
    (
        SELECT SUM(stock_actual) FROM inventario 
        WHERE almacen_id = a.almacen_id
    ) AS stock_total
FROM almacen a
WHERE a.almacen_id IN (
    SELECT DISTINCT almacen_id FROM inventario
)
ORDER BY stock_total DESC;


-- ============================================================
-- 7. SUBCONSULTA CON NOT IN - Productos sin movimiento
-- ============================================================
SELECT 
    p.producto_id,
    p.nombre,
    p.codigo,
    c.nombre AS categoria,
    p.estado
FROM producto p
LEFT JOIN categoria c ON p.categoria_id = c.categoria_id
WHERE p.producto_id NOT IN (
    SELECT DISTINCT producto_id FROM detalle_venta
)
AND p.estado = 'ACTIVO'
LIMIT 20;


-- ============================================================
-- 8. SUBCONSULTA MÚLTIPLE - Performance de proveedores
-- ============================================================
SELECT 
    pr.proveedor_id,
    pr.nombre,
    (
        SELECT COUNT(DISTINCT compra_id) 
        FROM compra 
        WHERE proveedor_id = pr.proveedor_id 
        AND fecha >= CURRENT_DATE - INTERVAL '6 months'
    ) AS compras_semestre,
    (
        SELECT SUM(total_compra) 
        FROM compra 
        WHERE proveedor_id = pr.proveedor_id 
        AND fecha >= CURRENT_DATE - INTERVAL '6 months'
    ) AS monto_semestre,
    (
        SELECT MAX(fecha) FROM compra 
        WHERE proveedor_id = pr.proveedor_id
    ) AS ultima_compra,
    (
        SELECT COUNT(DISTINCT producto_id) 
        FROM detalle_compra dc
        WHERE dc.compra_id IN (
            SELECT compra_id FROM compra WHERE proveedor_id = pr.proveedor_id
        )
    ) AS variedad_productos
FROM proveedor pr
WHERE pr.estado = 'ACTIVO'
AND pr.proveedor_id IN (
    SELECT DISTINCT proveedor_id FROM compra 
    WHERE fecha >= CURRENT_DATE - INTERVAL '1 year'
)
ORDER BY monto_semestre DESC
LIMIT 20;


-- ============================================================
-- 9. SUBCONSULTA CON CASE - Segmentación de clientes
-- ============================================================
SELECT 
    c.cliente_id,
    c.nombre,
    c.tipo_cliente,
    (
        SELECT SUM(total_venta) 
        FROM venta 
        WHERE cliente_id = c.cliente_id
    ) AS total_gastado,
    CASE
        WHEN (SELECT SUM(total_venta) FROM venta WHERE cliente_id = c.cliente_id) > 50000 
            THEN 'VIP'
        WHEN (SELECT SUM(total_venta) FROM venta WHERE cliente_id = c.cliente_id) > 10000 
            THEN 'Preferencial'
        WHEN (SELECT SUM(total_venta) FROM venta WHERE cliente_id = c.cliente_id) > 0 
            THEN 'Regular'
        ELSE 'Sin Compras'
    END AS categoria_cliente
FROM cliente c
WHERE EXISTS (
    SELECT 1 FROM venta WHERE cliente_id = c.cliente_id
)
ORDER BY total_gastado DESC
LIMIT 25;


-- ============================================================
-- 10. SUBCONSULTA COMPLEJA - Dashboard en tiempo real
-- ============================================================
SELECT 
    'Datos Generales' AS reporte,
    (SELECT COUNT(*) FROM cliente) AS total_clientes,
    (SELECT COUNT(*) FROM producto) AS total_productos,
    (SELECT COUNT(*) FROM almacen) AS total_almacenes,
    (SELECT SUM(total_venta) FROM venta WHERE fecha >= CURRENT_DATE - INTERVAL '30 days') AS ventas_30_dias,
    (SELECT AVG(total_venta) FROM venta WHERE fecha >= CURRENT_DATE - INTERVAL '30 days') AS ticket_promedio,
    (SELECT COUNT(*) FROM venta WHERE fecha >= CURRENT_DATE - INTERVAL '1 day') AS ventas_hoy;


-- ============================================================
-- 11. CTE (Common Table Expression) en PostgreSQL - Alternativa avanzada
-- ============================================================
WITH productos_vendidos AS (
    SELECT 
        p.producto_id,
        p.nombre,
        SUM(dv.cantidad) AS cantidad_total,
        COUNT(DISTINCT dv.venta_id) AS num_ventas
    FROM producto p
    INNER JOIN detalle_venta dv ON p.producto_id = dv.producto_id
    WHERE dv.venta_id IN (
        SELECT venta_id FROM venta WHERE fecha >= CURRENT_DATE - INTERVAL '6 months'
    )
    GROUP BY p.producto_id, p.nombre
),
promedio_ventas AS (
    SELECT AVG(cantidad_total) AS media FROM productos_vendidos
)
SELECT 
    pv.producto_id,
    pv.nombre,
    pv.cantidad_total,
    pv.num_ventas,
    pv.cantidad_total - ROUND(CAST(pv.cantidad_total - (SELECT media FROM promedio_ventas) AS NUMERIC), 2) AS diff_promedio
FROM productos_vendidos pv
WHERE pv.cantidad_total > (SELECT media FROM promedio_ventas)
ORDER BY pv.cantidad_total DESC;
