-- 04_queries.sql
USE inventario_demo;

-- ========== Consultas básicas ==========
-- Productos disponibles
SELECT producto_id, nombre, descripcion, precio, stock
FROM productos
WHERE activo = 1
ORDER BY nombre;

-- Proveedores que suministraron un producto X (ej: 1)
SELECT DISTINCT pr.proveedor_id, pr.nombre, pr.email
FROM proveedores pr
JOIN transacciones t ON t.proveedor_id = pr.proveedor_id
WHERE t.tipo = 'COMPRA' AND t.producto_id = 1
ORDER BY pr.nombre;

-- Transacciones en fecha específica
SELECT * FROM transacciones WHERE fecha = '2025-08-05';

-- Agregaciones: total vendidas y valor total compras
SELECT
  SUM(CASE WHEN tipo='VENTA'  THEN cantidad ELSE 0 END) AS total_unidades_vendidas,
  SUM(CASE WHEN tipo='COMPRA' THEN cantidad ELSE 0 END) AS total_unidades_compradas
FROM transacciones;

-- Valor total de compras (usa snapshot precio_unitario)
SELECT SUM(CASE WHEN tipo='COMPRA' THEN cantidad * precio_unitario ELSE 0 END) AS valor_total_compras
FROM transacciones;

-- ========== Consultas complejas ==========
-- Total de ventas del mes anterior (dinámico)
SELECT
  p.producto_id,
  p.nombre,
  SUM(t.cantidad) AS unidades_vendidas_mes_anterior
FROM transacciones t
JOIN productos p ON p.producto_id = t.producto_id
WHERE t.tipo = 'VENTA'
  AND t.fecha >= DATE_FORMAT(DATE_SUB(CURDATE(), INTERVAL 1 MONTH), '%Y-%m-01')
  AND t.fecha <  DATE_FORMAT(CURDATE(), '%Y-%m-01')
GROUP BY p.producto_id, p.nombre
ORDER BY unidades_vendidas_mes_anterior DESC;

-- JOINs: detalle de compras
SELECT
  t.transaccion_id, t.fecha, t.cantidad, t.precio_unitario,
  p.nombre  AS producto,
  pr.nombre AS proveedor
FROM transacciones t
JOIN productos   p  ON p.producto_id  = t.producto_id
LEFT JOIN proveedores pr ON pr.proveedor_id = t.proveedor_id
WHERE t.tipo = 'COMPRA'
ORDER BY t.fecha DESC;

-- Subconsulta: productos NO vendidos en últimos 30 días
SELECT *
FROM productos prod
WHERE prod.activo = 1
  AND prod.producto_id NOT IN (
    SELECT DISTINCT t.producto_id
    FROM transacciones t
    WHERE t.tipo = 'VENTA'
      AND t.fecha >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
  );

-- Reporte: stock valorizado actual (precio * stock)
SELECT
  p.producto_id,
  p.nombre,
  p.stock,
  p.precio,
  (p.stock * p.precio) AS valor_stock
FROM productos p
WHERE p.activo = 1
ORDER BY valor_stock DESC;
