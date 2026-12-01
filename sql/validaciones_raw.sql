USE TuriaDW;

-- Pie de la carga 3
SELECT linea AS lineas_segun_pie,
        importe_neto AS importe_segun_pie
FROM raw.erp_ventas 
WHERE id_carga = 3 
AND num_pedido = 'TOTAL';

SELECT COUNT(*) AS lineas_cargadas,
       SUM(CAST(REPLACE(importe_neto, ',', '.') AS DECIMAL(14,2))) AS suma_lineas
FROM raw.erp_ventas 
WHERE id_carga = 3 
AND num_pedido <> 'TOTAL';

-- Total en raw y acentos del archivo UTF-8
SELECT COUNT(*) AS filas 
FROM raw.erp_ventas;

SELECT DISTINCT descripcion 
FROM raw.erp_ventas
WHERE id_carga = 3 
AND descripcion LIKE N'%ó%';

--------------------------------------------------------------------------------------------------

--Detectar duplicados
SELECT COUNT(*) AS lineas_repetidas
FROM (
    SELECT num_pedido, linea
    FROM raw.erp_ventas
    WHERE num_pedido <> 'TOTAL'
    GROUP BY num_pedido, linea                       -- una fila por línea de pedido
    HAVING COUNT(DISTINCT nombre_archivo) > 1        -- que aparezca en 2 o más archivos distintos
) AS r;

WITH repetidas AS (
    SELECT num_pedido, linea
    FROM raw.erp_ventas
    WHERE num_pedido <> 'TOTAL'
    GROUP BY num_pedido, linea
    HAVING COUNT(DISTINCT nombre_archivo) > 1
)
SELECT v.nombre_archivo, v.fecha_pedido, COUNT(*) AS lineas
FROM raw.erp_ventas AS v
JOIN repetidas AS r
  ON v.num_pedido = r.num_pedido AND v.linea = r.linea
GROUP BY v.nombre_archivo, v.fecha_pedido
ORDER BY v.nombre_archivo, v.fecha_pedido;


WITH repetidas AS (
    SELECT num_pedido, linea
    FROM raw.erp_ventas
    WHERE num_pedido <> 'TOTAL'
    GROUP BY num_pedido, linea
    HAVING COUNT(DISTINCT nombre_archivo) > 1
),
una_vez AS (
    SELECT DISTINCT v.num_pedido, v.linea, v.importe_neto      -- cada línea repetida, una sola vez
    FROM raw.erp_ventas AS v
    JOIN repetidas AS r ON v.num_pedido = r.num_pedido AND v.linea = r.linea
)
SELECT COUNT(*) AS lineas,
       SUM(CAST(REPLACE(importe_neto, ',', '.') AS DECIMAL(14,2))) AS importe_contado_dos_veces
FROM una_vez;


-----------------------------------------------------------------------------------------------------
--Validacion de transformacion de tipo de datos
USE TuriaDW;

WITH convertida AS (
    SELECT
        TRY_CAST(num_pedido AS INT)                                       AS num_pedido,
        CASE WHEN fecha_pedido LIKE '____-__-__' THEN TRY_CONVERT(DATE, fecha_pedido, 23)
             ELSE                                     TRY_CONVERT(DATE, fecha_pedido, 103)
        END                                                               AS fecha_pedido,
        UPPER(TRIM(cod_cliente))                                          AS cod_cliente,
        UPPER(TRIM(cod_comercial))                                        AS cod_comercial,
        TRY_CAST(linea AS INT)                                            AS linea,
        UPPER(TRIM(cod_producto))                                         AS cod_producto,
        TRY_CAST(cantidad AS INT)                                         AS cantidad,
        TRY_CAST(REPLACE(precio_unitario, ',' , '.') AS DECIMAL (10,2))   AS precio_unitario,   -- DECIMAL(10,2)
        TRY_CAST(REPLACE(dto_pct, ',' , '.') AS DECIMAL (5,2))            AS dto_pct,           -- DECIMAL(5,2)
        TRY_CAST(REPLACE(importe_neto, ',', '.') AS DECIMAL (12,2))       AS importe_neto       -- DECIMAL(12,2)
    FROM raw.erp_ventas
    WHERE num_pedido <> 'TOTAL'
)
SELECT COUNT(*)                                                    AS filas,
       SUM(CASE WHEN num_pedido      IS NULL THEN 1 ELSE 0 END)    AS fallos_pedido,
       SUM(CASE WHEN fecha_pedido    IS NULL THEN 1 ELSE 0 END)    AS fallos_fecha,
       SUM(CASE WHEN linea           IS NULL THEN 1 ELSE 0 END)    AS fallos_linea,
       SUM(CASE WHEN cantidad        IS NULL THEN 1 ELSE 0 END)    AS fallos_cantidad,
       SUM(CASE WHEN precio_unitario IS NULL THEN 1 ELSE 0 END)    AS fallos_precio,
       SUM(CASE WHEN dto_pct         IS NULL THEN 1 ELSE 0 END)    AS fallos_dto,
       SUM(CASE WHEN importe_neto    IS NULL THEN 1 ELSE 0 END)    AS fallos_importe,
       MIN(fecha_pedido)                                           AS primera_fecha,
       MAX(fecha_pedido)                                           AS ultima_fecha,
       SUM(importe_neto)                                           AS importe_total,
       COUNT(DISTINCT cod_cliente)                                 AS clientes_distintos,
       COUNT(DISTINCT cod_producto)                                AS productos_distintos
FROM convertida;



