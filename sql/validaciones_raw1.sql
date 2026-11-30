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