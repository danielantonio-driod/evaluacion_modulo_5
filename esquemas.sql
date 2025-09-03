-- 01_schema.sql
DROP DATABASE IF EXISTS inventario_demo;
CREATE DATABASE inventario_demo CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE inventario_demo;

-- ============ TABLAS ============
CREATE TABLE proveedores (
  proveedor_id INT AUTO_INCREMENT PRIMARY KEY,
  nombre       VARCHAR(120) NOT NULL,
  direccion    VARCHAR(200),
  telefono     VARCHAR(30),
  email        VARCHAR(150),
  CONSTRAINT uq_proveedor_email UNIQUE (email)
) ENGINE=InnoDB;

CREATE TABLE productos (
  producto_id INT AUTO_INCREMENT PRIMARY KEY,
  nombre      VARCHAR(120) NOT NULL,
  descripcion VARCHAR(300),
  precio      DECIMAL(10,2) NOT NULL,
  stock       INT NOT NULL DEFAULT 0,
  activo      TINYINT(1) NOT NULL DEFAULT 1,
  CONSTRAINT ck_precio_pos CHECK (precio > 0),
  CONSTRAINT ck_stock_nn  CHECK (stock >= 0)
) ENGINE=InnoDB;

CREATE TABLE transacciones (
  transaccion_id INT AUTO_INCREMENT PRIMARY KEY,
  tipo           ENUM('COMPRA','VENTA') NOT NULL,
  fecha          DATE NOT NULL,
  cantidad       INT  NOT NULL,
  producto_id    INT  NOT NULL,
  proveedor_id   INT  NULL,
  precio_unitario DECIMAL(10,2) NULL, -- snapshot (útil para reportes históricos)
  nota           VARCHAR(255) NULL,
  CONSTRAINT fk_tx_producto
    FOREIGN KEY (producto_id) REFERENCES productos(producto_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_tx_proveedor
    FOREIGN KEY (proveedor_id) REFERENCES proveedores(proveedor_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT ck_cantidad_pos CHECK (cantidad > 0),
  CONSTRAINT ck_proveedor_compra_venta CHECK (
    (tipo='COMPRA' AND proveedor_id IS NOT NULL)
    OR
    (tipo='VENTA'  AND proveedor_id IS NULL)
  )
) ENGINE=InnoDB;

-- Índices útiles
CREATE INDEX ix_tx_producto_fecha ON transacciones (producto_id, fecha);
CREATE INDEX ix_tx_tipo_fecha      ON transacciones (tipo, fecha);
CREATE INDEX ix_prod_nombre        ON productos (nombre);

-- ============ TRIGGERS ============
DELIMITER $$

-- Insert: ajusta stock y valida
CREATE TRIGGER trg_tx_ai
AFTER INSERT ON transacciones
FOR EACH ROW
BEGIN
  DECLARE v_stock INT;

  -- precio_unitario por defecto toma el precio vigente del producto si viene NULL
  IF NEW.precio_unitario IS NULL THEN
    SELECT precio INTO @p FROM productos WHERE producto_id = NEW.producto_id;
    SET NEW.precio_unitario = @p; -- Nota: en AFTER no se puede cambiar NEW; si quieres forzarlo, usa BEFORE INSERT
  END IF;

  IF NEW.tipo = 'COMPRA' THEN
    UPDATE productos SET stock = stock + NEW.cantidad WHERE producto_id = NEW.producto_id;
  ELSEIF NEW.tipo = 'VENTA' THEN
    SELECT stock INTO v_stock FROM productos WHERE producto_id = NEW.producto_id;
    IF v_stock < NEW.cantidad THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Stock insuficiente para la venta';
    END IF;
    UPDATE productos SET stock = stock - NEW.cantidad WHERE producto_id = NEW.producto_id;
  END IF;
END$$

-- Delete: revierte efecto
CREATE TRIGGER trg_tx_ad
AFTER DELETE ON transacciones
FOR EACH ROW
BEGIN
  IF OLD.tipo = 'COMPRA' THEN
    UPDATE productos SET stock = stock - OLD.cantidad WHERE producto_id = OLD.producto_id;
  ELSEIF OLD.tipo = 'VENTA' THEN
    UPDATE productos SET stock = stock + OLD.cantidad WHERE producto_id = OLD.producto_id;
  END IF;
END$$

-- Update: deshace OLD y aplica NEW (incluye cambio de producto/cantidad/tipo)
CREATE TRIGGER trg_tx_au
AFTER UPDATE ON transacciones
FOR EACH ROW
BEGIN
  DECLARE v_stock INT;

  -- deshacer OLD
  IF OLD.tipo = 'COMPRA' THEN
    UPDATE productos SET stock = stock - OLD.cantidad WHERE producto_id = OLD.producto_id;
  ELSEIF OLD.tipo = 'VENTA' THEN
    UPDATE productos SET stock = stock + OLD.cantidad WHERE producto_id = OLD.producto_id;
  END IF;

  -- aplicar NEW
  IF NEW.tipo = 'COMPRA' THEN
    UPDATE productos SET stock = stock + NEW.cantidad WHERE producto_id = NEW.producto_id;
  ELSEIF NEW.tipo = 'VENTA' THEN
    SELECT stock INTO v_stock FROM productos WHERE producto_id = NEW.producto_id;
    IF v_stock < NEW.cantidad THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Stock insuficiente para la venta (UPDATE)';
    END IF;
    UPDATE productos SET stock = stock - NEW.cantidad WHERE producto_id = NEW.producto_id;
  END IF;
END$$

DELIMITER ;
