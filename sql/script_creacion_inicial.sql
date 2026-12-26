
 /* TP Base de Datos 2C 2026 - LOS_BICIBANDIDOS
   script_creacion_inicial.sql: tablas, indices, migracion y trigger */

USE GD2C_2026;
GO

-- 1. ESQUEMA


IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'LOS_BICIBANDIDOS')
	EXEC ('CREATE SCHEMA LOS_BICIBANDIDOS');
GO

-- 2. TABLAS

-- provincias
CREATE TABLE LOS_BICIBANDIDOS.Provincia (
	id_provincia INT IDENTITY(1,1),
	nombre VARCHAR(255) NOT NULL,
	CONSTRAINT PK_Provincia PRIMARY KEY (id_provincia),
	CONSTRAINT UQ_Provincia_Nombre UNIQUE (nombre)
	);
GO

-- localidades (hay nombres repetidos en distintas provincias)
CREATE TABLE LOS_BICIBANDIDOS.Localidad (
	id_localidad INT IDENTITY(1,1),
	nombre VARCHAR(255) NOT NULL,
	id_provincia INT NOT NULL,
	CONSTRAINT PK_Localidad PRIMARY KEY (id_localidad),
	CONSTRAINT UQ_Localidad_Nombre_Provincia UNIQUE (nombre, id_provincia),
	CONSTRAINT FK_Localidad_Provincia
		FOREIGN KEY (id_provincia) REFERENCES LOS_BICIBANDIDOS.Provincia (id_provincia)
	);
GO

-- formas de pago
CREATE TABLE LOS_BICIBANDIDOS.Forma_Pago (
	id_forma_pago INT IDENTITY(1,1),
	descripcion VARCHAR(255) NOT NULL,
	CONSTRAINT PK_Forma_Pago PRIMARY KEY (id_forma_pago),
	CONSTRAINT UQ_Forma_Pago_Descripcion UNIQUE (descripcion)
	);
GO

-- clientes, dni + nombre + apellido porque hay DNI repetidos
CREATE TABLE LOS_BICIBANDIDOS.Cliente (
	id_cliente INT IDENTITY(1,1),
	nombre VARCHAR(255) NOT NULL,
	apellido VARCHAR(255) NOT NULL,
	dni VARCHAR(255) NOT NULL,
	telefono VARCHAR(255),
	email VARCHAR(255),
	direccion VARCHAR(255),
	fecha_nacimiento DATETIME2(6),
	id_localidad INT NOT NULL,
	CONSTRAINT PK_Cliente PRIMARY KEY (id_cliente),
	CONSTRAINT UQ_Cliente_Dni_Nombre_Apellido UNIQUE (dni, nombre, apellido),
	CONSTRAINT FK_Cliente_Localidad
		FOREIGN KEY (id_localidad) REFERENCES LOS_BICIBANDIDOS.Localidad (id_localidad)
	);
GO

-- marcas
CREATE TABLE LOS_BICIBANDIDOS.Marca (
	id_marca INT IDENTITY(1,1),
	descripcion VARCHAR(255) NOT NULL,
	CONSTRAINT PK_Marca PRIMARY KEY (id_marca),
	CONSTRAINT UQ_Marca_Descripcion UNIQUE (descripcion)
	);
GO

-- bicicleta / accesorio
CREATE TABLE LOS_BICIBANDIDOS.Tipo_Producto (
	id_tipo_producto INT IDENTITY(1,1),
	descripcion VARCHAR(255) NOT NULL,
	CONSTRAINT PK_Tipo_Producto PRIMARY KEY (id_tipo_producto),
	CONSTRAINT UQ_Tipo_Producto_Descripcion UNIQUE (descripcion)
	);
GO

-- MTB, Gravel, Urbana, etc
CREATE TABLE LOS_BICIBANDIDOS.Categoria_Bicicleta (
	id_categoria_bicicleta INT IDENTITY(1,1),
	descripcion VARCHAR(255) NOT NULL,
	CONSTRAINT PK_Categoria_Bicicleta PRIMARY KEY (id_categoria_bicicleta),
	CONSTRAINT UQ_Categoria_Bicicleta_Descripcion UNIQUE (descripcion)
	);
GO

-- categorias de accesorio
CREATE TABLE LOS_BICIBANDIDOS.Categoria_Accesorio (
	id_categoria_accesorio INT IDENTITY(1,1),
	descripcion VARCHAR(255) NOT NULL,
	CONSTRAINT PK_Categoria_Accesorio PRIMARY KEY (id_categoria_accesorio),
	CONSTRAINT UQ_Categoria_Accesorio_Descripcion UNIQUE (descripcion)
	);
GO

-- modelos de bici
CREATE TABLE LOS_BICIBANDIDOS.Modelo (
	id_modelo INT IDENTITY(1,1),
	nombre VARCHAR(255) NOT NULL,
	rodado VARCHAR(255) NOT NULL,
	cuadro VARCHAR(255) NOT NULL,
	color VARCHAR(255) NOT NULL,
	id_marca INT NOT NULL,
	id_categoria_bicicleta INT NOT NULL,
	CONSTRAINT PK_Modelo PRIMARY KEY (id_modelo),
	CONSTRAINT UQ_Modelo UNIQUE (nombre, rodado, cuadro, color, id_marca, id_categoria_bicicleta),
	CONSTRAINT FK_Modelo_Marca
		FOREIGN KEY (id_marca) REFERENCES LOS_BICIBANDIDOS.Marca (id_marca),
	CONSTRAINT FK_Modelo_Categoria_Bicicleta
		FOREIGN KEY (id_categoria_bicicleta) REFERENCES LOS_BICIBANDIDOS.Categoria_Bicicleta (id_categoria_bicicleta)
	);
GO

-- productos (bicis y accesorios)
CREATE TABLE LOS_BICIBANDIDOS.Producto (
	cod_producto VARCHAR(255) NOT NULL,
	nombre VARCHAR(255) NOT NULL,
	descripcion VARCHAR(255),
	precio NUMERIC(38,2) NOT NULL,
	id_tipo_producto INT NOT NULL,
	CONSTRAINT PK_Producto PRIMARY KEY (cod_producto),
	CONSTRAINT CK_Producto_Precio CHECK (precio >= 0),
	CONSTRAINT FK_Producto_Tipo
		FOREIGN KEY (id_tipo_producto) REFERENCES LOS_BICIBANDIDOS.Tipo_Producto (id_tipo_producto)
	);
GO

-- bicicletas, garantIa en meses
CREATE TABLE LOS_BICIBANDIDOS.Bicicleta (
	cod_producto VARCHAR(255) NOT NULL,
	meses_garantia INT NOT NULL,
	id_modelo INT NOT NULL,
	CONSTRAINT PK_Bicicleta PRIMARY KEY (cod_producto),
	CONSTRAINT CK_Bicicleta_Meses_Garantia CHECK (meses_garantia >= 0),
	CONSTRAINT FK_Bicicleta_Producto
		FOREIGN KEY (cod_producto) REFERENCES LOS_BICIBANDIDOS.Producto (cod_producto),
	CONSTRAINT FK_Bicicleta_Modelo
		FOREIGN KEY (id_modelo) REFERENCES LOS_BICIBANDIDOS.Modelo (id_modelo)
	);
GO

-- accesorios, talle y color pueden faltar
CREATE TABLE LOS_BICIBANDIDOS.Accesorio (
	cod_producto VARCHAR(255) NOT NULL,
	talle VARCHAR(255),
	color VARCHAR(255),
	id_marca INT NOT NULL,
	id_categoria_accesorio INT NOT NULL,
	CONSTRAINT PK_Accesorio PRIMARY KEY (cod_producto),
	CONSTRAINT FK_Accesorio_Producto
		FOREIGN KEY (cod_producto) REFERENCES LOS_BICIBANDIDOS.Producto (cod_producto),
	CONSTRAINT FK_Accesorio_Marca
		FOREIGN KEY (id_marca) REFERENCES LOS_BICIBANDIDOS.Marca (id_marca),
	CONSTRAINT FK_Accesorio_Categoria
		FOREIGN KEY (id_categoria_accesorio) REFERENCES LOS_BICIBANDIDOS.Categoria_Accesorio (id_categoria_accesorio)
	);
GO

-- locales
CREATE TABLE LOS_BICIBANDIDOS.Local (
	id_local INT IDENTITY(1,1),
	nombre VARCHAR(255) NOT NULL,
	telefono VARCHAR(255),
	email VARCHAR(255),
	direccion VARCHAR(255),
	id_localidad INT NOT NULL,
	CONSTRAINT PK_Local PRIMARY KEY (id_local),
	CONSTRAINT UQ_Local_Nombre UNIQUE (nombre),
	CONSTRAINT FK_Local_Localidad
		FOREIGN KEY (id_localidad) REFERENCES LOS_BICIBANDIDOS.Localidad (id_localidad)
	);
GO

-- puestos
CREATE TABLE LOS_BICIBANDIDOS.Puesto (
	id_puesto INT IDENTITY(1,1),
	nombre VARCHAR(255) NOT NULL,
	CONSTRAINT PK_Puesto PRIMARY KEY (id_puesto),
	CONSTRAINT UQ_Puesto_Nombre UNIQUE (nombre)
	);
GO

-- empleados, cada uno en un Unico local
CREATE TABLE LOS_BICIBANDIDOS.Empleado (
	id_empleado INT IDENTITY(1,1),
	nombre VARCHAR(255) NOT NULL,
	apellido VARCHAR(255) NOT NULL,
	dni VARCHAR(255) NOT NULL,
	fecha_ingreso DATETIME2(6),
	telefono VARCHAR(255),
	email VARCHAR(255),
	domicilio VARCHAR(255),
	fecha_nacimiento DATETIME2(6),
	id_local INT NOT NULL,
	id_puesto INT NOT NULL,
	id_localidad INT NOT NULL,
	CONSTRAINT PK_Empleado PRIMARY KEY (id_empleado),
	CONSTRAINT UQ_Empleado_Dni UNIQUE (dni),
	CONSTRAINT FK_Empleado_Local
		FOREIGN KEY (id_local) REFERENCES LOS_BICIBANDIDOS.Local (id_local),
	CONSTRAINT FK_Empleado_Puesto
		FOREIGN KEY (id_puesto) REFERENCES LOS_BICIBANDIDOS.Puesto (id_puesto),
	CONSTRAINT FK_Empleado_Localidad
		FOREIGN KEY (id_localidad) REFERENCES LOS_BICIBANDIDOS.Localidad (id_localidad)
	);
GO

-- Estados possibles de una biciceta de alquiler
CREATE TABLE LOS_BICIBANDIDOS.Estado_Bici_Alquiler (
	id_estado_bici_alquiler INT IDENTITY(1,1),
	descripcion VARCHAR(255) NOT NULL,
	CONSTRAINT PK_Estado_Bici_Alquiler PRIMARY KEY (id_estado_bici_alquiler),
	CONSTRAINT UQ_Estado_Bici_Alquiler_Descripcion UNIQUE (descripcion)
	);
GO

-- bicis para alquilar
CREATE TABLE LOS_BICIBANDIDOS.Bicicleta_Alquiler (
	id_bicicleta_alquiler INT IDENTITY(1,1),
	nro_serie VARCHAR(255) NOT NULL,
	precio_hora NUMERIC(38,2) NOT NULL,
	precio_dia NUMERIC(38,2) NOT NULL,
	id_local INT NOT NULL,
	id_modelo INT NOT NULL,
	id_estado_bici_alquiler INT NOT NULL,
	CONSTRAINT PK_Bicicleta_Alquiler PRIMARY KEY (id_bicicleta_alquiler),
	CONSTRAINT UQ_Bicicleta_Alquiler_Nro_Serie UNIQUE (nro_serie),
	CONSTRAINT CK_Bicicleta_Alquiler_Precio_Hora CHECK (precio_hora >= 0),
	CONSTRAINT CK_Bicicleta_Alquiler_Precio_Dia CHECK (precio_dia >= 0),
	CONSTRAINT FK_Bicicleta_Alquiler_Local
		FOREIGN KEY (id_local) REFERENCES LOS_BICIBANDIDOS.Local (id_local),
	CONSTRAINT FK_Bicicleta_Alquiler_Modelo
		FOREIGN KEY (id_modelo) REFERENCES LOS_BICIBANDIDOS.Modelo (id_modelo),
	CONSTRAINT FK_Bicicleta_Alquiler_Estado
		FOREIGN KEY (id_estado_bici_alquiler) REFERENCES LOS_BICIBANDIDOS.Estado_Bici_Alquiler (id_estado_bici_alquiler)
	);
GO

-- estados de un alquiler
CREATE TABLE LOS_BICIBANDIDOS.Estado_Alquiler (
	id_estado_alquiler INT IDENTITY(1,1),
	descripcion VARCHAR(255) NOT NULL,
	CONSTRAINT PK_Estado_Alquiler PRIMARY KEY (id_estado_alquiler),
	CONSTRAINT UQ_Estado_Alquiler_Descripcion UNIQUE (descripcion)
	);
GO

-- alquileres, sin CHECK de fechas porque en la maestra puede haber invertidas
CREATE TABLE LOS_BICIBANDIDOS.Alquiler (
	id_alquiler INT IDENTITY(1,1),
	nro_alquiler INT NOT NULL,
	fecha_inicio DATETIME2(6) NOT NULL,
	fecha_fin_pactada DATETIME2(6) NOT NULL,
	fecha_devolucion_real DATETIME2(6),
	importe_total NUMERIC(38,2) NOT NULL,
	id_bicicleta_alquiler INT NOT NULL,
	id_cliente INT NOT NULL,
	id_empleado INT NOT NULL,
	id_forma_pago INT NOT NULL,
	id_estado_alquiler INT NOT NULL,
	CONSTRAINT PK_Alquiler PRIMARY KEY (id_alquiler),
	CONSTRAINT UQ_Alquiler_Nro UNIQUE (nro_alquiler),
	CONSTRAINT CK_Alquiler_Importe CHECK (importe_total >= 0),
	CONSTRAINT FK_Alquiler_Bicicleta
		FOREIGN KEY (id_bicicleta_alquiler) REFERENCES LOS_BICIBANDIDOS.Bicicleta_Alquiler (id_bicicleta_alquiler),
	CONSTRAINT FK_Alquiler_Cliente
		FOREIGN KEY (id_cliente) REFERENCES LOS_BICIBANDIDOS.Cliente (id_cliente),
	CONSTRAINT FK_Alquiler_Empleado
		FOREIGN KEY (id_empleado) REFERENCES LOS_BICIBANDIDOS.Empleado (id_empleado),
	CONSTRAINT FK_Alquiler_Forma_Pago
		FOREIGN KEY (id_forma_pago) REFERENCES LOS_BICIBANDIDOS.Forma_Pago (id_forma_pago),
	CONSTRAINT FK_Alquiler_Estado
		FOREIGN KEY (id_estado_alquiler) REFERENCES LOS_BICIBANDIDOS.Estado_Alquiler (id_estado_alquiler)
	);
GO

-- ventas, el local sale del empleado
CREATE TABLE LOS_BICIBANDIDOS.Venta (
	id_venta INT IDENTITY(1,1),
	nro_venta INT NOT NULL,
	fecha_hora_venta DATETIME2(6) NOT NULL,
	total NUMERIC(38,2) NOT NULL,
	id_empleado INT NOT NULL,
	id_cliente INT NOT NULL,
	id_forma_pago INT NOT NULL,
	CONSTRAINT PK_Venta PRIMARY KEY (id_venta),
	CONSTRAINT UQ_Venta_Nro UNIQUE (nro_venta),
	CONSTRAINT CK_Venta_Total CHECK (total >= 0),
	CONSTRAINT FK_Venta_Empleado
		FOREIGN KEY (id_empleado) REFERENCES LOS_BICIBANDIDOS.Empleado (id_empleado),
	CONSTRAINT FK_Venta_Cliente
		FOREIGN KEY (id_cliente) REFERENCES LOS_BICIBANDIDOS.Cliente (id_cliente),
	CONSTRAINT FK_Venta_Forma_Pago
		FOREIGN KEY (id_forma_pago) REFERENCES LOS_BICIBANDIDOS.Forma_Pago (id_forma_pago)
	);
GO

-- detalle, con ID propio porque se repiten productos en una venta
CREATE TABLE LOS_BICIBANDIDOS.Detalle_Venta (
	id_detalle_venta INT IDENTITY(1,1),
	id_venta INT NOT NULL,
	cod_producto VARCHAR(255) NOT NULL,
	cantidad INT NOT NULL,
	precio_unitario NUMERIC(38,2) NOT NULL,
	subtotal NUMERIC(38,2) NOT NULL,
	CONSTRAINT PK_Detalle_Venta PRIMARY KEY (id_detalle_venta),
	CONSTRAINT CK_Detalle_Venta_Cantidad CHECK (cantidad > 0),
	CONSTRAINT CK_Detalle_Venta_Precio CHECK (precio_unitario >= 0),
	CONSTRAINT CK_Detalle_Venta_Subtotal CHECK (subtotal >= 0),
	CONSTRAINT FK_Detalle_Venta_Venta
		FOREIGN KEY (id_venta) REFERENCES LOS_BICIBANDIDOS.Venta (id_venta),
	CONSTRAINT FK_Detalle_Venta_Producto
		FOREIGN KEY (cod_producto) REFERENCES LOS_BICIBANDIDOS.Producto (cod_producto)
	);
GO

-- categorias de repuesto
CREATE TABLE LOS_BICIBANDIDOS.Categoria_Repuesto (
	id_categoria_repuesto INT IDENTITY(1,1),
	descripcion VARCHAR(255) NOT NULL,
	CONSTRAINT PK_Categoria_Repuesto PRIMARY KEY (id_categoria_repuesto),
	CONSTRAINT UQ_Categoria_Repuesto_Descripcion UNIQUE (descripcion)
	);
GO

-- estados de reparacion
CREATE TABLE LOS_BICIBANDIDOS.Estado_Reparacion (
	id_estado_reparacion INT IDENTITY(1,1),
	descripcion VARCHAR(255) NOT NULL,
	CONSTRAINT PK_Estado_Reparacion PRIMARY KEY (id_estado_reparacion),
	CONSTRAINT UQ_Estado_Reparacion_Descripcion UNIQUE (descripcion)
	);
GO

-- proveedores
CREATE TABLE LOS_BICIBANDIDOS.Proveedor (
	id_proveedor INT IDENTITY(1,1),
	razon_social VARCHAR(255) NOT NULL,
	cuit VARCHAR(255) NOT NULL,
	telefono VARCHAR(255),
	email VARCHAR(255),
	direccion VARCHAR(255),
	id_localidad INT NOT NULL,
	CONSTRAINT PK_Proveedor PRIMARY KEY (id_proveedor),
	CONSTRAINT UQ_Proveedor_Cuit UNIQUE (cuit),
	CONSTRAINT FK_Proveedor_Localidad
		FOREIGN KEY (id_localidad) REFERENCES LOS_BICIBANDIDOS.Localidad (id_localidad)
	);
GO

-- repuestos, sin marca porque la de la maestra es la de la bici
CREATE TABLE LOS_BICIBANDIDOS.Repuesto (
	cod_repuesto VARCHAR(255) NOT NULL,
	descripcion VARCHAR(255) NOT NULL,
	compatibilidad VARCHAR(255),
	precio NUMERIC(38,2) NOT NULL,
	id_categoria_repuesto INT NOT NULL,
	CONSTRAINT PK_Repuesto PRIMARY KEY (cod_repuesto),
	CONSTRAINT CK_Repuesto_Precio CHECK (precio >= 0),
	CONSTRAINT FK_Repuesto_Categoria
		FOREIGN KEY (id_categoria_repuesto) REFERENCES LOS_BICIBANDIDOS.Categoria_Repuesto (id_categoria_repuesto)
	);
GO

-- compras, el local sale del empleado
CREATE TABLE LOS_BICIBANDIDOS.Compra (
	id_compra INT IDENTITY(1,1),
	nro_compra INT NOT NULL,
	fecha DATETIME2(6) NOT NULL,
	monto_total NUMERIC(38,2) NOT NULL,
	id_empleado INT NOT NULL,
	id_proveedor INT NOT NULL,
	CONSTRAINT PK_Compra PRIMARY KEY (id_compra),
	CONSTRAINT UQ_Compra_Nro UNIQUE (nro_compra),
	CONSTRAINT CK_Compra_Total CHECK (monto_total >= 0),
	CONSTRAINT FK_Compra_Empleado
		FOREIGN KEY (id_empleado) REFERENCES LOS_BICIBANDIDOS.Empleado (id_empleado),
	CONSTRAINT FK_Compra_Proveedor
		FOREIGN KEY (id_proveedor) REFERENCES LOS_BICIBANDIDOS.Proveedor (id_proveedor)
	);
GO

-- detalle de compra, el subtotal se calcula
CREATE TABLE LOS_BICIBANDIDOS.Detalle_Compra (
	id_detalle_compra INT IDENTITY(1,1),
	id_compra INT NOT NULL,
	cod_producto VARCHAR(255) NOT NULL,
	cantidad INT NOT NULL,
	precio_unitario NUMERIC(38,2) NOT NULL,
	subtotal AS CAST(cantidad * precio_unitario AS NUMERIC(38,2)),
	CONSTRAINT PK_Detalle_Compra PRIMARY KEY (id_detalle_compra),
	CONSTRAINT CK_Detalle_Compra_Cantidad CHECK (cantidad > 0),
	CONSTRAINT CK_Detalle_Compra_Precio CHECK (precio_unitario >= 0),
	CONSTRAINT FK_Detalle_Compra_Compra
		FOREIGN KEY (id_compra) REFERENCES LOS_BICIBANDIDOS.Compra (id_compra),
	CONSTRAINT FK_Detalle_Compra_Producto
		FOREIGN KEY (cod_producto) REFERENCES LOS_BICIBANDIDOS.Producto (cod_producto)
	);
GO

-- reparaciones
CREATE TABLE LOS_BICIBANDIDOS.Reparacion (
	id_reparacion INT IDENTITY(1,1),
	nro_reparacion INT NOT NULL,
	nro_serie_bici VARCHAR(255),
	fecha_ingreso DATETIME2(6) NOT NULL,
	fecha_entrega_estimada DATETIME2(6),
	fecha_entrega_real DATETIME2(6),
	diagnostico VARCHAR(255),
	precio_mano_obra NUMERIC(38,2) NOT NULL,
	precio_repuestos NUMERIC(38,2),
	total NUMERIC(38,2) NOT NULL,
	id_cliente INT NOT NULL,
	id_empleado INT NOT NULL,
	id_modelo INT NOT NULL,
	id_estado_reparacion INT NOT NULL,
	CONSTRAINT PK_Reparacion PRIMARY KEY (id_reparacion),
	CONSTRAINT UQ_Reparacion_Nro UNIQUE (nro_reparacion),
	CONSTRAINT CK_Reparacion_Total CHECK (total >= 0),
	CONSTRAINT FK_Reparacion_Cliente
		FOREIGN KEY (id_cliente) REFERENCES LOS_BICIBANDIDOS.Cliente (id_cliente),
	CONSTRAINT FK_Reparacion_Empleado
		FOREIGN KEY (id_empleado) REFERENCES LOS_BICIBANDIDOS.Empleado (id_empleado),
	CONSTRAINT FK_Reparacion_Modelo
		FOREIGN KEY (id_modelo) REFERENCES LOS_BICIBANDIDOS.Modelo (id_modelo),
	CONSTRAINT FK_Reparacion_Estado
		FOREIGN KEY (id_estado_reparacion) REFERENCES LOS_BICIBANDIDOS.Estado_Reparacion (id_estado_reparacion)
	);
GO

-- repuestos usados en cada reparacion
CREATE TABLE LOS_BICIBANDIDOS.Reparacion_Repuesto (
	id_reparacion_repuesto INT IDENTITY(1,1),
	id_reparacion INT NOT NULL,
	cod_repuesto VARCHAR(255) NOT NULL,
	cantidad INT NOT NULL,
	precio_unitario NUMERIC(38,2) NOT NULL,
	subtotal NUMERIC(38,2) NOT NULL,
	CONSTRAINT PK_Reparacion_Repuesto PRIMARY KEY (id_reparacion_repuesto),
	CONSTRAINT CK_Reparacion_Repuesto_Cantidad CHECK (cantidad > 0),
	CONSTRAINT CK_Reparacion_Repuesto_Precio CHECK (precio_unitario >= 0),
	CONSTRAINT CK_Reparacion_Repuesto_Subtotal CHECK (subtotal >= 0),
	CONSTRAINT FK_Reparacion_Repuesto_Reparacion
		FOREIGN KEY (id_reparacion) REFERENCES LOS_BICIBANDIDOS.Reparacion (id_reparacion),
	CONSTRAINT FK_Reparacion_Repuesto_Repuesto
		FOREIGN KEY (cod_repuesto) REFERENCES LOS_BICIBANDIDOS.Repuesto (cod_repuesto)
	);
GO

-- 3. iNDICES sobre las FKs de los JOINs

-- clientes
CREATE INDEX IX_Cliente_Localidad ON LOS_BICIBANDIDOS.Cliente (id_localidad);
-- ventas
CREATE INDEX IX_Venta_Cliente ON LOS_BICIBANDIDOS.Venta (id_cliente);
CREATE INDEX IX_Venta_Empleado ON LOS_BICIBANDIDOS.Venta (id_empleado);
CREATE INDEX IX_Venta_Forma_Pago ON LOS_BICIBANDIDOS.Venta (id_forma_pago);
-- detalle de venta
CREATE INDEX IX_Detalle_Venta_Venta ON LOS_BICIBANDIDOS.Detalle_Venta (id_venta);
CREATE INDEX IX_Detalle_Venta_Producto ON LOS_BICIBANDIDOS.Detalle_Venta (cod_producto);
GO

-- modelo
CREATE INDEX IX_Modelo_Marca ON LOS_BICIBANDIDOS.Modelo (id_marca);
CREATE INDEX IX_Modelo_Categoria ON LOS_BICIBANDIDOS.Modelo (id_categoria_bicicleta);
-- bicicleta
CREATE INDEX IX_Bicicleta_Modelo ON LOS_BICIBANDIDOS.Bicicleta (id_modelo);
-- accesorio
CREATE INDEX IX_Accesorio_Marca ON LOS_BICIBANDIDOS.Accesorio (id_marca);
CREATE INDEX IX_Accesorio_Categoria ON LOS_BICIBANDIDOS.Accesorio (id_categoria_accesorio);
GO

-- local
CREATE INDEX IX_Local_Localidad ON LOS_BICIBANDIDOS.Local (id_localidad);
-- empleado
CREATE INDEX IX_Empleado_Local ON LOS_BICIBANDIDOS.Empleado (id_local);
CREATE INDEX IX_Empleado_Puesto ON LOS_BICIBANDIDOS.Empleado (id_puesto);
CREATE INDEX IX_Empleado_Localidad ON LOS_BICIBANDIDOS.Empleado (id_localidad);
-- bici de alquiler
CREATE INDEX IX_Bicicleta_Alquiler_Local ON LOS_BICIBANDIDOS.Bicicleta_Alquiler (id_local);
CREATE INDEX IX_Bicicleta_Alquiler_Modelo ON LOS_BICIBANDIDOS.Bicicleta_Alquiler (id_modelo);
CREATE INDEX IX_Bicicleta_Alquiler_Estado ON LOS_BICIBANDIDOS.Bicicleta_Alquiler (id_estado_bici_alquiler);
-- este lo usa el trigger
CREATE INDEX IX_Alquiler_Bicicleta_Fecha ON LOS_BICIBANDIDOS.Alquiler (id_bicicleta_alquiler, fecha_inicio);
-- alquiler
CREATE INDEX IX_Alquiler_Cliente ON LOS_BICIBANDIDOS.Alquiler (id_cliente);
CREATE INDEX IX_Alquiler_Empleado ON LOS_BICIBANDIDOS.Alquiler (id_empleado);
CREATE INDEX IX_Alquiler_Forma_Pago ON LOS_BICIBANDIDOS.Alquiler (id_forma_pago);
CREATE INDEX IX_Alquiler_Estado ON LOS_BICIBANDIDOS.Alquiler (id_estado_alquiler);
GO

-- proveedor
CREATE INDEX IX_Proveedor_Localidad ON LOS_BICIBANDIDOS.Proveedor (id_localidad);
-- repuesto
CREATE INDEX IX_Repuesto_Categoria ON LOS_BICIBANDIDOS.Repuesto (id_categoria_repuesto);
-- compras
CREATE INDEX IX_Compra_Proveedor ON LOS_BICIBANDIDOS.Compra (id_proveedor);
CREATE INDEX IX_Compra_Empleado ON LOS_BICIBANDIDOS.Compra (id_empleado);
-- detalle de compra
CREATE INDEX IX_Detalle_Compra_Compra ON LOS_BICIBANDIDOS.Detalle_Compra (id_compra);
CREATE INDEX IX_Detalle_Compra_Producto ON LOS_BICIBANDIDOS.Detalle_Compra (cod_producto);
-- reparaciones
CREATE INDEX IX_Reparacion_Cliente ON LOS_BICIBANDIDOS.Reparacion (id_cliente);
CREATE INDEX IX_Reparacion_Empleado ON LOS_BICIBANDIDOS.Reparacion (id_empleado);
CREATE INDEX IX_Reparacion_Modelo ON LOS_BICIBANDIDOS.Reparacion (id_modelo);
CREATE INDEX IX_Reparacion_Estado ON LOS_BICIBANDIDOS.Reparacion (id_estado_reparacion);
-- repuestos de cada reparacion
CREATE INDEX IX_Reparacion_Repuesto_Reparacion ON LOS_BICIBANDIDOS.Reparacion_Repuesto (id_reparacion);
CREATE INDEX IX_Reparacion_Repuesto_Repuesto ON LOS_BICIBANDIDOS.Reparacion_Repuesto (cod_repuesto);
GO

-- 4. STORED PROCEDURES DE MIGRACION

-- provincias, salen de 4 columnas distintas
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_provincia
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.Provincia (nombre)
	SELECT Cliente_Provincia FROM gd_esquema.Maestra WHERE Cliente_Provincia IS NOT NULL
	UNION
	SELECT Empleado_Provincia FROM gd_esquema.Maestra WHERE Empleado_Provincia IS NOT NULL
	UNION
	SELECT Local_Provincia FROM gd_esquema.Maestra WHERE Local_Provincia IS NOT NULL
	UNION
	SELECT Proveedor_Provincia FROM gd_esquema.Maestra WHERE Proveedor_Provincia IS NOT NULL;
END
GO

-- localidades
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_localidad
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.Localidad (nombre, id_provincia)
	SELECT l.localidad, p.id_provincia
	FROM (
		SELECT Cliente_Localidad AS localidad, Cliente_Provincia AS provincia
		FROM gd_esquema.Maestra WHERE Cliente_Localidad IS NOT NULL
		UNION
		SELECT Empleado_Localidad, Empleado_Provincia
		FROM gd_esquema.Maestra WHERE Empleado_Localidad IS NOT NULL
		UNION
		SELECT Local_Localidad, Local_Provincia
		FROM gd_esquema.Maestra WHERE Local_Localidad IS NOT NULL
		UNION
		SELECT Proveedor_Localidad, Proveedor_Provincia
		FROM gd_esquema.Maestra WHERE Proveedor_Localidad IS NOT NULL
	) l
	JOIN LOS_BICIBANDIDOS.Provincia p ON p.nombre = l.provincia;
END
GO

-- formas de pago
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_forma_pago
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.Forma_Pago (descripcion)
	SELECT DISTINCT Forma_Pago_Forma_Pago
	FROM gd_esquema.Maestra
	WHERE Forma_Pago_Forma_Pago IS NOT NULL;
END
GO

-- clientes
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_cliente
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.Cliente
		(nombre, apellido, dni, telefono, email, direccion, fecha_nacimiento, id_localidad)
	SELECT DISTINCT
		m.Cliente_Nombre_Cliente, m.Cliente_Apellido_Cliente, m.Cliente_Dni_Cliente,
		m.Cliente_Telefono_Cliente, m.Cliente_Email_Cliente, m.Cliente_Direccion_Cliente,
		m.Cliente_Fecha_Nacimiento_Cliente, l.id_localidad
	FROM gd_esquema.Maestra m
	JOIN LOS_BICIBANDIDOS.Provincia p ON p.nombre = m.Cliente_Provincia
	JOIN LOS_BICIBANDIDOS.Localidad l ON l.nombre = m.Cliente_Localidad
	                                 AND l.id_provincia = p.id_provincia
	WHERE m.Cliente_Dni_Cliente IS NOT NULL;
END
GO

-- marcas
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_marca
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.Marca (descripcion)
	SELECT DISTINCT Marca_Marca
	FROM gd_esquema.Maestra
	WHERE Marca_Marca IS NOT NULL;
END
GO

-- tipos de producto
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_tipo_producto
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.Tipo_Producto (descripcion)
	SELECT DISTINCT Tipo_Producto_Tipo_Producto
	FROM gd_esquema.Maestra
	WHERE Tipo_Producto_Tipo_Producto IS NOT NULL;
END
GO

-- categorias de bici
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_categoria_bicicleta
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.Categoria_Bicicleta (descripcion)
	SELECT DISTINCT Categoria_Bicicleta_Categoria_Bicicleta
	FROM gd_esquema.Maestra
	WHERE Categoria_Bicicleta_Categoria_Bicicleta IS NOT NULL;
END
GO

-- categorias de accesorio
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_categoria_accesorio
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.Categoria_Accesorio (descripcion)
	SELECT DISTINCT Categoria_Accesorios_Categoria_Accesorio
	FROM gd_esquema.Maestra
	WHERE Categoria_Accesorios_Categoria_Accesorio IS NOT NULL;
END
GO

-- modelos
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_modelo
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.Modelo
		(nombre, rodado, cuadro, color, id_marca, id_categoria_bicicleta)
	SELECT DISTINCT
		m.Modelo_Bicicleta_Modelo_Bicicleta, m.Modelo_Bicicleta_Rodado_Modelo_Bicicleta,
		m.Modelo_Bicicleta_Cuadro_Modelo_Bicicleta, m.Modelo_Bicicleta_Color_Modelo_Bicicleta,
		ma.id_marca, cb.id_categoria_bicicleta
	FROM gd_esquema.Maestra m
	JOIN LOS_BICIBANDIDOS.Marca ma ON ma.descripcion = m.Marca_Marca
	JOIN LOS_BICIBANDIDOS.Categoria_Bicicleta cb ON cb.descripcion = m.Categoria_Bicicleta_Categoria_Bicicleta
	WHERE m.Modelo_Bicicleta_Modelo_Bicicleta IS NOT NULL;
END
GO

-- productos
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_producto
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.Producto
		(cod_producto, nombre, descripcion, precio, id_tipo_producto)
	SELECT DISTINCT
		m.Producto_Cod_Producto, m.Producto_Nombre_Producto, m.Producto_Descripcion_Producto,
		m.Producto_Precio_Venta_Producto, tp.id_tipo_producto
	FROM gd_esquema.Maestra m
	JOIN LOS_BICIBANDIDOS.Tipo_Producto tp ON tp.descripcion = m.Tipo_Producto_Tipo_Producto
	WHERE m.Producto_Cod_Producto IS NOT NULL;
END
GO

-- bicis, el modelo se busca por los 6 atributos
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_bicicleta
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.Bicicleta
		(cod_producto, meses_garantia, id_modelo)
	SELECT DISTINCT
		m.Producto_Cod_Producto, m.Bicicleta_Venta_Meses_Garantia_Bici_Venta, mo.id_modelo
	FROM gd_esquema.Maestra m
	JOIN LOS_BICIBANDIDOS.Marca ma ON ma.descripcion = m.Marca_Marca
	JOIN LOS_BICIBANDIDOS.Categoria_Bicicleta cb ON cb.descripcion = m.Categoria_Bicicleta_Categoria_Bicicleta
	JOIN LOS_BICIBANDIDOS.Modelo mo ON mo.nombre = m.Modelo_Bicicleta_Modelo_Bicicleta
	                               AND mo.rodado = m.Modelo_Bicicleta_Rodado_Modelo_Bicicleta
	                               AND mo.cuadro = m.Modelo_Bicicleta_Cuadro_Modelo_Bicicleta
	                               AND mo.color = m.Modelo_Bicicleta_Color_Modelo_Bicicleta
	                               AND mo.id_marca = ma.id_marca
	                               AND mo.id_categoria_bicicleta = cb.id_categoria_bicicleta
	WHERE m.Modelo_Bicicleta_Modelo_Bicicleta IS NOT NULL
	  AND m.Producto_Cod_Producto IS NOT NULL;
END
GO

-- accesorios
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_accesorio
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.Accesorio
		(cod_producto, talle, color, id_marca, id_categoria_accesorio)
	SELECT DISTINCT
		m.Producto_Cod_Producto, m.Accesorio_Talle_Accesorio, m.Accesorio_Color_Accesorio,
		ma.id_marca, ca.id_categoria_accesorio
	FROM gd_esquema.Maestra m
	JOIN LOS_BICIBANDIDOS.Marca ma ON ma.descripcion = m.Marca_Marca
	JOIN LOS_BICIBANDIDOS.Categoria_Accesorio ca ON ca.descripcion = m.Categoria_Accesorios_Categoria_Accesorio
	WHERE m.Categoria_Accesorios_Categoria_Accesorio IS NOT NULL
	  AND m.Producto_Cod_Producto IS NOT NULL;
END
GO

-- locales
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_local
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.Local (nombre, telefono, email, direccion, id_localidad)
	SELECT DISTINCT
		m.Local_Nombre_Local, m.Local_Telefono_Local, m.Local_Email_Local,
		m.Local_Direccion_Local, l.id_localidad
	FROM gd_esquema.Maestra m
	JOIN LOS_BICIBANDIDOS.Provincia p ON p.nombre = m.Local_Provincia
	JOIN LOS_BICIBANDIDOS.Localidad l ON l.nombre = m.Local_Localidad
	                                 AND l.id_provincia = p.id_provincia
	WHERE m.Local_Nombre_Local IS NOT NULL;
END
GO

-- puestos
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_puesto
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.Puesto (nombre)
	SELECT DISTINCT Empleado_Puesto_Empleado
	FROM gd_esquema.Maestra
	WHERE Empleado_Puesto_Empleado IS NOT NULL;
END
GO

-- empleados, el local no se saca de alquileres porque ahi es el de la bici
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_empleado
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.Empleado
		(nombre, apellido, dni, fecha_ingreso, telefono, email, domicilio, fecha_nacimiento,
		 id_local, id_puesto, id_localidad)
	SELECT DISTINCT
		m.Empleado_Nombre_Empleado, m.Empleado_Apellido_Empleado, m.Empleado_Dni_Empleado,
		m.Empleado_Fecha_Ingreso_Empleado, m.Empleado_Telefono_Empleado, m.Empleado_Email_Empleado,
		m.Empleado_Domicilio_Empleado, m.Empleado_Fecha_Nac_Empleado,
		lo.id_local, pu.id_puesto, l.id_localidad
	FROM gd_esquema.Maestra m
	JOIN LOS_BICIBANDIDOS.Local lo ON lo.nombre = m.Local_Nombre_Local
	JOIN LOS_BICIBANDIDOS.Puesto pu ON pu.nombre = m.Empleado_Puesto_Empleado
	JOIN LOS_BICIBANDIDOS.Provincia p ON p.nombre = m.Empleado_Provincia
	JOIN LOS_BICIBANDIDOS.Localidad l ON l.nombre = m.Empleado_Localidad
	                                 AND l.id_provincia = p.id_provincia
	WHERE m.Empleado_Dni_Empleado IS NOT NULL
	  AND m.Alquiler_Nro_Alquiler IS NULL;
END
GO

-- estados de las bicis
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_estado_bici_alquiler
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.Estado_Bici_Alquiler (descripcion)
	SELECT DISTINCT Estado_Bici_Alquiler_Estado_Bici_Alquiler
	FROM gd_esquema.Maestra
	WHERE Estado_Bici_Alquiler_Estado_Bici_Alquiler IS NOT NULL;
END
GO

-- bicis de alquiler
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_bicicleta_alquiler
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.Bicicleta_Alquiler
		(nro_serie, precio_hora, precio_dia, id_local, id_modelo, id_estado_bici_alquiler)
	SELECT DISTINCT
		m.Bicicleta_Alquiler_Nro_Serie_Bici_Alquiler, m.Bicicleta_Alquiler_Precio_Bici_Alquiler_Hora,
		m.Bicicleta_Alquiler_Precio_Bici_Alquiler_Dia, lo.id_local, mo.id_modelo, eb.id_estado_bici_alquiler
	FROM gd_esquema.Maestra m
	JOIN LOS_BICIBANDIDOS.Local lo ON lo.nombre = m.Local_Nombre_Local
	JOIN LOS_BICIBANDIDOS.Modelo mo ON mo.nombre = m.Modelo_Bicicleta_Modelo_Bicicleta
	                               AND mo.rodado = m.Modelo_Bicicleta_Rodado_Modelo_Bicicleta
	                               AND mo.cuadro = m.Modelo_Bicicleta_Cuadro_Modelo_Bicicleta
	                               AND mo.color = m.Modelo_Bicicleta_Color_Modelo_Bicicleta
	JOIN LOS_BICIBANDIDOS.Estado_Bici_Alquiler eb ON eb.descripcion = m.Estado_Bici_Alquiler_Estado_Bici_Alquiler
	WHERE m.Bicicleta_Alquiler_Nro_Serie_Bici_Alquiler IS NOT NULL;
END
GO

-- estados de alquiler
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_estado_alquiler
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.Estado_Alquiler (descripcion)
	SELECT DISTINCT Estado_Alquiler_Estado_Alquiler
	FROM gd_esquema.Maestra
	WHERE Estado_Alquiler_Estado_Alquiler IS NOT NULL;
END
GO

-- alquileres
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_alquiler
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.Alquiler
		(nro_alquiler, fecha_inicio, fecha_fin_pactada, fecha_devolucion_real, importe_total,
		 id_bicicleta_alquiler, id_cliente, id_empleado, id_forma_pago, id_estado_alquiler)
	SELECT DISTINCT
		m.Alquiler_Nro_Alquiler, m.Alquiler_Fecha_Inicio_Alquiler, m.Alquiler_Fecha_Fin_Pactada_Alquiler,
		m.Alquiler_Fecha_Devolucion_Real_Alquiler, m.Alquiler_Importe_Total_Alquiler,
		ba.id_bicicleta_alquiler, c.id_cliente, e.id_empleado, fp.id_forma_pago, ea.id_estado_alquiler
	FROM gd_esquema.Maestra m
	JOIN LOS_BICIBANDIDOS.Bicicleta_Alquiler ba ON ba.nro_serie = m.Bicicleta_Alquiler_Nro_Serie_Bici_Alquiler
	JOIN LOS_BICIBANDIDOS.Cliente c ON c.dni = m.Cliente_Dni_Cliente
	                              AND c.nombre = m.Cliente_Nombre_Cliente
	                              AND c.apellido = m.Cliente_Apellido_Cliente
	JOIN LOS_BICIBANDIDOS.Empleado e ON e.dni = m.Empleado_Dni_Empleado
	JOIN LOS_BICIBANDIDOS.Forma_Pago fp ON fp.descripcion = m.Forma_Pago_Forma_Pago
	JOIN LOS_BICIBANDIDOS.Estado_Alquiler ea ON ea.descripcion = m.Estado_Alquiler_Estado_Alquiler
	WHERE m.Alquiler_Nro_Alquiler IS NOT NULL;
END
GO

-- ventas
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_venta
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.Venta
		(nro_venta, fecha_hora_venta, total, id_empleado, id_cliente, id_forma_pago)
	SELECT DISTINCT
		m.Venta_Nro_Venta, m.Venta_Fecha_Hora_Venta, m.Venta_Total_Venta,
		e.id_empleado, c.id_cliente, fp.id_forma_pago
	FROM gd_esquema.Maestra m
	JOIN LOS_BICIBANDIDOS.Cliente c ON c.dni = m.Cliente_Dni_Cliente
	                              AND c.nombre = m.Cliente_Nombre_Cliente
	                              AND c.apellido = m.Cliente_Apellido_Cliente
	JOIN LOS_BICIBANDIDOS.Forma_Pago fp ON fp.descripcion = m.Forma_Pago_Forma_Pago
	JOIN LOS_BICIBANDIDOS.Empleado e ON e.dni = m.Empleado_Dni_Empleado
	WHERE m.Venta_Nro_Venta IS NOT NULL;
END
GO

-- cada renglopn de venta, sin DISTINCT porque hay repetidos
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_detalle_venta
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.Detalle_Venta
		(id_venta, cod_producto, cantidad, precio_unitario, subtotal)
	SELECT
		v.id_venta, m.Producto_Cod_Producto, m.Detalle_Venta_Cantidad_Prod_Venta,
		m.Detalle_Venta_Precio_Unitario_Prod_Venta, m.Detalle_Venta_Subtotal_Prod_Venta
	FROM gd_esquema.Maestra m
	JOIN LOS_BICIBANDIDOS.Venta v ON v.nro_venta = m.Venta_Nro_Venta
	WHERE m.Venta_Nro_Venta IS NOT NULL
	  AND m.Detalle_Venta_Cantidad_Prod_Venta IS NOT NULL;
END
GO

-- categorias de repuesto
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_categoria_repuesto
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.Categoria_Repuesto (descripcion)
	SELECT DISTINCT Categoria_Repuestos_Categoria_Respuesto
	FROM gd_esquema.Maestra
	WHERE Categoria_Repuestos_Categoria_Respuesto IS NOT NULL;
END
GO

-- estados de reparacion
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_estado_reparacion
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.Estado_Reparacion (descripcion)
	SELECT DISTINCT Estado_Reparacion_Estado_Reparacion
	FROM gd_esquema.Maestra
	WHERE Estado_Reparacion_Estado_Reparacion IS NOT NULL;
END
GO

-- proveedores
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_proveedor
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.Proveedor
		(razon_social, cuit, telefono, email, direccion, id_localidad)
	SELECT DISTINCT
		m.Proveedor_Razon_Social_Proveedor, m.Proveedor_Cuit_Proveedor, m.Proveedor_Telefono_Proveedor,
		m.Proveedor_Email_Proveedor, m.Proveedor_Direccion_Proveedor, l.id_localidad
	FROM gd_esquema.Maestra m
	JOIN LOS_BICIBANDIDOS.Provincia p ON p.nombre = m.Proveedor_Provincia
	JOIN LOS_BICIBANDIDOS.Localidad l ON l.nombre = m.Proveedor_Localidad
	                                 AND l.id_provincia = p.id_provincia
	WHERE m.Proveedor_Cuit_Proveedor IS NOT NULL;
END
GO

-- repuestos
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_repuesto
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.Repuesto
		(cod_repuesto, descripcion, compatibilidad, precio, id_categoria_repuesto)
	SELECT DISTINCT
		m.Repuesto_Cod_Repuesto, m.Repuesto_Desc_Repuesto, m.Repuesto_Compatibilidad_Repuesto,
		m.Repuesto_Precio_Repuesto, cr.id_categoria_repuesto
	FROM gd_esquema.Maestra m
	JOIN LOS_BICIBANDIDOS.Categoria_Repuesto cr ON cr.descripcion = m.Categoria_Repuestos_Categoria_Respuesto
	WHERE m.Repuesto_Cod_Repuesto IS NOT NULL;
END
GO

-- compras
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_compra
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.Compra
		(nro_compra, fecha, monto_total, id_empleado, id_proveedor)
	SELECT DISTINCT
		m.Compra_Nro_Compra, m.Compra_Fecha_Compra, m.Compra_Total_Compra,
		e.id_empleado, pr.id_proveedor
	FROM gd_esquema.Maestra m
	JOIN LOS_BICIBANDIDOS.Empleado e ON e.dni = m.Empleado_Dni_Empleado
	JOIN LOS_BICIBANDIDOS.Proveedor pr ON pr.cuit = m.Proveedor_Cuit_Proveedor
	WHERE m.Compra_Nro_Compra IS NOT NULL;
END
GO

-- detalle de compra
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_detalle_compra
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.Detalle_Compra
		(id_compra, cod_producto, cantidad, precio_unitario)
	SELECT
		c.id_compra, m.Producto_Cod_Producto, m.Detalle_Compra_Cantidad_Prod_Compra,
		m.Detalle_Compra_Precio_Unitario_Prod_Compra
	FROM gd_esquema.Maestra m
	JOIN LOS_BICIBANDIDOS.Compra c ON c.nro_compra = m.Compra_Nro_Compra
	WHERE m.Compra_Nro_Compra IS NOT NULL
	  AND m.Detalle_Compra_Cantidad_Prod_Compra IS NOT NULL;
END
GO

-- reparaciones
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_reparacion
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.Reparacion
		(nro_reparacion, nro_serie_bici, fecha_ingreso, fecha_entrega_estimada, fecha_entrega_real,
		 diagnostico, precio_mano_obra, precio_repuestos, total,
		 id_cliente, id_empleado, id_modelo, id_estado_reparacion)
	SELECT DISTINCT
		m.Reparacion_Nro_Reparacion, m.Reparacion_Numero_Serie_Bici_Reparacion,
		m.Reparacion_Fecha_Ingreso_Reparacion, m.Reparacion_Fecha_Entrega_Estimada_Reparacion,
		m.Reparacion_Fecha_Entrega_Real_Reparacion, m.Reparacion_Diagnostico_Reparacion,
		m.Reparacion_Precio_Mano_Obra_Reparacion, m.Reparacion_Precio_Repuestos_Reparacion,
		m.Reparacion_Precio_Total_Reparacion,
		cl.id_cliente, e.id_empleado, mo.id_modelo, er.id_estado_reparacion
	FROM gd_esquema.Maestra m
	JOIN LOS_BICIBANDIDOS.Cliente cl ON cl.dni = m.Cliente_Dni_Cliente
	                               AND cl.nombre = m.Cliente_Nombre_Cliente
	                               AND cl.apellido = m.Cliente_Apellido_Cliente
	JOIN LOS_BICIBANDIDOS.Empleado e ON e.dni = m.Empleado_Dni_Empleado
	JOIN LOS_BICIBANDIDOS.Modelo mo ON mo.nombre = m.Modelo_Bicicleta_Modelo_Bicicleta
	                               AND mo.rodado = m.Modelo_Bicicleta_Rodado_Modelo_Bicicleta
	                               AND mo.cuadro = m.Modelo_Bicicleta_Cuadro_Modelo_Bicicleta
	                               AND mo.color = m.Modelo_Bicicleta_Color_Modelo_Bicicleta
	JOIN LOS_BICIBANDIDOS.Estado_Reparacion er ON er.descripcion = m.Estado_Reparacion_Estado_Reparacion
	WHERE m.Reparacion_Nro_Reparacion IS NOT NULL;
END
GO

-- repuestos usados
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_reparacion_repuesto
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.Reparacion_Repuesto
		(id_reparacion, cod_repuesto, cantidad, precio_unitario, subtotal)
	SELECT
		r.id_reparacion, m.Repuesto_Cod_Repuesto, m.Detalle_Reparacion_Cantidad_Repuesto,
		m.Detalle_Reparacion_Precio_Unitario_Repuesto, m.Detalle_Reparacion_Subtotal_Repuesto
	FROM gd_esquema.Maestra m
	JOIN LOS_BICIBANDIDOS.Reparacion r ON r.nro_reparacion = m.Reparacion_Nro_Reparacion
	WHERE m.Reparacion_Nro_Reparacion IS NOT NULL
	  AND m.Repuesto_Cod_Repuesto IS NOT NULL
	  AND m.Detalle_Reparacion_Cantidad_Repuesto IS NOT NULL;
END
GO

-- corre toda la migracion, si algo falla vuelve todo atras
CREATE PROCEDURE LOS_BICIBANDIDOS.migrar_todo
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION;
		EXEC LOS_BICIBANDIDOS.migrar_provincia;
		EXEC LOS_BICIBANDIDOS.migrar_localidad;
		EXEC LOS_BICIBANDIDOS.migrar_forma_pago;
		EXEC LOS_BICIBANDIDOS.migrar_cliente;
		EXEC LOS_BICIBANDIDOS.migrar_marca;
		EXEC LOS_BICIBANDIDOS.migrar_tipo_producto;
		EXEC LOS_BICIBANDIDOS.migrar_categoria_bicicleta;
		EXEC LOS_BICIBANDIDOS.migrar_categoria_accesorio;
		EXEC LOS_BICIBANDIDOS.migrar_modelo;
		EXEC LOS_BICIBANDIDOS.migrar_producto;
		EXEC LOS_BICIBANDIDOS.migrar_bicicleta;
		EXEC LOS_BICIBANDIDOS.migrar_accesorio;
		EXEC LOS_BICIBANDIDOS.migrar_local;
		EXEC LOS_BICIBANDIDOS.migrar_puesto;
		EXEC LOS_BICIBANDIDOS.migrar_empleado;
		EXEC LOS_BICIBANDIDOS.migrar_estado_bici_alquiler;
		EXEC LOS_BICIBANDIDOS.migrar_bicicleta_alquiler;
		EXEC LOS_BICIBANDIDOS.migrar_estado_alquiler;
		EXEC LOS_BICIBANDIDOS.migrar_alquiler;
		EXEC LOS_BICIBANDIDOS.migrar_venta;
		EXEC LOS_BICIBANDIDOS.migrar_detalle_venta;
		EXEC LOS_BICIBANDIDOS.migrar_categoria_repuesto;
		EXEC LOS_BICIBANDIDOS.migrar_estado_reparacion;
		EXEC LOS_BICIBANDIDOS.migrar_proveedor;
		EXEC LOS_BICIBANDIDOS.migrar_repuesto;
		EXEC LOS_BICIBANDIDOS.migrar_compra;
		EXEC LOS_BICIBANDIDOS.migrar_detalle_compra;
		EXEC LOS_BICIBANDIDOS.migrar_reparacion;
		EXEC LOS_BICIBANDIDOS.migrar_reparacion_repuesto;
		COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		IF @@TRANCOUNT > 0
			ROLLBACK TRANSACTION;
		THROW;
	END CATCH
END
GO

-- 5. MIGRACIÓN

EXEC LOS_BICIBANDIDOS.migrar_todo;
GO

-- 6. TRIGGER

-- para que una bici no quede alquilada dos veces en las mismas fechas
CREATE TRIGGER LOS_BICIBANDIDOS.TR_Alquiler_Sin_Solapamiento
ON LOS_BICIBANDIDOS.Alquiler
AFTER INSERT, UPDATE
AS
BEGIN
	SET NOCOUNT ON;
	IF EXISTS (
		SELECT 1
		FROM inserted i
		JOIN LOS_BICIBANDIDOS.Alquiler a
		  ON a.id_bicicleta_alquiler = i.id_bicicleta_alquiler
		 AND a.id_alquiler <> i.id_alquiler
		 AND a.fecha_inicio < COALESCE(i.fecha_devolucion_real, i.fecha_fin_pactada)
		 AND i.fecha_inicio < COALESCE(a.fecha_devolucion_real, a.fecha_fin_pactada)
	)
	BEGIN
		ROLLBACK TRANSACTION;
		THROW 50001, 'La bicicleta ya tiene un alquiler en un período que se superpone.', 1;
	END
END
GO