-- =====================================================================
-- AQ ERP · Reconocimiento World Office · SOLO LECTURA
-- 04 · Columnas y tipos de TODAS las tablas base (para filtrar despues)
-- Uso manual: ejecutar CONECTADO A LA BASE DE WORLD OFFICE.
-- Genera un catalogo completo columna-por-columna. No escribe nada.
-- =====================================================================
SET NOCOUNT ON;

SELECT
    c.TABLE_SCHEMA              AS esquema,
    c.TABLE_NAME                AS tabla,
    c.ORDINAL_POSITION          AS pos,
    c.COLUMN_NAME               AS columna,
    c.DATA_TYPE                 AS tipo,
    c.CHARACTER_MAXIMUM_LENGTH  AS longitud,
    c.NUMERIC_PRECISION         AS precision_num,
    c.NUMERIC_SCALE             AS escala_num,
    c.IS_NULLABLE               AS acepta_null
FROM INFORMATION_SCHEMA.COLUMNS c
JOIN INFORMATION_SCHEMA.TABLES t
      ON  t.TABLE_SCHEMA = c.TABLE_SCHEMA
      AND t.TABLE_NAME   = c.TABLE_NAME
      AND t.TABLE_TYPE   = 'BASE TABLE'
ORDER BY c.TABLE_NAME, c.ORDINAL_POSITION;
