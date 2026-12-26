# 0001 · Separar vínculos Bluetooth y entradas activas

**Estado** Aceptada.

**Contexto** macOS conserva vínculos con mandos apagados. IOHID expone entradas activas.

**Problema** Inicio quedaba vacío al apagar dos mandos ya enlazados.

**Alternativas** Conservar un historial propio produciría registros obsoletos al olvidar un dispositivo. Buscar por nombre mezclaría mandos con accesorios de la misma marca.

**Decisión** Consultar el inventario Bluetooth de system_profiler por separado, aceptar clases de mando y distinguir registros por una clave derivada. Reservar IOHID para las entradas activas.

**Consecuencias** El resultado depende de los campos que exponga macOS. Una consulta fallida conserva el último inventario válido en memoria. Un anuncio LE sin modelo reconocido puede requerir enlace previo desde Ajustes.
