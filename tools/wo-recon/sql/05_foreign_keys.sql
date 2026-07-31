-- =====================================================================
-- AQ ERP · Reconocimiento World Office · SOLO LECTURA
-- 05 · Llaves foraneas (relaciones entre tablas)
-- Uso manual: ejecutar CONECTADO A LA BASE DE WORLD OFFICE.
-- Con esto se ve como se une encabezado <-> detalle, factura <-> tercero, etc.
-- No escribe nada.
-- =====================================================================
SET NOCOUNT ON;

SELECT
    fk.name     AS fk,
    tp.name     AS tabla_hija,
    cp.name     AS col_hija,
    tr.name     AS tabla_padre,
    cr.name     AS col_padre
FROM sys.foreign_keys fk
JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id = fk.object_id
JOIN sys.tables  tp ON tp.object_id = fkc.parent_object_id
JOIN sys.columns cp ON cp.object_id = tp.object_id AND cp.column_id = fkc.parent_column_id
JOIN sys.tables  tr ON tr.object_id = fkc.referenced_object_id
JOIN sys.columns cr ON cr.object_id = tr.object_id AND cr.column_id = fkc.referenced_column_id
ORDER BY tp.name, fk.name;
