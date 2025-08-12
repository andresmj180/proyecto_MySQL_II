--  Crear usuarios con roles y permisos específicos (MySQL 8+)
--  Primero, crear usuarios (ajustar password)

CREATE USER IF NOT EXISTS 'admin'@'localhost' IDENTIFIED BY 'AdminPass123!';
CREATE USER IF NOT EXISTS 'vendedor'@'localhost' IDENTIFIED BY 'VendedorPass123!';
CREATE USER IF NOT EXISTS 'contador'@'localhost' IDENTIFIED BY 'ContadorPass123!';
CREATE USER IF NOT EXISTS 'empleado'@'localhost' IDENTIFIED BY 'EmpleadoPass123!';
CREATE USER IF NOT EXISTS 'invitado'@'localhost' IDENTIFIED BY 'InvitadoPass123!';

--  1. Administrador: acceso total
GRANT ALL PRIVILEGES ON finca_agricola.* TO 'admin'@'localhost';

--  2. Vendedor: puede ver y modificar ventas e inventario, leer productos y clientes
GRANT SELECT, INSERT, UPDATE ON finca_agricola.venta TO 'vendedor'@'localhost';
GRANT SELECT, INSERT, UPDATE ON finca_agricola.detalle_venta TO 'vendedor'@'localhost';
GRANT SELECT, UPDATE ON finca_agricola.inventario TO 'vendedor'@'localhost';
GRANT SELECT ON finca_agricola.producto TO 'vendedor'@'localhost';
GRANT SELECT ON finca_agricola.cliente TO 'vendedor'@'localhost';

--  3. Contador: puede ver compras, ventas y reportes, pero no modificar empleados o maquinaria
GRANT SELECT ON finca_agricola.compra TO 'contador'@'localhost';
GRANT SELECT ON finca_agricola.venta TO 'contador'@'localhost';
GRANT SELECT ON finca_agricola.detalle_venta TO 'contador'@'localhost';
GRANT SELECT ON finca_agricola.reporte_ventas TO 'contador'@'localhost';
GRANT SELECT ON finca_agricola.reporte_mantenimiento TO 'contador'@'localhost';
GRANT SELECT ON finca_agricola.reporte_ventas_anual TO 'contador'@'localhost';

--  4. Empleado: acceso limitado a su propia información (ejemplo lectura de ciudad y producto)
GRANT SELECT ON finca_agricola.ciudad TO 'empleado'@'localhost';
GRANT SELECT ON finca_agricola.producto TO 'empleado'@'localhost';

--  5. Invitado: solo lectura muy limitada (productos y ciudades)
GRANT SELECT ON finca_agricola.producto TO 'invitado'@'localhost';
GRANT SELECT ON finca_agricola.ciudad TO 'invitado'@'localhost';

--  Aplicar cambios
FLUSH PRIVILEGES;
