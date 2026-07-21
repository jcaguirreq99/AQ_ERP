# Etapa 7 — Modelo de datos de AQ ERP (borrador)

> **Estado: BORRADOR para validar con datos reales de World Office.**
> El reconocimiento del SQL de WO (`tools/wo-recon/`) confirmará qué vive en
> WO y qué debe vivir en AQ ERP. Este documento es el punto de partida.

## Principio rector

- **World Office = fuente de verdad** de: **facturas**, **terceros (clientes)** y **cartera**.
- **AQ ERP = dueño** de: **inventario físico** (multi-almacén, por movimientos),
  **remisiones / entregas parciales**, **transformaciones (embolsado)**,
  **traslados**, **devoluciones**, **importaciones** y el **saldo por entregar**.
- AQ ERP **lee** de WO a través de una **capa anticorrupción** (ver
  `integracion-world-office.md`); **nunca escribe** en WO.

## Entidades

### Núcleo de inventario (dueño: AQ ERP)

- **Almacen** — bodega principal o patio.
  - `id`, `nombre`, `tipo` (`bodega` | `patio`), `activo`.
  - Regla de visibilidad: el rol *Patio* ve **solo su propio** almacén.
- **Producto** (ítem) — referencia del catálogo (~120).
  - `id`, `codigo_wo` (mapeo al ítem de WO), `descripcion`, `categoria`
    (varilla, cemento, granel, químico, costal, …), `unidad_base`,
    `es_granel` (bool), `activo`.
- **UnidadMedida** y **Conversion** — m³, unidad, costal, etc.
  - Conversión clave del **embolsado**: `1 m³ granel ≈ 30 costales` (**configurable**).
  - Los **costales se venden por m³ y por unidad** → se necesita conversión bidireccional.
- **Movimiento** — el registro base del inventario (todo se deriva de aquí).
  - `id`, `tipo` (`entrada` | `salida` | `traslado` | `transformacion` | `ajuste` | `merma`),
    `producto_id`, `cantidad`, `unidad_id`,
    `almacen_origen_id` (nullable), `almacen_destino_id` (nullable),
    `fecha`, `documento_tipo` + `documento_ref` (factura WO / remisión / importación / devolución),
    `costo_unitario` (para landed cost / valorización), `motivo`, `usuario_id`.
  - **Traslado** = salida de un almacén + entrada en otro (origen y destino).
  - **Transformación (embolsado)** = salida de granel (m³) + entrada de costales (unidad),
    ligados por la conversión configurable.
- **Existencia** — **derivada** (vista/materialización) de `Movimiento`.
  - `producto_id` × `almacen_id` → cantidad disponible. No es fuente de verdad;
    se recalcula desde los movimientos.

### Entrega / remisión (dueño: AQ ERP)

- **Factura** *(espejo de WO — solo lectura desde WO)*.
  - `id_wo`, `numero`, `tercero_ref_wo`, `fecha`, `total`.
  - `estado_entrega` → **derivado en AQ ERP** (no viene de WO): `pendiente` | `parcial` | `completa`.
- **FacturaRenglon** *(espejo de WO)*.
  - `factura_id_wo`, `producto_ref_wo`, `cantidad_facturada`, `precio`.
  - `cantidad_entregada` y `saldo_por_entregar` → **calculados por AQ ERP** a partir de las remisiones.
- **Remision** — **solo existe cuando la entrega es parcial**.
  - `id`, `consecutivo_manual` (papel), `factura_id_wo`, `fecha`, `estado`, `vehiculo_id`.
- **RemisionRenglon**.
  - `remision_id`, `factura_renglon_ref`, `cantidad_entregada`.
  - Invariante: `Σ cantidad_entregada ≤ cantidad_facturada` (**nunca se entrega de más**).
  - Genera un `Movimiento` de tipo `salida` en el almacén correspondiente.

### Devoluciones, importaciones, equipos

- **Devolucion** — `factura_ref`, `producto_id`, `cantidad`, `motivo`, `defectuoso` (bool).
  - Si **no** defectuoso → `Movimiento` `entrada` (vuelve como disponible).
  - Si **defectuoso** → `Movimiento` `merma` (no vuelve como disponible).
- **Importacion** — llegada de embarcación.
  - Genera `Movimiento` `entrada`; el **flete se capitaliza** en `costo_unitario` (**landed cost**).
- **Vehiculo/Equipo** — `tipo` (`camion` | `volqueta` | `montacargas`), capacidad.
  - El **montacargas no entrega** (solo mueve dentro de la bodega).

### Referencias a World Office (espejo / cache local)

- **Tercero** *(espejo de WO)* — `id_wo`, `nit`, `nombre`, `direccion`, `ubicacion` (para domicilios).
- **Cartera** *(lectura de WO)* — saldo por cobrar por tercero (si es accesible por SELECT).

## Diagrama (conceptual)

```mermaid
erDiagram
    ALMACEN         ||--o{ MOVIMIENTO : "origen/destino"
    PRODUCTO        ||--o{ MOVIMIENTO : "de"
    PRODUCTO        ||--o{ EXISTENCIA : "tiene"
    ALMACEN         ||--o{ EXISTENCIA : "en"
    FACTURA         ||--o{ FACTURA_RENGLON : "detalle"
    FACTURA         ||--o{ REMISION : "se entrega por"
    REMISION        ||--o{ REMISION_RENGLON : "detalle"
    FACTURA_RENGLON ||--o{ REMISION_RENGLON : "salda"
    REMISION        }o--|| VEHICULO : "usa"
    FACTURA         }o--|| TERCERO : "de (WO)"
    REMISION_RENGLON ||--|| MOVIMIENTO : "genera salida"
    DEVOLUCION      ||--|| MOVIMIENTO : "genera entrada/merma"
    IMPORTACION     ||--o{ MOVIMIENTO : "genera entradas"

    FACTURA {
        int  id_wo
        string numero
        int  tercero_ref_wo
        string estado_entrega "derivado en AQ ERP"
    }
    FACTURA_RENGLON {
        int  factura_id_wo
        int  producto_ref_wo
        decimal cantidad_facturada
        decimal cantidad_entregada "calc AQ ERP"
        decimal saldo_por_entregar "calc AQ ERP"
    }
    MOVIMIENTO {
        int  id
        string tipo "entrada|salida|traslado|transformacion|ajuste|merma"
        int  producto_id
        decimal cantidad
        int  almacen_origen_id
        int  almacen_destino_id
    }
```

## Reglas de negocio a preservar en el modelo

1. **Saldo por entregar** = `cantidad_facturada − Σ(remisiones entregadas)`. Es lo que
   produce las **~2.500 pendientes**. Vive en AQ ERP (WO probablemente no lo tenga; a confirmar).
2. **Nunca entregar más de lo facturado** (invariante en `RemisionRenglon`).
3. **Multi-almacén real**: la existencia siempre es por (producto, almacén). El *Patio* ve solo el suyo.
4. **Todo cambio de inventario es un `Movimiento`** (auditable, reversible por contra-movimiento).
5. **Defectuoso ≠ disponible**: devolución defectuosa entra como **merma**.
6. **Embolsado configurable** (≈30 costales/m³) y costales vendibles por m³ **y** por unidad.
