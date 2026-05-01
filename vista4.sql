/* =========================================================
                     VISTA 4
   ========================================================= */

CREATE VIEW Vista_Bajo_Stock AS
SELECT Nombre,Stock_Minimo
FROM dbo.producto  
WHERE stock_Minimo =< 0;

SELECT * FROM Vista_Bajo_Stock;