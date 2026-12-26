# Publicación virtual

Automatic conserva la ruta física detectada y evita repetir una publicación gestionada. GenericHID usa IOHIDUserDevice y el VID/PID de origen, transporte Virtual y serial UDC. Reporte 1 de 16 bytes con hasta 16 botones, hat neutro 8, X/Y/Rx/Ry con signo y Z/Rz de 10 bits en palabras de 16. Por defecto sin reporte de salida HID. El adaptador libusb usa un canal distinto.

SDLCompatible y AppleGameControllerCompatible devuelven Unavailable hasta verificar una identidad, descriptor, mapeo y reportes coherentes. No se anuncian como Xbox Bluetooth, DualShock o DualSense. Un dispositivo visible en IOKit puede carecer de perfil para GameController. Probar por separado con make probes y controllerctl virtual status. El laboratorio de SDL virtual no pasa por IOHIDUserDevice.

El publicador es de propietario único. stop es idempotente e intenta neutralizar antes de cancelar. El reporte de entrada ocupa 16 bytes fijos. Las pruebas sin dispositivo cubren el envío inactivo y el formato. Falta verificar la retirada real.

## Salida experimental

Solo en Serve para PowerA 20D6:200C, con publicación autorizada y PULSO_GIP_HID_OUTPUT=1. Desactivada por defecto. Reporte Output de proveedor de cuatro bytes incluido ID 2, porcentajes izquierdo y derecho (0–100) y duración GIP (1–50, o cero para parar). Se acepta como máximo uno cada 20 ms y solo se conserva el último. La sesión reconstruye GIP y solicita parada al cerrar. No equivale a force feedback estándar. Pendientes validación del callback de macOS y prueba física.

El catálogo v1 admite NativePassthrough (no reclama USB), MonitorOnly (captura pasiva), CompatibilityAdapter (sin publicación HID), GenericHID y Automatic. Si existe un dispositivo nativo prevalece incluso ante una coincidencia virtual. El servicio retira los trabajadores de perfiles deshabilitados. SDLCompatible y AppleGameControllerCompatible quedan excluidos del catálogo hasta validar sus descriptores.
