# Dependencias

- Los adaptadores binarios en domain/protocol reciben vistas acotadas de bytes y devuelven valores del dominio. No abren conexiones ni consultan la interfaz.
- infrastructure/usb, hid y share administran los recursos de cada transporte. Los tipos de IOKit y libusb quedan en esas fronteras.
- presentation/cli traduce argumentos y errores. Las vistas consumen modelos tipados a través de Bridge. Conserva las claves y tipos JSON al cambiar implementaciones.
- La configuración existente utiliza json-c. Evita extender ese acoplamiento a los parsers de reportes. Una dependencia nueva debe justificar licencia, coste, compatibilidad y estrategia de actualización.
