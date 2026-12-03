-- =====================================================================
-- Validaciones de stg (F2-04c). Esperado a 03-12-2026:
-- destino: pasa a stg 79.722 · Duplicado 1.200 · Prueba 36 · TOTAL 24 (= 80.982 filas de raw)
-- tipo_linea: Venta 74.513 · Portes 5.043 · Devolución 166
-- líneas de pedido repetidas entre las que pasan: 0
-- =====================================================================

USE TuriaDW;

-- 1. ¿A dónde va cada fila?
SELECT ISNULL(motivo_descarte, N'(pasa a stg)') AS destino, COUNT(*) AS filas
FROM stg.v_erp_clasificada
GROUP BY motivo_descarte
ORDER BY filas DESC;

-- 2. De las que pasan, ¿de qué tipo son?
SELECT tipo_linea, COUNT(*) AS filas
FROM stg.v_erp_clasificada
WHERE motivo_descarte IS NULL
GROUP BY tipo_linea;

-- 3. Ninguna línea de pedido repetida entre las que pasan (esperado: vacío)
SELECT num_pedido, linea, COUNT(*) AS veces
FROM stg.v_erp_clasificada
WHERE motivo_descarte IS NULL
GROUP BY num_pedido, linea
HAVING COUNT(*) > 1;