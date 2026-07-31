# AQ ERP — Brief de contexto + tarea de lectura del SQL de World Office

> **Para:** la sesión de Claude Code que corre en el **PC del servidor** de la oficina (Leticia).
> **De:** el equipo de diseño de AQ ERP (rol CTO), en coordinación con Juan Camilo Aguirre (JC, "el Ing.").
> **Objetivo de este archivo:** darte todo el contexto del proyecto y una **tarea concreta de SOLO LECTURA** sobre la base de datos de World Office, para validar el diseño con datos reales.

---

## 0. Lo primero (léelo antes de tocar nada)

Vas a trabajar contra la **base de datos contable PRODUCTIVA** de la empresa (World Office, sobre SQL Server). Reglas **innegociables**:

1. **SOLO LECTURA.** Únicamente `SELECT` y vistas de sistema (`sys.*`, `INFORMATION_SCHEMA.*`). **Nunca** ejecutes `INSERT`, `UPDATE`, `DELETE`, `DROP`, `ALTER`, `CREATE`, `TRUNCATE`, ni procedimientos que escriban. Si dudas de si algo escribe, **no lo corras**.
2. **No subas datos a ningún servicio externo.** Todo el análisis y los archivos quedan **locales** en este PC.
3. **Cuidado con el rendimiento** (es horario laboral y es la BD real): usa `TOP (n)` en las muestras, evita escaneos completos de tablas gigantes, y no corras cargas pesadas en paralelo.
4. **Confirma la conexión con JC antes de extraer en volumen.** Corre primero la prueba de conexión (§5, paso 1) y pásale el resultado.
5. Ya existe respaldo (el servicio *World Office Backup* está activo), pero eso **no** te autoriza a modificar nada.

---

## 1. Quién es la empresa y qué estamos construyendo

- **Empresa:** Group AQ S.A.S. — **NIT 900406385**. Distribuidora de **materiales de construcción** en **Leticia, Amazonas, Colombia**.
- **Proyecto:** **AQ ERP**, el sistema operativo interno de la empresa. Se está **diseñando** por fases (plan maestro de 13 etapas, con aprobación entre etapas). Hoy van entregadas y aprobadas las Etapas 0 a 4, y entregada la Etapa 5 (Design System).
- **Rol de AQ ERP vs. World Office:** La **facturación y contabilidad se hacen en World Office** (WO). AQ ERP se encarga de la **operación física**: inventario multi-almacén, despachos/entregas, remisiones parciales, transformaciones (embolsado), traslados entre patios, cierre diario e informes. **AQ ERP NO reemplaza a WO**; se integra con él (lee las ventas/facturas).
- **Por eso te necesitamos:** para **entender cómo World Office guarda sus datos** (facturas, clientes, inventario, movimientos) y así diseñar bien la integración (la "capa anticorrupción") y validar el modelo de datos de AQ ERP con datos verídicos.

---

## 2. Cómo opera el negocio (para que reconozcas los datos)

- **Catálogo amplio (~120 referencias):** varillas, hierro, mallas, perfilería, láminas, cemento, ferretería, químicos de piscina, costales, y **granel** (arena y gravilla). El **granel es UNA línea más**, no el centro de todo.
- **Bodega principal = hub** de casi todo el catálogo. El **granel (arena/gravilla)** vive en **patios**: *Patio propio*, *Patio Nuñez*, *Patio Km4*.
- **Equipos de entrega:** 1 **camión** de cola larga (varillas y materiales largos) + 2 **volquetas** (granel) + 1 **montacargas** (solo mueve pesado dentro de la bodega; **no entrega**).
- **Venta y facturación:** se hacen en **World Office**. Una **factura** lista productos y cantidades.
- **Entregas y remisiones:**
  - La entrega puede ser **completa** o **parcial**.
  - **Remisión = solo cuando es parcial.** Tiene **consecutivo propio (manual, en papel)**; los productos se **toman de la factura**; se registra la **cantidad entregada** y queda un **saldo por entregar**.
  - **Una factura puede tener varias remisiones** hasta saldarse. Nunca se entrega **más** de lo facturado.
  - Esto explica por qué en los datos hay **~2.500 "pedidos/entregas pendientes"** (facturas con saldo por entregar).
- **Inventario:** modelo **único multi-almacén, basado en movimientos** (entrada, salida, traslado, transformación, ajuste, merma). El **embolsado** es una transformación (granel en m³ → costales; factor **≈30 costales/m³**, configurable). Los **costales se venden por m³ y también por unidad**.
- **Devoluciones:** reingresan con **motivo**; si el producto está **defectuoso NO vuelve como disponible** (se descuenta como merma).
- **Importaciones:** entran como **ENTRADA** de inventario cuando llega la embarcación (el flete se capitaliza como costo puesto / landed cost).

---

## 3. Roles / usuarios de AQ ERP (contexto, no de la BD de WO)

- **Administrador = JC ("el Ing.")** → superadmin, editor y respaldo operativo.
- **Almacén 1 (jefe de bodega)** → opera desde el PC; hace las entregas; edita su operación.
- **Patio 1** → edita su patio; **ve solo su propio stock**, no el de la bodega.
- **Gerencia / Jefe / Contador** → **solo consulta** (no mueven datos).
- **Ventas/Caja, conductores y ayudantes → NO son usuarios** de AQ ERP.

---

## 4. Situación de World Office (lo que ya sabemos)

- **Licencia EMPRESARIAL + multiempresa**, NIT 900406385. Versión **Servidor/Escritorio con SQL Server on-premise** (no es SaaS puro).
- **Confirmado (Servicios de Windows del PC principal):** corre el servicio **`SQL Server (WORLDOFFICE)`** → instancia nombrada **`WORLDOFFICE`**, en ejecución, automático. También corren *World Office Manager / Control / Backup*.
- **Vías de integración posibles:** **A)** API REST (preferida; hay un caso de soporte abierto con WO, aún sin respuesta). **B)** **Lectura directa del SQL Server** (esta vía — ya confirmada como viable porque el servidor está aquí). **C)** Exportación manual (último recurso).
- **Este ejercicio usa la vía B, en modo SOLO LECTURA**, para reconocer el esquema y ver datos reales. No define aún la integración final (eso se decide en las Etapas 10–11 del plan).

---

## 5. TU TAREA — reconocimiento de datos (SOLO LECTURA)

Conéctate a la instancia **`localhost\WORLDOFFICE`**. La herramienta más segura y disponible suele ser **`sqlcmd`** (viene con SQL Server; si no está, ubícala o instala las *SQL Server Command Line Utilities* / SSMS).

### Paso 1 — Probar conexión (y avisar a JC el resultado)
Intenta **primero autenticación de Windows** (si el usuario de Windows es sysadmin de la instancia, entra sin contraseña):
```bat
sqlcmd -S localhost\WORLDOFFICE -E -Q "SELECT @@VERSION;"
```
Si falla por *login*, usa credenciales SQL (JC las tiene / las buscará):
```bat
sqlcmd -S localhost\WORLDOFFICE -U <usuario> -P <clave> -Q "SELECT @@VERSION;"
```
> Pega a JC lo que responda (la versión, o el error exacto) antes de seguir.

### Paso 2 — Listar las bases de datos
```sql
SELECT name FROM sys.databases ORDER BY name;
```
Identifica la base de **World Office** (normalmente la de datos de negocio; puede tener un nombre tipo la empresa o "WO…"). Descarta las de sistema (`master`, `model`, `msdb`, `tempdb`).

### Paso 3 — Listar las tablas por número de filas (para ver las grandes)
En la base de WO:
```sql
SELECT s.name AS esquema, t.name AS tabla, SUM(p.rows) AS filas
FROM sys.tables t
JOIN sys.schemas s ON s.schema_id = t.schema_id
JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0,1)
GROUP BY s.name, t.name
ORDER BY filas DESC;
```

### Paso 4 — Ubicar las tablas clave
World Office usa **nombres en español**. Busca (por nombre y por tamaño) las tablas de:
- **Facturas / documentos de venta** (encabezado) y su **detalle / renglones** (líneas por producto).
- **Terceros / clientes.**
- **Productos / inventario / ítems** y **unidades de medida**.
- **Bodegas / almacenes.**
- **Movimientos de inventario** y **saldos / existencias**.
- **Cartera** (si existe; saldos por cobrar por cliente).

Pistas de búsqueda (no asumas los nombres; **verifícalos** contra el listado real):
```sql
SELECT TABLE_SCHEMA, TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE='BASE TABLE'
  AND (TABLE_NAME LIKE '%factura%' OR TABLE_NAME LIKE '%document%'
       OR TABLE_NAME LIKE '%renglon%' OR TABLE_NAME LIKE '%detalle%'
       OR TABLE_NAME LIKE '%tercero%' OR TABLE_NAME LIKE '%client%'
       OR TABLE_NAME LIKE '%invent%' OR TABLE_NAME LIKE '%producto%' OR TABLE_NAME LIKE '%articulo%'
       OR TABLE_NAME LIKE '%bodega%' OR TABLE_NAME LIKE '%almacen%'
       OR TABLE_NAME LIKE '%movim%' OR TABLE_NAME LIKE '%saldo%' OR TABLE_NAME LIKE '%existenc%'
       OR TABLE_NAME LIKE '%cartera%')
ORDER BY TABLE_NAME;
```
Para ver las columnas de una tabla candidata:
```sql
SELECT COLUMN_NAME, DATA_TYPE, CHARACTER_MAXIMUM_LENGTH, IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = '<NombreDeLaTabla>'
ORDER BY ORDINAL_POSITION;
```
Y las llaves foráneas (relaciones entre tablas):
```sql
SELECT fk.name AS fk, tp.name AS tabla_hija, cp.name AS col_hija,
       tr.name AS tabla_padre, cr.name AS col_padre
FROM sys.foreign_keys fk
JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id = fk.object_id
JOIN sys.tables tp ON tp.object_id = fkc.parent_object_id
JOIN sys.columns cp ON cp.object_id = tp.object_id AND cp.column_id = fkc.parent_column_id
JOIN sys.tables tr ON tr.object_id = fkc.referenced_object_id
JOIN sys.columns cr ON cr.object_id = tr.object_id AND cr.column_id = fkc.referenced_column_id
ORDER BY tp.name;
```

### Paso 5 — Exportar esquema + muestras a CSV (carpeta local, ej. `C:\AQ_WO_Extract`)
Para cada tabla clave, exporta:
- **El esquema** (columnas y tipos — lo del paso 4).
- **Una muestra de ~200 filas recientes.** Ejemplo con `sqlcmd` a CSV:
```bat
sqlcmd -S localhost\WORLDOFFICE -E -d <BaseWO> -s "," -W -Q "SET NOCOUNT ON; SELECT TOP (200) * FROM <esquema>.<Tabla> ORDER BY <columna_fecha> DESC;" -o "C:\AQ_WO_Extract\<Tabla>_muestra.csv"
```
- **Un extracto de facturas con saldo por entregar** (las ~2.500 pendientes), si logras identificar cómo se marca el saldo/estado de entrega. Si no hay un campo de "entregado", extrae facturas recientes con su detalle para analizarlo.

> Anonimiza lo que puedas si vas a compartir fuera del PC (ej. nombres/NITs de clientes) — pero como todo queda local para análisis, prioriza que las relaciones queden claras.

### Paso 6 — Entregable
Escribe un **resumen en Markdown** con:
1. Nombre de la base de WO y las **tablas clave** identificadas (con su rol).
2. **Cómo se representa una factura**: tabla de encabezado + tabla de detalle, y la **llave** que las une.
3. Cómo se representan **cliente (tercero)**, **producto/ítem**, **bodega**, **movimiento de inventario** y **saldo/existencia**.
4. Si existe (o no) un concepto de **remisión / entrega parcial / saldo por entregar** dentro de WO, o si eso solo vivirá en AQ ERP.
5. La **ruta de los CSV** exportados.

Ese resumen + los CSV se llevan de vuelta a la sesión principal de AQ ERP (con JC) para integrarlos en la **Etapa 7 — Arquitectura de datos** y en el diseño de la integración con World Office.

---

## 6. Preguntas que buscamos responder con estos datos

- ¿Cómo se estructura una **factura y su detalle** (tablas y llaves)? ¿Trae ya el estado de entrega o solo el de facturación/cartera?
- ¿Cómo modela WO el **inventario**: productos, bodegas, existencias y **movimientos**? ¿Maneja **multi-bodega**?
- ¿Cómo se representa el **cliente (tercero)** y su **ubicación** (para domicilios)?
- ¿Hay **cartera** (saldos por cobrar) accesible por SELECT?
- ¿Qué campos sirven para detectar las **facturas con saldo por entregar** (los ~2.500 pendientes)?

Con esas respuestas, AQ ERP deja de diseñarse en teoría y se ajusta a **cómo son los datos reales** de Group AQ.

---

*Documento de handoff — Group AQ S.A.S. · AQ ERP · Confidencial. Uso interno para reconocimiento técnico de solo lectura.*
