-- 03_seed.sql
USE inventario_demo;

INSERT INTO proveedores (nombre, direccion, telefono, email) VALUES
('Proveedor Andes',  'Av. Norte 123', '22223333', 'andes@provee.com'),
('Tecno Sur SA',     'Calle Sur 55',  '22224444', 'ventas@tecnosur.com');

INSERT INTO productos (nombre, descripcion, precio, stock, activo) VALUES
('Teclado Mecánico', 'Switch azul',     42000, 10, 1),
('Mouse Óptico',     '16000 DPI',       28000, 20, 1),
('Pantalla 27"',     '144Hz IPS',      220000,  5, 1);

-- Compras y ventas de ejemplo
CALL comprar_producto(1, 1, 5,  41000, '2025-08-01');
CALL comprar_producto(2, 2, 10, 27000, '2025-08-03');
CALL vender_producto (1, 3,  45000, '2025-08-05');
CALL vender_producto (2, 2,  30000, '2025-08-06');

-- Prueba de error: venta sin stock (debería fallar)
-- CALL vender_producto (3, 50, 250000, '2025-08-10');
