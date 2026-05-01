/* =========================================================
                     VISTA 7
   ========================================================= */

   CREATE VIEW Vista_Reporte_General AS
   SELECT 
    P.Nombre AS producto,
    p.Precio,
    p.Stock_Minimo,
    c.Nombre AS categoria,
    pr.Nombre AS Proveedor
    FROM dbo.producto P 
    JOIN dbo.categoria c ON p.categoria_id = c.categoria_id
    JOIN dbo.proveedor pr ON p.proveedor_id = pr.proveedor_id;

    SELECT * FROM Vista_Productos_Categoria;
    