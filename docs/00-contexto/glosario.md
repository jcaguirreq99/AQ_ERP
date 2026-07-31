# Glosario AQ ERP / World Office

| Término | Significado en este proyecto |
|---|---|
| **AQ ERP** | Sistema operativo interno de Group AQ para la operación física (inventario, despachos, entregas). No factura. |
| **World Office (WO)** | Software contable/facturación de la empresa, sobre SQL Server on-premise. Fuente de verdad de facturas, terceros y cartera. |
| **Tercero** | Nombre en WO para un cliente/proveedor (persona o empresa con NIT). |
| **Factura** | Documento de venta hecho en WO; lista productos y cantidades. |
| **Remisión** | Documento de **entrega parcial**, con consecutivo manual en papel. Toma productos de una factura y registra la cantidad entregada. Vive (por ahora) fuera de WO. |
| **Saldo por entregar** | Diferencia entre lo facturado y lo ya entregado por remisiones. Genera las ~2.500 "pendientes". |
| **Granel** | Arena y gravilla, vendidas por m³. Viven en patios, no en la bodega. |
| **Embolsado** | Transformación de granel (m³) a **costales** (≈30 costales/m³, configurable). |
| **Patio** | Ubicación de almacenamiento de granel (Patio propio, Patio Nuñez, Patio Km4). |
| **Movimiento** | Unidad del modelo de inventario: entrada, salida, traslado, transformación, ajuste, merma. |
| **Existencia / saldo** | Cantidad disponible de un producto en un almacén; se deriva de los movimientos. |
| **Merma** | Pérdida de inventario (p. ej. devolución de producto defectuoso que no vuelve como disponible). |
| **Landed cost** | Costo puesto de una importación: valor + flete capitalizado. |
| **Cartera** | Saldos por cobrar por cliente (en WO). |
| **Capa anticorrupción (ACL)** | Capa de AQ ERP que traduce los datos de WO al modelo propio, para no acoplarse al esquema interno de WO. |
| **JC / "el Ing."** | Juan Camilo Aguirre — administrador/superadmin de AQ ERP. |
