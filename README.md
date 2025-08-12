# 🌱 Gestión de una Finca de Producción Agrícola

## 📌 Descripción del Proyecto
Este proyecto consiste en el diseño e implementación de una **base de datos MySQL** para administrar de forma integral una finca agrícola.  
Su objetivo es centralizar y optimizar la información relacionada con cultivos, personal, ventas, compras e inventarios, reduciendo errores y mejorando la toma de decisiones.

Entre las funcionalidades más destacadas se encuentran:
- Registro de cultivos, parcelas y producción.
- Control de inventarios, insumos y proveedores.
- Gestión de ventas, clientes y transacciones.
- Administración de personal y asignación de tareas.
- Automatización de procesos con **procedimientos, funciones, triggers y eventos**.
- Aplicación de roles de usuario con permisos personalizados para mayor seguridad.

---

## 💻 Requisitos del Sistema
Para poner en marcha este proyecto, necesitas contar con:
- **MySQL Server** 8.0 o superior.  
- **MySQL Workbench** (opcional, para manejo visual).  
- Un sistema operativo compatible: Windows, Linux o macOS.  
- Acceso a la terminal de comandos de MySQL.

---

## ⚙️ Instalación y Configuración

1. **Obtener el proyecto**  
   Clona este repositorio o descárgalo y colócalo en tu entorno de trabajo.

2. **Crear la base de datos y su estructura**  
   ```sql
   SOURCE ddl.sql;
   ```

3. **Insertar los datos iniciales**  
   ```sql
   SOURCE dml.sql;
   ```

4. **Ejecutar el resto de scripts**  
   - Consultas: `SOURCE dql_select.sql;`  
   - Procedimientos: `SOURCE dql_procedimientos.sql;`  
   - Funciones: `SOURCE dql_funciones.sql;`  
   - Triggers: `SOURCE dql_triggers.sql;`  
   - Eventos: `SOURCE dql_eventos.sql;`

5. **Configurar roles y permisos de usuario**  
   ```sql
   SOURCE roles_permisos.sql;
   ```

---

## 🗂 Estructura de la Base de Datos
La base de datos está organizada en múltiples tablas relacionadas entre sí mediante claves foráneas.  
Algunas de las más importantes son:
- **cultivos** → Información de cultivos plantados y sus características.  
- **parcelas** → Áreas o lotes de cultivo.  
- **inventario** → Insumos y productos en stock.  
- **ventas** y **detalle_venta** → Registro de transacciones con clientes.  
- **personal** → Datos de los empleados y sus funciones.  

---

## 🔍 Ejemplos de Consultas

**Básica** – Listar cultivos y área plantada:  
```sql
SELECT nombre_cultivo, area_hectareas
FROM cultivos;
```

**Avanzada** – Total de ventas por mes:  
```sql
SELECT MONTH(fecha_venta) AS Mes, SUM(total) AS TotalVentas
FROM ventas
GROUP BY Mes;
```

---

## ⚙️ Procedimientos, Funciones, Triggers y Eventos
El sistema incluye:
- **Procedimientos almacenados**: Automatizan tareas como registrar una venta y descontar stock.  
- **Funciones**: Devuelven cálculos, como rendimiento por hectárea.  
- **Triggers**: Garantizan integridad (ej. evitar ventas sin inventario disponible).  
- **Eventos**: Ejecutan tareas programadas, como generación de reportes.

Ejemplo:  
```sql
CALL registrar_venta(1, '2025-08-11', 5);
```

---

## 👥 Roles de Usuario y Permisos
Se definieron cinco roles con diferentes alcances:
1. **Administrador** → Acceso total.  
2. **Gerente** → Generación de reportes y consultas avanzadas.  
3. **Encargado de inventario** → Manejo de stock e insumos.  
4. **Vendedor** → Registro de ventas y consultas básicas.  
5. **Consultor** → Acceso de solo lectura.

Ejemplo de asignación:  
```sql
CREATE USER 'usuario1'@'localhost' IDENTIFIED BY 'clave123';
GRANT 'vendedor' TO 'usuario1'@'localhost';
```

---

## 🤝 Contribuciones
Proyecto desarrollado por el equipo:  
- **Integrante 1** → Modelado de la base de datos, creación de tablas (`ddl.sql`), carga de datos (`dml.sql`) y diagramas.  
- **Integrante 2** → Desarrollo de procedimientos, funciones, triggers, eventos y configuración de roles y permisos.

---

## 📄 Licencia
este proyecto es de uso academico y/o empresarial

---

## 📬 Contacto

corre:andresmj160@gmail.com
tel: 3054402533 

---

## 👨‍🌾 Creadores

Andres Molina
Pedro Quiñones
