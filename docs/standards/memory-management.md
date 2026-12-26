# Memoria

Asigna un propietario RAII a cada recurso adquirido, incluso durante la construcción. Empareja las referencias Create y Copy con CFRelease, la lista de libusb con libusb_free_device_list y cada tubería con su cierre correspondiente. Impide copiar titulares exclusivos.

Las vistas y los punteros prestados no prolongan la vida del búfer. En una transferencia asíncrona conserva contexto y datos hasta su finalización. Comprueba tamaños antes de reservar y evita que una excepción atraviese una interfaz C.
