DELIMITER //

--  1. Reporte mensual de ventas (ejemplo simplificado: inserta total ventas del mes en tabla reporte_ventas)
CREATE TABLE IF NOT EXISTS reporte_ventas (
  id_reporte INT AUTO_INCREMENT PRIMARY KEY,
  mes INT,
  anio INT,
  total_ventas DECIMAL(15,2)
);
// Evento que corre el primer día de cada mes para reporte mes anterior
CREATE EVENT IF NOT EXISTS reporte_mensual_ventas
ON SCHEDULE EVERY 1 MONTH
STARTS '2025-09-01 00:00:00'
DO
BEGIN
  DECLARE mes INT;
  DECLARE anio INT;
  SET mes = MONTH(CURRENT_DATE - INTERVAL 1 MONTH);
  SET anio = YEAR(CURRENT_DATE - INTERVAL 1 MONTH);
  INSERT INTO reporte_ventas(mes, anio, total_ventas)
  SELECT mes, anio, IFNULL(SUM(total),0)
  FROM venta
  WHERE MONTH(fecha) = mes AND YEAR(fecha) = anio;
END;
//

--  2. Actualizar salarios (ejemplo: aumento del 5% anual el 1 de enero)
CREATE EVENT IF NOT EXISTS aumento_salarial_anual
ON SCHEDULE EVERY 1 YEAR
STARTS '2026-01-01 00:00:00'
DO
BEGIN
  UPDATE empleado SET salario = salario * 1.05;
END;
//

--  3. Actualizar inventario diario (ejemplo: podría restar productos vendidos en el día, simplificado)
CREATE EVENT IF NOT EXISTS actualizar_inventario_diario
ON SCHEDULE EVERY 1 DAY
STARTS '2025-08-11 00:00:00'
DO
BEGIN
  --  Ejemplo: restar las cantidades vendidas en el día a inventario (simplificado)
  UPDATE inventario i
  JOIN (
    SELECT id_producto, SUM(cantidad) as total_vendido
    FROM detalle_venta dv
    JOIN venta v ON dv.id_venta = v.id_venta
    WHERE v.fecha = CURRENT_DATE()
    GROUP BY id_producto
  ) AS ventas_dia ON i.id_producto = ventas_dia.id_producto
  SET i.cantidad = i.cantidad - ventas_dia.total_vendido;
END;
//

--  4. Limpieza de datos antiguos (ejemplo: borrar ventas con fecha anterior a 5 años)
CREATE EVENT IF NOT EXISTS limpieza_ventas_antiguas
ON SCHEDULE EVERY 1 MONTH
STARTS '2025-08-01 01:00:00'
DO
BEGIN
  DELETE FROM detalle_venta WHERE id_venta IN (
    SELECT id_venta FROM venta WHERE fecha < DATE_SUB(CURRENT_DATE(), INTERVAL 5 YEAR)
  );
  DELETE FROM venta WHERE fecha < DATE_SUB(CURRENT_DATE(), INTERVAL 5 YEAR);
END;
//

--  5. Resumen mensual de mantenimiento
CREATE TABLE IF NOT EXISTS reporte_mantenimiento (
  id_reporte INT AUTO_INCREMENT PRIMARY KEY,
  mes INT,
  anio INT,
  total_mantenimiento DECIMAL(15,2)
);
CREATE EVENT IF NOT EXISTS reporte_mantenimiento_mensual
ON SCHEDULE EVERY 1 MONTH
STARTS '2025-09-01 01:00:00'
DO
BEGIN
  DECLARE mes INT;
  DECLARE anio INT;
  SET mes = MONTH(CURRENT_DATE - INTERVAL 1 MONTH);
  SET anio = YEAR(CURRENT_DATE - INTERVAL 1 MONTH);
  INSERT INTO reporte_mantenimiento(mes, anio, total_mantenimiento)
  SELECT mes, anio, IFNULL(SUM(costo),0)
  FROM mantenimiento
  WHERE MONTH(fecha) = mes AND YEAR(fecha) = anio;
END;
//

--  6. Actualizar estado maquinaria mensual (ejemplo simple, todos a "Disponible" el 1 de cada mes)
CREATE EVENT IF NOT EXISTS reset_estado_maquinaria
ON SCHEDULE EVERY 1 MONTH
STARTS '2025-09-01 00:00:00'
DO
BEGIN
  UPDATE maquinaria SET estado = 'Disponible';
END;
//

--  7. Enviar recordatorio (simulado con insert en tabla log) para mantenimiento próximo
CREATE TABLE IF NOT EXISTS log_recordatorios (
  id_log INT AUTO_INCREMENT PRIMARY KEY,
  mensaje VARCHAR(255),
  fecha DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE EVENT IF NOT EXISTS recordatorio_mantenimiento
ON SCHEDULE EVERY 1 WEEK
STARTS '2025-08-10 08:00:00'
DO
BEGIN
  INSERT INTO log_recordatorios (mensaje)
  SELECT CONCAT('Revisar mantenimiento de maquinaria ID ', id_maquinaria)
  FROM maquinaria WHERE estado = 'Necesita mantenimiento';
END;
//

--  8. Actualizar inventario semanal (ejemplo hipotético: revisión de stock)
CREATE EVENT IF NOT EXISTS revision_inventario_semanal
ON SCHEDULE EVERY 1 WEEK
STARTS '2025-08-10 06:00:00'
DO
BEGIN
  --  Se podría generar alertas o ajustes; aquí solo un log
  INSERT INTO log_recordatorios (mensaje) VALUES ('Revisión semanal de inventario realizada.');
END;
//

--  9. Actualizar lista de precios trimestral (ejemplo simple, no cambia valores)
CREATE EVENT IF NOT EXISTS actualizar_precios_trimestral
ON SCHEDULE EVERY 3 MONTH
STARTS '2025-10-01 00:00:00'
DO
BEGIN
  --  Placeholder para actualización de precios
  INSERT INTO log_recordatorios (mensaje) VALUES ('Actualización trimestral de precios realizada.');
END;
//

--  10. Generar informe anual ventas
CREATE TABLE IF NOT EXISTS reporte_ventas_anual (
  id_reporte INT AUTO_INCREMENT PRIMARY KEY,
  anio INT,
  total_ventas DECIMAL(15,2)
);
CREATE EVENT IF NOT EXISTS reporte_anual_ventas
ON SCHEDULE EVERY 1 YEAR
STARTS '2026-01-01 02:00:00'
DO
BEGIN
  DECLARE anio INT;
  SET anio = YEAR(CURRENT_DATE - INTERVAL 1 YEAR);
  INSERT INTO reporte_ventas_anual(anio, total_ventas)
  SELECT anio, IFNULL(SUM(total),0) FROM venta WHERE YEAR(fecha) = anio;
END;
//

--  11. Actualizar estado clientes inactivos (ejemplo: clientes sin venta en 1 año)
CREATE TABLE IF NOT EXISTS cliente_estado (
  id_cliente INT PRIMARY KEY,
  estado VARCHAR(20)
);
CREATE EVENT IF NOT EXISTS actualizar_estado_clientes
ON SCHEDULE EVERY 1 MONTH
STARTS '2025-08-01 03:00:00'
DO
BEGIN
  INSERT INTO cliente_estado(id_cliente, estado)
  SELECT c.id_cliente, IF(MAX(v.fecha) < DATE_SUB(CURRENT_DATE(), INTERVAL 1 YEAR), 'Inactivo', 'Activo')
  FROM cliente c
  LEFT JOIN venta v ON c.id_cliente = v.id_cliente
  GROUP BY c.id_cliente
  ON DUPLICATE KEY UPDATE estado=VALUES(estado);
END;
//

--  12. Backup automático simplificado (ejemplo log)
CREATE EVENT IF NOT EXISTS backup_diario
ON SCHEDULE EVERY 1 DAY
STARTS '2025-08-11 02:00:00'
DO
BEGIN
  INSERT INTO log_recordatorios (mensaje) VALUES ('Backup diario de base de datos realizado.');
END;
//

--  13. Actualizar salarios por cargo (ejemplo: 3% cada 6 meses)
CREATE EVENT IF NOT EXISTS aumento_semestral_cargo
ON SCHEDULE EVERY 6 MONTH
STARTS '2025-08-01 00:00:00'
DO
BEGIN
  UPDATE empleado SET salario = salario * 1.03;
END;
//

--  14. Reiniciar reportes temporales mensual
CREATE EVENT IF NOT EXISTS limpiar_reportes_mensuales
ON SCHEDULE EVERY 1 MONTH
STARTS '2025-09-02 01:00:00'
DO
BEGIN
  DELETE FROM reporte_ventas WHERE mes < MONTH(CURRENT_DATE() - INTERVAL 6 MONTH);
  DELETE FROM reporte_mantenimiento WHERE mes < MONTH(CURRENT_DATE() - INTERVAL 6 MONTH);
END;
//

--  15. Revisar maquinaria fuera de servicio semanalmente (cambia estado)
CREATE EVENT IF NOT EXISTS actualizar_maquinaria_fuera_servicio
ON SCHEDULE EVERY 1 WEEK
STARTS '2025-08-10 07:00:00'
DO
BEGIN
  UPDATE maquinaria SET estado = 'Fuera de servicio' WHERE estado = 'Dañada';
END;
//

DELIMITER ;
