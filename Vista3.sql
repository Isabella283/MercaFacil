/* =========================================================
                     VISTA 3
   ========================================================= */

   CREATE VIEW Vista_productos_proveedor AS
   SELECT p.Nombre AS producto, pr.Nombre AS proveedor
   FROM dbo.producto p 
   JOIN dbo.Proveedor pr ON p.proveedor_id = pr.proveedor_id;

   SELECT * FROM Vista_Productos_Categoria;