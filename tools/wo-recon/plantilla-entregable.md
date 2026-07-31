# Reconocimiento World Office — Entregable (Group AQ S.A.S.)

> Llena esta plantilla con lo que veas en los CSV generados por el kit.
> Este documento + los CSV vuelven a la sesión principal de AQ ERP (con JC)
> para la **Etapa 7 — Arquitectura de datos**.
>
> Fecha del reconocimiento: `____________`
> Ejecutado por: `____________`  ·  Carpeta de salida: `C:\AQ_WO_Extract\____________`

---

## 0. Prueba de conexión (Paso 1)

- Modo de autenticación usado: `Windows (-E)` / `SQL (usuario ____)`
- Resultado de `SELECT @@VERSION` (pegar):

```
____________________________________________________
```

- ¿Hubo error? Pegar el mensaje exacto: `____________`

---

## 1. Base de datos de World Office

- Nombre de la base identificada: `____________`
- Otras bases (descartadas por ser de sistema o de otra empresa): `____________`
- Fuente: `01_databases.csv`

### Tablas clave identificadas
(sacar de `02_tablas_por_filas.csv` + `03_tablas_clave.csv`)

| Rol                                   | Esquema.Tabla | Filas aprox. | Notas |
|---------------------------------------|---------------|--------------|-------|
| Factura / documento venta (encabezado)|               |              |       |
| Detalle / renglones de factura        |               |              |       |
| Tercero / cliente                     |               |              |       |
| Producto / ítem / inventario          |               |              |       |
| Unidad de medida                      |               |              |       |
| Bodega / almacén                      |               |              |       |
| Movimiento de inventario (kardex)     |               |              |       |
| Saldo / existencia                    |               |              |       |
| Cartera (por cobrar)                  |               |              |       |
| Remisión / entrega (si existe)        |               |              |       |

---

## 2. Cómo se representa una FACTURA

- Tabla de **encabezado**: `____________`
- Tabla de **detalle/renglones**: `____________`
- **Llave que las une** (de `05_foreign_keys.csv`): `detalle.____ → encabezado.____`
- ¿Cómo se distingue una factura de venta de otros documentos (nota, cotización, etc.)?
  ¿Hay una columna de tipo/prefijo/concepto de documento? `____________`
- Campos de cantidad, precio, total en el detalle: `____________`

---

## 3. Cliente (tercero), producto, bodega, movimiento, saldo

- **Tercero/cliente**: tabla `____________` · llave `____________` ·
  campos de identificación (NIT/nombre) `____________` ·
  campos de **ubicación/dirección** (para domicilios) `____________`
- **Producto/ítem**: tabla `____________` · código `____________` ·
  descripción `____________` · unidad de medida `____________`
- **Bodega/almacén**: tabla `____________` · ¿WO maneja **multi-bodega**? `Sí / No` ·
  ¿cómo se asocia la existencia a la bodega? `____________`
- **Movimiento de inventario**: tabla `____________` · ¿registra entradas/salidas/traslados? `____________` ·
  columnas de cantidad, signo, fecha, bodega, documento origen `____________`
- **Saldo/existencia**: ¿es una tabla materializada o se calcula por movimientos? `____________` ·
  tabla (si existe) `____________`

---

## 4. ¿Existe remisión / entrega parcial / saldo por entregar EN WO?

- ¿Hay tabla o campo de **remisión** / **entrega**? `Sí / No` — cuál: `____________`
- ¿Hay un campo de **estado de entrega** o **cantidad entregada vs. facturada**? `Sí / No` — cuál: `____________`
- ¿Cómo se detectarían las **~2.500 facturas con saldo por entregar**?
  (campo de estado, o cruce factura vs. algo, o **no existe y vivirá solo en AQ ERP**): `____________`
- **Conclusión**: el concepto de entrega parcial → `vive en WO` / `vivirá en AQ ERP`.

---

## 5. Cartera (por cobrar)

- ¿Accesible por SELECT? `Sí / No`
- Tabla / vista: `____________`
- ¿Saldo por cliente disponible? `____________`

---

## 6. Rutas de los archivos

- Carpeta base: `C:\AQ_WO_Extract\____________\`
- CSV de descubrimiento: `01_databases.csv`, `02_tablas_por_filas.csv`, `03_tablas_clave.csv`, `04_columnas_todas.csv`, `05_foreign_keys.csv`
- Muestras: `muestras\*.csv`
- Log: `_recon.log` · Manifiesto: `_manifest.txt`

---

## 7. Observaciones / dudas para JC

- `____________`
