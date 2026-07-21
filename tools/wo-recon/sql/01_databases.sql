-- =====================================================================
-- AQ ERP · Reconocimiento World Office · SOLO LECTURA
-- 01 · Listar bases de datos de la instancia
-- Uso manual (SSMS o sqlcmd):  ejecutar conectado a la instancia (cualquier BD).
-- No escribe nada. Solo lee vistas de sistema.
-- =====================================================================
SET NOCOUNT ON;

SELECT
    name          AS base_datos,
    database_id,
    create_date,
    state_desc,
    recovery_model_desc
FROM sys.databases
ORDER BY name;
