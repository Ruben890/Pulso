# Arquitectura

Pulso separa el inventario, el procesamiento de entradas y la configuración. SwiftUI solicita inventarios mediante Bridge y controllerctl. Hub mantiene la selección y los perfiles. La búsqueda de radio utiliza PulsoRadio en Objective-C++ y comunica los cambios a RadioModel en el hilo principal.

La ruta USB identifica interfaces, comprueba perfiles y entrega reportes a adaptadores del dominio. El estado normalizado puede viajar por el canal local autorizado. Los mandos HID que administra macOS mantienen su ruta nativa. Consulta el [modelo](domain-model.md), las [dependencias](dependency-rules.md) y el [flujo para ampliar funciones](feature-structure.md).
