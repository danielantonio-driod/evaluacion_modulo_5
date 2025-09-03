-- 02_procedures.sql
USE inventario_demo;

DELIMITER $$

-- COMPRA: inserta transacción y actualiza stock (vía trigger)
CREATE PROCEDURE comprar_producto(
  IN p_producto_id INT,
  IN p_proveedor_id INT,
  IN p_cantidad INT,
  IN p_precio_unitario DECIMAL(10,2),
  IN p_fecha DATE
)
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
    INSERT INTO transacciones (tipo, fecha, cantidad, producto_id, proveedor_id, precio_unitario, nota)
    VALUES ('COMPRA', COALESCE(p_fecha, CURDATE()), p_cantidad, p_producto_id, p_proveedor_id, p_precio_unitario, 'Compra vía SP');
  COMMIT;
END$$

-- VENTA: valida stock por trigger; proveedor_id debe ser NULL
CREATE PROCEDURE vender_producto(
  IN p_producto_id INT,
  IN p_cantidad INT,
  IN p_precio_unitario DECIMAL(10,2),
  IN p_fecha DATE
)
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
    INSERT INTO transacciones (tipo, fecha, cantidad, producto_id, proveedor_id, precio_unitario, nota)
    VALUES ('VENTA', COALESCE(p_fecha, CURDATE()), p_cantidad, p_producto_id, NULL, p_precio_unitario, 'Venta vía SP');
  COMMIT;
END$$

-- ANULAR: elimina por ID (revierte stock por trigger)
CREATE PROCEDURE anular_transaccion(IN p_transaccion_id INT)
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
    DELETE FROM transacciones WHERE transaccion_id = p_transaccion_id;
  COMMIT;
END$$

DELIMITER ;
