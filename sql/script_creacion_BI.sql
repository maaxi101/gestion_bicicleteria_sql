/* TP Base de Datos 2C 2026 - LOS_BICIBANDIDOS
   script_creacion_BI.sql: modelo BI, se carga desde el transaccional */

USE GD2C_2026;
GO

-- 1. esquema (por si no existe)


IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'LOS_BICIBANDIDOS')
	EXEC ('CREATE SCHEMA LOS_BICIBANDIDOS');
GO

-- 2. DIMENSIONES

-- tiempo por mes, id = anio*100 + mes
CREATE TABLE LOS_BICIBANDIDOS.BI_Dim_Tiempo (
	id_tiempo INT NOT NULL,
	anio INT NOT NULL,
	trimestre INT NOT NULL,
	mes INT NOT NULL,
	CONSTRAINT PK_BI_Dim_Tiempo PRIMARY KEY (id_tiempo),
	CONSTRAINT UQ_BI_Dim_Tiempo_Anio_Mes UNIQUE (anio, mes)
	);
GO

-- rangos etarios del enunciado
CREATE TABLE LOS_BICIBANDIDOS.BI_Dim_Rango_Etario (
	id_rango_etario INT IDENTITY(1,1),
	descripcion VARCHAR(255) NOT NULL,
	edad_desde INT NOT NULL,
	edad_hasta INT,
	CONSTRAINT PK_BI_Dim_Rango_Etario PRIMARY KEY (id_rango_etario),
	CONSTRAINT UQ_BI_Dim_Rango_Etario_Descripcion UNIQUE (descripcion)
	);
GO

-- bicicleta / accesorio
CREATE TABLE LOS_BICIBANDIDOS.BI_Dim_Tipo_Producto (
	id_tipo_producto INT IDENTITY(1,1),
	descripcion VARCHAR(255) NOT NULL,
	CONSTRAINT PK_BI_Dim_Tipo_Producto PRIMARY KEY (id_tipo_producto),
	CONSTRAINT UQ_BI_Dim_Tipo_Producto_Descripcion UNIQUE (descripcion)
	);
GO

-- local con localidad y provincia
CREATE TABLE LOS_BICIBANDIDOS.BI_Dim_Local (
	id_local INT IDENTITY(1,1),
	nombre VARCHAR(255) NOT NULL,
	localidad VARCHAR(255),
	provincia VARCHAR(255),
	CONSTRAINT PK_BI_Dim_Local PRIMARY KEY (id_local),
	CONSTRAINT UQ_BI_Dim_Local_Nombre UNIQUE (nombre)
	);
GO

-- categoria de bici
CREATE TABLE LOS_BICIBANDIDOS.BI_Dim_Categoria_Bicicleta (
	id_categoria_bicicleta INT IDENTITY(1,1),
	descripcion VARCHAR(255) NOT NULL,
	CONSTRAINT PK_BI_Dim_Categoria_Bicicleta PRIMARY KEY (id_categoria_bicicleta),
	CONSTRAINT UQ_BI_Dim_Categoria_Bicicleta_Descripcion UNIQUE (descripcion)
	);
GO

-- categoria de repuesto
CREATE TABLE LOS_BICIBANDIDOS.BI_Dim_Categoria_Repuesto (
	id_categoria_repuesto INT IDENTITY(1,1),
	descripcion VARCHAR(255) NOT NULL,
	CONSTRAINT PK_BI_Dim_Categoria_Repuesto PRIMARY KEY (id_categoria_repuesto),
	CONSTRAINT UQ_BI_Dim_Categoria_Repuesto_Descripcion UNIQUE (descripcion)
	);
GO

-- mano de obra / repuestos
CREATE TABLE LOS_BICIBANDIDOS.BI_Dim_Tipo_Ingreso_Reparacion (
	id_tipo_ingreso INT IDENTITY(1,1),
	descripcion VARCHAR(255) NOT NULL,
	CONSTRAINT PK_BI_Dim_Tipo_Ingreso_Reparacion PRIMARY KEY (id_tipo_ingreso),
	CONSTRAINT UQ_BI_Dim_Tipo_Ingreso_Reparacion_Descripcion UNIQUE (descripcion)
	);
GO
-- 3 HECHOS
-- la CORRECION Ventas: un unico hecho por operacion

CREATE TABLE LOS_BICIBANDIDOS.BI_Hecho_Venta (
	id_tiempo INT NOT NULL,
	id_local INT NOT NULL,
	id_tipo_producto INT NOT NULL,
	id_rango_etario INT NOT NULL,
	cantidad_ventas INT NOT NULL,
	cantidad_renglones INT NOT NULL,
	unidades INT NOT NULL,
	importe NUMERIC(38,2) NOT NULL,
	CONSTRAINT PK_BI_Hecho_Venta PRIMARY KEY (id_tiempo, id_local, id_tipo_producto, id_rango_etario),
	CONSTRAINT FK_BI_Hecho_Venta_Tiempo
		FOREIGN KEY (id_tiempo) REFERENCES LOS_BICIBANDIDOS.BI_Dim_Tiempo (id_tiempo),
	CONSTRAINT FK_BI_Hecho_Venta_Local
		FOREIGN KEY (id_local) REFERENCES LOS_BICIBANDIDOS.BI_Dim_Local (id_local),
	CONSTRAINT FK_BI_Hecho_Venta_Tipo_Producto
		FOREIGN KEY (id_tipo_producto) REFERENCES LOS_BICIBANDIDOS.BI_Dim_Tipo_Producto (id_tipo_producto),
	CONSTRAINT FK_BI_Hecho_Venta_Rango_Etario
		FOREIGN KEY (id_rango_etario) REFERENCES LOS_BICIBANDIDOS.BI_Dim_Rango_Etario (id_rango_etario)
	);
GO

-- alquileres, horas solo de los devueltos
CREATE TABLE LOS_BICIBANDIDOS.BI_Hecho_Alquiler (
	id_tiempo INT NOT NULL,
	id_local INT NOT NULL,
	id_categoria_bicicleta INT NOT NULL,
	id_rango_etario INT NOT NULL,
	cantidad_alquileres INT NOT NULL,
	importe NUMERIC(38,2) NOT NULL,
	horas NUMERIC(38,2) NOT NULL,
	cantidad_con_devolucion INT NOT NULL,
	CONSTRAINT PK_BI_Hecho_Alquiler PRIMARY KEY (id_tiempo, id_local, id_categoria_bicicleta, id_rango_etario),
	CONSTRAINT FK_BI_Hecho_Alquiler_Tiempo
		FOREIGN KEY (id_tiempo) REFERENCES LOS_BICIBANDIDOS.BI_Dim_Tiempo (id_tiempo),
	CONSTRAINT FK_BI_Hecho_Alquiler_Local
		FOREIGN KEY (id_local) REFERENCES LOS_BICIBANDIDOS.BI_Dim_Local (id_local),
	CONSTRAINT FK_BI_Hecho_Alquiler_Categoria_Bicicleta
		FOREIGN KEY (id_categoria_bicicleta) REFERENCES LOS_BICIBANDIDOS.BI_Dim_Categoria_Bicicleta (id_categoria_bicicleta),
	CONSTRAINT FK_BI_Hecho_Alquiler_Rango_Etario
		FOREIGN KEY (id_rango_etario) REFERENCES LOS_BICIBANDIDOS.BI_Dim_Rango_Etario (id_rango_etario)
	);
GO

-- reparaciones, desvio = real - estimada
CREATE TABLE LOS_BICIBANDIDOS.BI_Hecho_Reparacion (
	id_tiempo INT NOT NULL,
	id_local INT NOT NULL,
	id_categoria_bicicleta INT NOT NULL,
	id_rango_etario INT NOT NULL,
	cantidad_reparaciones INT NOT NULL,
	desvio_dias INT NOT NULL,
	desvio_abs_dias INT NOT NULL,
	cantidad_con_entrega INT NOT NULL,
	CONSTRAINT PK_BI_Hecho_Reparacion PRIMARY KEY (id_tiempo, id_local, id_categoria_bicicleta, id_rango_etario),
	CONSTRAINT FK_BI_Hecho_Reparacion_Tiempo
		FOREIGN KEY (id_tiempo) REFERENCES LOS_BICIBANDIDOS.BI_Dim_Tiempo (id_tiempo),
	CONSTRAINT FK_BI_Hecho_Reparacion_Local
		FOREIGN KEY (id_local) REFERENCES LOS_BICIBANDIDOS.BI_Dim_Local (id_local),
	CONSTRAINT FK_BI_Hecho_Reparacion_Categoria_Bicicleta
		FOREIGN KEY (id_categoria_bicicleta) REFERENCES LOS_BICIBANDIDOS.BI_Dim_Categoria_Bicicleta (id_categoria_bicicleta),
	CONSTRAINT FK_BI_Hecho_Reparacion_Rango_Etario
		FOREIGN KEY (id_rango_etario) REFERENCES LOS_BICIBANDIDOS.BI_Dim_Rango_Etario (id_rango_etario)
	);
GO

-- lo que se cobro en reparaciones por tipo
CREATE TABLE LOS_BICIBANDIDOS.BI_Hecho_Reparacion_Ingreso (
	id_tiempo INT NOT NULL,
	id_local INT NOT NULL,
	id_tipo_ingreso INT NOT NULL,
	importe NUMERIC(38,2) NOT NULL,
	CONSTRAINT PK_BI_Hecho_Reparacion_Ingreso PRIMARY KEY (id_tiempo, id_local, id_tipo_ingreso),
	CONSTRAINT FK_BI_Hecho_Reparacion_Ingreso_Tiempo
		FOREIGN KEY (id_tiempo) REFERENCES LOS_BICIBANDIDOS.BI_Dim_Tiempo (id_tiempo),
	CONSTRAINT FK_BI_Hecho_Reparacion_Ingreso_Local
		FOREIGN KEY (id_local) REFERENCES LOS_BICIBANDIDOS.BI_Dim_Local (id_local),
	CONSTRAINT FK_BI_Hecho_Reparacion_Ingreso_Tipo_Ingreso
		FOREIGN KEY (id_tipo_ingreso) REFERENCES LOS_BICIBANDIDOS.BI_Dim_Tipo_Ingreso_Reparacion (id_tipo_ingreso)
	);
GO

-- repuestos usados
CREATE TABLE LOS_BICIBANDIDOS.BI_Hecho_Reparacion_Repuesto (
	id_tiempo INT NOT NULL,
	id_local INT NOT NULL,
	id_categoria_repuesto INT NOT NULL,
	unidades INT NOT NULL,
	cantidad_renglones INT NOT NULL,
	CONSTRAINT PK_BI_Hecho_Reparacion_Repuesto PRIMARY KEY (id_tiempo, id_local, id_categoria_repuesto),
	CONSTRAINT FK_BI_Hecho_Reparacion_Repuesto_Tiempo
		FOREIGN KEY (id_tiempo) REFERENCES LOS_BICIBANDIDOS.BI_Dim_Tiempo (id_tiempo),
	CONSTRAINT FK_BI_Hecho_Reparacion_Repuesto_Local
		FOREIGN KEY (id_local) REFERENCES LOS_BICIBANDIDOS.BI_Dim_Local (id_local),
	CONSTRAINT FK_BI_Hecho_Reparacion_Repuesto_Categoria_Repuesto
		FOREIGN KEY (id_categoria_repuesto) REFERENCES LOS_BICIBANDIDOS.BI_Dim_Categoria_Repuesto (id_categoria_repuesto)
	);
GO

-- compras
CREATE TABLE LOS_BICIBANDIDOS.BI_Hecho_Compra (
	id_tiempo INT NOT NULL,
	id_local INT NOT NULL,
	id_tipo_producto INT NOT NULL,
	cantidad_compras INT NOT NULL,
	cantidad_renglones INT NOT NULL,
	unidades INT NOT NULL,
	importe NUMERIC(38,2) NOT NULL,
	CONSTRAINT PK_BI_Hecho_Compra PRIMARY KEY (id_tiempo, id_local, id_tipo_producto),
	CONSTRAINT FK_BI_Hecho_Compra_Tiempo
		FOREIGN KEY (id_tiempo) REFERENCES LOS_BICIBANDIDOS.BI_Dim_Tiempo (id_tiempo),
	CONSTRAINT FK_BI_Hecho_Compra_Local
		FOREIGN KEY (id_local) REFERENCES LOS_BICIBANDIDOS.BI_Dim_Local (id_local),
	CONSTRAINT FK_BI_Hecho_Compra_Tipo_Producto
		FOREIGN KEY (id_tipo_producto) REFERENCES LOS_BICIBANDIDOS.BI_Dim_Tipo_Producto (id_tipo_producto)
	);
GO

-- 4. FUNCIÓN AUXILIAR

-- rango etario del cliente a la fecha del hecho, no la de hoy
CREATE FUNCTION LOS_BICIBANDIDOS.BI_rango_etario_en_fecha
	(@fecha_nacimiento DATETIME2(6), @fecha DATETIME2(6))
RETURNS TABLE
AS
RETURN (
	SELECT re.id_rango_etario
	FROM LOS_BICIBANDIDOS.BI_Dim_Rango_Etario re
	CROSS APPLY (
		SELECT DATEDIFF(YEAR, @fecha_nacimiento, @fecha)
		     - CASE WHEN DATEADD(YEAR, DATEDIFF(YEAR, @fecha_nacimiento, @fecha), @fecha_nacimiento) > @fecha
		            THEN 1 ELSE 0 END AS edad
	) e
	WHERE e.edad >= re.edad_desde
	  AND (re.edad_hasta IS NULL OR e.edad <= re.edad_hasta)
);
GO

-- 5 STORED PROCEDURES DE CARGA 

-- meses que tuvieron operaciones
CREATE PROCEDURE LOS_BICIBANDIDOS.BI_migrar_dim_tiempo
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.BI_Dim_Tiempo (id_tiempo, anio, trimestre, mes)
	SELECT f.anio * 100 + f.mes, f.anio, (f.mes - 1) / 3 + 1, f.mes
	FROM (
		SELECT YEAR(fecha_hora_venta) AS anio, MONTH(fecha_hora_venta) AS mes
		FROM LOS_BICIBANDIDOS.Venta
		UNION
		SELECT YEAR(fecha_inicio), MONTH(fecha_inicio)
		FROM LOS_BICIBANDIDOS.Alquiler
		UNION
		SELECT YEAR(fecha_ingreso), MONTH(fecha_ingreso)
		FROM LOS_BICIBANDIDOS.Reparacion
		UNION
		SELECT YEAR(fecha), MONTH(fecha)
		FROM LOS_BICIBANDIDOS.Compra
	) f;
END
GO

-- el borde va al rango de abajo (25 -> rango 1)
CREATE PROCEDURE LOS_BICIBANDIDOS.BI_migrar_dim_rango_etario
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.BI_Dim_Rango_Etario (descripcion, edad_desde, edad_hasta)
	VALUES
		('Menores de 25 años inclusive', 0, 25),
		('Entre 25 y 35 años inclusive', 26, 35),
		('Entre 35 y 50 años inclusive', 36, 50),
		('Mayores de 50 años', 51, NULL);
END
GO

-- tipos de producto
CREATE PROCEDURE LOS_BICIBANDIDOS.BI_migrar_dim_tipo_producto
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.BI_Dim_Tipo_Producto (descripcion)
	SELECT descripcion
	FROM LOS_BICIBANDIDOS.Tipo_Producto;
END
GO

-- locales
CREATE PROCEDURE LOS_BICIBANDIDOS.BI_migrar_dim_local
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.BI_Dim_Local (nombre, localidad, provincia)
	SELECT lo.nombre, l.nombre, p.nombre
	FROM LOS_BICIBANDIDOS.Local lo
	JOIN LOS_BICIBANDIDOS.Localidad l ON l.id_localidad = lo.id_localidad
	JOIN LOS_BICIBANDIDOS.Provincia p ON p.id_provincia = l.id_provincia;
END
GO

-- categorias de bici
CREATE PROCEDURE LOS_BICIBANDIDOS.BI_migrar_dim_categoria_bicicleta
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.BI_Dim_Categoria_Bicicleta (descripcion)
	SELECT descripcion
	FROM LOS_BICIBANDIDOS.Categoria_Bicicleta;
END
GO

-- categorias de repuesto
CREATE PROCEDURE LOS_BICIBANDIDOS.BI_migrar_dim_categoria_repuesto
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.BI_Dim_Categoria_Repuesto (descripcion)
	SELECT descripcion
	FROM LOS_BICIBANDIDOS.Categoria_Repuesto;
END
GO

-- los 2 tipos del enunciado
CREATE PROCEDURE LOS_BICIBANDIDOS.BI_migrar_dim_tipo_ingreso_reparacion
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.BI_Dim_Tipo_Ingreso_Reparacion (descripcion)
	VALUES ('Mano de Obra'), ('Repuestos');
END
GO

-- ventas, se usa el subtotal porque el total a veces difiere en centavos
CREATE PROCEDURE LOS_BICIBANDIDOS.BI_migrar_hecho_venta
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.BI_Hecho_Venta
		(id_tiempo, id_local, id_tipo_producto, id_rango_etario,
		 cantidad_ventas, cantidad_renglones, unidades, importe)
	SELECT
		t.id_tiempo, dl.id_local, dtp.id_tipo_producto, re.id_rango_etario,
		COUNT(DISTINCT v.id_venta), COUNT(*), SUM(dv.cantidad), SUM(dv.subtotal)
	FROM LOS_BICIBANDIDOS.Detalle_Venta dv
	JOIN LOS_BICIBANDIDOS.Venta v ON v.id_venta = dv.id_venta
	JOIN LOS_BICIBANDIDOS.Producto p ON p.cod_producto = dv.cod_producto
	JOIN LOS_BICIBANDIDOS.Tipo_Producto tp ON tp.id_tipo_producto = p.id_tipo_producto
	JOIN LOS_BICIBANDIDOS.BI_Dim_Tipo_Producto dtp ON dtp.descripcion = tp.descripcion
	JOIN LOS_BICIBANDIDOS.Empleado e ON e.id_empleado = v.id_empleado
	JOIN LOS_BICIBANDIDOS.Local lo ON lo.id_local = e.id_local
	JOIN LOS_BICIBANDIDOS.BI_Dim_Local dl ON dl.nombre = lo.nombre
	JOIN LOS_BICIBANDIDOS.Cliente c ON c.id_cliente = v.id_cliente
	CROSS APPLY (SELECT YEAR(v.fecha_hora_venta) * 100 + MONTH(v.fecha_hora_venta) AS id_tiempo) t
	CROSS APPLY LOS_BICIBANDIDOS.BI_rango_etario_en_fecha(c.fecha_nacimiento, v.fecha_hora_venta) re
	GROUP BY t.id_tiempo, dl.id_local, dtp.id_tipo_producto, re.id_rango_etario;
END
GO

-- alquileres, el local es el de la bici. sin devolucion suma 0 horas
CREATE PROCEDURE LOS_BICIBANDIDOS.BI_migrar_hecho_alquiler
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.BI_Hecho_Alquiler
		(id_tiempo, id_local, id_categoria_bicicleta, id_rango_etario,
		 cantidad_alquileres, importe, horas, cantidad_con_devolucion)
	SELECT
		t.id_tiempo, dl.id_local, dcb.id_categoria_bicicleta, re.id_rango_etario,
		COUNT(*), SUM(a.importe_total),
		SUM(CASE WHEN d.con_devolucion = 1
		         THEN DATEDIFF(MINUTE, a.fecha_inicio, a.fecha_devolucion_real) / 60.0
		         ELSE 0 END),
		SUM(d.con_devolucion)
	FROM LOS_BICIBANDIDOS.Alquiler a
	JOIN LOS_BICIBANDIDOS.Bicicleta_Alquiler ba ON ba.id_bicicleta_alquiler = a.id_bicicleta_alquiler
	JOIN LOS_BICIBANDIDOS.Local lo ON lo.id_local = ba.id_local
	JOIN LOS_BICIBANDIDOS.BI_Dim_Local dl ON dl.nombre = lo.nombre
	JOIN LOS_BICIBANDIDOS.Modelo mo ON mo.id_modelo = ba.id_modelo
	JOIN LOS_BICIBANDIDOS.Categoria_Bicicleta cb ON cb.id_categoria_bicicleta = mo.id_categoria_bicicleta
	JOIN LOS_BICIBANDIDOS.BI_Dim_Categoria_Bicicleta dcb ON dcb.descripcion = cb.descripcion
	JOIN LOS_BICIBANDIDOS.Cliente c ON c.id_cliente = a.id_cliente
	CROSS APPLY (SELECT YEAR(a.fecha_inicio) * 100 + MONTH(a.fecha_inicio) AS id_tiempo) t
	CROSS APPLY LOS_BICIBANDIDOS.BI_rango_etario_en_fecha(c.fecha_nacimiento, a.fecha_inicio) re
	CROSS APPLY (
		SELECT CASE WHEN a.fecha_devolucion_real IS NOT NULL
		             AND a.fecha_devolucion_real >= a.fecha_inicio
		            THEN 1 ELSE 0 END AS con_devolucion
	) d
	GROUP BY t.id_tiempo, dl.id_local, dcb.id_categoria_bicicleta, re.id_rango_etario;
END
GO

-- reparaciones, el desvio va solo si estan las dos fechas
CREATE PROCEDURE LOS_BICIBANDIDOS.BI_migrar_hecho_reparacion
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.BI_Hecho_Reparacion
		(id_tiempo, id_local, id_categoria_bicicleta, id_rango_etario,
		 cantidad_reparaciones, desvio_dias, desvio_abs_dias, cantidad_con_entrega)
	SELECT
		t.id_tiempo, dl.id_local, dcb.id_categoria_bicicleta, re.id_rango_etario,
		COUNT(*),
		SUM(d.desvio), SUM(ABS(d.desvio)), SUM(d.con_entrega)
	FROM LOS_BICIBANDIDOS.Reparacion r
	JOIN LOS_BICIBANDIDOS.Empleado e ON e.id_empleado = r.id_empleado
	JOIN LOS_BICIBANDIDOS.Local lo ON lo.id_local = e.id_local
	JOIN LOS_BICIBANDIDOS.BI_Dim_Local dl ON dl.nombre = lo.nombre
	JOIN LOS_BICIBANDIDOS.Modelo mo ON mo.id_modelo = r.id_modelo
	JOIN LOS_BICIBANDIDOS.Categoria_Bicicleta cb ON cb.id_categoria_bicicleta = mo.id_categoria_bicicleta
	JOIN LOS_BICIBANDIDOS.BI_Dim_Categoria_Bicicleta dcb ON dcb.descripcion = cb.descripcion
	JOIN LOS_BICIBANDIDOS.Cliente c ON c.id_cliente = r.id_cliente
	CROSS APPLY (SELECT YEAR(r.fecha_ingreso) * 100 + MONTH(r.fecha_ingreso) AS id_tiempo) t
	CROSS APPLY LOS_BICIBANDIDOS.BI_rango_etario_en_fecha(c.fecha_nacimiento, r.fecha_ingreso) re
	CROSS APPLY (
		SELECT
			CASE WHEN r.fecha_entrega_estimada IS NOT NULL AND r.fecha_entrega_real IS NOT NULL
			     THEN 1 ELSE 0 END AS con_entrega,
			CASE WHEN r.fecha_entrega_estimada IS NOT NULL AND r.fecha_entrega_real IS NOT NULL
			     THEN DATEDIFF(DAY, r.fecha_entrega_estimada, r.fecha_entrega_real)
			     ELSE 0 END AS desvio
	) d
	GROUP BY t.id_tiempo, dl.id_local, dcb.id_categoria_bicicleta, re.id_rango_etario;
END
GO
-- mano de obra + repuestos, desde el detalle porque el total no coincide
CREATE PROCEDURE LOS_BICIBANDIDOS.BI_migrar_hecho_reparacion_ingreso
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.BI_Hecho_Reparacion_Ingreso
		(id_tiempo, id_local, id_tipo_ingreso, importe)
	SELECT t.id_tiempo, dl.id_local, ti.id_tipo_ingreso, SUM(r.precio_mano_obra)
	FROM LOS_BICIBANDIDOS.Reparacion r
	JOIN LOS_BICIBANDIDOS.Empleado e ON e.id_empleado = r.id_empleado
	JOIN LOS_BICIBANDIDOS.Local lo ON lo.id_local = e.id_local
	JOIN LOS_BICIBANDIDOS.BI_Dim_Local dl ON dl.nombre = lo.nombre
	JOIN LOS_BICIBANDIDOS.BI_Dim_Tipo_Ingreso_Reparacion ti ON ti.descripcion = 'Mano de Obra'
	CROSS APPLY (SELECT YEAR(r.fecha_ingreso) * 100 + MONTH(r.fecha_ingreso) AS id_tiempo) t
	GROUP BY t.id_tiempo, dl.id_local, ti.id_tipo_ingreso
	UNION ALL
	SELECT t.id_tiempo, dl.id_local, ti.id_tipo_ingreso, SUM(rr.subtotal)
	FROM LOS_BICIBANDIDOS.Reparacion_Repuesto rr
	JOIN LOS_BICIBANDIDOS.Reparacion r ON r.id_reparacion = rr.id_reparacion
	JOIN LOS_BICIBANDIDOS.Empleado e ON e.id_empleado = r.id_empleado
	JOIN LOS_BICIBANDIDOS.Local lo ON lo.id_local = e.id_local
	JOIN LOS_BICIBANDIDOS.BI_Dim_Local dl ON dl.nombre = lo.nombre
	JOIN LOS_BICIBANDIDOS.BI_Dim_Tipo_Ingreso_Reparacion ti ON ti.descripcion = 'Repuestos'
	CROSS APPLY (SELECT YEAR(r.fecha_ingreso) * 100 + MONTH(r.fecha_ingreso) AS id_tiempo) t
	GROUP BY t.id_tiempo, dl.id_local, ti.id_tipo_ingreso;
END
GO

-- repuestos por categoria
CREATE PROCEDURE LOS_BICIBANDIDOS.BI_migrar_hecho_reparacion_repuesto
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.BI_Hecho_Reparacion_Repuesto
		(id_tiempo, id_local, id_categoria_repuesto,
		 unidades, cantidad_renglones)
	SELECT
		t.id_tiempo, dl.id_local, dcr.id_categoria_repuesto,
		SUM(rr.cantidad), COUNT(*)
	FROM LOS_BICIBANDIDOS.Reparacion_Repuesto rr
	JOIN LOS_BICIBANDIDOS.Reparacion r ON r.id_reparacion = rr.id_reparacion
	JOIN LOS_BICIBANDIDOS.Empleado e ON e.id_empleado = r.id_empleado
	JOIN LOS_BICIBANDIDOS.Local lo ON lo.id_local = e.id_local
	JOIN LOS_BICIBANDIDOS.BI_Dim_Local dl ON dl.nombre = lo.nombre
	JOIN LOS_BICIBANDIDOS.Repuesto rp ON rp.cod_repuesto = rr.cod_repuesto
	JOIN LOS_BICIBANDIDOS.Categoria_Repuesto cr ON cr.id_categoria_repuesto = rp.id_categoria_repuesto
	JOIN LOS_BICIBANDIDOS.BI_Dim_Categoria_Repuesto dcr ON dcr.descripcion = cr.descripcion
	CROSS APPLY (SELECT YEAR(r.fecha_ingreso) * 100 + MONTH(r.fecha_ingreso) AS id_tiempo) t
	GROUP BY t.id_tiempo, dl.id_local, dcr.id_categoria_repuesto;
END
GO

-- compras, desde el detalle porque el monto_total da menos
CREATE PROCEDURE LOS_BICIBANDIDOS.BI_migrar_hecho_compra
AS
BEGIN
	SET NOCOUNT ON;
	INSERT INTO LOS_BICIBANDIDOS.BI_Hecho_Compra
		(id_tiempo, id_local, id_tipo_producto,
		 cantidad_compras, cantidad_renglones, unidades, importe)
	SELECT
		t.id_tiempo, dl.id_local, dtp.id_tipo_producto,
		COUNT(DISTINCT c.id_compra), COUNT(*), SUM(dc.cantidad), SUM(dc.subtotal)
	FROM LOS_BICIBANDIDOS.Detalle_Compra dc
	JOIN LOS_BICIBANDIDOS.Compra c ON c.id_compra = dc.id_compra
	JOIN LOS_BICIBANDIDOS.Producto p ON p.cod_producto = dc.cod_producto
	JOIN LOS_BICIBANDIDOS.Tipo_Producto tp ON tp.id_tipo_producto = p.id_tipo_producto
	JOIN LOS_BICIBANDIDOS.BI_Dim_Tipo_Producto dtp ON dtp.descripcion = tp.descripcion
	JOIN LOS_BICIBANDIDOS.Empleado e ON e.id_empleado = c.id_empleado
	JOIN LOS_BICIBANDIDOS.Local lo ON lo.id_local = e.id_local
	JOIN LOS_BICIBANDIDOS.BI_Dim_Local dl ON dl.nombre = lo.nombre
	CROSS APPLY (SELECT YEAR(c.fecha) * 100 + MONTH(c.fecha) AS id_tiempo) t
	GROUP BY t.id_tiempo, dl.id_local, dtp.id_tipo_producto;
END
GO

-- corre toda la carga, si algo falla vuelve todo atras
CREATE PROCEDURE LOS_BICIBANDIDOS.BI_migrar_todo
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION;
		EXEC LOS_BICIBANDIDOS.BI_migrar_dim_tiempo;
		EXEC LOS_BICIBANDIDOS.BI_migrar_dim_rango_etario;
		EXEC LOS_BICIBANDIDOS.BI_migrar_dim_tipo_producto;
		EXEC LOS_BICIBANDIDOS.BI_migrar_dim_local;
		EXEC LOS_BICIBANDIDOS.BI_migrar_dim_categoria_bicicleta;
		EXEC LOS_BICIBANDIDOS.BI_migrar_dim_categoria_repuesto;
		EXEC LOS_BICIBANDIDOS.BI_migrar_dim_tipo_ingreso_reparacion;
		EXEC LOS_BICIBANDIDOS.BI_migrar_hecho_venta;
		EXEC LOS_BICIBANDIDOS.BI_migrar_hecho_alquiler;
		EXEC LOS_BICIBANDIDOS.BI_migrar_hecho_reparacion;
		EXEC LOS_BICIBANDIDOS.BI_migrar_hecho_reparacion_ingreso;
		EXEC LOS_BICIBANDIDOS.BI_migrar_hecho_reparacion_repuesto;
		EXEC LOS_BICIBANDIDOS.BI_migrar_hecho_compra;
		COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		IF @@TRANCOUNT > 0
			ROLLBACK TRANSACTION;
		THROW;
	END CATCH
END
GO

-- 6. CARGA DEL MODELO BI

EXEC LOS_BICIBANDIDOS.BI_migrar_todo;
GO

-- 7. VISTAS (sin ORDER BY, no lo admite)

-- 1: facturacion mensual por local
CREATE VIEW LOS_BICIBANDIDOS.BI_Vista_01_Facturacion_Ventas_Mensual_Local
AS
	SELECT
		t.anio, t.mes, l.nombre AS nombre_local,
		SUM(h.importe) AS facturacion
	FROM LOS_BICIBANDIDOS.BI_Hecho_Venta h
	JOIN LOS_BICIBANDIDOS.BI_Dim_Tiempo t ON t.id_tiempo = h.id_tiempo
	JOIN LOS_BICIBANDIDOS.BI_Dim_Local l ON l.id_local = h.id_local
	GROUP BY t.anio, t.mes, l.nombre;
GO

-- 2: ticket promedio por tipo y rango etario
CREATE VIEW LOS_BICIBANDIDOS.BI_Vista_02_Ticket_Promedio_Tipo_Producto_Rango_Etario
AS
	SELECT
		t.anio, t.mes, tp.descripcion AS tipo_producto, re.descripcion AS rango_etario,
		SUM(h.cantidad_ventas) AS cantidad_ventas,
		SUM(h.importe) AS importe,
		CAST(SUM(h.importe) / NULLIF(SUM(h.cantidad_ventas), 0) AS NUMERIC(38,2)) AS ticket_promedio
	FROM LOS_BICIBANDIDOS.BI_Hecho_Venta h
	JOIN LOS_BICIBANDIDOS.BI_Dim_Tiempo t ON t.id_tiempo = h.id_tiempo
	JOIN LOS_BICIBANDIDOS.BI_Dim_Tipo_Producto tp ON tp.id_tipo_producto = h.id_tipo_producto
	JOIN LOS_BICIBANDIDOS.BI_Dim_Rango_Etario re ON re.id_rango_etario = h.id_rango_etario
	GROUP BY t.anio, t.mes, tp.descripcion, re.descripcion;
GO

-- 3: % de ventas por tipo, por trimestre y local
CREATE VIEW LOS_BICIBANDIDOS.BI_Vista_03_Porcentaje_Ventas_Trimestral_Tipo_Producto_Local
AS
	SELECT
		t.anio, t.trimestre, l.nombre AS nombre_local, tp.descripcion AS tipo_producto,
		SUM(h.importe) AS importe,
		CAST(SUM(h.importe) * 100.0
		     / NULLIF(SUM(SUM(h.importe)) OVER (PARTITION BY t.anio, t.trimestre, l.nombre), 0)
		     AS NUMERIC(38,2)) AS porcentaje_importe,
		SUM(h.unidades) AS unidades,
		CAST(SUM(h.unidades) * 100.0
		     / NULLIF(SUM(SUM(h.unidades)) OVER (PARTITION BY t.anio, t.trimestre, l.nombre), 0)
		     AS NUMERIC(38,2)) AS porcentaje_unidades
	FROM LOS_BICIBANDIDOS.BI_Hecho_Venta h
	JOIN LOS_BICIBANDIDOS.BI_Dim_Tiempo t ON t.id_tiempo = h.id_tiempo
	JOIN LOS_BICIBANDIDOS.BI_Dim_Local l ON l.id_local = h.id_local
	JOIN LOS_BICIBANDIDOS.BI_Dim_Tipo_Producto tp ON tp.id_tipo_producto = h.id_tipo_producto
	GROUP BY t.anio, t.trimestre, l.nombre, tp.descripcion;
GO

-- 4: promedio de horas de alquiler
CREATE VIEW LOS_BICIBANDIDOS.BI_Vista_04_Promedio_Horas_Alquiler_Local_Mes
AS
	SELECT
		t.anio, t.mes, l.nombre AS nombre_local,
		SUM(h.cantidad_con_devolucion) AS alquileres_con_devolucion,
		CAST(SUM(h.horas) / NULLIF(SUM(h.cantidad_con_devolucion), 0) AS NUMERIC(38,2)) AS promedio_horas
	FROM LOS_BICIBANDIDOS.BI_Hecho_Alquiler h
	JOIN LOS_BICIBANDIDOS.BI_Dim_Tiempo t ON t.id_tiempo = h.id_tiempo
	JOIN LOS_BICIBANDIDOS.BI_Dim_Local l ON l.id_local = h.id_local
	GROUP BY t.anio, t.mes, l.nombre;
GO

-- 5: top 5 categorias mas alquiladas por año
CREATE VIEW LOS_BICIBANDIDOS.BI_Vista_05_Top5_Categorias_Bicicleta_Alquiladas_Anual
AS
	WITH ranking AS (
		SELECT
			t.anio, cb.descripcion AS categoria_bicicleta,
			SUM(h.cantidad_alquileres) AS cantidad_alquileres,
			ROW_NUMBER() OVER (PARTITION BY t.anio
			                   ORDER BY SUM(h.cantidad_alquileres) DESC, cb.descripcion) AS posicion
		FROM LOS_BICIBANDIDOS.BI_Hecho_Alquiler h
		JOIN LOS_BICIBANDIDOS.BI_Dim_Tiempo t ON t.id_tiempo = h.id_tiempo
		JOIN LOS_BICIBANDIDOS.BI_Dim_Categoria_Bicicleta cb ON cb.id_categoria_bicicleta = h.id_categoria_bicicleta
		GROUP BY t.anio, cb.descripcion
	)
	SELECT anio, posicion, categoria_bicicleta, cantidad_alquileres
	FROM ranking
	WHERE posicion <= 5;
GO

-- 6: desvio promedio en dias, positivo = se entrego tarde
CREATE VIEW LOS_BICIBANDIDOS.BI_Vista_06_Desvio_Promedio_Reparaciones_Local_Trimestre
AS
	SELECT
		t.anio, t.trimestre, l.nombre AS nombre_local,
		SUM(h.cantidad_con_entrega) AS reparaciones_con_entrega,
		CAST(SUM(h.desvio_dias) * 1.0 / NULLIF(SUM(h.cantidad_con_entrega), 0) AS NUMERIC(38,2)) AS desvio_promedio_dias,
		CAST(SUM(h.desvio_abs_dias) * 1.0 / NULLIF(SUM(h.cantidad_con_entrega), 0) AS NUMERIC(38,2)) AS desvio_promedio_abs_dias
	FROM LOS_BICIBANDIDOS.BI_Hecho_Reparacion h
	JOIN LOS_BICIBANDIDOS.BI_Dim_Tiempo t ON t.id_tiempo = h.id_tiempo
	JOIN LOS_BICIBANDIDOS.BI_Dim_Local l ON l.id_local = h.id_local
	GROUP BY t.anio, t.trimestre, l.nombre;
GO

-- 7: ranking de repuestos por mes
CREATE VIEW LOS_BICIBANDIDOS.BI_Vista_07_Ranking_Categorias_Repuesto_Mensual
AS
	SELECT
		t.anio, t.mes,
		RANK() OVER (PARTITION BY t.anio, t.mes ORDER BY SUM(h.unidades) DESC) AS posicion,
		cr.descripcion AS categoria_repuesto,
		SUM(h.unidades) AS unidades
	FROM LOS_BICIBANDIDOS.BI_Hecho_Reparacion_Repuesto h
	JOIN LOS_BICIBANDIDOS.BI_Dim_Tiempo t ON t.id_tiempo = h.id_tiempo
	JOIN LOS_BICIBANDIDOS.BI_Dim_Categoria_Repuesto cr ON cr.id_categoria_repuesto = h.id_categoria_repuesto
	GROUP BY t.anio, t.mes, cr.descripcion;
GO

-- 8: % mano de obra / repuestos
CREATE VIEW LOS_BICIBANDIDOS.BI_Vista_08_Porcentaje_Facturacion_Reparaciones_Tipo_Ingreso_Trimestre
AS
	SELECT
		t.anio, t.trimestre, ti.descripcion AS tipo_ingreso,
		SUM(h.importe) AS importe,
		CAST(SUM(h.importe) * 100.0
		     / NULLIF(SUM(SUM(h.importe)) OVER (PARTITION BY t.anio, t.trimestre), 0)
		     AS NUMERIC(38,2)) AS porcentaje
	FROM LOS_BICIBANDIDOS.BI_Hecho_Reparacion_Ingreso h
	JOIN LOS_BICIBANDIDOS.BI_Dim_Tiempo t ON t.id_tiempo = h.id_tiempo
	JOIN LOS_BICIBANDIDOS.BI_Dim_Tipo_Ingreso_Reparacion ti ON ti.id_tipo_ingreso = h.id_tipo_ingreso
	GROUP BY t.anio, t.trimestre, ti.descripcion;
GO

-- 9: promedio de unidades por compra
CREATE VIEW LOS_BICIBANDIDOS.BI_Vista_09_Promedio_Unidades_Compradas_Tipo_Producto_Trimestre
AS
	SELECT
		t.anio, t.trimestre, tp.descripcion AS tipo_producto,
		SUM(h.cantidad_compras) AS cantidad_compras,
		SUM(h.unidades) AS unidades,
		CAST(SUM(h.unidades) * 1.0 / NULLIF(SUM(h.cantidad_compras), 0) AS NUMERIC(38,2)) AS promedio_unidades
	FROM LOS_BICIBANDIDOS.BI_Hecho_Compra h
	JOIN LOS_BICIBANDIDOS.BI_Dim_Tiempo t ON t.id_tiempo = h.id_tiempo
	JOIN LOS_BICIBANDIDOS.BI_Dim_Tipo_Producto tp ON tp.id_tipo_producto = h.id_tipo_producto
	GROUP BY t.anio, t.trimestre, tp.descripcion;
GO

-- 10: total de compras por local
CREATE VIEW LOS_BICIBANDIDOS.BI_Vista_10_Compras_Mensual_Local
AS
	SELECT
		t.anio, t.mes, l.nombre AS nombre_local,
		SUM(h.importe) AS importe_compras
	FROM LOS_BICIBANDIDOS.BI_Hecho_Compra h
	JOIN LOS_BICIBANDIDOS.BI_Dim_Tiempo t ON t.id_tiempo = h.id_tiempo
	JOIN LOS_BICIBANDIDOS.BI_Dim_Local l ON l.id_local = h.id_local
	GROUP BY t.anio, t.mes, l.nombre;
GO

-- 11: facturacion total del negocio por mes y local
CREATE VIEW LOS_BICIBANDIDOS.BI_Vista_11_Facturacion_Negocio_Mensual_Local
AS
	SELECT
		t.anio, t.mes, l.nombre AS nombre_local,
		SUM(u.ventas) AS facturacion_ventas,
		SUM(u.alquileres) AS facturacion_alquileres,
		SUM(u.reparaciones) AS facturacion_reparaciones,
		SUM(u.ventas + u.alquileres + u.reparaciones) AS facturacion_total
	FROM (
		SELECT id_tiempo, id_local,
		       importe AS ventas,
		       CAST(0 AS NUMERIC(38,2)) AS alquileres,
		       CAST(0 AS NUMERIC(38,2)) AS reparaciones
		FROM LOS_BICIBANDIDOS.BI_Hecho_Venta
		UNION ALL
		SELECT id_tiempo, id_local,
		       CAST(0 AS NUMERIC(38,2)),
		       importe,
		       CAST(0 AS NUMERIC(38,2))
		FROM LOS_BICIBANDIDOS.BI_Hecho_Alquiler
		UNION ALL
		SELECT id_tiempo, id_local,
		       CAST(0 AS NUMERIC(38,2)),
		       CAST(0 AS NUMERIC(38,2)),
		       importe
		FROM LOS_BICIBANDIDOS.BI_Hecho_Reparacion_Ingreso
	) u
	JOIN LOS_BICIBANDIDOS.BI_Dim_Tiempo t ON t.id_tiempo = u.id_tiempo
	JOIN LOS_BICIBANDIDOS.BI_Dim_Local l ON l.id_local = u.id_local
	GROUP BY t.anio, t.mes, l.nombre;
GO