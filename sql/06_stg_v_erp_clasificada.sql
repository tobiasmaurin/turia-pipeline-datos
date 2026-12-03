USE TuriaDW;
GO

CREATE OR ALTER VIEW stg.v_erp_clasificada
AS
WITH convertida AS (
    SELECT
        id_fila                                                           AS id_fila_raw,
        id_carga,
        nombre_archivo,
        num_pedido                                                        AS num_pedido_txt,   -- el texto original, para descartes
        linea                                                             AS linea_txt,
        TRY_CAST(num_pedido AS INT)                                       AS num_pedido,
        CASE WHEN fecha_pedido LIKE '____-__-__' THEN TRY_CONVERT(DATE, fecha_pedido, 23)
             ELSE                                     TRY_CONVERT(DATE, fecha_pedido, 103)
        END                                                               AS fecha_pedido,
        UPPER(TRIM(cod_cliente))                                          AS cod_cliente,
        UPPER(TRIM(cod_comercial))                                        AS cod_comercial,
        TRY_CAST(linea AS INT)                                            AS linea,
        UPPER(TRIM(cod_producto))                                         AS cod_producto,
        descripcion,
        TRY_CAST(cantidad AS INT)                                         AS cantidad,
        TRY_CAST(REPLACE(precio_unitario, ',', '.') AS DECIMAL(10,2))     AS precio_unitario,
        TRY_CAST(REPLACE(dto_pct, ',', '.') AS DECIMAL(5,2))              AS dto_pct,
        TRY_CAST(REPLACE(importe_neto, ',', '.') AS DECIMAL(12,2))        AS importe_neto
    FROM raw.erp_ventas                      -- TODAS las filas, también las TOTAL
),
numerada AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY num_pedido, linea
                              ORDER BY nombre_archivo, id_fila_raw)       AS n_copia
    FROM convertida
)
SELECT *,
       CASE WHEN num_pedido_txt = 'TOTAL' THEN N'Fila de control TOTAL'
            WHEN cod_cliente = 'CL0000'   THEN N'Pedido de prueba (D-03)'
            WHEN n_copia > 1              THEN N'Duplicado (T-03)'
       END                                                                AS motivo_descarte,   -- sin ELSE: si no coincide nada, NULL = pasa a stg
       CASE WHEN cod_producto = 'PORTES'  THEN N'Portes'
            WHEN cantidad < 0             THEN N'Devolución'
            ELSE                               N'Venta'
       END                                                                AS tipo_linea
FROM numerada;
