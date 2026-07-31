# Etapa 7 — Preguntas abiertas (a resolver con el reconocimiento de WO)

> Estas son las preguntas del **§6 del brief**. Se responden con los CSV que
> genere el kit `tools/wo-recon/` corriendo en el servidor. Cada respuesta
> ajusta el modelo (`modelo-datos-aq-erp.md`) y la integración
> (`integracion-world-office.md`).

| # | Pregunta | Dónde se responde | Respuesta |
|--:|----------|-------------------|-----------|
| 1 | ¿Cómo se estructura una **factura y su detalle** (tablas y llaves)? | `03_tablas_clave.csv`, `05_foreign_keys.csv` | _pendiente_ |
| 2 | ¿La factura trae **estado de entrega**, o solo facturación/cartera? | `04_columnas_todas.csv`, muestras | _pendiente_ |
| 3 | ¿Cómo modela WO el **inventario** (productos, bodegas, existencias, movimientos)? ¿**multi-bodega**? | `02/03/04`, muestras | _pendiente_ |
| 4 | ¿Cómo se representa el **cliente (tercero)** y su **ubicación** (domicilios)? | columnas de la tabla de terceros | _pendiente_ |
| 5 | ¿Hay **cartera** (por cobrar) accesible por `SELECT`? | `03_tablas_clave.csv` (LIKE '%cartera%') | _pendiente_ |
| 6 | ¿Qué campos detectan las **~2.500 facturas con saldo por entregar**? | columnas + muestras de factura | _pendiente_ |
| 7 | ¿Existe concepto de **remisión / entrega parcial** dentro de WO, o vivirá solo en AQ ERP? | `03` (LIKE '%remision%','%entrega%') | _pendiente_ |

## Cómo cerrar cada pregunta

1. Correr el kit en el servidor (ver `tools/wo-recon/README.md`).
2. Llenar `tools/wo-recon/plantilla-entregable.md` con lo observado.
3. Traer ese entregable + los CSV a la sesión principal.
4. Actualizar la columna **Respuesta** de esta tabla y ajustar el modelo/ACL.

## Decisiones que dependen de estas respuestas

- **Si WO NO tiene estado de entrega/remisión** → el saldo por entregar y la
  remisión son **100% de AQ ERP** (confirma el diseño actual).
- **Si WO SÍ tiene algún estado de entrega** → decidir si AQ ERP lo lee o lo
  reemplaza, para no duplicar la verdad.
- **Multi-bodega en WO** → define si el mapeo de existencias es 1:1 o si AQ ERP
  lleva su propia partición física por almacén/patio.
- **Cartera accesible** → habilita (o no) mostrar saldos por cobrar dentro de AQ ERP.
