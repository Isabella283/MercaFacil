/* =========================================================
                     VISTA 5
   ========================================================= */

   CREATE VIEW Vista_Conteo_Categorias AS
   SELECT c.Nombre AS categoria,COUNT(p.producto_id) AS Total_productos
   FROM dbo.Categoria c
   LEFT JOIN dbo.producto p ON c.categoria_id = p.categoria_id
   GROUP BY c.Nombre;

   SELECT * FROM Vista_Productos_Categoria;