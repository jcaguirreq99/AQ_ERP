# Plan maestro AQ ERP — estado

> Reconstruido a partir del **brief** (§1, §4). El brief menciona un
> **plan maestro de 13 etapas** con aprobación entre cada una, pero solo
> detalla algunas. Las que no aparecen aquí con nombre **deben confirmarse
> con JC** desde la sesión principal (ahí viven los entregables aprobados).

## Estado conocido

| Etapa | Nombre | Estado |
|------:|--------|--------|
| 0 | (por confirmar) | ✅ Aprobada |
| 1 | (por confirmar) | ✅ Aprobada |
| 2 | (por confirmar) | ✅ Aprobada |
| 3 | (por confirmar) | ✅ Aprobada |
| 4 | (por confirmar) | ✅ Aprobada |
| 5 | **Design System** | 📦 Entregada (pendiente aprobación) |
| 6 | (por confirmar) | ⬜ Pendiente |
| 7 | **Arquitectura de datos** | 🛠️ En preparación → ver `docs/07-arquitectura-datos/` |
| 8 | (por confirmar) | ⬜ Pendiente |
| 9 | (por confirmar) | ⬜ Pendiente |
| 10 | (por confirmar) — **integración WO** | ⬜ Pendiente |
| 11 | (por confirmar) — **integración WO** | ⬜ Pendiente |
| 12 | (por confirmar) | ⬜ Pendiente |

> El brief indica: *"la integración final se decide en las Etapas 10–11"*
> y que el reconocimiento del SQL de WO (el kit en `tools/wo-recon/`)
> alimenta la **Etapa 7 — Arquitectura de datos**.

## Cómo integrará AQ ERP con World Office

Vías posibles (del brief §4), en orden de preferencia:

- **A) API REST de WO** — preferida. Hay un caso de soporte abierto con WO, sin respuesta aún.
- **B) Lectura directa del SQL Server** — **confirmada como viable** (el servidor está en la oficina).
  Es la vía del ejercicio de reconocimiento (SOLO LECTURA).
- **C) Exportación manual** — último recurso.

## Pendiente de traer desde la sesión principal

- [ ] Nombres/objetivos reales de las Etapas 0–4, 6, 8–13.
- [ ] Entregable aprobado de la **Etapa 5 (Design System)** → `docs/05-design-system/`.
- [ ] Cualquier modelo de datos o wireframe ya aprobado, para versionarlo aquí.
