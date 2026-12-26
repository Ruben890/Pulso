# Socket local v3

Actualizar juntos controllerctl y el adaptador. Directorio 0700 del UID bajo /tmp. Flujo PLSO, versión 3, tipo de un byte (saludo, crudo, estado o salida), longitud LE16 e ID LE32. Saludo del servidor con máscara lectura 1 o lectura y vibración 3. Estado de 15 bytes seguido por 1 a 1024 bytes originales. Salidas hasta 64 bytes con ID creciente. Hasta 16 clientes. Se corta una escritura que agota el buffer del socket. Una trama incompleta tiene plazo de aproximadamente un segundo.

En share, PULSO_RUMBLE_PID permite designar al iniciar el proceso un único PID para vibración GIP filtrada. Sin él, el adaptador consume localmente las salidas y el mando no vibra. Serve solo permite lectura. El UID, el PID y el nombre del ejecutable (controllerctl o controller-adapter) no prueban firma ni impiden reutilización de PID. Faltan registro firmado, verificación mutua por audit token y autorización desde el lanzador. No hay administración en el protocolo. No se encontró escucha TCP en driver/src.

El diagnóstico Swift LocalDebug arranca apagado y usa 127.0.0.1. Sus datos son visibles a otros procesos locales cuando se activa.

La prueba de saturación reprodujo un bloqueo en send con MSG_DONTWAIT en macOS 27.3. Ambos extremos configurados usan además O_NONBLOCK. Un cliente que no consume se desconecta y el lector activo continúa. La prueba limita el tiempo de ejecución y comprueba POLLHUP y reconexión.
