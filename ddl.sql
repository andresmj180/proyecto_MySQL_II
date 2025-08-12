CREATE DATABASE IF NOT EXISTS finca_agricola;
USE finca_agricola;


CREATE DATABASE IF NOT EXISTS finca_agricola;
USE finca_agricola;

--  Tabla ciudad (para ubicar empleados y proveedores, si aplica)
CREATE TABLE ciudad (
  id_ciudad INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(100) NOT NULL,
  departamento VARCHAR(100)
);

--  Empleados
CREATE TABLE empleado (
  id_empleado INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(100) NOT NULL,
  cargo VARCHAR(50),
  salario DECIMAL(10,2),
  id_ciudad INT,
  FOREIGN KEY (id_ciudad) REFERENCES ciudad(id_ciudad)
);

--  Clientes
CREATE TABLE cliente (
  id_cliente INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(100) NOT NULL,
  telefono VARCHAR(20),
  direccion VARCHAR(150),
  id_ciudad INT,
  FOREIGN KEY (id_ciudad) REFERENCES ciudad(id_ciudad)
);

--  Productos
CREATE TABLE producto (
  id_producto INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(50) NOT NULL,
  tipo VARCHAR(50),
  unidad_medida VARCHAR(20)
);

--  Lotes de cultivo
CREATE TABLE lote (
  id_lote INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(50) NOT NULL,
  tamaño_ha DECIMAL(5,2)
);

--  Inventario
CREATE TABLE inventario (
  id_inventario INT AUTO_INCREMENT PRIMARY KEY,
  id_producto INT NOT NULL,
  cantidad DECIMAL(10,2),
  FOREIGN KEY (id_producto) REFERENCES producto(id_producto)
);

--  Proveedores
CREATE TABLE proveedor (
  id_proveedor INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(100),
  telefono VARCHAR(20),
  id_ciudad INT,
  FOREIGN KEY (id_ciudad) REFERENCES ciudad(id_ciudad)
);

--  Compras
CREATE TABLE compra (
  id_compra INT AUTO_INCREMENT PRIMARY KEY,
  id_proveedor INT NOT NULL,
  fecha DATE,
  total DECIMAL(10,2),
  FOREIGN KEY (id_proveedor) REFERENCES proveedor(id_proveedor)
);

CREATE TABLE IF NOT EXISTS detalle_compra (
  id_detalle_compra INT AUTO_INCREMENT PRIMARY KEY,
  id_compra INT NOT NULL,
  id_producto INT NOT NULL,
  cantidad DECIMAL(10,2),
  precio DECIMAL(10,2),
  FOREIGN KEY (id_compra) REFERENCES compra(id_compra),
  FOREIGN KEY (id_producto) REFERENCES producto(id_producto)
);

--  Ventas
CREATE TABLE venta (
  id_venta INT AUTO_INCREMENT PRIMARY KEY,
  id_cliente INT NOT NULL,
  fecha DATE,
  total DECIMAL(10,2),
  FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente)
);

--  Detalles de venta
CREATE TABLE detalle_venta (
  id_detalle INT AUTO_INCREMENT PRIMARY KEY,
  id_venta INT NOT NULL,
  id_producto INT NOT NULL,
  cantidad DECIMAL(10,2),
  precio DECIMAL(10,2),
  FOREIGN KEY (id_venta) REFERENCES venta(id_venta),
  FOREIGN KEY (id_producto) REFERENCES producto(id_producto)
);

--  Maquinaria
CREATE TABLE maquinaria (
  id_maquinaria INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(50),
  tipo VARCHAR(50),
  estado VARCHAR(20)
);

--  Mantenimiento de maquinaria
CREATE TABLE mantenimiento (
  id_mantenimiento INT AUTO_INCREMENT PRIMARY KEY,
  id_maquinaria INT NOT NULL,
  fecha DATE,
  costo DECIMAL(10,2),
  FOREIGN KEY (id_maquinaria) REFERENCES maquinaria(id_maquinaria)
);
