# Cómo opera el negocio (Group AQ S.A.S.)

> Reconstruido a partir del **brief de contexto** (`brief-servidor-sql-worldoffice.md`, §1–§2).
> Sirve para que cualquiera que lea el modelo de datos entienda el negocio real.

## Empresa

- **Group AQ S.A.S.** — **NIT 900406385**.
- Distribuidora de **materiales de construcción** en **Leticia, Amazonas, Colombia**.
- **Facturación y contabilidad**: se hacen en **World Office (WO)**, sobre SQL Server on-premise.
- **AQ ERP**: sistema operativo interno para la **operación física**. **No reemplaza a WO**; se integra (lee ventas/facturas).

## Catálogo

- ~**120 referencias**: varillas, hierro, mallas, perfilería, láminas, cemento,
  ferretería, químicos de piscina, costales y **granel** (arena y gravilla).
- El **granel es UNA línea más**, no el centro del negocio.

## Almacenes / ubicaciones

- **Bodega principal = hub** de casi todo el catálogo.
- **Granel (arena/gravilla)** vive en **patios**: *Patio propio*, *Patio Nuñez*, *Patio Km4*.
- Modelo de inventario: **único, multi-almacén, basado en movimientos**.

## Equipos de entrega

- 1 **camión** de cola larga (varillas y materiales largos).
- 2 **volquetas** (granel).
- 1 **montacargas** (solo mueve pesado dentro de la bodega; **no entrega**).

## Venta, factura y entrega

- La **venta y la factura** se hacen en **World Office**. Una factura lista productos y cantidades.
- La **entrega** puede ser **completa** o **parcial**.
- **Remisión = solo cuando la entrega es parcial**:
  - Tiene **consecutivo propio, manual, en papel**.
  - Los productos se **toman de la factura**.
  - Se registra la **cantidad entregada** y queda un **saldo por entregar**.
  - Una **factura puede tener varias remisiones** hasta saldarse.
  - **Nunca** se entrega **más** de lo facturado.
- Esto explica las **~2.500 facturas con saldo por entregar** ("pedidos/entregas pendientes").

## Inventario (movimientos)

Tipos de movimiento: **entrada, salida, traslado, transformación, ajuste, merma**.

- **Embolsado** = transformación: granel en m³ → **costales**. Factor **≈30 costales/m³** (configurable).
- Los **costales se venden por m³ y también por unidad**.
- **Devoluciones**: reingresan con **motivo**; si el producto está **defectuoso NO vuelve como disponible**
  (se descuenta como **merma**).
- **Importaciones**: entran como **ENTRADA** cuando llega la embarcación; el **flete se capitaliza**
  como costo puesto (**landed cost**).

## Roles / usuarios de AQ ERP

(Contexto de AQ ERP, **no** de la base de WO.)

| Rol | Alcance |
|---|---|
| **Administrador = JC ("el Ing.")** | Superadmin, editor y respaldo operativo. |
| **Almacén 1 (jefe de bodega)** | Opera desde el PC; hace las entregas; edita su operación. |
| **Patio 1** | Edita su patio; **ve solo su propio stock**, no el de la bodega. |
| **Gerencia / Jefe / Contador** | **Solo consulta.** |
| Ventas/Caja, conductores, ayudantes | **No** son usuarios de AQ ERP. |
