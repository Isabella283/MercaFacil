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
