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
