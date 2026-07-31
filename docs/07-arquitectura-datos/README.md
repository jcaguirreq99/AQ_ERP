# Etapa 7 — Arquitectura de datos

Diseño del modelo de datos de AQ ERP y de la integración con World Office.
**Todo aquí es borrador** hasta validar con el reconocimiento del SQL real de WO.

## Contenido

| Documento | Qué contiene |
|---|---|
| [`modelo-datos-aq-erp.md`](./modelo-datos-aq-erp.md) | Entidades de AQ ERP: inventario por movimientos, multi-almacén, remisiones y saldo por entregar, devoluciones, importaciones. |
| [`integracion-world-office.md`](./integracion-world-office.md) | Capa anticorrupción (ACL): qué se lee de WO, qué es de AQ ERP, vías A/B/C. |
| [`preguntas-abiertas.md`](./preguntas-abiertas.md) | Las preguntas del §6 del brief, a cerrar con los datos reales. |

## Flujo para completar la etapa

1. **Reconocer WO** → correr `tools/wo-recon/` en el servidor (SOLO LECTURA).
2. **Entregable** → llenar `tools/wo-recon/plantilla-entregable.md` + traer los CSV.
3. **Cerrar preguntas** → actualizar `preguntas-abiertas.md`.
4. **Ajustar diseño** → refinar `modelo-datos-aq-erp.md` e `integracion-world-office.md`
   con la evidencia.
5. **Aprobación** de la etapa con JC.

> Contexto del negocio: [`../00-contexto/negocio.md`](../00-contexto/negocio.md).
> Brief original: [`../00-contexto/brief-servidor-sql-worldoffice.md`](../00-contexto/brief-servidor-sql-worldoffice.md).
