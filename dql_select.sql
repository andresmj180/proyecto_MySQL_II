SELECT SUM(cantidad) AS inventario_total FROM inventario;

--  2. Stock por producto (cantidad y unidad)
SELECT p.id_producto, p.nombre, p.unidad_medida, IFNULL(i.cantidad,0) AS stock
FROM producto p
LEFT JOIN inventario i ON p.id_producto = i.id_producto
ORDER BY p.nombre;

--  3. Productos con stock menor a X (parámetro ejemplo 100)
SELECT p.id_producto, p.nombre, i.cantidad
FROM inventario i
JOIN producto p ON i.id_producto = p.id_producto
WHERE i.cantidad < 100
ORDER BY i.cantidad ASC;

--  4. Top 10 productos por stock
SELECT p.nombre, i.cantidad
FROM inventario i JOIN producto p ON i.id_producto = p.id_producto
ORDER BY i.cantidad DESC
LIMIT 10;

--  5. Productos sin inventario (NULL o 0)
SELECT p.id_producto, p.nombre
FROM producto p
LEFT JOIN inventario i ON p.id_producto = i.id_producto
WHERE i.cantidad IS NULL OR i.cantidad = 0;

/* Aggregación + subconsulta */
--  6. Valor total (estimado) del inventario si tuviéramos precio medio por producto (subconsulta ejemplo)
--  (Nota: no hay precio en 'producto', así que usamos AVG precio en detalle_venta como proxy)
SELECT p.id_producto, p.nombre,
    IFNULL(i.cantidad,0) AS cantidad,
    IFNULL((SELECT AVG(precio) FROM detalle_venta WHERE id_producto = p.id_producto),0) AS precio_promedio,
    IFNULL(i.cantidad,0) * IFNULL((SELECT AVG(precio) FROM detalle_venta WHERE id_producto = p.id_producto),0) AS valor_estimado
FROM producto p
LEFT JOIN inventario i ON p.id_producto = i.id_producto;

/* ----------  Producción / Lotes ----------  */
--  7. Producción total por lote
SELECT l.id_lote, l.nombre, SUM(IFNULL(pr.cantidad,0)) AS total_producido
FROM lote l
LEFT JOIN produccion pr ON l.id_lote = pr.id_lote
GROUP BY l.id_lote, l.nombre;

--  8. Producción mensual (año y mes)
SELECT YEAR(fecha) AS ano, MONTH(fecha) AS mes, SUM(cantidad) AS total_por_mes
FROM produccion
GROUP BY YEAR(fecha), MONTH(fecha)
ORDER BY ano, mes;

--  9. Rendimiento promedio por hectárea por lote (subconsulta)
SELECT l.id_lote, l.nombre, l.tamaño_ha,
    (SELECT IFNULL(SUM(p2.cantidad)/l.tamaño_ha,0) FROM produccion p2 WHERE p2.id_lote = l.id_lote) AS rendimiento_promedio_por_ha
FROM lote l;

/* ----------  Ventas ----------  */
--  10. Ventas totales acumuladas
SELECT SUM(total) AS total_ventas FROM venta;

--  11. Ventas por cliente
SELECT c.id_cliente, c.nombre, COUNT(v.id_venta) AS num_ventas, IFNULL(SUM(v.total),0) AS total_comprado
FROM cliente c
LEFT JOIN venta v ON c.id_cliente = v.id_cliente
GROUP BY c.id_cliente, c.nombre
ORDER BY total_comprado DESC;

--  12. Ventas por mes (últimos 12 meses)
SELECT YEAR(fecha) AS ano, MONTH(fecha) AS mes, SUM(total) AS ventas_mes
FROM venta
WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 12 MONTH)
GROUP BY YEAR(fecha), MONTH(fecha)
ORDER BY ano, mes;

--  13. Detalle de ventas con producto y cliente
SELECT v.id_venta, v.fecha, c.nombre AS cliente, p.nombre AS producto, dv.cantidad, dv.precio
FROM venta v
JOIN detalle_venta dv ON v.id_venta = dv.id_venta
JOIN producto p ON dv.id_producto = p.id_producto
JOIN cliente c ON v.id_cliente = c.id_cliente
ORDER BY v.fecha DESC;

--  14. Top 10 clientes por gasto
SELECT c.id_cliente, c.nombre, SUM(v.total) AS gasto_total
FROM cliente c
JOIN venta v ON c.id_cliente = v.id_cliente
GROUP BY c.id_cliente, c.nombre
ORDER BY gasto_total DESC
LIMIT 10;

--  15. Top 10 productos más vendidos (por cantidad)
SELECT p.id_producto, p.nombre, SUM(dv.cantidad) AS cantidad_vendida
FROM detalle_venta dv JOIN producto p ON dv.id_producto = p.id_producto
GROUP BY p.id_producto, p.nombre
ORDER BY cantidad_vendida DESC
LIMIT 10;

/* Subconsulta compleja */
--  16. Clientes cuyo gasto está por encima del promedio de todos los clientes (subconsulta agregada)
SELECT id_cliente, nombre, total_compras
FROM (
  SELECT c.id_cliente, c.nombre, IFNULL(SUM(v.total),0) AS total_compras
  FROM cliente c
  LEFT JOIN venta v ON c.id_cliente = v.id_cliente
  GROUP BY c.id_cliente, c.nombre
) t
WHERE total_compras > (SELECT AVG(total_compras) FROM (
             SELECT IFNULL(SUM(v2.total),0) AS total_compras
             FROM cliente c2
             LEFT JOIN venta v2 ON c2.id_cliente = v2.id_cliente
             GROUP BY c2.id_cliente
            ) s);

/* ----------  Compras / Proveedores ----------  */
--  17. Compras totales
SELECT SUM(total) AS total_compras FROM compra;

--  18. Compras por proveedor
SELECT pr.id_proveedor, pr.nombre, COUNT(c.id_compra) AS num_compras, IFNULL(SUM(c.total),0) AS total_proveedor
FROM proveedor pr
LEFT JOIN compra c ON pr.id_proveedor = c.id_proveedor
GROUP BY pr.id_proveedor, pr.nombre
ORDER BY total_proveedor DESC;

--  19. Proveedores sin compras en el último año
SELECT pr.id_proveedor, pr.nombre
FROM proveedor pr
WHERE NOT EXISTS (
  SELECT 1 FROM compra c WHERE c.id_proveedor = pr.id_proveedor AND c.fecha >= DATE_SUB(CURDATE(), INTERVAL 1 YEAR)
);

/* ----------  Costos operativos / Gastos ----------  */
--  20. (Si existiera tabla gastos) Resumen placeholder: total de compras como proxy de costos operativos
SELECT YEAR(fecha) AS ano, MONTH(fecha) AS mes, SUM(total) AS gasto_mes
FROM compra
GROUP BY YEAR(fecha), MONTH(fecha)
ORDER BY ano, mes;

/* ----------  Desempeño de empleados ----------  */
--  21. Empleados y salario
SELECT id_empleado, nombre, cargo, salario FROM empleado ORDER BY salario DESC;

--  22. Promedio salarial por cargo
SELECT cargo, AVG(salario) AS salario_promedio, COUNT(*) AS num_empleados
FROM empleado
GROUP BY cargo
ORDER BY salario_promedio DESC;

/* Subconsulta / correlación */
--  23. Empleados cuyo salario está por encima del salario promedio del cargo (subconsulta correlada)
SELECT e.id_empleado, e.nombre, e.cargo, e.salario
FROM empleado e
WHERE e.salario > (
  SELECT AVG(salario) FROM empleado e2 WHERE e2.cargo = e.cargo
);

/* ----------  Maquinaria y mantenimiento ----------  */
--  24. Maquinaria y estado
SELECT id_maquinaria, nombre, tipo, estado FROM maquinaria ORDER BY nombre;

--  25. Costo total de mantenimiento por máquina
SELECT m.id_maquinaria, m.nombre, IFNULL(SUM(mt.costo),0) AS costo_total
FROM maquinaria m
LEFT JOIN mantenimiento mt ON m.id_maquinaria = mt.id_maquinaria
GROUP BY m.id_maquinaria, m.nombre;

/* ----------  Indicadores / combinadas ----------  */
--  26. Margen estimado por venta (venta.total - costo estimado)
--  (no existe costo de producción por producto; como ejemplo se usa AVG precio de compra en detalle_compras si existiera)
SELECT v.id_venta, v.fecha, v.total,
    (v.total - (SELECT IFNULL(SUM(dc.cantidad * dc.precio_unitario),0) FROM detalle_compras dc JOIN compra c2 ON dc.id_compra = c2.id_compra WHERE c2.fecha <= v.fecha)) AS margen_estimado
FROM venta v
LIMIT 20;

/* ----------  Consultas con ventanas (MySQL 8) ----------  */
--  27. Ventas acumuladas por cliente (running total)
SELECT id_cliente, fecha, total,
    SUM(total) OVER (PARTITION BY id_cliente ORDER BY fecha ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS acumulado_cliente
FROM venta
ORDER BY id_cliente, fecha;

/* ----------  Consultas útiles varias (28-60) ----------  */
--  28. Inventario por tipo de producto
SELECT p.tipo, SUM(i.cantidad) AS total_por_tipo
FROM inventario i JOIN producto p ON i.id_producto = p.id_producto
GROUP BY p.tipo;

--  29. Productos sin ventas (no aparecen en detalle_venta)
SELECT p.id_producto, p.nombre
FROM producto p
LEFT JOIN detalle_venta dv ON p.id_producto = dv.id_producto
WHERE dv.id_detalle IS NULL;

--  30. Ventas promedio por mes (ultimos 12 meses)
SELECT AVG(mes_total) AS promedio_mensual
FROM (
 SELECT YEAR(fecha) ano, MONTH(fecha) mes, SUM(total) AS mes_total
 FROM venta
 WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 12 MONTH)
 GROUP BY YEAR(fecha), MONTH(fecha)
) x;

--  31. Frecuencia de compras por proveedor (count)
SELECT p.nombre, COUNT(c.id_compra) AS frecuencia
FROM proveedor p LEFT JOIN compra c ON p.id_proveedor = c.id_proveedor
GROUP BY p.id_proveedor, p.nombre
ORDER BY frecuencia DESC;

--  32. Productos con mayor crecimiento de ventas (comparar meses: ejemplo mes actual vs anterior)
SELECT p.id_producto, p.nombre,
    COALESCE((SELECT SUM(dv2.cantidad) FROM detalle_venta dv2 JOIN venta v2 ON dv2.id_venta = v2.id_venta WHERE dv2.id_producto = p.id_producto AND YEAR(v2.fecha)=YEAR(CURDATE()) AND MONTH(v2.fecha)=MONTH(CURDATE())),0) AS vendido_mes_actual,
    COALESCE((SELECT SUM(dv3.cantidad) FROM detalle_venta dv3 JOIN venta v3 ON dv3.id_venta = v3.id_venta WHERE dv3.id_producto = p.id_producto AND YEAR(v3.fecha)=YEAR(DATE_SUB(CURDATE(), INTERVAL 1 MONTH)) AND MONTH(v3.fecha)=MONTH(DATE_SUB(CURDATE(), INTERVAL 1 MONTH))),0) AS vendido_mes_anterior
FROM producto p
ORDER BY vendido_mes_actual - vendido_mes_anterior DESC
LIMIT 10;

--  33. Lista de clientes y su última compra (subconsulta)
SELECT c.id_cliente, c.nombre,
    (SELECT MAX(v2.fecha) FROM venta v2 WHERE v2.id_cliente = c.id_cliente) AS ultima_compra
FROM cliente c;

--  34. Productos con precio promedio de venta (por detalle_venta)
SELECT p.id_producto, p.nombre, AVG(dv.precio) AS precio_promedio
FROM producto p JOIN detalle_venta dv ON p.id_producto = dv.id_producto
GROUP BY p.id_producto, p.nombre;

--  35. Compras por mes por proveedor
SELECT pr.id_proveedor, pr.nombre, YEAR(c.fecha) ano, MONTH(c.fecha) mes, SUM(c.total) AS total_mes
FROM compra c JOIN proveedor pr ON c.id_proveedor = pr.id_proveedor
GROUP BY pr.id_proveedor, pr.nombre, YEAR(c.fecha), MONTH(c.fecha)
ORDER BY pr.nombre, ano, mes;

--  36. Lead time promedio entre compra y disponibilidad (ejemplo: no hay fecha de entrada a inventario; placeholder)
SELECT AVG(DATEDIFF(c.fecha, c.fecha)) AS leadtime_placeholder FROM compra c; --  placeholder (necesita tabla movimientos) 

--  37. Proveedores con mayor monto acumulado en compras
SELECT pr.id_proveedor, pr.nombre, SUM(c.total) AS total_proveedor
FROM proveedor pr JOIN compra c ON pr.id_proveedor = c.id_proveedor
GROUP BY pr.id_proveedor, pr.nombre
ORDER BY total_proveedor DESC
LIMIT 10;

--  38. Productos con mayor rotación (ventas / inventario) (usar COALESCE para evitar división por cero)
SELECT p.id_producto, p.nombre,
    COALESCE(SUM(dv.cantidad),0) AS total_vendido,
    COALESCE(i.cantidad,0) AS stock_actual,
    CASE WHEN COALESCE(i.cantidad,0)=0 THEN NULL ELSE SUM(dv.cantidad)/i.cantidad END AS rotacion
FROM producto p
LEFT JOIN detalle_venta dv ON p.id_producto = dv.id_producto
LEFT JOIN inventario i ON p.id_producto = i.id_producto
GROUP BY p.id_producto, p.nombre, i.cantidad
ORDER BY rotacion DESC;

--  39. Ventas por empleado (si existiera relación venta->empleado; no existe en esquema actual) -> placeholder
SELECT 'No aplica' AS nota;

--  40. Maquinaria que no ha tenido mantenimiento en 6 meses
SELECT m.id_maquina, m.nombre
FROM maquinaria m
WHERE NOT EXISTS (
  SELECT 1 FROM mantenimiento mt WHERE mt.id_maquinaria = m.id_maquinaria AND mt.fecha >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH)
);

--  41. Promedio de costo de mantenimiento por máquina
SELECT m.id_maquina, m.nombre, IFNULL(AVG(mt.costo),0) AS costo_promedio
FROM maquinaria m LEFT JOIN mantenimiento mt ON m.id_maquinaria = mt.id_maquinaria
GROUP BY m.id_maquina, m.nombre;

--  42. Productos por tipo y número de registros
SELECT tipo, COUNT(*) AS num_productos FROM producto GROUP BY tipo;

--  43. Clientes por ciudad
SELECT ci.nombre AS ciudad, COUNT(c.id_cliente) AS num_clientes
FROM ciudad ci LEFT JOIN cliente c ON ci.id_ciudad = c.id_ciudad
GROUP BY ci.id_ciudad, ci.nombre;

--  44. Proveedores por ciudad
SELECT ci.nombre AS ciudad, COUNT(pv.id_proveedor) AS num_proveedores
FROM ciudad ci LEFT JOIN proveedor pv ON ci.id_ciudad = pv.id_ciudad
GROUP BY ci.id_ciudad, ci.nombre;

--  45. Inventario promedio por producto
SELECT AVG(cantidad) AS inventario_promedio FROM inventario;

--  46. Productos con ventas en los últimos 30 días
SELECT DISTINCT p.id_producto, p.nombre
FROM producto p JOIN detalle_venta dv ON p.id_producto = dv.id_producto
JOIN venta v ON dv.id_venta = v.id_venta
WHERE v.fecha >= DATE_SUB(CURDATE(), INTERVAL 30 DAY);

--  47. Distribución mensual de ventas (conteo de facturas)
SELECT YEAR(fecha) ano, MONTH(fecha) mes, COUNT(*) AS num_ventas
FROM venta
GROUP BY ano, mes
ORDER BY ano, mes;

--  48. Media y desviación estándar de ventas (por mes) - usa stddev_samp
SELECT YEAR(fecha) ano, MONTH(fecha) mes,
    AVG(total) AS media_mes, STDDEV_SAMP(total) AS desv_mes
FROM venta
GROUP BY ano, mes;

--  49. Comparativo compra vs venta por mes (sumas)
SELECT ano, mes,
    total_compra, total_venta
FROM (
 SELECT YEAR(fecha) ano, MONTH(fecha) mes, SUM(total) AS total_compra, 0 AS total_venta FROM compra GROUP BY ano, mes
 UNION ALL
 SELECT YEAR(fecha) ano, MONTH(fecha) mes, 0 AS total_compra, SUM(total) AS total_venta FROM venta GROUP BY ano, mes
) resumen
GROUP BY ano, mes
ORDER BY ano, mes;

--  50. Fecha de última compra por proveedor
SELECT pr.id_proveedor, pr.nombre,
    (SELECT MAX(c.fecha) FROM compra c WHERE c.id_proveedor = pr.id_proveedor) AS ultima_compra
FROM proveedor pr;

/* ----------  Consultas avanzadas / con subconsultas complejas (51-80) ----------  */

--  51. Productos cuyo stock es menor que la media de su tipo (subconsulta)
SELECT p.id_producto, p.nombre, i.cantidad
FROM producto p
JOIN inventario i ON p.id_producto = i.id_producto
WHERE i.cantidad < (
  SELECT AVG(i2.cantidad) FROM inventario i2 JOIN producto p2 ON i2.id_producto = p2.id_producto WHERE p2.tipo = p.tipo
);

--  52. Ranking de productos por ingresos (cantidad * precio)
SELECT p.id_producto, p.nombre, SUM(dv.cantidad * dv.precio) AS ingresos
FROM detalle_venta dv JOIN producto p ON dv.id_producto = p.id_producto
GROUP BY p.id_producto, p.nombre
ORDER BY ingresos DESC;

--  53. Crecimiento porcentual de ventas mes a mes para un producto específico (id_prod = X)
--  Ejemplo general: product id placeholder -> mostrar método (requiere reemplazar X)
SELECT ano, mes, vendido,
    LAG(vendido) OVER (ORDER BY ano, mes) AS vendido_anterior,
    CASE WHEN LAG(vendido) OVER (ORDER BY ano, mes) IS NULL THEN NULL
      WHEN LAG(vendido) OVER (ORDER BY ano, mes) = 0 THEN NULL
      ELSE ROUND((vendido - LAG(vendido) OVER (ORDER BY ano, mes)) / LAG(vendido) OVER (ORDER BY ano, mes) * 100,2) END AS pct_cambio
FROM (
  SELECT YEAR(v.fecha) ano, MONTH(v.fecha) mes, SUM(dv.cantidad) AS vendido
  FROM venta v JOIN detalle_venta dv ON v.id_venta = dv.id_venta
  WHERE dv.id_producto = 1
  GROUP BY YEAR(v.fecha), MONTH(v.fecha)
) t;

--  54. Clientes con compras en los últimos N días (ejemplo 90)
SELECT DISTINCT c.id_cliente, c.nombre
FROM cliente c JOIN venta v ON c.id_cliente = v.id_cliente
WHERE v.fecha >= DATE_SUB(CURDATE(), INTERVAL 90 DAY);

--  55. Productos con mayor margen teórico (precio venta promedio - precio compra promedio)
--  (requiere detalle_compras; si no existe, se deja como ejemplo con subconsulta vacía)
SELECT p.id_producto, p.nombre,
    IFNULL((SELECT AVG(dv2.precio) FROM detalle_venta dv2 WHERE dv2.id_producto = p.id_producto),0) AS precio_venta_prom,
    IFNULL((SELECT AVG(dc.precio_unitario) FROM detalle_compras dc WHERE dc.id_producto = p.id_producto),0) AS precio_compra_prom,
    IFNULL((SELECT AVG(dv2.precio) FROM detalle_venta dv2 WHERE dv2.id_producto = p.id_producto),0) - IFNULL((SELECT AVG(dc.precio_unitario) FROM detalle_compras dc WHERE dc.id_producto = p.id_producto),0) AS margen_estimado
FROM producto p
ORDER BY margen_estimado DESC;

--  56. Últimas 10 ventas con su detalle
SELECT v.id_venta, v.fecha, c.nombre AS cliente, dv.id_producto, p.nombre AS producto, dv.cantidad, dv.precio
FROM venta v
JOIN cliente c ON v.id_cliente = c.id_cliente
JOIN detalle_venta dv ON v.id_venta = dv.id_venta
JOIN producto p ON dv.id_producto = p.id_producto
ORDER BY v.fecha DESC
LIMIT 10;

--  57. Días con mayores ventas (top 5 por total)
SELECT fecha, SUM(total) AS total_dia
FROM venta
GROUP BY fecha
ORDER BY total_dia DESC
LIMIT 5;

--  58. Productos con ventas recurrentes (venden al menos en 3 meses distintos)
SELECT p.id_producto, p.nombre, COUNT(DISTINCT CONCAT(YEAR(v.fecha),'-',MONTH(v.fecha))) AS meses_vendidos
FROM producto p JOIN detalle_venta dv ON p.id_producto = dv.id_producto JOIN venta v ON dv.id_venta = v.id_venta
GROUP BY p.id_producto, p.nombre
HAVING meses_vendidos >= 3;

--  59. Clientes con promedio de compra por factura mayor a X (ejemplo X=100000)
SELECT c.id_cliente, c.nombre, AVG(v.total) AS promedio_por_factura
FROM cliente c JOIN venta v ON c.id_cliente = v.id_cliente
GROUP BY c.id_cliente, c.nombre
HAVING promedio_por_factura > 100000;

--  60. Producción promedio por lote en los últimos 12 meses
SELECT l.id_lote, l.nombre, AVG(pr.cantidad) AS promedio_12m
FROM lote l JOIN produccion pr ON l.id_lote = pr.id_lote
WHERE pr.fecha >= DATE_SUB(CURDATE(), INTERVAL 12 MONTH)
GROUP BY l.id_lote, l.nombre;

/* ----------  Consultas analíticas y KPI (61-100) ----------  */

--  61. KPI: Ingresos promedio por cliente
SELECT AVG(total_cliente) AS ingreso_promedio_cliente
FROM (
 SELECT id_cliente, SUM(total) AS total_cliente
 FROM venta
 GROUP BY id_cliente
) t;

--  62. KPI: Coeficiente de Gini simplificado (distribución de ventas entre clientes) - aproximación
SELECT 'placeholder' AS nota; --  cálculo complejo fuera del alcance sencillo

--  63. Productos con stock < 10% de la media de su tipo
SELECT p.id_producto, p.nombre, i.cantidad, avg_tipo.media_tipo
FROM producto p
JOIN inventario i ON p.id_producto = i.id_producto
JOIN (
 SELECT p2.tipo, AVG(i2.cantidad) AS media_tipo
 FROM producto p2 JOIN inventario i2 ON p2.id_producto = i2.id_producto
 GROUP BY p2.tipo
) avg_tipo ON avg_tipo.tipo = p.tipo
WHERE i.cantidad < 0.1 * avg_tipo.media_tipo;

--  64. Ventas diarias promedio última semana
SELECT AVG(total_dia) AS promedio_7d FROM (
 SELECT DATE(fecha) fecha_d, SUM(total) total_dia
 FROM venta
 WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)
 GROUP BY DATE(fecha)
) t;

--  65. Clientes inactivos (sin compras en 1 año)
SELECT id_cliente, nombre
FROM cliente
WHERE NOT EXISTS (SELECT 1 FROM venta v WHERE v.id_cliente = cliente.id_cliente AND v.fecha >= DATE_SUB(CURDATE(), INTERVAL 1 YEAR));

--  66. Productos con mayor número de facturas (frecuencia de venta)
SELECT p.id_producto, p.nombre, COUNT(DISTINCT dv.id_venta) AS num_facturas
FROM producto p JOIN detalle_venta dv ON p.id_producto = dv.id_producto
GROUP BY p.id_producto, p.nombre
ORDER BY num_facturas DESC;

--  67. Costo medio de mantenimiento por mes (últimos 12 meses)
SELECT YEAR(fecha) AS ano, MONTH(fecha) AS mes, SUM(costo) AS total_mes, AVG(costo) AS promedio_mes
FROM mantenimiento
WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 12 MONTH)
GROUP BY ano, mes
ORDER BY ano, mes;

--  68. Producto con mayor valor vendido (cantidad*precio)
SELECT p.id_producto, p.nombre, SUM(dv.cantidad * dv.precio) AS valor_vendido
FROM producto p JOIN detalle_venta dv ON p.id_producto = dv.id_producto
GROUP BY p.id_producto, p.nombre
ORDER BY valor_vendido DESC
LIMIT 1;

--  69. Ventas por ciudad (usa cliente->ciudad)
SELECT ci.nombre AS ciudad, SUM(v.total) AS ventas_ciudad
FROM venta v JOIN cliente c ON v.id_cliente = c.id_cliente JOIN ciudad ci ON c.id_ciudad = ci.id_ciudad
GROUP BY ci.id_ciudad, ci.nombre
ORDER BY ventas_ciudad DESC;

--  70. Promedio de días entre mantenimiento por máquina (si hay suficientes datos)
SELECT m.id_maquinaria, m.nombre,
    AVG(DATEDIFF(mt.fecha, LAG(mt.fecha) OVER (PARTITION BY mt.id_maquinaria ORDER BY mt.fecha))) AS dias_entre_mantenimientos
FROM mantenimiento mt JOIN maquinaria m ON mt.id_maquinaria = m.id_maquinaria
GROUP BY m.id_maquinaria, m.nombre;

--  71. Compras promedio por proveedor (últimos 12 meses)
SELECT pr.id_proveedor, pr.nombre, AVG(c.total) AS promedio_compra
FROM proveedor pr JOIN compra c ON pr.id_proveedor = c.id_proveedor
WHERE c.fecha >= DATE_SUB(CURDATE(), INTERVAL 12 MONTH)
GROUP BY pr.id_proveedor, pr.nombre;

--  72. Productos que aumentaron ventas en últimos 3 meses (trend positivo)
SELECT p.id_producto, p.nombre,
    SUM(CASE WHEN v.fecha >= DATE_SUB(CURDATE(), INTERVAL 3 MONTH) THEN dv.cantidad ELSE 0 END) AS ventas_3m,
    SUM(CASE WHEN v.fecha >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH) AND v.fecha < DATE_SUB(CURDATE(), INTERVAL 3 MONTH) THEN dv.cantidad ELSE 0 END) AS ventas_3m_prev
FROM producto p JOIN detalle_venta dv ON p.id_producto = dv.id_producto JOIN venta v ON dv.id_venta = v.id_venta
GROUP BY p.id_producto, p.nombre
HAVING ventas_3m > ventas_3m_prev
ORDER BY ventas_3m - ventas_3m_prev DESC;

--  73. Empleados con más registros en nómina (si existiera nómina) -> placeholder
SELECT 'No aplica' AS nota;

--  74. Índice de diversificación de productos vendidos (número de productos vendidos / total productos)
SELECT (SELECT COUNT(DISTINCT id_producto) FROM detalle_venta) / (SELECT COUNT(*) FROM producto) AS indice_diversificacion;

--  75. Productos vendidos por proveedor (requiere mapping proveedor->producto; placeholder)
SELECT 'Necesita tabla de suministro' AS nota;

--  76. Duración media desde compra hasta venta (requiere trazabilidad) -> placeholder
SELECT 'Necesita tabla de movimientos' AS nota;

--  77. Clientes que sólo compraron un vez (one-timers)
SELECT c.id_clientE, c.nombre
FROM cliente c
JOIN venta v ON c.id_cliente = v.id_cliente
GROUP BY c.id_cliente, c.nombre
HAVING COUNT(v.id_venta) = 1;

--  78. Productos con mayor variación de precio (desviación en detalle_venta)
SELECT p.id_producto, p.nombre, STDDEV_SAMP(dv.precio) AS desv_precio
FROM producto p JOIN detalle_venta dv ON p.id_producto = dv.id_producto
GROUP BY p.id_producto, p.nombre
ORDER BY desv_precio DESC
LIMIT 10;

--  79. Clientes con facturas impares (si existiera estado) -> placeholder
SELECT 'No aplica: falta campo estado de venta' AS nota;

--  80. Inventario promedio por lote (si enlace lote->inventario existiera) -> placeholder
SELECT 'Si se añade relación lote->inventario se puede calcular' AS nota;

/* Consultas finales 81-100: combinaciones útiles y derivadas */

--  81. Ventas por día de la semana (para ver patrones)
SELECT DAYNAME(fecha) AS dia_semana, SUM(total) AS ventas_dia
FROM venta
GROUP BY DAYNAME(fecha)
ORDER BY FIELD(DAYNAME(fecha),'Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday');

--  82. Productos con mayor número de clientes compradores distintos
SELECT p.id_producto, p.nombre, COUNT(DISTINCT v.id_cliente) AS clientes_distintos
FROM producto p
JOIN detalle_venta dv ON p.id_producto = dv.id_producto
JOIN venta v ON dv.id_venta = v.id_venta
GROUP BY p.id_producto, p.nombre
ORDER BY clientes_distintos DESC;

--  83. Tiempo desde última venta de cada producto (en días)
SELECT p.id_producto, p.nombre,
    DATEDIFF(CURDATE(), (SELECT MAX(v2.fecha) FROM venta v2 JOIN detalle_venta dv2 ON v2.id_venta = dv2.id_venta WHERE dv2.id_producto = p.id_producto)) AS dias_desde_ultima_venta
FROM producto p;

--  84. Inventario por proveedor (si existiera mapping proveedor-producto) -> placeholder
SELECT 'Requiere tabla de proveedores por producto' AS nota;

--  85. Total de ventas acumuladas por año
SELECT YEAR(fecha) AS ano, SUM(total) AS total_ano
FROM venta
GROUP BY YEAR(fecha)
ORDER BY ano;

--  86. Evolución de precios promedio de venta por producto (últimos 12 meses)
SELECT p.id_producto, p.nombre, YEAR(v.fecha) ano, MONTH(v.fecha) mes, AVG(dv.precio) AS precio_promedio_mes
FROM producto p JOIN detalle_venta dv ON p.id_producto = dv.id_producto JOIN venta v ON dv.id_venta = v.id_venta
WHERE v.fecha >= DATE_SUB(CURDATE(), INTERVAL 12 MONTH)
GROUP BY p.id_producto, p.nombre, YEAR(v.fecha), MONTH(v.fecha)
ORDER BY p.id_producto, ano, mes;

--  87. Ventas y compras netas por mes (suma ventas - compras)
SELECT ano, mes, SUM(total_venta) - SUM(total_compra) AS neto_mes
FROM (
 SELECT YEAR(fecha) ano, MONTH(fecha) mes, SUM(total) AS total_venta, 0 AS total_compra FROM venta GROUP BY ano, mes
 UNION ALL
 SELECT YEAR(fecha) ano, MONTH(fecha) mes, 0, SUM(total) FROM compra GROUP BY ano, mes
) t
GROUP BY ano, mes
ORDER BY ano, mes;

--  88. Productos que nunca se compraron ni vendieron
SELECT p.id_producto, p.nombre
FROM producto p
LEFT JOIN detalle_compras dc ON p.id_producto = dc.id_producto
LEFT JOIN detalle_venta dv ON p.id_producto = dv.id_producto
WHERE dc.id_detalle IS NULL AND dv.id_detalle IS NULL;

--  89. Lista de mantenimientos recientes (últimos 30 días)
SELECT m.id_mantenimiento, m.id_maquinaria, maq.nombre, m.fecha, m.costo
FROM mantenimiento m JOIN maquinaria maq ON m.id_maquinaria = maq.id_maquinaria
WHERE m.fecha >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
ORDER BY m.fecha DESC;

--  90. Top 5 máquinas por costo acumulado de mantenimiento
SELECT maq.id_maquinaria, maq.nombre, SUM(m.costo) AS costo_total
FROM maquinaria maq JOIN mantenimiento m ON maq.id_maquinaria = m.id_maquinaria
GROUP BY maq.id_maquinaria, maq.nombre
ORDER BY costo_total DESC
LIMIT 5;

--  91. Productos con pico de ventas en un mes específico (ejemplo agosto del año actual)
SELECT p.id_producto, p.nombre, SUM(dv.cantidad) AS vendido_agosto
FROM detalle_venta dv JOIN venta v ON dv.id_venta = v.id_venta JOIN producto p ON dv.id_producto = p.id_producto
WHERE YEAR(v.fecha) = YEAR(CURDATE()) AND MONTH(v.fecha) = 8
GROUP BY p.id_producto, p.nombre
ORDER BY vendido_agosto DESC;

--  92. Comparativo de ventas entre dos periodos (ejemplo: últimos 30 días vs 30-60 días)
SELECT periodo, SUM(total) AS total_periodo
FROM (
 SELECT '0_30' AS periodo, total FROM venta WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
 UNION ALL
 SELECT '31_60' AS periodo, total FROM venta WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 60 DAY) AND fecha < DATE_SUB(CURDATE(), INTERVAL 30 DAY)
) t
GROUP BY periodo;

--  93. Productos con mayor crecimiento en clientes (clientes distintos que compraron)
SELECT p.id_producto, p.nombre, COUNT(DISTINCT v.id_cliente) AS clientes_distintos
FROM producto p JOIN detalle_venta dv ON p.id_producto = dv.id_producto JOIN venta v ON dv.id_venta = v.id_venta
GROUP BY p.id_producto, p.nombre
ORDER BY clientes_distintos DESC
LIMIT 10;

--  94. Productos que tienen stock pero no han vendido en 90 días
SELECT p.id_producto, p.nombre, i.cantidad
FROM producto p JOIN inventario i ON p.id_producto = i.id_producto
WHERE i.cantidad > 0 AND NOT EXISTS (
  SELECT 1 FROM detalle_venta dv JOIN venta v ON dv.id_venta = v.id_venta WHERE dv.id_producto = p.id_producto AND v.fecha >= DATE_SUB(CURDATE(), INTERVAL 90 DAY)
);

--  95. Ventas promedio por cliente por mes
SELECT c.id_cliente, c.nombre, AVG(v.total) AS promedio_mensual
FROM cliente c JOIN venta v ON c.id_cliente = v.id_cliente
GROUP BY c.id_cliente, c.nombre;

--  96. Distribución de ventas por tipo de producto
SELECT p.tipo, SUM(dv.cantidad * dv.precio) AS ventas_por_tipo
FROM detalle_venta dv JOIN producto p ON dv.id_producto = p.id_producto
GROUP BY p.tipo;

--  97. Productos con mayor estacionalidad (variación alta mes a mes) - aproximación
SELECT p.id_producto, p.nombre, VAR_POP(mes_tot) AS var_mes
FROM (
 SELECT p.id_producto, p.nombre, YEAR(v.fecha) ano, MONTH(v.fecha) mes, SUM(dv.cantidad) AS mes_tot
 FROM producto p JOIN detalle_venta dv ON p.id_producto = dv.id_producto JOIN venta v ON dv.id_venta = v.id_venta
 GROUP BY p.id_producto, p.nombre, YEAR(v.fecha), MONTH(v.fecha)
) mts
GROUP BY id_producto, nombre
ORDER BY var_mes DESC
LIMIT 10;

--  98. Productos con ventas en más de N clientes (ejemplo N=5)
SELECT p.id_producto, p.nombre, COUNT(DISTINCT v.id_cliente) AS clientes_count
FROM producto p JOIN detalle_venta dv ON p.id_producto = dv.id_producto JOIN venta v ON dv.id_venta = v.id_venta
GROUP BY p.id_producto, p.nombre
HAVING clientes_count > 5
ORDER BY clientes_count DESC;

--  99. Inventario por ciudad (si existiera almacen por ciudad) -> placeholder
SELECT 'No aplica: no hay inventario por ciudad en esquema' AS nota;

--  100. Verificación rápida: filas por tabla
SELECT
 (SELECT COUNT(*) FROM ciudad) AS cnt_ciudad,
 (SELECT COUNT(*) FROM empleado) AS cnt_empleado,
 (SELECT COUNT(*) FROM cliente) AS cnt_cliente,
 (SELECT COUNT(*) FROM producto) AS cnt_producto,
 (SELECT COUNT(*) FROM lote) AS cnt_lote,
 (SELECT COUNT(*) FROM inventario) AS cnt_inventario,
 (SELECT COUNT(*) FROM proveedor) AS cnt_proveedor,
 (SELECT COUNT(*) FROM compra) AS cnt_compra,
 (SELECT COUNT(*) FROM venta) AS cnt_venta,
 (SELECT COUNT(*) FROM detalle_venta) AS cnt_detalle_venta,
 (SELECT COUNT(*) FROM maquinaria) AS cnt_maquinaria,
 (SELECT COUNT(*) FROM mantenimiento) AS cnt_mantenimiento;