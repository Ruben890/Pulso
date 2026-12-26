# Publicación virtual

Automatic conserva la ruta física detectada y evita repetir una publicación gestionada. GenericHID usa IOHIDUserDevice y el VID/PID de origen, transporte Virtual y serial UDC. Reporte 1 de 16 bytes con hasta 16 botones, hat neutro 8, X/Y/Rx/Ry con signo y Z/Rz de 10 bits en palabras de 16. Sin reporte de salida HID. El adaptador libusb usa un canal distinto.

SDLCompatible y AppleGameControllerCompatible devuelven Unavailable hasta verificar una identidad, descriptor, mapeo y reportes coherentes. No se anuncian como Xbox Bluetooth, DualShock o DualSense. Un dispositivo visible en IOKit puede carecer de perfil para GameController. Probar por separado con make probes y controllerctl virtual status. El laboratorio de SDL virtual no pasa por IOHIDUserDevice.

El publicador es de propietario único. stop es idempotente e intenta neutralizar antes de cancelar. El reporte de entrada ocupa 16 bytes fijos. Las pruebas sin dispositivo cubren el envío inactivo y el formato. Falta verificar la retirada real.
