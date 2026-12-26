# Arquitectura

Pulso separa el inventario, el procesamiento de entradas y la configuración. SwiftUI solicita inventarios mediante Bridge y controllerctl. Hub mantiene la selección y los perfiles. La búsqueda de radio utiliza PulsoRadio en Objective-C++ y comunica los cambios a RadioModel en el hilo principal.

La ruta USB identifica interfaces, comprueba perfiles y entrega reportes a adaptadores del dominio. El estado normalizado puede viajar por el canal local autorizado. Los mandos HID que administra macOS mantienen su ruta nativa. Consulta el [modelo](domain-model.md), las [dependencias](dependency-rules.md) y el [flujo para ampliar funciones](feature-structure.md).

En sesiones USB GIP de servicio, laboratorio y uso compartido, el trabajador de control valida preferencias cada segundo. Conserva un único reemplazo pendiente. El lector intercambia la configuración completa sin esperar al mutex. El trabajador se cancela y se une antes del cierre de la sesión. Un perfil inválido conserva el anterior.

La lectura local admite archivos regulares de hasta 64 KiB sin enlaces simbólicos, JSON estricto y UTF-8 válido. El trabajador omite intercambios cuando la configuración no cambia. Eliminar campos opcionales del perfil restaura los valores estándar de recorrido y gatillos.
