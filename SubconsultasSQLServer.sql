/* =========================================================
   MERCA FACIL - SUBCONSULTAS EN SQL SERVER
   Ejemplos ejecutables de subconsultas
   ========================================================= */

-- ============================================================
-- 1. SUBCONSULTA ESCALAR - Obtener categoría de un producto
-- ============================================================
SELECT 
    producto_id,
    nombre,
    (SELECT nombre FROM dbo.Categoria WHERE categoria_id = 1) AS categoria
FROM dbo.Producto
WHERE categoria_id = 1;


-- ============================================================
-- 2. SUBCONSULTA EN CLÁUSULA WHERE - Productos arriba del promedio
-- ============================================================
SELECT 
    p.producto_id,
    p.nombre,
    p.codigo,
    (SELECT AVG(precio_unitario) FROM dbo.DetalleVenta) AS precio_promedio_sistema
FROM dbo.Producto p
WHERE p.producto_id IN (
    SELECT DISTINCT producto_id 
    FROM dbo.DetalleVenta 
    WHERE precio_unitario > (
        SELECT AVG(precio_unitario) FROM dbo.DetalleVenta
    )
);


-- ============================================================
-- 3. SUBCONSULTA CORRELACIONADA - Ventas comparadas con promedio del almacén
-- ============================================================
SELECT TOP 20
    v.venta_id,
    v.numero_factura,
    v.total_venta,
    v.almacen_id,
    (SELECT AVG(total_venta) FROM dbo.Venta v2 WHERE v2.almacen_id = v.almacen_id) AS promedio_almacen,
    ROUND(v.total_venta - (SELECT AVG(total_venta) FROM dbo.Venta v2 WHERE v2.almacen_id = v.almacen_id), 2) AS diferencia
FROM dbo.Venta v
WHERE v.fecha >= DATEADD(MONTH, -3, GETDATE())
ORDER BY v.total_venta DESC;


-- ============================================================
-- 4. SUBCONSULTA CON EXISTS - Clientes activos
-- ============================================================
SELECT TOP 15
    c.cliente_id,
    c.nombre,
    c.documento,
    c.tipo_cliente,
    (SELECT COUNT(*) FROM dbo.Venta WHERE cliente_id = c.cliente_id) AS total_compras
FROM dbo.Cliente c
WHERE EXISTS (
    SELECT 1 FROM dbo.Venta v 
    WHERE v.cliente_id = c.cliente_id 
    AND v.fecha >= DATEADD(MONTH, -1, GETDATE())
)
ORDER BY (SELECT COUNT(*) FROM dbo.Venta WHERE cliente_id = c.cliente_id) DESC;


-- ============================================================
-- 5. SUBCONSULTA EN FROM (Tabla Derivada) - Ranking de productos
-- ============================================================
SELECT TOP 10
    producto_id,
    nombre,
    total_vendido,
    num_transacciones,
    ROUND(CAST(total_vendido AS FLOAT) / num_transacciones, 2) AS promedio_por_transaccion
FROM (
    SELECT 
        p.producto_id,
        p.nombre,
        SUM(dv.cantidad) AS total_vendido,
        COUNT(DISTINCT dv.venta_id) AS num_transacciones
    FROM dbo.Producto p
    INNER JOIN dbo.DetalleVenta dv ON p.producto_id = dv.producto_id
    WHERE dv.venta_id IN (
        SELECT venta_id FROM dbo.Venta WHERE fecha >= DATEADD(MONTH, -3, GETDATE())
    )
    GROUP BY p.producto_id, p.nombre
) AS top_productos
WHERE total_vendido > (
    SELECT AVG(cantidad_promedio) FROM (
        SELECT SUM(cantidad) AS cantidad_promedio
        FROM dbo.DetalleVenta
        GROUP BY producto_id
    ) AS promedios
)
ORDER BY total_vendido DESC;


-- ============================================================
-- 6. SUBCONSULTA ANIDADA - Estado de inventario por almacén
-- ============================================================
SELECT 
    a.almacen_id,
    a.nombre,
    (
        SELECT COUNT(*) FROM dbo.Inventario 
        WHERE almacen_id = a.almacen_id 
        AND stock_actual > 0
    ) AS productos_con_stock,
    (
        SELECT COUNT(*) FROM dbo.Inventario 
        WHERE almacen_id = a.almacen_id 
        AND stock_actual = 0
    ) AS productos_sin_stock,
    (
        SELECT SUM(stock_actual) FROM dbo.Inventario 
        WHERE almacen_id = a.almacen_id
    ) AS stock_total
FROM dbo.Almacen a
WHERE a.almacen_id IN (
    SELECT DISTINCT almacen_id FROM dbo.Inventario
)
ORDER BY stock_total DESC;


-- ============================================================
-- 7. SUBCONSULTA CON NOT IN - Productos sin movimiento
-- ============================================================
SELECT TOP 20
    p.producto_id,
    p.nombre,
    p.codigo,
    c.nombre AS categoria,
    p.estado
FROM dbo.Producto p
LEFT JOIN dbo.Categoria c ON p.categoria_id = c.categoria_id
WHERE p.producto_id NOT IN (
    SELECT DISTINCT producto_id FROM dbo.DetalleVenta
)
AND p.estado = 'ACTIVO';


-- ============================================================
-- 8. SUBCONSULTA MÚLTIPLE - Performance de proveedores
-- ============================================================
SELECT TOP 20
    pr.proveedor_id,
    pr.nombre,
    (
        SELECT COUNT(DISTINCT compra_id) 
        FROM dbo.Compra 
        WHERE proveedor_id = pr.proveedor_id 
        AND fecha >= DATEADD(MONTH, -6, GETDATE())
    ) AS compras_semestre,
    (
        SELECT SUM(total_compra) 
        FROM dbo.Compra 
        WHERE proveedor_id = pr.proveedor_id 
        AND fecha >= DATEADD(MONTH, -6, GETDATE())
    ) AS monto_semestre,
    (
        SELECT MAX(fecha) FROM dbo.Compra 
        WHERE proveedor_id = pr.proveedor_id
    ) AS ultima_compra,
    (
        SELECT COUNT(DISTINCT producto_id) 
        FROM dbo.DetalleCompra dc
        WHERE dc.compra_id IN (
            SELECT compra_id FROM dbo.Compra WHERE proveedor_id = pr.proveedor_id
        )
    ) AS variedad_productos
FROM dbo.Proveedor pr
WHERE pr.estado = 'ACTIVO'
AND pr.proveedor_id IN (
    SELECT DISTINCT proveedor_id FROM dbo.Compra 
    WHERE fecha >= DATEADD(YEAR, -1, GETDATE())
)
ORDER BY monto_semestre DESC;


-- ============================================================
-- 9. SUBCONSULTA CON CASE - Segmentación de clientes
-- ============================================================
SELECT TOP 25
    c.cliente_id,
    c.nombre,
    c.tipo_cliente,
    (
        SELECT SUM(total_venta) 
        FROM dbo.Venta 
        WHERE cliente_id = c.cliente_id
    ) AS total_gastado,
    CASE
        WHEN (SELECT SUM(total_venta) FROM dbo.Venta WHERE cliente_id = c.cliente_id) > 50000 
            THEN 'VIP'
        WHEN (SELECT SUM(total_venta) FROM dbo.Venta WHERE cliente_id = c.cliente_id) > 10000 
            THEN 'Preferencial'
        WHEN (SELECT SUM(total_venta) FROM dbo.Venta WHERE cliente_id = c.cliente_id) > 0 
            THEN 'Regular'
        ELSE 'Sin Compras'
    END AS categoria_cliente
FROM dbo.Cliente c
WHERE EXISTS (
    SELECT 1 FROM dbo.Venta WHERE cliente_id = c.cliente_id
)
ORDER BY total_gastado DESC;


-- ============================================================
-- 10. SUBCONSULTA COMPLEJA - Dashboard ejecutivo en tiempo real
-- ============================================================
SELECT 
    'Datos Generales' AS reporte,
    (SELECT COUNT(*) FROM dbo.Cliente) AS total_clientes,
    (SELECT COUNT(*) FROM dbo.Producto) AS total_productos,
    (SELECT COUNT(*) FROM dbo.Almacen) AS total_almacenes,
    (SELECT SUM(total_venta) FROM dbo.Venta WHERE fecha >= DATEADD(DAY, -30, GETDATE())) AS ventas_30_dias,
    (SELECT AVG(total_venta) FROM dbo.Venta WHERE fecha >= DATEADD(DAY, -30, GETDATE())) AS ticket_promedio,
    (SELECT COUNT(*) FROM dbo.Venta WHERE fecha >= DATEADD(DAY, -1, GETDATE())) AS ventas_hoy;
