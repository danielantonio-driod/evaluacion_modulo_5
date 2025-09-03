# Inventario Demo (MySQL 8.0)

Sistema mínimo de gestión de inventario con **productos**, **proveedores** y **transacciones** (compras/ventas). Mantiene **stock** con **triggers**, asegura **integridad referencial** y entrega **procedimientos** para operaciones atómicas.

## Requisitos
- MySQL 8.0+
- Usuario con privilegios para crear BD.

## Instalación rápida
1. Ejecuta `esquema.sql`
2. Ejecuta `procedimientos.sql`
3. (Opcional) Ejecuta `fuentes.sql`
4. Explora con `consultas.sql`

## Modelo de datos
- **productos**(producto_id, nombre, descripcion, precio, stock, activo)
- **proveedores**(proveedor_id, nombre, direccion, telefono, email)
- **transacciones**(transaccion_id, tipo=[COMPRA|VENTA], fecha, cantidad, producto_id, proveedor_id?, precio_unitario, nota)

**Reglas:**
- `COMPRA` requiere `proveedor_id`.
- `VENTA` obliga `proveedor_id` = `NULL`.
- `cantidad > 0`, `precio > 0`, `stock >= 0`.
- Triggers mantienen el **stock** y evitan **ventas sin stock**.

## Operación
- **Compra:** `CALL comprar_producto(prod, prov, cant, precio_unit, 'YYYY-MM-DD');`
- **Venta:** `CALL vender_producto(prod, cant, precio_unit, 'YYYY-MM-DD');`
- **Anular:** `CALL anular_transaccion(id_transaccion);`

## Consultas útiles
- Productos disponibles, proveedores por producto, transacciones por fecha.
- Agregados (SUM/COUNT), ventas del **mes anterior**, **JOINs** y **subconsultas** (no vendidos 30 días).
- **Stock valorizado**.

## Normalización (3FN)
- Sin redundancias: cada tabla mantiene atributos propios de su PK.
- **precio_unitario** en `transacciones` como **snapshot** (desnormalización consciente para reportes históricos).
- Se evita borrar productos con historial: usar `activo=0`.

## Errores y transacciones
- Procedimientos usan `START TRANSACTION` + `COMMIT/ROLLBACK`.
- Triggers lanzan `SIGNAL` ante stock insuficiente.
