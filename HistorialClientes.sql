USE MercaFacil


/* =========================================================
          CREACIÓN DE TABLA HISTORIAL DE CLIENTES
   ========================================================= */
CREATE TABLE Clientes_Historial (
    historial_id INT IDENTITY(1,1) PRIMARY KEY,
    cliente_id INT NOT NULL,
    documento VARCHAR(20) NOT NULL,
    nombre VARCHAR(120) NOT NULL,
    direccion VARCHAR(150) NOT NULL,
    telefono VARCHAR(30) NOT NULL,
    tipo_cliente VARCHAR(15) NOT NULL,
    accion VARCHAR(10) NOT NULL,
    fecha_accion DATETIME NOT NULL DEFAULT GETDATE(),
    usuario_accion VARCHAR(100) NOT NULL DEFAULT SYSTEM_USER
);
GO

* =========================================================
   PROCEDIMIENTO PARA CONSULTAR EL HISTORIAL
   ========================================================= */
CREATE PROCEDURE LeerClientes_Historial
AS
BEGIN
    SELECT
        historial_id,
        cliente_id,
        documento,
        nombre,
        direccion,
        telefono,
        tipo_cliente,
        accion,
        fecha_accion,
        usuario_accion
    FROM Clientes_Historial
    ORDER BY fecha_accion DESC;
END;
GO


EXEC LeerClientes_Historial

/* ==============================================================
-- PROCEDIMIENTO PARA CONSULTAR HISTORIAL POR DOCUMENTO O CLIENTE
================================================================= */


CREATE PROCEDURE BuscarCliente_Historial
    @documento VARCHAR(20) = NULL,
    @cliente_id INT = NULL
AS
BEGIN
    SELECT *
    FROM Clientes_Historial
    WHERE (@documento IS NULL OR documento = @documento)
      AND (@cliente_id IS NULL OR cliente_id = @cliente_id)
    ORDER BY fecha_accion DESC;
END;
GO


EXEC BuscarCliente_Historial @documento = '100000006';


/* ==============================================================
      PROCEDIMIENTO PARA RESTAURAR CLIENTE DESDE HISTORIAL
================================================================= */


CREATE PROCEDURE RestaurarClienteEliminado_Historial
    @historial_id INT
AS
BEGIN
    SET NOCOUNT ON;


    IF NOT EXISTS (
        SELECT 1
        FROM Clientes_Historial
        WHERE historial_id = @historial_id
          AND accion = 'DELETE'
    )
    BEGIN
        PRINT 'El registro no corresponde a una eliminación.';
        RETURN;
    END;


    DECLARE @cliente_id INT;


    SELECT @cliente_id = cliente_id
    FROM Clientes_Historial
    WHERE historial_id = @historial_id;


    IF EXISTS (SELECT 1 FROM Cliente WHERE cliente_id = @cliente_id)
    BEGIN
        PRINT 'El cliente ya existe. No se puede restaurar.';
    END
    ELSE
    BEGIN
        SET IDENTITY_INSERT Cliente ON;


        INSERT INTO Cliente (
            cliente_id,
            documento,
            nombre,
            direccion,
            telefono,
            tipo_cliente
        )
        SELECT
            cliente_id,
            documento,
            nombre,
            direccion,
            telefono,
            tipo_cliente
        FROM Clientes_Historial
        WHERE historial_id = @historial_id;


        SET IDENTITY_INSERT Cliente OFF;


        PRINT 'Cliente restaurado correctamente.';
    END
END;
GO


EXEC RestaurarClienteEliminado_Historial @historial_id = 1;


SELECT * FROM Cliente;



/* =========================================================
   DISPARADOR PARA GUARDAR CLIENTES ACTUALIZADOS
   Guarda los datos anteriores antes del UPDATE
   ========================================================= */
CREATE TRIGGER TR_Clientes_Actualizados
ON Cliente
AFTER UPDATE
AS
BEGIN
    INSERT INTO Clientes_Historial (
        cliente_id,
        documento,
        nombre,
        direccion,
        telefono,
        tipo_cliente,
        accion,
        fecha_accion,
        usuario_accion
    )
    SELECT
        d.cliente_id,
        d.documento,
        d.nombre,
        d.direccion,
        d.telefono,
        d.tipo_cliente,
        'UPDATE',
        GETDATE(),
        SYSTEM_USER
    FROM deleted d;
END;
GO

/* =========================================================
   DISPARADOR PARA GUARDAR CLIENTES ELIMINADOS
   ========================================================= */
CREATE TRIGGER TR_Clientes_Eliminados
ON Cliente
AFTER DELETE
AS
BEGIN
    INSERT INTO Clientes_Historial (
        cliente_id,
        documento,
        nombre,
        direccion,
        telefono,
        tipo_cliente,
        accion,
        fecha_accion,
        usuario_accion
    )
    SELECT
        d.cliente_id,
        d.documento,
        d.nombre,
        d.direccion,
        d.telefono,
        d.tipo_cliente,
        'DELETE',
        GETDATE(),
        SYSTEM_USER
    FROM deleted d;
END;
GO




