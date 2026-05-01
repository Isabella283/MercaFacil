/* =========================================================
   MERCA FACIL - SQL SERVER
   Base de datos transaccional
   ========================================================= */


CREATE DATABASE MercaFacil;
USE MercaFacil;
/* =========================================================
                    TABLAS MAESTRAS
   ========================================================= */
CREATE TABLE dbo.Categoria (
    categoria_id INT IDENTITY(1,1) NOT NULL,
    codigo VARCHAR(20) NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    categoria_padre_id INT NULL,
    CONSTRAINT PK_Categoria PRIMARY KEY (categoria_id),
    CONSTRAINT UQ_Categoria_Codigo UNIQUE (codigo),
    CONSTRAINT FK_Categoria_Padre FOREIGN KEY (categoria_padre_id)
        REFERENCES dbo.Categoria(categoria_id)
);
GO


CREATE TABLE dbo.Producto (
    producto_id INT IDENTITY(1,1) NOT NULL,
    codigo VARCHAR(20) NOT NULL,
    nombre VARCHAR(120) NOT NULL,
    unidad_medida VARCHAR(20) NOT NULL,
    stock_minimo INT NOT NULL,
    stock_maximo INT NOT NULL,
    estado VARCHAR(10) NOT NULL,
    categoria_id INT NOT NULL,
    CONSTRAINT PK_Producto PRIMARY KEY (producto_id),
    CONSTRAINT UQ_Producto_Codigo UNIQUE (codigo),
    CONSTRAINT CK_Producto_StockMinimo CHECK (stock_minimo >= 0),
    CONSTRAINT CK_Producto_StockMaximo CHECK (stock_maximo >= stock_minimo),
    CONSTRAINT CK_Producto_Estado CHECK (estado IN ('ACTIVO', 'INACTIVO')),
    CONSTRAINT FK_Producto_Categoria FOREIGN KEY (categoria_id)
        REFERENCES dbo.Categoria(categoria_id)
);
GO


CREATE TABLE dbo.Proveedor (
    proveedor_id INT IDENTITY(1,1) NOT NULL,
    nit VARCHAR(20) NOT NULL,
    nombre VARCHAR(120) NOT NULL,
    direccion VARCHAR(150) NULL,
    telefono VARCHAR(30) NULL,
    estado VARCHAR(10) NOT NULL CONSTRAINT DF_Proveedor_Estado DEFAULT ('ACTIVO'),
    CONSTRAINT PK_Proveedor PRIMARY KEY (proveedor_id),
    CONSTRAINT UQ_Proveedor_NIT UNIQUE (nit),
    CONSTRAINT CK_Proveedor_Estado CHECK (estado IN ('ACTIVO', 'INACTIVO'))
);
GO


CREATE TABLE dbo.Cliente (
    cliente_id INT IDENTITY(1,1) NOT NULL,
    documento VARCHAR(20) NOT NULL,
    nombre VARCHAR(120) NOT NULL,
    direccion VARCHAR(150) NULL,
    telefono VARCHAR(30) NULL,
    tipo_cliente VARCHAR(15) NOT NULL,
    CONSTRAINT PK_Cliente PRIMARY KEY (cliente_id),
    CONSTRAINT UQ_Cliente_Documento UNIQUE (documento),
    CONSTRAINT CK_Cliente_Tipo CHECK (tipo_cliente IN ('REGULAR', 'MAYORISTA'))
);
GO


CREATE TABLE dbo.Almacen (
    almacen_id INT IDENTITY(1,1) NOT NULL,
    codigo VARCHAR(20) NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    direccion VARCHAR(150) NOT NULL,
    gerente VARCHAR(100) NULL,
    CONSTRAINT PK_Almacen PRIMARY KEY (almacen_id),
    CONSTRAINT UQ_Almacen_Codigo UNIQUE (codigo)
);
GO


CREATE TABLE dbo.Inventario (
    inventario_id INT IDENTITY(1,1) NOT NULL,
    almacen_id INT NOT NULL,
    producto_id INT NOT NULL,
    stock_actual INT NOT NULL,
    CONSTRAINT PK_Inventario PRIMARY KEY (inventario_id),
    CONSTRAINT UQ_Inventario UNIQUE (almacen_id, producto_id),
    CONSTRAINT CK_Inventario_Stock CHECK (stock_actual >= 0),
    CONSTRAINT FK_Inventario_Almacen FOREIGN KEY (almacen_id)
        REFERENCES dbo.Almacen(almacen_id),
    CONSTRAINT FK_Inventario_Producto FOREIGN KEY (producto_id)
        REFERENCES dbo.Producto(producto_id)
);
GO


CREATE TABLE dbo.TipoPrecio (
    tipo_precio_id INT IDENTITY(1,1) NOT NULL,
    codigo VARCHAR(20) NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    CONSTRAINT PK_TipoPrecio PRIMARY KEY (tipo_precio_id),
    CONSTRAINT UQ_TipoPrecio_Codigo UNIQUE (codigo)
);
GO


CREATE TABLE dbo.Precios_Producto (
    precio_producto_id INT IDENTITY(1,1) NOT NULL,
    producto_id INT NOT NULL,
    tipo_precio_id INT NOT NULL,
    precio DECIMAL(12,2) NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NULL,
    activo BIT NOT NULL CONSTRAINT DF_PreciosProducto_Activo DEFAULT (1),
    CONSTRAINT PK_PreciosProducto PRIMARY KEY (precio_producto_id),
    CONSTRAINT UQ_PreciosProducto UNIQUE (producto_id, tipo_precio_id, fecha_inicio),
    CONSTRAINT CK_PreciosProducto_Precio CHECK (precio > 0),
    CONSTRAINT CK_PreciosProducto_Fechas CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio),
    CONSTRAINT FK_PreciosProducto_Producto FOREIGN KEY (producto_id)
        REFERENCES dbo.Producto(producto_id),
    CONSTRAINT FK_PreciosProducto_TipoPrecio FOREIGN KEY (tipo_precio_id)
        REFERENCES dbo.TipoPrecio(tipo_precio_id)
);
GO

/* =========================================================
                 CONSULTAS DE PRUEBA
   ========================================================= */


-- 1. Productos con precio superior al promedio general
CREATE VIEW dbo.vw_productos_precio_superior_promedio
AS
SELECT p.producto_id, p.nombre
FROM dbo.Producto p
WHERE p.producto_id IN (
    SELECT pp.producto_id
    FROM dbo.Precios_Producto pp
    WHERE pp.precio > (
        SELECT AVG(precio * 1.0) FROM dbo.Precios_Producto
    )
);
GO
SELECT * FROM dbo.vw_productos_precio_superior_promedio;


-- 2. Clientes con compras superiores al promedio por cliente
SELECT c.cliente_id, c.nombre
FROM dbo.Cliente c
WHERE c.cliente_id IN (
    SELECT v.cliente_id
    FROM dbo.Venta v
    GROUP BY v.cliente_id
    HAVING SUM(v.total_venta) > (
        SELECT AVG(t.total_por_cliente * 1.0)
        FROM (
            SELECT SUM(total_venta) AS total_por_cliente
            FROM dbo.Venta
            GROUP BY cliente_id
        ) t
    )
);
GO

/* =========================================================
   1. Productos con precio de venta superior al promedio
   ========================================================= */
SELECT
    p.producto_id,
    p.nombre
FROM producto p
WHERE p.producto_id IN (
    SELECT pp.producto_id
    FROM precios_producto pp
    WHERE pp.precio > (
        SELECT AVG(precio)
        FROM precios_producto
    )
);


/* =========================================================
   2. Clientes que han comprado más que el promedio general
   ========================================================= */
SELECT
    c.cliente_id,
    c.nombre
FROM cliente c
WHERE c.cliente_id IN (
    SELECT v.cliente_id
    FROM venta v
    GROUP BY v.cliente_id
    HAVING SUM(v.total_venta) > (
        SELECT AVG(total_por_cliente)
        FROM (
            SELECT SUM(total_venta) AS total_por_cliente
            FROM venta
            GROUP BY cliente_id
        ) AS promedios
    )
);


/* =========================================================
   3. Productos nunca vendidos
   ========================================================= */
SELECT
    p.producto_id,
    p.nombre
FROM producto p
WHERE p.producto_id NOT IN (
    SELECT DISTINCT dv.producto_id
    FROM DetalleVenta dv
);


/* =========================================================
   4. Productos con inventario menor al promedio de inventario
   ========================================================= */
SELECT
    p.id_producto,
    p.nombre_producto,
    i.stock_actual
FROM productos p
INNER JOIN inventario i ON p.id_producto = i.id_producto
WHERE i.stock_actual < (
    SELECT AVG(stock_actual * 1.0)
    FROM inventario
);


/* =========================================================
   5. Proveedores que suministran productos de una categoría específica
      usando subconsulta
   ========================================================= */
SELECT
    pr.id_proveedor,
    pr.nombre_proveedor
FROM proveedores pr
WHERE pr.id_proveedor IN (
    SELECT DISTINCT dp.id_proveedor
    FROM detalle_pedido dp
    WHERE dp.id_producto IN (
        SELECT p.id_producto
        FROM productos p
        WHERE p.id_categoria IN (
            SELECT c.id_categoria
            FROM categorias c
            WHERE c.nombre_categoria = 'Lácteos'
        )
    )
);


/* =========================================================
   6. Productos con el mayor precio registrado
   ========================================================= */
SELECT
    p.id_producto,
    p.nombre_producto,
    pp.precio
FROM productos p
INNER JOIN precios_producto pp ON p.id_producto = pp.id_producto
WHERE pp.precio = (
    SELECT MAX(precio)
    FROM precios_producto
);


/* =========================================================
   MERCA FACIL - SQL SERVER
   Base de datos transaccional
   ========================================================= */


CREATE DATABASE MercaFacil;
USE MercaFacil;
/* =========================================================
                    TABLAS MAESTRAS
   ========================================================= */
CREATE TABLE dbo.Categoria (
    categoria_id INT IDENTITY(1,1) NOT NULL,
    codigo VARCHAR(20) NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    categoria_padre_id INT NULL,
    CONSTRAINT PK_Categoria PRIMARY KEY (categoria_id),
    CONSTRAINT UQ_Categoria_Codigo UNIQUE (codigo),
    CONSTRAINT FK_Categoria_Padre FOREIGN KEY (categoria_padre_id)
        REFERENCES dbo.Categoria(categoria_id)
);
GO


CREATE TABLE dbo.Producto (
    producto_id INT IDENTITY(1,1) NOT NULL,
    codigo VARCHAR(20) NOT NULL,
    nombre VARCHAR(120) NOT NULL,
    unidad_medida VARCHAR(20) NOT NULL,
    stock_minimo INT NOT NULL,
    stock_maximo INT NOT NULL,
    estado VARCHAR(10) NOT NULL,
    categoria_id INT NOT NULL,
    CONSTRAINT PK_Producto PRIMARY KEY (producto_id),
    CONSTRAINT UQ_Producto_Codigo UNIQUE (codigo),
    CONSTRAINT CK_Producto_StockMinimo CHECK (stock_minimo >= 0),
    CONSTRAINT CK_Producto_StockMaximo CHECK (stock_maximo >= stock_minimo),
    CONSTRAINT CK_Producto_Estado CHECK (estado IN ('ACTIVO', 'INACTIVO')),
    CONSTRAINT FK_Producto_Categoria FOREIGN KEY (categoria_id)
        REFERENCES dbo.Categoria(categoria_id)
);
GO


CREATE TABLE dbo.Proveedor (
    proveedor_id INT IDENTITY(1,1) NOT NULL,
    nit VARCHAR(20) NOT NULL,
    nombre VARCHAR(120) NOT NULL,
    direccion VARCHAR(150) NULL,
    telefono VARCHAR(30) NULL,
    estado VARCHAR(10) NOT NULL CONSTRAINT DF_Proveedor_Estado DEFAULT ('ACTIVO'),
    CONSTRAINT PK_Proveedor PRIMARY KEY (proveedor_id),
    CONSTRAINT UQ_Proveedor_NIT UNIQUE (nit),
    CONSTRAINT CK_Proveedor_Estado CHECK (estado IN ('ACTIVO', 'INACTIVO'))
);
GO


CREATE TABLE dbo.Cliente (
    cliente_id INT IDENTITY(1,1) NOT NULL,
    documento VARCHAR(20) NOT NULL,
    nombre VARCHAR(120) NOT NULL,
    direccion VARCHAR(150) NULL,
    telefono VARCHAR(30) NULL,
    tipo_cliente VARCHAR(15) NOT NULL,
    CONSTRAINT PK_Cliente PRIMARY KEY (cliente_id),
    CONSTRAINT UQ_Cliente_Documento UNIQUE (documento),
    CONSTRAINT CK_Cliente_Tipo CHECK (tipo_cliente IN ('REGULAR', 'MAYORISTA'))
);
GO


CREATE TABLE dbo.Almacen (
    almacen_id INT IDENTITY(1,1) NOT NULL,
    codigo VARCHAR(20) NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    direccion VARCHAR(150) NOT NULL,
    gerente VARCHAR(100) NULL,
    CONSTRAINT PK_Almacen PRIMARY KEY (almacen_id),
    CONSTRAINT UQ_Almacen_Codigo UNIQUE (codigo)
);
GO


CREATE TABLE dbo.Inventario (
    inventario_id INT IDENTITY(1,1) NOT NULL,
    almacen_id INT NOT NULL,
    producto_id INT NOT NULL,
    stock_actual INT NOT NULL,
    CONSTRAINT PK_Inventario PRIMARY KEY (inventario_id),
    CONSTRAINT UQ_Inventario UNIQUE (almacen_id, producto_id),
    CONSTRAINT CK_Inventario_Stock CHECK (stock_actual >= 0),
    CONSTRAINT FK_Inventario_Almacen FOREIGN KEY (almacen_id)
        REFERENCES dbo.Almacen(almacen_id),
    CONSTRAINT FK_Inventario_Producto FOREIGN KEY (producto_id)
        REFERENCES dbo.Producto(producto_id)
);
GO


CREATE TABLE dbo.TipoPrecio (
    tipo_precio_id INT IDENTITY(1,1) NOT NULL,
    codigo VARCHAR(20) NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    CONSTRAINT PK_TipoPrecio PRIMARY KEY (tipo_precio_id),
    CONSTRAINT UQ_TipoPrecio_Codigo UNIQUE (codigo)
);
GO


CREATE TABLE dbo.Precios_Producto (
    precio_producto_id INT IDENTITY(1,1) NOT NULL,
    producto_id INT NOT NULL,
    tipo_precio_id INT NOT NULL,
    precio DECIMAL(12,2) NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NULL,
    activo BIT NOT NULL CONSTRAINT DF_PreciosProducto_Activo DEFAULT (1),
    CONSTRAINT PK_PreciosProducto PRIMARY KEY (precio_producto_id),
    CONSTRAINT UQ_PreciosProducto UNIQUE (producto_id, tipo_precio_id, fecha_inicio),
    CONSTRAINT CK_PreciosProducto_Precio CHECK (precio > 0),
    CONSTRAINT CK_PreciosProducto_Fechas CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio),
    CONSTRAINT FK_PreciosProducto_Producto FOREIGN KEY (producto_id)
        REFERENCES dbo.Producto(producto_id),
    CONSTRAINT FK_PreciosProducto_TipoPrecio FOREIGN KEY (tipo_precio_id)
        REFERENCES dbo.TipoPrecio(tipo_precio_id)
);
GO


/* =========================================================
                 TABLAS TRANSACCIONALES
   ========================================================= */
CREATE TABLE dbo.Compra (
    compra_id INT IDENTITY(1,1) NOT NULL,
    numero_factura VARCHAR(20) NOT NULL,
    fecha DATE NOT NULL,
    tipo_pago VARCHAR(10) NOT NULL,
    proveedor_id INT NOT NULL,
    almacen_id INT NOT NULL,
    total_compra DECIMAL(14,2) NOT NULL,
    CONSTRAINT PK_Compra PRIMARY KEY (compra_id),
    CONSTRAINT UQ_Compra_NumeroFactura UNIQUE (numero_factura),
    CONSTRAINT CK_Compra_TipoPago CHECK (tipo_pago IN ('CONTADO', 'CREDITO')),
    CONSTRAINT CK_Compra_Total CHECK (total_compra >= 0),
    CONSTRAINT FK_Compra_Proveedor FOREIGN KEY (proveedor_id)
        REFERENCES dbo.Proveedor(proveedor_id),
    CONSTRAINT FK_Compra_Almacen FOREIGN KEY (almacen_id)
        REFERENCES dbo.Almacen(almacen_id)
);
GO


CREATE TABLE dbo.DetalleCompra (
    detalle_compra_id INT IDENTITY(1,1) NOT NULL,
    compra_id INT NOT NULL,
    producto_id INT NOT NULL,
    cantidad INT NOT NULL,
    costo_unitario DECIMAL(12,2) NOT NULL,
    subtotal DECIMAL(14,2) NOT NULL,
    CONSTRAINT PK_DetalleCompra PRIMARY KEY (detalle_compra_id),
    CONSTRAINT UQ_DetalleCompra UNIQUE (compra_id, producto_id),
    CONSTRAINT CK_DetalleCompra_Cantidad CHECK (cantidad > 0),
    CONSTRAINT CK_DetalleCompra_Costo CHECK (costo_unitario > 0),
    CONSTRAINT CK_DetalleCompra_Subtotal CHECK (subtotal >= 0),
    CONSTRAINT FK_DetalleCompra_Compra FOREIGN KEY (compra_id)
        REFERENCES dbo.Compra(compra_id),
    CONSTRAINT FK_DetalleCompra_Producto FOREIGN KEY (producto_id)
        REFERENCES dbo.Producto(producto_id)
);
GO


CREATE TABLE dbo.Venta (
    venta_id INT IDENTITY(1,1) NOT NULL,
    numero_factura VARCHAR(20) NOT NULL,
    fecha DATE NOT NULL,
    tipo_pago VARCHAR(10) NOT NULL,
    cliente_id INT NOT NULL,
    almacen_id INT NOT NULL,
    total_venta DECIMAL(14,2) NOT NULL,
    CONSTRAINT PK_Venta PRIMARY KEY (venta_id),
    CONSTRAINT UQ_Venta_NumeroFactura UNIQUE (numero_factura),
    CONSTRAINT CK_Venta_TipoPago CHECK (tipo_pago IN ('CONTADO', 'CREDITO')),
    CONSTRAINT CK_Venta_Total CHECK (total_venta >= 0),
    CONSTRAINT FK_Venta_Cliente FOREIGN KEY (cliente_id)
        REFERENCES dbo.Cliente(cliente_id),
    CONSTRAINT FK_Venta_Almacen FOREIGN KEY (almacen_id)
        REFERENCES dbo.Almacen(almacen_id)
);
GO


CREATE TABLE dbo.DetalleVenta (
    detalle_venta_id INT IDENTITY(1,1) NOT NULL,
    venta_id INT NOT NULL,
    producto_id INT NOT NULL,
    tipo_precio_id INT NOT NULL,
    cantidad INT NOT NULL,
    precio_unitario DECIMAL(12,2) NOT NULL,
    subtotal DECIMAL(14,2) NOT NULL,
    CONSTRAINT PK_DetalleVenta PRIMARY KEY (detalle_venta_id),
    CONSTRAINT UQ_DetalleVenta UNIQUE (venta_id, producto_id, tipo_precio_id),
    CONSTRAINT CK_DetalleVenta_Cantidad CHECK (cantidad > 0),
    CONSTRAINT CK_DetalleVenta_Precio CHECK (precio_unitario > 0),
    CONSTRAINT CK_DetalleVenta_Subtotal CHECK (subtotal >= 0),
    CONSTRAINT FK_DetalleVenta_Venta FOREIGN KEY (venta_id)
        REFERENCES dbo.Venta(venta_id),
    CONSTRAINT FK_DetalleVenta_Producto FOREIGN KEY (producto_id)
        REFERENCES dbo.Producto(producto_id),
    CONSTRAINT FK_DetalleVenta_TipoPrecio FOREIGN KEY (tipo_precio_id)
        REFERENCES dbo.TipoPrecio(tipo_precio_id)
);
GO


CREATE TABLE dbo.Pedido (
    pedido_id INT IDENTITY(1,1) NOT NULL,
    numero_pedido VARCHAR(20) NOT NULL,
    fecha DATE NOT NULL,
    proveedor_id INT NOT NULL,
    almacen_id INT NOT NULL,
    estado VARCHAR(15) NOT NULL,
    CONSTRAINT PK_Pedido PRIMARY KEY (pedido_id),
    CONSTRAINT UQ_Pedido_Numero UNIQUE (numero_pedido),
    CONSTRAINT CK_Pedido_Estado CHECK (estado IN ('PENDIENTE', 'RECIBIDO', 'CANCELADO')),
    CONSTRAINT FK_Pedido_Proveedor FOREIGN KEY (proveedor_id)
        REFERENCES dbo.Proveedor(proveedor_id),
    CONSTRAINT FK_Pedido_Almacen FOREIGN KEY (almacen_id)
        REFERENCES dbo.Almacen(almacen_id)
);
GO


CREATE TABLE dbo.DetallePedido (
    detalle_pedido_id INT IDENTITY(1,1) NOT NULL,
    pedido_id INT NOT NULL,
    producto_id INT NOT NULL,
    cantidad INT NOT NULL,
    costo_estimado DECIMAL(12,2) NULL,
    CONSTRAINT PK_DetallePedido PRIMARY KEY (detalle_pedido_id),
    CONSTRAINT UQ_DetallePedido UNIQUE (pedido_id, producto_id),
    CONSTRAINT CK_DetallePedido_Cantidad CHECK (cantidad > 0),
    CONSTRAINT CK_DetallePedido_Costo CHECK (costo_estimado IS NULL OR costo_estimado > 0),
    CONSTRAINT FK_DetallePedido_Pedido FOREIGN KEY (pedido_id)
    REFERENCES dbo.Pedido(pedido_id),
    CONSTRAINT FK_DetallePedido_Producto FOREIGN KEY (producto_id)
    REFERENCES dbo.Producto(producto_id)
);
GO


/* =========================================================
                     DATOS MAESTROS
   ========================================================= */
INSERT INTO dbo.Categoria(codigo, nombre, categoria_padre_id) VALUES
('CAT-ALI', 'Alimentos', NULL),
('CAT-LMP', 'Limpieza', NULL),
('CAT-HOG', 'Hogar', NULL),
('CAT-ELE', 'Electrodomésticos', NULL);
GO


INSERT INTO dbo.Categoria(codigo, nombre, categoria_padre_id) VALUES
('CAT-LAC', 'Lácteos', 1),
('CAT-BEB', 'Bebidas', 1);
GO


INSERT INTO dbo.Producto(codigo, nombre, unidad_medida, stock_minimo, stock_maximo, estado, categoria_id) VALUES
('PROD-001', 'Leche Entera 1L', 'UND', 20, 200, 'ACTIVO', 5),
('PROD-002', 'Yogur Natural 1L', 'UND', 15, 150, 'ACTIVO', 5),
('PROD-003', 'Queso Campesino 500g', 'UND', 10, 100, 'ACTIVO', 5),
('PROD-004', 'Gaseosa Cola 1.5L', 'UND', 20, 250, 'ACTIVO', 6),
('PROD-005', 'Jugo Naranja 1L', 'UND', 15, 180, 'ACTIVO', 6),
('PROD-006', 'Detergente 1Kg', 'UND', 10, 120, 'ACTIVO', 2),
('PROD-007', 'Jabón de Baño', 'UND', 15, 200, 'ACTIVO', 2),
('PROD-008', 'Escoba Multiuso', 'UND', 5, 50, 'ACTIVO', 3),
('PROD-009', 'Cafetera Eléctrica', 'UND', 2, 20, 'ACTIVO', 4),
('PROD-010', 'Licuadora 500W', 'UND', 2, 20, 'ACTIVO', 4);
GO
SELECT * FROM dbo.Producto;


INSERT INTO dbo.Proveedor(nit, nombre, direccion, telefono, estado) VALUES
('900100001', 'Lácteos del Norte SAS', 'Calle 10 #20-30', '3001112233', 'ACTIVO'),
('900100002', 'Bebidas del Valle SAS', 'Carrera 15 #40-50', '3001112244', 'ACTIVO'),
('900100003', 'Aseo Total SAS', 'Calle 45 #12-10', '3001112255', 'ACTIVO'),
('900100004', 'Hogar y Más SAS', 'Avenida 80 #30-20', '3001112266', 'ACTIVO'),
('900100005', 'ElectroCentro SAS', 'Carrera 70 #50-30', '3001112277', 'ACTIVO');
GO
SELECT * FROM dbo.Proveedor;


INSERT INTO dbo.Cliente(documento, nombre, direccion, telefono, tipo_cliente) VALUES
('100000001', 'Ana Gómez', 'Calle 1 #2-3', '3011000001', 'REGULAR'),
('100000002', 'Luis Pérez', 'Calle 4 #5-6', '3011000002', 'REGULAR'),
('100000003', 'María Rojas', 'Calle 7 #8-9', '3011000003', 'MAYORISTA'),
('100000004', 'Carlos Díaz', 'Carrera 10 #11-12', '3011000004', 'REGULAR'),
('100000005', 'Sandra Ruiz', 'Carrera 13 #14-15', '3011000005', 'MAYORISTA');
GO
SELECT * FROM dbo.Cliente;


INSERT INTO dbo.Almacen(codigo, nombre, direccion, gerente) VALUES
('ALM-001', 'Merca Fácil Centro', 'Av. Central #100-20', 'Laura Vélez'),
('ALM-002', 'Merca Fácil Norte', 'Calle 80 #45-60', 'Jorge Rincón');
GO
SELECT * FROM dbo.Almacen;


INSERT INTO dbo.Inventario(almacen_id, producto_id, stock_actual) VALUES
(1,1,80),(1,2,60),(1,3,40),(1,4,100),(1,5,75),
(1,6,50),(1,7,90),(1,8,20),(1,9,8),(1,10,7),
(2,1,65),(2,2,45),(2,3,35),(2,4,110),(2,5,70),
(2,6,55),(2,7,95),(2,8,18),(2,9,6),(2,10,5);
GO
SELECT * FROM dbo.Inventario;


INSERT INTO dbo.TipoPrecio(codigo, nombre) VALUES
('DET', 'Detal'),
('MAY', 'Mayorista'),
('PRO', 'Promoción');
GO
SELECT * FROM dbo.TipoPrecio;


INSERT INTO dbo.Precios_Producto(producto_id, tipo_precio_id, precio, fecha_inicio, fecha_fin, activo) VALUES
(1,1,3800,'2025-01-01',NULL,1),
(1,2,3500,'2025-01-01',NULL,1),
(1,3,3600,'2025-01-01',NULL,1),
(2,1,3200,'2025-01-01',NULL,1),
(2,2,2950,'2025-01-01',NULL,1),
(3,1,7600,'2025-01-01',NULL,1),
(3,2,7100,'2025-01-01',NULL,1),
(4,1,4500,'2025-01-01',NULL,1),
(4,2,4200,'2025-01-01',NULL,1),
(5,1,5600,'2025-01-01',NULL,1),
(5,2,5200,'2025-01-01',NULL,1),
(5,3,5000,'2025-01-01',NULL,1),
(6,1,9300,'2025-01-01',NULL,1),
(6,2,8800,'2025-01-01',NULL,1),
(7,1,2500,'2025-01-01',NULL,1),
(7,2,2200,'2025-01-01',NULL,1),
(8,1,12000,'2025-01-01',NULL,1),
(8,2,11000,'2025-01-01',NULL,1),
(9,1,69000,'2025-01-01',NULL,1),
(9,2,65000,'2025-01-01',NULL,1),
(10,1,112000,'2025-01-01',NULL,1),
(10,2,104000,'2025-01-01',NULL,1);
GO
SELECT * FROM dbo.Precios_Producto;


/* =========================================================
                  DATOS TRANSACCIONALES
   ========================================================= */
INSERT INTO dbo.Compra(numero_factura, fecha, tipo_pago, proveedor_id, almacen_id, total_compra) VALUES
('FC-001','2025-06-01','CONTADO',1,1,210000),
('FC-002','2025-06-03','CREDITO',2,1,185000),
('FC-003','2025-06-05','CONTADO',3,2,320000),
('FC-004','2025-06-06','CREDITO',5,2,450000);
GO
SELECT * FROM dbo.Compra;


INSERT INTO dbo.DetalleCompra(compra_id, producto_id, cantidad, costo_unitario, subtotal) VALUES
(1,1,30,3000,90000),
(1,2,20,2500,50000),
(1,3,10,7000,70000),
(2,4,25,3500,87500),
(2,5,20,4875,97500),
(3,6,20,8000,160000),
(3,7,40,2000,80000),
(3,8,10,8000,80000),
(4,9,4,80000,320000),
(4,10,1,130000,130000);
GO
SELECT * FROM dbo.DetalleCompra;


INSERT INTO dbo.Venta(numero_factura, fecha, tipo_pago, cliente_id, almacen_id, total_venta) VALUES
('FV-001','2025-06-10','CONTADO',1,1,15700),
('FV-002','2025-06-11','CREDITO',3,1,30000),
('FV-003','2025-06-12','CONTADO',2,2,140000),
('FV-004','2025-06-13','CONTADO',5,2,208000);
GO
SELECT * FROM dbo.Venta;


INSERT INTO dbo.DetalleVenta(venta_id, producto_id, tipo_precio_id, cantidad, precio_unitario, subtotal) VALUES
(1,1,1,2,3800,7600),
(1,7,1,2,2500,5000),
(1,4,1,1,4500,4500),
(2,2,2,5,2950,14750),
(2,5,2,3,5200,15600),
(3,9,1,1,69000,69000),
(3,8,1,3,12000,36000),
(3,7,1,14,2500,35000),
(4,10,2,1,104000,104000),
(4,4,2,10,4200,42000),
(4,1,2,8,3500,28000),
(4,7,2,14,2200,30800);
GO
SELECT * FROM dbo.DetalleVenta;


INSERT INTO dbo.Pedido(numero_pedido, fecha, proveedor_id, almacen_id, estado) VALUES
('PD-001','2025-05-25',1,1,'RECIBIDO'),
('PD-002','2025-05-28',2,1,'RECIBIDO'),
('PD-003','2025-06-02',5,2,'PENDIENTE');
GO
SELECT * FROM dbo.Pedido;


INSERT INTO dbo.DetallePedido(pedido_id, producto_id, cantidad, costo_estimado) VALUES
(1,1,30,3000),
(1,2,20,2500),
(1,3,10,7000),
(2,4,25,3500),
(2,5,20,4875),
(3,9,4,80000),
(3,10,2,130000);
GO
SELECT * FROM dbo.DetallePedido;


/* =========================================================
                     VISTA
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
/* =========================================================
                 CONSULTAS DE PRUEBA
   ========================================================= */


-- 1. Productos con precio superior al promedio general
CREATE VIEW dbo.vw_productos_precio_superior_promedio
AS
SELECT p.producto_id, p.nombre
FROM dbo.Producto p
WHERE p.producto_id IN (
    SELECT pp.producto_id
    FROM dbo.Precios_Producto pp
    WHERE pp.precio > (
        SELECT AVG(precio * 1.0) FROM dbo.Precios_Producto
    )
);
GO
SELECT * FROM dbo.vw_productos_precio_superior_promedio;


-- 2. Clientes con compras superiores al promedio por cliente
SELECT c.cliente_id, c.nombre
FROM dbo.Cliente c
WHERE c.cliente_id IN (
    SELECT v.cliente_id
    FROM dbo.Venta v
    GROUP BY v.cliente_id
    HAVING SUM(v.total_venta) > (
        SELECT AVG(t.total_por_cliente * 1.0)
        FROM (
            SELECT SUM(total_venta) AS total_por_cliente
            FROM dbo.Venta
            GROUP BY cliente_id
        ) t
    )
);
GO


/* =========================================================
   1. Productos con precio de venta superior al promedio
   ========================================================= */
SELECT
    p.producto_id,
    p.nombre
FROM producto p
WHERE p.producto_id IN (
    SELECT pp.producto_id
    FROM precios_producto pp
    WHERE pp.precio > (
        SELECT AVG(precio)
        FROM precios_producto
    )
);


/* =========================================================
   2. Clientes que han comprado más que el promedio general
   ========================================================= */
SELECT
    c.cliente_id,
    c.nombre
FROM cliente c
WHERE c.cliente_id IN (
    SELECT v.cliente_id
    FROM venta v
    GROUP BY v.cliente_id
    HAVING SUM(v.total_venta) > (
        SELECT AVG(total_por_cliente)
        FROM (
            SELECT SUM(total_venta) AS total_por_cliente
            FROM venta
            GROUP BY cliente_id
        ) AS promedios
    )
);


/* =========================================================
   3. Productos nunca vendidos
   ========================================================= */
SELECT
    p.producto_id,
    p.nombre
FROM producto p
WHERE p.producto_id NOT IN (
    SELECT DISTINCT dv.producto_id
    FROM DetalleVenta dv
);


/* =========================================================
   4. Productos con inventario menor al promedio de inventario
   ========================================================= */
SELECT
    p.id_producto,
    p.nombre_producto,
    i.stock_actual
FROM productos p
INNER JOIN inventario i ON p.id_producto = i.id_producto
WHERE i.stock_actual < (
    SELECT AVG(stock_actual * 1.0)
    FROM inventario
);


/* =========================================================
   5. Proveedores que suministran productos de una categoría específica
      usando subconsulta
   ========================================================= */
SELECT
    pr.id_proveedor,
    pr.nombre_proveedor
FROM proveedores pr
WHERE pr.id_proveedor IN (
    SELECT DISTINCT dp.id_proveedor
    FROM detalle_pedido dp
    WHERE dp.id_producto IN (
        SELECT p.id_producto
        FROM productos p
        WHERE p.id_categoria IN (
            SELECT c.id_categoria
            FROM categorias c
            WHERE c.nombre_categoria = 'Lácteos'
        )
    )
);


/* =========================================================
   6. Productos con el mayor precio registrado
   ========================================================= */
SELECT
    p.id_producto,
    p.nombre_producto,
    pp.precio
FROM productos p
INNER JOIN precios_producto pp ON p.id_producto = pp.id_producto
WHERE pp.precio = (
    SELECT MAX(precio)
    FROM precios_producto
);







