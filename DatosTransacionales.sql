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
