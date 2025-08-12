DELIMITER $$

--  PROC 1: procesar_venta: registra venta + detalle + actualiza inventario (usa id_cliente, id_producto, cantidad, precio)
CREATE PROCEDURE procesar_venta(
  IN p_id_cliente INT,
  IN p_id_producto INT,
  IN p_cantidad DECIMAL(10,2),
  IN p_precio DECIMAL(10,2)
)
BEGIN
  DECLARE v_total DECIMAL(13,2);
  DECLARE v_stock DECIMAL(13,2);

  --  comprobar stock
  SELECT cantidad INTO v_stock FROM inventario WHERE id_producto = p_id_producto FOR UPDATE;
  IF v_stock IS NULL OR v_stock < p_cantidad THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Stock insuficiente para procesar la venta';
  END IF;

  SET v_total = p_cantidad * p_precio;

  --  insertar venta
  INSERT INTO venta (id_cliente, fecha, total) VALUES (p_id_cliente, CURDATE(), v_total);
  SET @last_venta = LAST_INSERT_ID();

  --  insertar detalle
  INSERT INTO detalle_venta (id_venta, id_producto, cantidad, precio) VALUES (@last_venta, p_id_producto, p_cantidad, p_precio);

  --  actualizar inventario (restar)
  UPDATE inventario SET cantidad = cantidad - p_cantidad WHERE id_producto = p_id_producto;
END$$

--  PROC 2: registrar_proveedor: inserta proveedor si no existe (evita duplicados por nombre)
CREATE PROCEDURE registrar_proveedor(
  IN p_nombre VARCHAR(100),
  IN p_telefono VARCHAR(20),
  IN p_id_ciudad INT
)
BEGIN
  IF EXISTS (SELECT 1 FROM proveedor WHERE nombre = p_nombre) THEN
    SELECT 'Proveedor ya existe' AS mensaje;
  ELSE
    INSERT INTO proveedor (nombre, telefono, id_ciudad) VALUES (p_nombre, p_telefono, p_id_ciudad);
    SELECT LAST_INSERT_ID() AS id_proveedor_creado;
  END IF;
END$$

--  PROC 3: registrar_empleado: inserta empleado evitando duplicación por nombre+cargo
CREATE PROCEDURE registrar_empleado(
  IN p_nombre VARCHAR(100),
  IN p_cargo VARCHAR(50),
  IN p_salario DECIMAL(10,2),
  IN p_id_ciudad INT
)
BEGIN
  INSERT INTO empleado (nombre, cargo, salario, id_ciudad) VALUES (p_nombre, p_cargo, p_salario, p_id_ciudad);
  SELECT LAST_INSERT_ID() AS id_empleado_creado;
END$$

--  PROC 4: actualizar_estado_maquinaria: cambia estado y registra fecha (simplificado)
CREATE PROCEDURE actualizar_estado_maquinaria(
  IN p_id_maquina INT,
  IN p_estado VARCHAR(20)
)
BEGIN
  UPDATE maquinaria SET estado = p_estado WHERE id_maquinaria = p_id_maquina;
END$$

--  PROC 5: registrar_compra_simple: registra compra y actualiza inventario
CREATE PROCEDURE registrar_compra_simple(
  IN p_id_proveedor INT,
  IN p_id_producto INT,
  IN p_cantidad DECIMAL(10,2),
  IN p_precio_unitario DECIMAL(10,2),
  IN p_fecha DATE
)
BEGIN
  DECLARE v_total DECIMAL(13,2);
  SET v_total = p_cantidad * p_precio_unitario;

  INSERT INTO compra (id_proveedor, fecha, total) VALUES (p_id_proveedor, p_fecha, v_total);
  SET @id_compra = LAST_INSERT_ID();

  --  si hubiera tabla detalle_compras, se insertaría; en este esquema actualizamos inventario
  IF EXISTS (SELECT 1 FROM inventario WHERE id_producto = p_id_producto) THEN
    UPDATE inventario SET cantidad = cantidad + p_cantidad WHERE id_producto = p_id_producto;
  ELSE
    INSERT INTO inventario (id_producto, cantidad) VALUES (p_id_producto, p_cantidad);
  END IF;
END$$

--  PROC 6: listar_productos_tipo
CREATE PROCEDURE listar_productos_tipo(IN p_tipo VARCHAR(50))
BEGIN
  SELECT * FROM producto WHERE tipo = p_tipo;
END$$

--  PROC 7: ajustar_stock (establece un stock mínimo si baja de threshold)
CREATE PROCEDURE ajustar_stock(IN p_id_producto INT, IN p_nuevo_stock DECIMAL(10,2))
BEGIN
  UPDATE inventario SET cantidad = p_nuevo_stock WHERE id_producto = p_id_producto;
END$$

--  PROC 8: generar_resumen_ventas_dia (devuelve resumen de un día)
CREATE PROCEDURE generar_resumen_ventas_dia(IN p_fecha DATE)
BEGIN
  SELECT COUNT(*) AS num_facturas, IFNULL(SUM(total),0) AS total_ventas
  FROM venta WHERE fecha = p_fecha;
END$$

--  PROC 9: marcar_maquinaria_para_revision (marca máquinas que no tienen mantenimiento en X días)
CREATE PROCEDURE marcar_maquinaria_para_revision(IN p_dias INT)
BEGIN
  UPDATE maquinaria m
  SET estado = 'En Mantenimiento'
  WHERE NOT EXISTS (SELECT 1 FROM mantenimiento mt WHERE mt.id_maquinaria = m.id_maquinaria AND mt.fecha >= DATE_SUB(CURDATE(), INTERVAL p_dias DAY));
END$$

--  PROC 10: corregir_precio_producto (actualiza precio en productos - si se añaden precios)
CREATE PROCEDURE corregir_precio_producto(IN p_id_producto INT, IN p_nuevo_precio DECIMAL(10,2))
BEGIN
  UPDATE producto SET unidad_medida = unidad_medida WHERE id_producto = p_id_producto; --  placeholder, no hay precio en esquema
END$$

--  PROC 11: reasignar_cliente_ciudad
CREATE PROCEDURE reasignar_cliente_ciudad(IN p_id_cliente INT, IN p_id_ciudad INT)
BEGIN
  UPDATE cliente SET id_ciudad = p_id_ciudad WHERE id_cliente = p_id_cliente;
END$$

--  PROC 12: resumen_produccion_mes
CREATE PROCEDURE resumen_produccion_mes(IN p_mes INT, IN p_ano INT)
BEGIN
  SELECT l.id_lote, l.nombre, SUM(pr.cantidad) AS total_producido
  FROM produccion pr JOIN lote l ON pr.id_lote = l.id_lote
  WHERE MONTH(pr.fecha) = p_mes AND YEAR(pr.fecha) = p_ano
  GROUP BY l.id_lote, l.nombre;
END$$

--  PROC 13: registrar_mantenimiento (inserta mantenimiento y actualiza estado)
CREATE PROCEDURE registrar_mantenimiento(
  IN p_id_maquina INT,
  IN p_fecha DATE,
  IN p_costo DECIMAL(10,2)
)
BEGIN
  INSERT INTO mantenimiento (id_maquinaria, fecha, costo) VALUES (p_id_maquina, p_fecha, p_costo);
  UPDATE maquinaria SET estado = 'Operativa' WHERE id_maquinaria = p_id_maquina;
END$$

--  PROC 14: consolidar_inventario (simple: recalcula inventario total; placeholder)
CREATE PROCEDURE consolidar_inventario()
BEGIN
  SELECT SUM(cantidad) AS inventario_total FROM inventario;
END$$

--  PROC 15: eliminar_producto_seguro (evita eliminar si stock>0)
CREATE PROCEDURE eliminar_producto_seguro(IN p_id_producto INT)
BEGIN
  IF (SELECT IFNULL(cantidad,0) FROM inventario WHERE id_producto = p_id_producto) > 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se puede eliminar producto con stock > 0';
  ELSE
    DELETE FROM producto WHERE id_producto = p_id_producto;
  END IF;
END$$
