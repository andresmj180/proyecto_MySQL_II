DELIMITER $$

--  TRG 1: validar que no se inserte detalle_venta con cantidad <= 0
CREATE TRIGGER trg_validar_cantidad_detalle_venta
BEFORE INSERT ON detalle_venta
FOR EACH ROW
BEGIN
  IF NEW.cantidad <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cantidad en detalle de venta debe ser mayor que 0';
  END IF;
END$$

--  TRG 2: validar stock disponible antes de insertar detalle_venta (check previo)
CREATE TRIGGER trg_stock_disponible_before_insert
BEFORE INSERT ON detalle_venta
FOR EACH ROW
BEGIN
  DECLARE v_stock DECIMAL(12,2);
  SELECT IFNULL(cantidad,0) INTO v_stock FROM inventario WHERE id_producto = NEW.id_producto;
  IF v_stock < NEW.cantidad THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Stock insuficiente (trigger)';
  END IF;
END$$

--  TRG 3: actualizar inventario AFTER INSERT detalle_venta (resta stock)
CREATE TRIGGER trg_actualizar_inventario_after_venta
AFTER INSERT ON detalle_venta
FOR EACH ROW
BEGIN
  UPDATE inventario SET cantidad = GREATEST(0, cantidad - NEW.cantidad) WHERE id_producto = NEW.id_producto;
END$$

--  TRG 4: registrar historial de cambio de salario (si existiera table historial, aquí usamos INSERT en mantenimiento como proxy no ideal)
CREATE TRIGGER trg_historial_salario
AFTER UPDATE ON empleado
FOR EACH ROW
BEGIN
  IF OLD.salario <> NEW.salario THEN
    --  En este esquema no hay tabla historial_salario; por seguridad sólo hacemos SELECT (no modificamos)
    SELECT CONCAT('Cambio salario: ', OLD.salario, ' -> ', NEW.salario) AS evento;
  END IF;
END$$

--  TRG 5: evitar eliminar producto si hay stock > 0
CREATE TRIGGER trg_prevent_delete_producto
BEFORE DELETE ON producto
FOR EACH ROW
BEGIN
  IF (SELECT IFNULL(cantidad,0) FROM inventario WHERE id_producto = OLD.id_producto) > 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No puede eliminarse producto con stock > 0';
  END IF;
END$$

--  TRG 6: cuando se inserte mantenimiento, marcar maquinaria como 'En Mantenimiento'
CREATE TRIGGER trg_maintenance_set_status
AFTER INSERT ON mantenimiento
FOR EACH ROW
BEGIN
  UPDATE maquinaria SET estado = 'En Mantenimiento' WHERE id_maquinaria = NEW.id_maquinaria;
END$$

--  TRG 7: cuando se actualice mantenimiento y costo cambie, devolver mensaje (demo)
CREATE TRIGGER trg_after_update_mantenimiento
AFTER UPDATE ON mantenimiento
FOR EACH ROW
BEGIN
  IF OLD.costo <> NEW.costo THEN
    SELECT CONCAT('Costo mantenimiento actualizado para maquinaria ', NEW.id_maquinaria) AS aviso;
  END IF;
END$$

--  TRG 8: al insertar compra, si producto no está en inventario, crear registro
CREATE TRIGGER trg_after_insert_compra
AFTER INSERT ON compra
FOR EACH ROW
BEGIN
  --  No hay detalle_compra en este esquema, por eso sólo registramos evento
  SELECT CONCAT('Compra registrada ID:', NEW.id_compra) AS info;
END$$

--  TRG 9: al insertar cliente, validar teléfono no vacío
CREATE TRIGGER trg_before_insert_cliente
BEFORE INSERT ON cliente
FOR EACH ROW
BEGIN
  IF NEW.telefono IS NULL OR NEW.telefono = '' THEN
    SET NEW.telefono = 'No especificado';
  END IF;
END$$

--  TRG 10: al insertar empleado, si salario NULL, poner 0
CREATE TRIGGER trg_before_insert_empleado_set_default_salario
BEFORE INSERT ON empleado
FOR EACH ROW
BEGIN
  IF NEW.salario IS NULL THEN
    SET NEW.salario = 0;
  END IF;
END$$

--  TRG 11: evitar crear proveedor sin nombre
CREATE TRIGGER trg_before_insert_proveedor_nombre
BEFORE INSERT ON proveedor
FOR EACH ROW
BEGIN
  IF NEW.nombre IS NULL OR NEW.nombre = '' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Proveedor debe tener nombre';
  END IF;
END$$

--  TRG 12: asegurar que venta tenga total positivo
CREATE TRIGGER trg_before_insert_venta_total
BEFORE INSERT ON venta
FOR EACH ROW
BEGIN
  IF NEW.total < 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Total de venta no puede ser negativo';
  END IF;
END$$

--  TRG 13: al eliminar mantenimiento, marcar maquina operativa (si no hay otras razones)
CREATE TRIGGER trg_after_delete_mantenimiento
AFTER DELETE ON mantenimiento
FOR EACH ROW
BEGIN
  UPDATE maquinaria SET estado = 'Operativa' WHERE id_maquinaria = OLD.id_maquinaria;
END$$

--  TRG 14: al insertar lote, si tamaño_ha es NULL poner 0
CREATE TRIGGER trg_before_insert_lote_default_ha
BEFORE INSERT ON lote
FOR EACH ROW
BEGIN
  IF NEW.tamaño_ha IS NULL THEN
    SET NEW.tamaño_ha = 0;
  END IF;
END$$

--  TRG 15: al actualizar inventario, evitar poner valores negativos
CREATE TRIGGER trg_before_update_inventario_no_negative
BEFORE UPDATE ON inventario
FOR EACH ROW
BEGIN
  IF NEW.cantidad < 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Inventario no puede ser negativo';
  END IF;
END$$

DELIMITER ;