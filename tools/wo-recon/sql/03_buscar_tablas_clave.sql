-- =====================================================================
-- AQ ERP · Reconocimiento World Office · SOLO LECTURA
-- 03 · Buscar tablas clave por nombre (World Office usa nombres en espanol)
-- Uso manual: ejecutar CONECTADO A LA BASE DE WORLD OFFICE.
-- NO asumas los nombres: esto es una pista, verifica contra el listado real.
-- No escribe nada.
-- =====================================================================
SET NOCOUNT ON;

SELECT
    TABLE_SCHEMA        AS esquema,
    TABLE_NAME          AS tabla
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
  AND (
        TABLE_NAME LIKE '%factura%'
     OR TABLE_NAME LIKE '%document%'
     OR TABLE_NAME LIKE '%renglon%'
     OR TABLE_NAME LIKE '%detalle%'
     OR TABLE_NAME LIKE '%tercero%'
     OR TABLE_NAME LIKE '%client%'
     OR TABLE_NAME LIKE '%invent%'
     OR TABLE_NAME LIKE '%producto%'
     OR TABLE_NAME LIKE '%articulo%'
     OR TABLE_NAME LIKE '%item%'
     OR TABLE_NAME LIKE '%unidad%'
     OR TABLE_NAME LIKE '%medida%'
     OR TABLE_NAME LIKE '%bodega%'
     OR TABLE_NAME LIKE '%almacen%'
     OR TABLE_NAME LIKE '%movim%'
     OR TABLE_NAME LIKE '%kardex%'
     OR TABLE_NAME LIKE '%saldo%'
     OR TABLE_NAME LIKE '%existenc%'
     OR TABLE_NAME LIKE '%cartera%'
     OR TABLE_NAME LIKE '%remision%'
     OR TABLE_NAME LIKE '%entrega%'
     OR TABLE_NAME LIKE '%pedido%'
  )
ORDER BY TABLE_NAME;
