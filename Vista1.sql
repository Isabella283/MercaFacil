/* =========================================================
                     VISTA 1
   ========================================================= */
CREATE VIEW dbo.vw_ventas_consolidadas
AS
SELECT
    v.venta_id,
    v.numero_factura,
    v.fecha,
    c.nombre AS cliente,
    a.nombre AS almacen,
    p.nombre AS producto,
    tp.nombre AS tipo_precio,
    dv.cantidad,
    dv.precio_unitario,
    dv.subtotal
FROM dbo.Venta v
INNER JOIN dbo.Cliente c ON v.cliente_id = c.cliente_id
INNER JOIN dbo.Almacen a ON v.almacen_id = a.almacen_id
INNER JOIN dbo.DetalleVenta dv ON v.venta_id = dv.venta_id
INNER JOIN dbo.Producto p ON dv.producto_id = p.producto_id
INNER JOIN dbo.TipoPrecio tp ON dv.tipo_precio_id = tp.tipo_precio_id;
GO
SELECT * FROM dbo.vw_ventas_consolidadas

