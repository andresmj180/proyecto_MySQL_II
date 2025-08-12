USE finca_agricola;

DELIMITER //

--  1. Rendimiento promedio por hectárea para un cultivo (producto)
CREATE FUNCTION rendimiento_promedio(id_producto INT) RETURNS DECIMAL(10,2)
BEGIN
  DECLARE rendimiento DECIMAL(10,2);
  --  Suponiendo que rendimiento se calcula como total vendido dividido por total hectáreas del lote asociado (simplificado)
  SELECT 
    IFNULL(SUM(dv.cantidad) / SUM(l.tamaño_ha), 0)
  INTO rendimiento
  FROM detalle_venta dv
  JOIN venta v ON dv.id_venta = v.id_venta
  JOIN lote l ON l.id_lote = dv.id_producto --  Aquí puede necesitar adaptación según relación real
  WHERE dv.id_producto = id_producto;
  RETURN rendimiento;
END;
//

--  2. Costo operativo total en rango de fechas
CREATE FUNCTION costo_operativo(inicio DATE, fin DATE) RETURNS DECIMAL(10,2)
BEGIN
  DECLARE total DECIMAL(10,2);
  SELECT IFNULL(SUM(costo), 0) INTO total FROM mantenimiento
  WHERE fecha BETWEEN inicio AND fin;
  
  --  Podrías sumar otros costos operativos (salarios, compras)
  RETURN total;
END;
//

--  3. Total ventas en un mes para un producto
CREATE FUNCTION ventas_producto_mes(id_prod INT, mes INT, anio INT) RETURNS DECIMAL(10,2)
BEGIN
  DECLARE total DECIMAL(10,2);
  SELECT IFNULL(SUM(dv.cantidad),0) INTO total
  FROM detalle_venta dv
  JOIN venta v ON dv.id_venta = v.id_venta
  WHERE dv.id_producto = id_prod
   AND MONTH(v.fecha) = mes
   AND YEAR(v.fecha) = anio;
  RETURN total;
END;
//

--  4. Salario promedio por cargo
CREATE FUNCTION salario_promedio(cargo VARCHAR(50)) RETURNS DECIMAL(10,2)
BEGIN
  DECLARE prom DECIMAL(10,2);
  SELECT IFNULL(AVG(salario), 0) INTO prom FROM empleado WHERE cargo = cargo;
  RETURN prom;
END;
//

--  5. Inventario total de un producto
CREATE FUNCTION inventario_producto(id_prod INT) RETURNS DECIMAL(10,2)
BEGIN
  DECLARE cant DECIMAL(10,2);
  SELECT IFNULL(cantidad,0) INTO cant FROM inventario WHERE id_producto = id_prod;
  RETURN cant;
END;
//

--  6. Total compras a un proveedor en rango de fechas
CREATE FUNCTION compras_proveedor(id_prov INT, inicio DATE, fin DATE) RETURNS DECIMAL(10,2)
BEGIN
  DECLARE total DECIMAL(10,2);
  SELECT IFNULL(SUM(total),0) INTO total FROM compra WHERE id_proveedor = id_prov AND fecha BETWEEN inicio AND fin;
  RETURN total;
END;
//

--  7. Número de ventas de un cliente
CREATE FUNCTION num_ventas_cliente(id_cli INT) RETURNS INT
BEGIN
  DECLARE n INT;
  SELECT COUNT(*) INTO n FROM venta WHERE id_cliente = id_cli;
  RETURN n;
END;
//

--  8. Total ventas en un día
CREATE FUNCTION ventas_dia(fecha DATE) RETURNS DECIMAL(10,2)
BEGIN
  DECLARE total DECIMAL(10,2);
  SELECT IFNULL(SUM(total),0) INTO total FROM venta WHERE fecha = fecha;
  RETURN total;
END;
//

--  9. Cantidad de mantenimiento en un rango
CREATE FUNCTION mantenimiento_periodo(inicio DATE, fin DATE) RETURNS INT
BEGIN
  DECLARE n INT;
  SELECT COUNT(*) INTO n FROM mantenimiento WHERE fecha BETWEEN inicio AND fin;
  RETURN n;
END;
//

--  10. Salario máximo en la finca
CREATE FUNCTION salario_max() RETURNS DECIMAL(10,2)
BEGIN
  DECLARE max_sal DECIMAL(10,2);
  SELECT IFNULL(MAX(salario),0) INTO max_sal FROM empleado;
  RETURN max_sal;
END;
//

--  11. Salario mínimo en la finca
CREATE FUNCTION salario_min() RETURNS DECIMAL(10,2)
BEGIN
  DECLARE min_sal DECIMAL(10,2);
  SELECT IFNULL(MIN(salario),0) INTO min_sal FROM empleado;
  RETURN min_sal;
END;
//

--  12. Total productos diferentes vendidos en un mes
CREATE FUNCTION productos_vendidos_mes(mes INT, anio INT) RETURNS INT
BEGIN
  DECLARE n INT;
  SELECT COUNT(DISTINCT dv.id_producto) INTO n
  FROM detalle_venta dv
  JOIN venta v ON dv.id_venta = v.id_venta
  WHERE MONTH(v.fecha) = mes AND YEAR(v.fecha) = anio;
  RETURN n;
END;
//

--  13. Total compras en un mes
CREATE FUNCTION total_compras_mes(mes INT, anio INT) RETURNS DECIMAL(10,2)
BEGIN
  DECLARE total DECIMAL(10,2);
  SELECT IFNULL(SUM(total),0) INTO total FROM compra WHERE MONTH(fecha) = mes AND YEAR(fecha) = anio;
  RETURN total;
END;
//

--  14. Total ventas por ciudad (clientes)
CREATE FUNCTION ventas_por_ciudad(id_ciudad INT) RETURNS DECIMAL(10,2)
BEGIN
  DECLARE total DECIMAL(10,2);
  SELECT IFNULL(SUM(v.total),0) INTO total
  FROM venta v
  JOIN cliente c ON v.id_cliente = c.id_cliente
  WHERE c.id_ciudad = id_ciudad;
  RETURN total;
END;
//

--  15. Inventario total finca (suma todos los productos)
CREATE FUNCTION inventario_total() RETURNS DECIMAL(10,2)
BEGIN
  DECLARE total DECIMAL(10,2);
  SELECT IFNULL(SUM(cantidad),0) INTO total FROM inventario;
  RETURN total;
END;
//

DELIMITER ;
