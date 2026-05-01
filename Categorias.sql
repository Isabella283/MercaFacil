USE MercaFacil


/* ============================================
            CREATE - Insertar categoría
   ============================================ */
CREATE PROCEDURE SP_Categoria_Insertar
    @codigo VARCHAR(20),
    @nombre VARCHAR(100),
    @categoria_padre_id INT = NULL
AS
BEGIN
    INSERT INTO Categoria (codigo, nombre, categoria_padre_id)
    VALUES (@codigo, @nombre, @categoria_padre_id);
END;
GO




/* ============================================
            READ - Listar categorías
   ============================================ */
CREATE PROCEDURE SP_Categoria_Listar
AS
BEGIN
    SELECT
        categoria_id,
        codigo,
        nombre,
        categoria_padre_id
    FROM Categoria
    ORDER BY categoria_id;
END;
GO


/* ============================================
            UPDATE - Actualizar categoría
   ============================================ */
CREATE PROCEDURE SP_Categoria_Actualizar
    @categoria_id INT,
    @codigo VARCHAR(20),
    @nombre VARCHAR(100),
    @categoria_padre_id INT = NULL
AS
BEGIN
    UPDATE Categoria
    SET
        codigo = @codigo,
        nombre = @nombre,
        categoria_padre_id = @categoria_padre_id
    WHERE categoria_id = @categoria_id;
END;
GO


/* ============================================
          DELETE - Eliminar categoría
   ============================================ */
CREATE PROCEDURE SP_Categoria_Eliminar
    @categoria_id INT
AS
BEGIN
    DELETE FROM Categoria
    WHERE categoria_id = @categoria_id;
END;
GO




/* ============================================
          EJECUCIÓN DE LOS PROCEDIMIENTOS
   ============================================ */


EXEC SP_Categoria_Insertar
    @codigo = 'CAT-FRU',
    @nombre = 'Frutas',
    @categoria_padre_id = 1;


EXEC SP_Categoria_Listar;


EXEC SP_Categoria_BuscarPorId
    @categoria_id = 1;


EXEC SP_Categoria_Actualizar
    @categoria_id = 1,
    @codigo = 'CAT-ALI',
    @nombre = 'Alimentos y víveres',
    @categoria_padre_id = NULL;


EXEC SP_Categoria_Eliminar
    @categoria_id = 6;

DELIMITER $$
CREATE PROCEDURE SP_Categoria_Insertar(
    IN p_codigo VARCHAR(20),
    IN p_nombre VARCHAR(100),
    IN p_categoria_padre_id INT
)
BEGIN
    INSERT INTO Categoria (codigo, nombre, categoria_padre_id)
    VALUES (p_codigo, p_nombre, p_categoria_padre_id);
END$$
DELIMITER ;


DELIMITER $$
CREATE PROCEDURE SP_Categoria_Listar()
BEGIN
    SELECT
        categoria_id,
        codigo,
        nombre,
        categoria_padre_id
    FROM Categoria
    ORDER BY categoria_id;
END$$
DELIMITER ;


DELIMITER $$
CREATE PROCEDURE SP_Categoria_Actualizar(
    IN p_categoria_id INT,
    IN p_codigo VARCHAR(20),
    IN p_nombre VARCHAR(100),
    IN p_categoria_padre_id INT
)
BEGIN
    UPDATE Categoria
    SET
        codigo = p_codigo,
        nombre = p_nombre,
        categoria_padre_id = p_categoria_padre_id
    WHERE categoria_id = p_categoria_id;
END$$
DELIMITER ;


DELIMITER $$
CREATE PROCEDURE SP_Categoria_Eliminar(
    IN p_categoria_id INT
)
BEGIN
    DELETE FROM Categoria
    WHERE categoria_id = p_categoria_id;
END$$
DELIMITER ;


-- EJECUCIÓN DE PROCEDIMIENTOS


CALL SP_Categoria_Insertar('CAT-FRU', 'Frutas', 1);
CALL SP_Categoria_Listar();
CALL SP_Categoria_BuscarPorId(1);
CALL SP_Categoria_Actualizar(1, 'CAT-ALI', 'Alimentos y víveres', NULL);
CALL SP_Categoria_Eliminar(6);

