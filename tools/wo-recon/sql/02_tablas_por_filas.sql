-- =====================================================================
-- AQ ERP · Reconocimiento World Office · SOLO LECTURA
-- 02 · Tablas por numero de filas (para ubicar las grandes)
-- Uso manual: ejecutar CONECTADO A LA BASE DE WORLD OFFICE (USE <BaseWO>).
-- No escribe nada.
-- =====================================================================
SET NOCOUNT ON;

SELECT
    s.name              AS esquema,
    t.name              AS tabla,
    SUM(p.rows)         AS filas
FROM sys.tables t
JOIN sys.schemas s      ON s.schema_id = t.schema_id
JOIN sys.partitions p   ON p.object_id = t.object_id AND p.index_id IN (0,1)
GROUP BY s.name, t.name
ORDER BY filas DESC;
