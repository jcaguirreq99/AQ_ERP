# Etapa 7 — Integración con World Office: capa anticorrupción (borrador)

> **Estado: BORRADOR.** Se concreta cuando llegue el reconocimiento del SQL
> (`tools/wo-recon/`) y se decida la vía final (Etapas 10–11 del plan).

## Objetivo

Que AQ ERP **lea** de World Office lo que necesita (facturas, terceros, cartera,
catálogo/existencias contables) **sin acoplarse** al esquema interno de WO, y
**sin escribir jamás** en su base productiva.

## Vías de integración (del brief §4)

| Vía | Descripción | Estado |
|---|---|---|
| **A. API REST de WO** | Preferida. Contrato estable, desacoplado del esquema. | Caso de soporte abierto con WO, **sin respuesta**. |
| **B. Lectura directa del SQL Server** | `SELECT` de solo lectura sobre la base de WO. **Viable** (servidor on-premise). | En reconocimiento (este ejercicio). |
| **C. Exportación manual** | CSV/Excel exportados a mano. | Último recurso. |

**Recomendación de arranque:** diseñar la ACL de modo que la **fuente** (A, B o C)
sea intercambiable. Empezar leyendo por **vía B en SOLO LECTURA** para validar el
modelo; migrar a **vía A** si/ cuando WO habilite la API.

## Forma de la capa anticorrupción (ACL)

```
World Office (SQL)            ACL de AQ ERP                     Dominio AQ ERP
─────────────────      ───────────────────────────      ───────────────────────
tablas WO (español) ─▶  1. Lectura aislada (SELECT)  ─▶  Factura / Tercero /
sys/INFORMATION_SCHEMA  2. Mapeo a modelo propio          Producto (espejo)
                        3. Sincronización / cache    ─▶  + inventario, remisiones
                        4. (nunca escribe en WO)          y saldo (dueño: AQ ERP)
```

Componentes:

1. **Lectura aislada.** Un único módulo con las consultas de solo lectura a WO.
   Nadie más en AQ ERP toca WO directamente. Credencial de BD con permiso
   **solo lectura** (idealmente un login SQL restringido a `db_datareader`).
2. **Mapeo (anti-corrupción).** Traduce nombres/estructuras de WO a las entidades
   de AQ ERP (`Factura`, `FacturaRenglon`, `Tercero`, `Producto`, …). Aquí se
   absorben rarezas del esquema de WO (nombres en español, tipos, banderas).
3. **Sincronización / espejo local.** AQ ERP guarda un **espejo** (cache) de las
   entidades de WO que necesita, con la marca de origen (`id_wo`) y `synced_at`,
   para no depender de WO en cada consulta y poder calcular el **saldo por entregar**.
4. **Sin escritura.** La ACL expone solo operaciones de lectura hacia WO.

## Qué se lee de WO vs. qué es de AQ ERP

| Dato | Fuente de verdad | Notas |
|---|---|---|
| Factura (encabezado + detalle) | **WO** | Espejo en AQ ERP para calcular entrega. |
| Tercero (cliente) + ubicación | **WO** | Espejo para domicilios. |
| Catálogo de productos / ítems | **WO** (a confirmar) | Mapear `codigo_wo` ↔ `Producto`. |
| Cartera (por cobrar) | **WO** | Si es accesible por SELECT. |
| Existencia **contable** | **WO** | Puede diferir de la física de AQ ERP. |
| Existencia **física** por almacén | **AQ ERP** | Basada en movimientos. |
| Remisión / entrega parcial / **saldo por entregar** | **AQ ERP** | Probablemente no existe en WO (a confirmar). |
| Traslados, transformaciones, devoluciones, importaciones | **AQ ERP** | — |

## Preguntas que el reconocimiento debe resolver

Ver `preguntas-abiertas.md`. Las respuestas concretan:

- Cómo unir **encabezado ↔ detalle** de factura (la llave).
- Cómo se identifica una **factura de venta** frente a otros documentos.
- Si WO tiene o no **estado de entrega / remisión** (define si el saldo por
  entregar es 100% de AQ ERP).
- Cómo se modela **multi-bodega** y los **movimientos** en WO (para mapear).
- Si la **cartera** es accesible por SELECT.

## Riesgos / cuidados

- **Es la BD productiva**: la vía B siempre en **SOLO LECTURA**, con `TOP(n)` en
  muestras y sin cargas pesadas en horario laboral.
- **Acoplamiento al esquema de WO**: mitigado por la ACL; si WO actualiza y cambia
  tablas, solo se ajusta el mapeo, no todo AQ ERP.
- **Consistencia física vs. contable**: la existencia de AQ ERP (física) puede
  diferir de la de WO (contable); hay que definir cuál manda para cada uso.
