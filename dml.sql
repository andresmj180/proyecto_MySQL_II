--  CIUDADES
INSERT INTO ciudad (nombre, departamento) VALUES
('Medellín','Antioquia'),
('Bogotá','Cundinamarca'),
('Cali','Valle del Cauca'),
('Barranquilla','Atlántico'),
('Cartagena','Bolívar'),
('Manizales','Caldas'),
('Pereira','Risaralda'),
('Bucaramanga','Santander'),
('Cúcuta','Norte de Santander'),
('Ibagué','Tolima'),
('Pasto','Nariño'),
('Neiva','Huila'),
('Villavicencio','Meta'),
('Sincelejo','Sucre'),
('Montería','Córdoba'),
('Santa Marta','Magdalena'),
('Popayán','Cauca'),
('Valledupar','Cesar'),
('Armenia','Quindío'),
('Tunja','Boyacá'),
('Riohacha','La Guajira'),
('Quibdó','Chocó'),
('Floridablanca','Santander'),
('Yopal','Casanare'),
('Florencia','Caquetá'),
('San José del Guaviare','Guaviare'),
('Arauca','Arauca'),
('Mitú','Vaupés'),
('Leticia','Amazonas'),
('Zipaquirá','Cundinamarca'),
('Envigado','Antioquia'),
('Itagüí','Antioquia'),
('Rionegro','Antioquia'),
('Riosucio','Chocó'),
('Belén de Umbría','Risaralda'),
('La Ceja','Antioquia'),
('La Dorada','Caldas'),
('Buenaventura','Valle del Cauca'),
('Tumaco','Nariño'),
('Chinchiná','Caldas'),
('Sogamoso','Boyacá'),
('Duitama','Boyacá'),
('Facatativá','Cundinamarca'),
('Palmira','Valle del Cauca'),
('Girardot','Cundinamarca'),
('Maicao','La Guajira'),
('Tabio','Cundinamarca'),
('Honda','Tolima'),
('Garzón','Huila'),
('Pitalito','Huila'),
('Cajicá','Cundinamarca');


--  EMPLEADOS
INSERT INTO empleado (nombre, cargo, salario, id_ciudad) VALUES
('Juan Pérez', 'Capataz', 2500.00, 1),
('María Gómez', 'Agrónoma', 3200.00, 2),
('Carlos Ruiz', 'Operador', 1800.00, 1);
('Luis Martínez', 'Agrónomo', 3200.00, 2),
('Sandra Gómez', 'Capataz', 2500.00, 1),
('José Fernández', 'Operador de Maquinaria', 1900.00, 3),
('Martha Rodríguez', 'Contadora', 3400.00, 4),
('Pedro Castillo', 'Veterinario', 3100.00, 5),
('Ana Salazar', 'Administradora', 3600.00, 6),
('Carlos Herrera', 'Técnico en riego', 2200.00, 7),
('Paola Ramírez', 'Jornalera', 1500.00, 8),
('Diego López', 'Agricultor', 2000.00, 9),
('Mónica Díaz', 'Ingeniera Agrónoma', 3500.00, 10),
('Fernando Ruiz', 'Operador', 1800.00, 11),
('Sandra Patiño', 'Administradora', 3600.00, 12),
('Jorge Morales', 'Capataz', 2500.00, 13),
('Liliana Torres', 'Contadora', 3400.00, 14),
('Andrés Ramírez', 'Técnico de mantenimiento', 2100.00, 15),
('Claudia Vargas', 'Veterinaria', 3200.00, 16),
('Ricardo Mendoza', 'Operador de Maquinaria', 1900.00, 17),
('María Pérez', 'Agrónoma', 3200.00, 18),
('Roberto Sánchez', 'Jornalero', 1500.00, 19),
('Verónica Castro', 'Administradora', 3600.00, 20);

--  CLIENTES
INSERT INTO cliente (nombre, telefono, direccion) VALUES
('Luis Torres', '3001234567', 'Vereda El Carmen'),
('Ana López', '3109876543', 'Finca La Esperanza');
('Jorge Herrera', '3101234567', 'Vereda La Esperanza'),
('Claudia Moreno', '3119876543', 'Finca Los Pinos'),
('Pedro Vargas', '3124567890', 'Vereda San José'),
('María Gutiérrez', '3131234567', 'Finca El Paraíso'),
('Luis Torres', '3149876543', 'Corregimiento La Ceja'),
('Ana López', '3154567890', 'Vereda El Carmen'),
('Carlos Ruiz', '3161234567', 'Finca La Esperanza'),
('Sofía Martínez', '3179876543', 'Vereda El Palmar'),
('Miguel Ángel', '3184567890', 'Finca Los Andes'),
('Isabel Díaz', '3191234567', 'Vereda La Pradera'),
('Julián Sánchez', '3209876543', 'Finca Santa María'),
('Natalia Flores', '3214567890', 'Vereda La Laguna'),
('Felipe Gómez', '3221234567', 'Finca El Roble'),
('Laura Castillo', '3239876543', 'Vereda El Cedro'),
('David Pérez', '3244567890', 'Finca Las Mercedes');

--  PRODUCTOS
INSERT INTO producto (nombre, tipo, unidad_medida) VALUES
('Aguacate Hass', 'Fruta', 'Kg'),
('Maíz Amarillo', 'Grano', 'Kg'),
('Leche entera', 'Lácteo', 'Litro');
('Café Excelso', 'Grano', 'Kg'),
('Papa Criolla', 'Tubérculo', 'Kg'),
('Queso campesino', 'Lácteo', 'Kg');
('Tomate Cherry', 'Fruta', 'Kg'),
('Banano', 'Fruta', 'Kg'),
('Café', 'Grano', 'Kg'),
('Yuca', 'Tubérculo', 'Kg'),
('Leche Descremada', 'Lácteo', 'Litro'),
('Queso Fresco', 'Lácteo', 'Kg'),
('Zanahoria', 'Hortaliza', 'Kg'),
('Cebolla', 'Hortaliza', 'Kg'),
('Fresa', 'Fruta', 'Kg'),
('Cacao', 'Grano', 'Kg'),
('Maíz Blanco', 'Grano', 'Kg'),
('Papa', 'Tubérculo', 'Kg'),
('Mango', 'Fruta', 'Kg'),
('Caña de Azúcar', 'Grano', 'Kg'),
('Pollo', 'Animal', 'Unidad');

--  LOTES
INSERT INTO lote (nombre, tamaño_ha) VALUES
('Lote Norte', 5.5),
('Lote Sur', 3.2),
('Lote Este', 4.7),
('Lote Oeste', 2.9),
('Lote Central', 6.0),
('Lote Bajo', 3.8),
('Lote Alto', 4.4),
('Lote Media', 5.0),
('Lote Grande', 7.2),
('Lote Pequeño', 1.5);



--  INVENTARIO
INSERT INTO inventario (id_producto, cantidad) VALUES
(1, 500),
(2, 800),
(3, 1200);
(4, 500),
(5, 400),
(6, 350),
(7, 700),
(8, 600),
(9, 450),
(10, 300),
(11, 550),
(12, 400),
(13, 650),
(14, 350),
(15, 200);


--  PROVEEDORES
INSERT INTO proveedor (nombre, telefono) VALUES
('Agroinsumos La Vega', '3105551111'),
('Fertilizantes ABC', '3125552222'),
('Maquinaria del Valle', '3135553333'),
('Semillas El Campo', '3145554444'),
('Productos Naturales', '3155555555'),
('Servicios Agrícolas S.A.', '3165556666'),
('Comercial Agrícola', '3175557777'),
('Distribuciones Rurales', '3185558888'),
('Logística Agropecuaria', '3195559999'),
('Centro de Maquinaria', '3205550000');

--  COMPRAS
INSERT INTO compra (id_proveedor, fecha, total) VALUES
(1, '2025-07-01', 150000.00),
(2, '2025-07-03', 220000.00),
(3, '2025-07-05', 310000.00),
(4, '2025-07-07', 280000.00),
(5, '2025-07-09', 195000.00),
(6, '2025-07-11', 260000.00),
(7, '2025-07-13', 170000.00),
(8, '2025-07-15', 290000.00),
(9, '2025-07-17', 230000.00),
(10, '2025-07-19', 210000.00),
(1, '2025-07-21', 180000.00),
(2, '2025-07-23', 240000.00),
(3, '2025-07-25', 270000.00),
(4, '2025-07-27', 300000.00),
(5, '2025-07-29', 160000.00),
(6, '2025-07-31', 200000.00),
(7, '2025-08-02', 250000.00),
(8, '2025-08-04', 220000.00),
(9, '2025-08-06', 190000.00),
(10, '2025-08-08', 210000.00);
--  VENTAS
INSERT INTO venta (fecha, total) VALUES
('2025-07-02', 80000.00),
('2025-07-04', 95000.00),
('2025-07-06', 120000.00),
('2025-07-08', 110000.00),
('2025-07-10', 90000.00),
('2025-07-12', 100000.00),
('2025-07-14', 115000.00),
('2025-07-16', 105000.00),
('2025-07-18', 125000.00),
('2025-07-20', 130000.00),
('2025-07-22', 95000.00),
('2025-07-24', 98000.00),
('2025-07-26', 102000.00),
('2025-07-28', 110000.00),
('2025-07-30', 120000.00),
('2025-08-01', 115000.00),
('2025-08-03', 125000.00),
('2025-08-05', 130000.00),
('2025-08-07', 140000.00),
('2025-08-09', 135000.00);

--  DETALLE DE VENTA
INSERT INTO detalle_venta (id_venta, id_producto, cantidad, precio) VALUES
(1, 1, 40, 48000.00),
(2, 2, 30, 28500.00),
(3, 3, 25, 37500.00),
(4, 4, 20, 30000.00),
(5, 5, 50, 60000.00),
(6, 6, 35, 52500.00),
(7, 7, 45, 67500.00),
(8, 8, 30, 39000.00),
(9, 9, 40, 56000.00),
(10, 10, 25, 37500.00),
(11, 11, 35, 52500.00),
(12, 12, 40, 60000.00),
(13, 13, 30, 45000.00),
(14, 14, 25, 37500.00),
(15, 15, 20, 30000.00),
(16, 1, 50, 60000.00),
(17, 2, 40, 52000.00),
(18, 3, 45, 67500.00),
(19, 4, 35, 52500.00),
(20, 5, 30, 45000.00);

--  MAQUINARIA
INSERT INTO maquinaria (nombre, tipo, estado) VALUES
('Tractor Massey Ferguson', 'Tractor', 'Operativo'),
('Motocultivador Honda', 'Motocultivador', 'Operativo'),
('Cosechadora Case IH', 'Cosechadora', 'En reparación'),
('Bomba de agua Grundfos', 'Bomba', 'Operativo'),
('Fumigadora Stihl', 'Fumigadora', 'Operativo'),
('Arado de Disco', 'Arado', 'Operativo'),
('Tractor John Deere', 'Tractor', 'Operativo'),
('Motobomba Yamaha', 'Bomba', 'En mantenimiento'),
('Pulverizadora Hardi', 'Pulverizadora', 'Operativo'),
('Sembradora Monosem', 'Sembradora', 'Operativo');


--  MANTENIMIENTOS
INSERT INTO mantenimiento (id_maquinaria, fecha, costo) VALUES
(1, '2025-07-05', 100000.00),
(2, '2025-07-10', 80000.00),
(3, '2025-07-15', 150000.00),
(4, '2025-07-20', 60000.00),
(5, '2025-07-25', 70000.00),
(6, '2025-07-30', 50000.00),
(7, '2025-08-04', 90000.00),
(8, '2025-08-09', 85000.00),
(9, '2025-08-14', 110000.00),
(10, '2025-08-19', 95000.00);