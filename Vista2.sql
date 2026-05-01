/* =========================================================
                     VISTA 2
   ========================================================= */

   CREATE VIEW Vista_Productos_categoria AS
   SELECT p.Nombre AS Producto, c.Nombre AS categoria
   FROM dbo.producto p
   JOIN dbo.Categoria c ON p.categoria_id = c.categoria_id;

   SELECT * FROM Vista_Productos_Categoria; 