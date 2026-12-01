USE TuriaDW;
GO

IF OBJECT_ID('stg.erp_ventas', 'U') IS NULL
CREATE TABLE stg.erp_ventas (
	id_fila_raw				INT				NOT NULL,
	id_carga				INT				NOT NULL,
	num_pedido				INT				NOT NULL,
	linea					INT				NOT NULL,
	fecha_pedido			DATE			NOT NULL,
	cod_cliente				NVARCHAR(10)	NOT NULL,
	cod_comercial			NVARCHAR(10)	NOT NULL,
	cod_producto			NVARCHAR(10)	NOT NULL,
	descripcion				NVARCHAR(100)	NOT NULL,
	cantidad				INT				NOT NULL,
	precio_unitario			DECIMAL(10,2)	NOT NULL,
	dto_pct					DECIMAL(10,2)	NOT NULL,
	importe_neto			DECIMAL(10,2)	NOT NULL,
	tipo_linea				NVARCHAR(50)	NOT NULL,
	fecha_proceso			DATETIME2(0) CONSTRAINT df_stg_erp_ventas_fecha_proceso DEFAULT SYSDATETIME(),

	CONSTRAINT pk_stg_erp_ventas PRIMARY KEY (num_pedido, linea)
	);


GO


IF OBJECT_ID('stg.erp_descartes', 'U') IS NULL
CREATE TABLE stg.erp_descartes (
	id_fila_raw				INT				NOT NULL,
	id_carga				INT				NOT NULL,
	nombre_archivo			NVARCHAR(200)	NOT NULL,
	num_pedido				NVARCHAR(50)	NOT NULL,
	linea					NVARCHAR(50)	NOT NULL,
	motivo					NVARCHAR(200)	NOT NULL,
	fecha_proceso			DATETIME2(0) CONSTRAINT df_stg_erp_descartes_fecha_proceso DEFAULT SYSDATETIME(),

	CONSTRAINT pk_stg_erp_descartes PRIMARY KEY (id_fila_raw)
	);

	GO