/* =========================================================
                     VISTA 6
   ========================================================= */

   CREATE VIEW Vista_Precio_Alto AS
   SELECT Nombre,precio
   FROM dbo.Producto
   WHERE Precio > (
    SELECT AVG(Precio) FROM dbo.Producto
   );

SELECT * FROM Vista_Productos_Categoria;