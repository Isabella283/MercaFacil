/* =========================================================
   MERCA FACIL - QUERIES CON SUBCONSULTAS
   INSERT, UPDATE, DELETE QUERIES
   ========================================================= */

-- ============================================================
-- 1. INSERT - Insertar productos de una categoría específica
-- ============================================================
INSERT INTO dbo.Inventario (almacen_id, producto_id, stock_actual)
SELECT 
    1 AS almacen_id,
    producto_id,
    0 AS stock_actual
FROM dbo.Producto
WHERE categoria_id = (
    SELECT categoria_id 
    FROM dbo.Categoria 
    WHERE nombre = 'Bebidas'
)
AND producto_id NOT IN (
    SELECT producto_id 
    FROM dbo.Inventario 
    WHERE almacen_id = 1
);


-- ============================================================
-- 2. INSERT - Copiar detalles de compra a historial
-- ============================================================
INSERT INTO dbo.DetalleCompra (compra_id, producto_id, cantidad, costo_unitario, subtotal)
SELECT 
    (SELECT MAX(compra_id) + 1 FROM dbo.Compra) AS compra_id,
    producto_id,
    cantidad,
    costo_unitario,
    subtotal
FROM dbo.DetalleCompra
WHERE compra_id = (
    SELECT compra_id 
    FROM dbo.Compra 
    WHERE numero_factura = 'FAC-001'
);


-- ============================================================
-- 3. UPDATE - Actualizar stock de inventario basado en compras
-- ============================================================
UPDATE dbo.Inventario
SET stock_actual = stock_actual + (
    SELECT SUM(cantidad)
    FROM dbo.DetalleCompra
    WHERE compra_id = (
        SELECT compra_id 
        FROM dbo.Compra 
        WHERE numero_factura = 'COMPRA-2026-001'
    )
    AND producto_id = dbo.Inventario.producto_id
)
WHERE almacen_id = (
    SELECT almacen_id 
    FROM dbo.Almacen 
    WHERE codigo = 'ALM-01'
);


-- ============================================================
-- 4. UPDATE - Cambiar estado de productos sin stock
-- ============================================================
UPDATE dbo.Producto
SET estado = 'INACTIVO'
WHERE producto_id IN (
    SELECT DISTINCT dp.producto_id
    FROM dbo.DetalleVenta dp
    JOIN dbo.Venta v ON dp.venta_id = v.venta_id
    WHERE v.fecha < DATEADD(DAY, -30, GETDATE())
    GROUP BY dp.producto_id
    HAVING SUM(dp.cantidad) = 0
);


-- ============================================================
-- 5. DELETE - Eliminar pedidos cancelados antiguos
-- ============================================================
DELETE FROM dbo.Pedido
WHERE estado = 'CANCELADO'
AND fecha < (
    SELECT DATEADD(MONTH, -6, GETDATE())
)
AND pedido_id NOT IN (
    SELECT pedido_id 
    FROM dbo.DetalleCompra
);


-- ============================================================
-- 6. DELETE - Limpiar detalles de venta sin referencia
-- ============================================================
DELETE FROM dbo.DetalleVenta
WHERE venta_id IN (
    SELECT venta_id 
    FROM dbo.Venta 
    WHERE total_venta = 0 
    AND fecha < DATEADD(DAY, -90, GETDATE())
);


-- ============================================================
-- 7. INSERT - Agregar cliente si no existe
-- ============================================================
IF NOT EXISTS (
    SELECT 1 
    FROM dbo.Cliente 
    WHERE documento = '1234567890'
)
INSERT INTO dbo.Cliente (documento, nombre, direccion, telefono, tipo_cliente)
VALUES ('1234567890', 'Nuevo Cliente', 'Calle Principal 123', '555-1234', 'REGULAR');


-- ============================================================
-- 8. UPDATE - Recalcular totales de ventas
-- ============================================================
UPDATE dbo.Venta
SET total_venta = (
    SELECT SUM(subtotal)
    FROM dbo.DetalleVenta
    WHERE venta_id = dbo.Venta.venta_id
)
WHERE venta_id IN (
    SELECT DISTINCT venta_id 
    FROM dbo.DetalleVenta
);


/* =========================================================
   REPORTES Y ANÁLISIS
   ========================================================= */

-- ============================================================
-- 9. REPORTE - Top 10 productos más vendidos
-- ============================================================
SELECT TOP 10
    p.producto_id,
    p.codigo,
    p.nombre,
    SUM(dv.cantidad) AS total_vendido,
    SUM(dv.subtotal) AS ingresos_totales,
    ROUND(AVG(dv.precio_unitario), 2) AS precio_promedio
FROM dbo.Producto p
INNER JOIN dbo.DetalleVenta dv ON p.producto_id = dv.producto_id
WHERE dv.venta_id IN (
    SELECT venta_id 
    FROM dbo.Venta 
    WHERE fecha >= DATEADD(MONTH, -3, GETDATE())
)
GROUP BY p.producto_id, p.codigo, p.nombre
ORDER BY total_vendido DESC;


-- ============================================================
-- 10. REPORTE - Análisis de inventario por almacén
-- ============================================================
SELECT 
    a.almacen_id,
    a.nombre AS nombre_almacen,
    COUNT(i.inventario_id) AS total_productos,
    ISNULL(SUM(i.stock_actual), 0) AS stock_total,
    ROUND(ISNULL(AVG(CAST(i.stock_actual AS FLOAT)), 0), 2) AS stock_promedio,
    COUNT(CASE WHEN i.stock_actual = 0 THEN 1 END) AS productos_sin_stock,
    SUM(CASE WHEN i.stock_actual < ISNULL((SELECT stock_minimo FROM dbo.Producto WHERE producto_id = i.producto_id), 0) THEN 1 ELSE 0 END) AS bajo_stock
FROM dbo.Almacen a
LEFT JOIN dbo.Inventario i ON a.almacen_id = i.almacen_id
GROUP BY a.almacen_id, a.nombre
ORDER BY a.nombre;


-- ============================================================
-- 11. REPORTE - Clientes con mayor volumen de compra
-- ============================================================
SELECT TOP 20
    c.cliente_id,
    c.nombre,
    c.tipo_cliente,
    COUNT(v.venta_id) AS total_compras,
    SUM(v.total_venta) AS monto_total_gastado,
    ROUND(AVG(v.total_venta), 2) AS ticket_promedio,
    MAX(v.fecha) AS ultima_compra
FROM dbo.Cliente c
LEFT JOIN dbo.Venta v ON c.cliente_id = v.cliente_id
WHERE c.cliente_id IN (
    SELECT cliente_id 
    FROM dbo.Venta 
    WHERE fecha >= DATEADD(MONTH, -12, GETDATE())
)
GROUP BY c.cliente_id, c.nombre, c.tipo_cliente
ORDER BY monto_total_gastado DESC;


-- ============================================================
-- 12. REPORTE - Desempeño de proveedores
-- ============================================================
SELECT 
    p.proveedor_id,
    p.nombre AS nombre_proveedor,
    COUNT(DISTINCT c.compra_id) AS total_compras,
    SUM(c.total_compra) AS monto_total_comprado,
    ROUND(AVG(c.total_compra), 2) AS compra_promedio,
    COUNT(DISTINCT c.almacen_id) AS almacenes_surtidos,
    COUNT(DISTINCT dc.producto_id) AS productos_diferentes,
    MAX(c.fecha) AS ultima_compra
FROM dbo.Proveedor p
LEFT JOIN dbo.Compra c ON p.proveedor_id = c.proveedor_id
LEFT JOIN dbo.DetalleCompra dc ON c.compra_id = dc.compra_id
WHERE p.proveedor_id IN (
    SELECT proveedor_id 
    FROM dbo.Compra 
    WHERE fecha >= DATEADD(MONTH, -6, GETDATE())
)
GROUP BY p.proveedor_id, p.nombre
ORDER BY monto_total_comprado DESC;


-- ============================================================
-- 13. REPORTE - Ventas por categoría de producto
-- ============================================================
SELECT 
    cat.categoria_id,
    cat.nombre AS categoria,
    COUNT(DISTINCT p.producto_id) AS total_productos,
    ISNULL(SUM(dv.cantidad), 0) AS unidades_vendidas,
    ISNULL(SUM(dv.subtotal), 0) AS ingresos_categoria,
    ROUND(ISNULL(AVG(dv.precio_unitario), 0), 2) AS precio_promedio,
    ROUND(CASE WHEN (SELECT SUM(total_venta) FROM dbo.Venta WHERE fecha >= DATEADD(MONTH, -3, GETDATE())) > 0
        THEN ISNULL(SUM(dv.subtotal), 0) * 100.0 / (SELECT SUM(total_venta) FROM dbo.Venta WHERE fecha >= DATEADD(MONTH, -3, GETDATE()))
        ELSE 0 END, 2) AS porcentaje_ventas
FROM dbo.Categoria cat
LEFT JOIN dbo.Producto p ON cat.categoria_id = p.categoria_id
LEFT JOIN dbo.DetalleVenta dv ON p.producto_id = dv.producto_id
LEFT JOIN dbo.Venta v ON dv.venta_id = v.venta_id AND v.fecha >= DATEADD(MONTH, -3, GETDATE())
GROUP BY cat.categoria_id, cat.nombre
ORDER BY ingresos_categoria DESC;


-- ============================================================
-- 14. REPORTE - Tendencia de ventas por mes
-- ============================================================
SELECT 
    YEAR(v.fecha) AS año,
    MONTH(v.fecha) AS mes,
    COUNT(DISTINCT v.venta_id) AS total_transacciones,
    SUM(v.total_venta) AS ventas_mes,
    ROUND(AVG(v.total_venta), 2) AS ticket_promedio,
    COUNT(DISTINCT v.cliente_id) AS clientes_unicos,
    COUNT(DISTINCT CASE WHEN v.tipo_pago = 'CREDITO' THEN v.venta_id END) AS ventas_credito
FROM dbo.Venta v
WHERE v.fecha >= DATEADD(YEAR, -1, GETDATE())
GROUP BY YEAR(v.fecha), MONTH(v.fecha)
ORDER BY año DESC, mes DESC;


-- ============================================================
-- 15. REPORTE - Productos que requieren reorden
-- ============================================================
SELECT 
    p.producto_id,
    p.codigo,
    p.nombre,
    p.stock_minimo,
    p.stock_maximo,
    ISNULL(SUM(i.stock_actual), 0) AS stock_actual_total,
    ROUND(ISNULL(AVG(dv.cantidad), 0), 2) AS venta_promedio_diaria,
    DATEDIFF(DAY, ISNULL(MAX(v.fecha), GETDATE()), GETDATE()) AS dias_sin_venta
FROM dbo.Producto p
LEFT JOIN dbo.Inventario i ON p.producto_id = i.producto_id
LEFT JOIN dbo.DetalleVenta dv ON p.producto_id = dv.producto_id
LEFT JOIN dbo.Venta v ON dv.venta_id = v.venta_id
WHERE p.estado = 'ACTIVO'
GROUP BY p.producto_id, p.codigo, p.nombre, p.stock_minimo, p.stock_maximo
HAVING ISNULL(SUM(i.stock_actual), 0) < p.stock_minimo
ORDER BY stock_actual_total ASC;


/* =========================================================
   CONSULTAS AVANZADAS CON SUBCONSULTAS ANIDADAS
   ========================================================= */

-- ============================================================
-- 16. SUBCONSULTA - Top productos con más movimiento
-- ============================================================
SELECT 
    producto_id,
    (SELECT nombre FROM dbo.Producto WHERE producto_id = dv.producto_id) AS nombre_producto,
    (SELECT codigo FROM dbo.Producto WHERE producto_id = dv.producto_id) AS codigo_producto,
    (SELECT nombre FROM dbo.Categoria WHERE categoria_id = 
        (SELECT categoria_id FROM dbo.Producto WHERE producto_id = dv.producto_id)
    ) AS categoria,
    SUM(cantidad) AS total_vendido,
    COUNT(DISTINCT venta_id) AS num_transacciones,
    (SELECT COUNT(*) FROM dbo.Almacen) AS total_almacenes
FROM dbo.DetalleVenta dv
WHERE venta_id IN (
    SELECT venta_id FROM dbo.Venta 
    WHERE fecha >= (
        SELECT DATEADD(MONTH, -3, GETDATE())
    )
)
GROUP BY producto_id
HAVING SUM(cantidad) > (
    SELECT AVG(cantidad_promedio)
    FROM (
        SELECT SUM(cantidad) AS cantidad_promedio
        FROM dbo.DetalleVenta
        GROUP BY producto_id
    ) AS promedios
)
ORDER BY total_vendido DESC;


-- ============================================================
-- 17. SUBCONSULTA CORRELACIONADA - Ventas vs Promedio del Almacén
-- ============================================================
SELECT 
    v.venta_id,
    v.numero_factura,
    v.fecha,
    v.total_venta,
    (SELECT nombre FROM dbo.Almacen WHERE almacen_id = v.almacen_id) AS almacen,
    (SELECT nombre FROM dbo.Cliente WHERE cliente_id = v.cliente_id) AS cliente,
    v.total_venta - (
        SELECT AVG(total_venta)
        FROM dbo.Venta v2
        WHERE v2.almacen_id = v.almacen_id
        AND v2.fecha >= DATEADD(MONTH, -3, GETDATE())
    ) AS diferencia_promedio,
    CASE 
        WHEN v.total_venta > (
            SELECT AVG(total_venta)
            FROM dbo.Venta v2
            WHERE v2.almacen_id = v.almacen_id
        ) THEN 'Por Encima'
        ELSE 'Por Debajo'
    END AS comparacion
FROM dbo.Venta v
WHERE v.fecha >= DATEADD(MONTH, -1, GETDATE())
AND v.almacen_id IN (
    SELECT almacen_id 
    FROM dbo.Almacen 
    WHERE almacen_id IN (
        SELECT DISTINCT almacen_id FROM dbo.Venta
    )
)
ORDER BY v.total_venta DESC;


-- ============================================================
-- 18. SUBCONSULTA CON EXISTS - Clientes que compraron en último mes
-- ============================================================
SELECT 
    c.cliente_id,
    c.nombre,
    c.documento,
    c.tipo_cliente,
    (SELECT COUNT(*) FROM dbo.Venta WHERE cliente_id = c.cliente_id AND fecha >= DATEADD(MONTH, -1, GETDATE())) AS compras_mes,
    (SELECT SUM(total_venta) FROM dbo.Venta WHERE cliente_id = c.cliente_id AND fecha >= DATEADD(MONTH, -1, GETDATE())) AS gasto_mes,
    (SELECT MAX(fecha) FROM dbo.Venta WHERE cliente_id = c.cliente_id) AS ultima_compra
FROM dbo.Cliente c
WHERE EXISTS (
    SELECT 1 FROM dbo.Venta v
    WHERE v.cliente_id = c.cliente_id
    AND v.fecha >= DATEADD(MONTH, -1, GETDATE())
)
AND NOT EXISTS (
    SELECT 1 FROM dbo.Venta v2
    WHERE v2.cliente_id = c.cliente_id
    AND v2.fecha >= DATEADD(MONTH, -3, GETDATE())
    AND v2.total_venta < 0
)
ORDER BY gasto_mes DESC;


-- ============================================================
-- 19. SUBCONSULTA - Inventario vs Costo vs Demanda
-- ============================================================
SELECT 
    p.producto_id,
    p.nombre,
    p.codigo,
    (SELECT SUM(stock_actual) FROM dbo.Inventario WHERE producto_id = p.producto_id) AS stock_total,
    (SELECT AVG(costo_unitario) FROM dbo.DetalleCompra WHERE producto_id = p.producto_id) AS costo_promedio,
    (SELECT AVG(precio_unitario) FROM dbo.DetalleVenta WHERE producto_id = p.producto_id) AS precio_promedio,
    (SELECT COUNT(*) FROM dbo.DetalleVenta WHERE producto_id = p.producto_id AND venta_id IN 
        (SELECT venta_id FROM dbo.Venta WHERE fecha >= DATEADD(MONTH, -3, GETDATE()))
    ) AS movimientos_3meses,
    ROUND(
        ((SELECT AVG(precio_unitario) FROM dbo.DetalleVenta WHERE producto_id = p.producto_id) - 
         (SELECT AVG(costo_unitario) FROM dbo.DetalleCompra WHERE producto_id = p.producto_id)) * 
        (SELECT COUNT(*) FROM dbo.DetalleVenta WHERE producto_id = p.producto_id), 2
    ) AS ganancia_estimada
FROM dbo.Producto p
WHERE p.estado = 'ACTIVO'
AND p.producto_id IN (
    SELECT DISTINCT producto_id FROM dbo.DetalleVenta 
    WHERE venta_id IN (
        SELECT venta_id FROM dbo.Venta WHERE fecha >= DATEADD(MONTH, -6, GETDATE())
    )
)
ORDER BY movimientos_3meses DESC;


-- ============================================================
-- 20. SUBCONSULTA - Análisis de Proveedores Activos
-- ============================================================
SELECT 
    pr.proveedor_id,
    pr.nombre,
    pr.nit,
    (SELECT COUNT(DISTINCT compra_id) FROM dbo.Compra WHERE proveedor_id = pr.proveedor_id AND fecha >= DATEADD(MONTH, -6, GETDATE())) AS compras_semestre,
    (SELECT SUM(total_compra) FROM dbo.Compra WHERE proveedor_id = pr.proveedor_id AND fecha >= DATEADD(MONTH, -6, GETDATE())) AS monto_total,
    (SELECT MAX(fecha) FROM dbo.Compra WHERE proveedor_id = pr.proveedor_id) AS ultima_compra,
    (SELECT COUNT(DISTINCT producto_id) FROM dbo.DetalleCompra WHERE compra_id IN 
        (SELECT compra_id FROM dbo.Compra WHERE proveedor_id = pr.proveedor_id)
    ) AS variedad_productos,
    CASE
        WHEN (SELECT COUNT(*) FROM dbo.Compra WHERE proveedor_id = pr.proveedor_id AND fecha >= DATEADD(MONTH, -1, GETDATE())) > 0 THEN 'Activo'
        WHEN (SELECT COUNT(*) FROM dbo.Compra WHERE proveedor_id = pr.proveedor_id AND fecha >= DATEADD(MONTH, -3, GETDATE())) > 0 THEN 'Moderadamente Activo'
        ELSE 'Inactivo'
    END AS estado_proveedor
FROM dbo.Proveedor pr
WHERE pr.estado = 'ACTIVO'
AND pr.proveedor_id IN (
    SELECT DISTINCT proveedor_id FROM dbo.Compra WHERE fecha >= DATEADD(YEAR, -1, GETDATE())
)
ORDER BY monto_total DESC;


-- ============================================================
-- 21. SUBCONSULTA - Ranking de Almacenes por Desempeño
-- ============================================================
SELECT 
    a.almacen_id,
    a.nombre,
    a.codigo,
    (SELECT COUNT(*) FROM dbo.Venta WHERE almacen_id = a.almacen_id AND fecha >= DATEADD(MONTH, -3, GETDATE())) AS transacciones,
    (SELECT SUM(total_venta) FROM dbo.Venta WHERE almacen_id = a.almacen_id AND fecha >= DATEADD(MONTH, -3, GETDATE())) AS ingresos_3m,
    (SELECT SUM(stock_actual) FROM dbo.Inventario WHERE almacen_id = a.almacen_id) AS stock_total,
    (SELECT COUNT(*) FROM dbo.Inventario WHERE almacen_id = a.almacen_id AND stock_actual = 0) AS items_sin_stock,
    RANK() OVER (ORDER BY (SELECT SUM(total_venta) FROM dbo.Venta WHERE almacen_id = a.almacen_id AND fecha >= DATEADD(MONTH, -3, GETDATE())) DESC) AS ranking_ventas
FROM dbo.Almacen a
WHERE a.almacen_id IN (
    SELECT DISTINCT almacen_id FROM dbo.Venta WHERE fecha >= DATEADD(MONTH, -3, GETDATE())
)
ORDER BY ranking_ventas;


-- ============================================================
-- 22. SUBCONSULTA - Matriz de Productos por Categoría y Almacén
-- ============================================================
SELECT 
    cat.categoria_id,
    cat.nombre AS categoria,
    a.almacen_id,
    a.nombre AS almacen,
    (SELECT COUNT(*) FROM dbo.Inventario i
     WHERE i.almacen_id = a.almacen_id 
     AND i.producto_id IN (SELECT producto_id FROM dbo.Producto WHERE categoria_id = cat.categoria_id)
    ) AS total_productos,
    (SELECT SUM(stock_actual) FROM dbo.Inventario i
     WHERE i.almacen_id = a.almacen_id 
     AND i.producto_id IN (SELECT producto_id FROM dbo.Producto WHERE categoria_id = cat.categoria_id)
    ) AS stock_categoria
FROM dbo.Categoria cat
CROSS JOIN (
    SELECT DISTINCT almacen_id FROM dbo.Almacen
) a
WHERE EXISTS (
    SELECT 1 FROM dbo.Producto p
    WHERE p.categoria_id = cat.categoria_id
    AND p.estado = 'ACTIVO'
)
ORDER BY cat.nombre, a.almacen_id;


-- ============================================================
-- 23. SUBCONSULTA - Productos Estrella (Alto Movimiento y Ganancia)
-- ============================================================
SELECT 
    TOP 10
    p.producto_id,
    p.nombre,
    (SELECT COUNT(*) FROM dbo.DetalleVenta WHERE producto_id = p.producto_id) AS total_ventas,
    (SELECT SUM(cantidad) FROM dbo.DetalleVenta WHERE producto_id = p.producto_id) AS unidades_totales,
    (SELECT AVG(precio_unitario) FROM dbo.DetalleVenta WHERE producto_id = p.producto_id) AS precio_promedio,
    (SELECT SUM(subtotal) FROM dbo.DetalleVenta WHERE producto_id = p.producto_id) AS ingresos_totales,
    ROUND(
        (SELECT SUM(subtotal) FROM dbo.DetalleVenta WHERE producto_id = p.producto_id) * 100.0 /
        (SELECT SUM(total_venta) FROM dbo.Venta WHERE venta_id IN 
            (SELECT venta_id FROM dbo.DetalleVenta WHERE producto_id = p.producto_id)
        ), 2
    ) AS porcentaje_contribucion
FROM dbo.Producto p
WHERE (SELECT COUNT(*) FROM dbo.DetalleVenta WHERE producto_id = p.producto_id) > (
    SELECT AVG(num_ventas) FROM (
        SELECT COUNT(*) AS num_ventas FROM dbo.DetalleVenta GROUP BY producto_id
    ) AS media_ventas
)
ORDER BY ingresos_totales DESC;
