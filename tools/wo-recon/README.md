# Kit de reconocimiento de World Office (SOLO LECTURA)

Herramienta para reconocer el esquema y ver datos reales de la base de
**World Office** (SQL Server on-premise) de Group AQ S.A.S., y así diseñar
la integración con **AQ ERP**. Corresponde al **§5 del brief** de contexto.

> ⚠️ **Este kit se ejecuta en el PC del servidor de la oficina (Leticia)**,
> donde corre la instancia `SQL Server (WORLDOFFICE)`. No se puede correr
> desde la nube ni desde otro PC que no alcance esa instancia.

## Reglas innegociables (del brief)

1. **SOLO LECTURA.** Todo lo que hay aquí es `SELECT` / `sys.*` /
   `INFORMATION_SCHEMA.*`. Nunca `INSERT/UPDATE/DELETE/DROP/ALTER/CREATE/TRUNCATE`.
2. **Nada sale a servicios externos.** Los CSV quedan **locales** en el PC
   (por defecto en `C:\AQ_WO_Extract\<timestamp>\`).
3. **Cuidado con el rendimiento** (es la BD productiva, en horario laboral):
   las muestras usan `TOP (n)`; no se hacen cargas pesadas en paralelo.
4. **Confirma la conexión con JC** (paso 1) antes de extraer en volumen.

## Requisito

- `sqlcmd` en el PATH (viene con *SQL Server Command Line Utilities* / SSMS).
  Verifica con:  `sqlcmd -?`

## Pasos

### Paso 1 — Probar conexión (y avisar a JC)
Doble clic en **`00_test_conexion.bat`** (usa autenticación de Windows).
Si tu usuario de Windows no es sysadmin de la instancia, ábrelo desde CMD con
credenciales SQL:

```bat
00_test_conexion.bat <usuario> <clave>
```

Copia la versión (o el error exacto) y pásaselo a JC **antes de seguir**.

### Paso 2 — Descubrimiento a nivel servidor (lista de bases)
```bat
ejecutar-recon.bat
```
Genera `00_version.txt` y `01_databases.csv`. Abre el CSV e identifica la base
de World Office (descarta `master`, `model`, `msdb`, `tempdb`).

### Paso 3 — Descubrimiento de la base de WO
```bat
ejecutar-recon.bat -Database <NombreBaseWO>
```
Genera, para esa base:
- `02_tablas_por_filas.csv` — tablas ordenadas por tamaño.
- `03_tablas_clave.csv` — tablas cuyo nombre sugiere factura/tercero/producto/bodega/movimiento/cartera.
- `04_columnas_todas.csv` — todas las columnas y tipos (catálogo completo).
- `05_foreign_keys.csv` — relaciones entre tablas (encabezado↔detalle, etc.).

### Paso 4 — Muestras de datos (después de decidir qué tablas importan)
1. Copia `config.muestras.ejemplo.txt` → `config.muestras.txt`.
2. Escribe las tablas reales (una por línea): `esquema.tabla | columna_fecha`.
3. Corre:
```bat
ejecutar-recon.bat -Database <NombreBaseWO> -SampleConfig .\config.muestras.txt
```
Exporta `muestras\<tabla>_muestra.csv` con `TOP (200)` filas cada una
(cambia con `-SampleRows N`).

### Paso 5 — Entregable
Llena **`plantilla-entregable.md`** con lo observado y llévalo, junto con los
CSV, a la sesión principal de AQ ERP (Etapa 7).

## Detalles útiles

- **Autenticación SQL** en lugar de Windows:
  `ejecutar-recon.bat -Database <BaseWO> -User sa -Password ****`
- **Delimitador** de los CSV: por defecto `|` (pipe), para no chocar con las
  comas de nombres/direcciones. Cámbialo con `-Delimiter ","` si lo prefieres.
- **Carpeta de salida**: cambia con `-OutDir "D:\otra\ruta"`. Cada corrida crea
  una subcarpeta con timestamp; no se pisan resultados.
- Los archivos `.sql` de la carpeta `sql/` también se pueden abrir y correr
  **manualmente en SSMS** si prefieres no usar PowerShell.

## Contenido

| Archivo | Qué hace |
|---|---|
| `00_test_conexion.bat` | Paso 1: prueba `SELECT @@VERSION`. |
| `ejecutar-recon.bat` | Lanzador que corre el orquestador de PowerShell. |
| `Run-WORecon.ps1` | Orquestador: descubrimiento (Fase 1) + muestras (Fase 2). |
| `sql/*.sql` | Las consultas de lectura, también usables a mano en SSMS. |
| `config.muestras.ejemplo.txt` | Plantilla de config para las muestras. |
| `plantilla-entregable.md` | El resumen a llenar y devolver a la Etapa 7. |
