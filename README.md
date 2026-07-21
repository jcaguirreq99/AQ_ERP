# AQ_ERP

Sistema de control de producción e inventario de **Group AQ S.A.S.** (NIT 900406385),
distribuidora de materiales de construcción en Leticia, Amazonas.

AQ ERP maneja la **operación física** (inventario multi-almacén por movimientos,
despachos, remisiones parciales, transformaciones/embolsado, traslados entre patios,
cierre diario e informes). **No reemplaza a World Office** (facturación y contabilidad):
se **integra** con él leyendo las ventas/facturas.

## Estructura del repositorio

```
docs/
  00-contexto/              Contexto del proyecto y del negocio
    brief-servidor-sql-worldoffice.md   Brief original (handoff)
    negocio.md              Cómo opera Group AQ
    plan-maestro.md         Las 13 etapas y su estado
    glosario.md             Términos AQ ERP / World Office
  05-design-system/         Etapa 5 (placeholder — traer de la sesión principal)
  07-arquitectura-datos/    Etapa 7 — modelo de datos + integración con WO (borrador)

tools/
  wo-recon/                 Kit de reconocimiento del SQL de World Office (SOLO LECTURA)
```

## Estado

- Etapas 0–4 aprobadas; Etapa 5 (Design System) entregada.
- **Etapa 7 (Arquitectura de datos)** en preparación: ver [`docs/07-arquitectura-datos/`](docs/07-arquitectura-datos/).
- Próximo paso técnico: correr el **kit de reconocimiento de World Office** en el
  PC del servidor (Leticia) — [`tools/wo-recon/`](tools/wo-recon/) — para validar el
  modelo de datos con datos reales.

## Nota sobre el reconocimiento de World Office

El kit `tools/wo-recon/` **debe ejecutarse en el PC del servidor de la oficina**,
donde corre la instancia `SQL Server (WORLDOFFICE)`. Es **100% de solo lectura** y
deja los resultados **locales** en ese PC. Ver [`tools/wo-recon/README.md`](tools/wo-recon/README.md).
