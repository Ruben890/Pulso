# Socket local v3

Actualizar juntos controllerctl y el adaptador. Directorio 0700 del UID bajo /tmp. Flujo PLSO, versión 3, tipo de un byte (saludo, crudo, estado o salida), longitud LE16 e ID LE32. Saludo del servidor con máscara lectura 1 o lectura y vibración 3. Estado de 15 bytes seguido por 1 a 1024 bytes originales. Salidas hasta 64 bytes con ID creciente. Hasta 16 clientes. Se corta una escritura que agota el buffer del socket. Una trama incompleta tiene plazo de aproximadamente un segundo.

El lanzador registra hasta 64 rutas de ejecutables por sesión mediante una tubería heredada por controllerctl. Al conectar se comprueban UID, PID, token de auditoría del socket y validez de código con Security.framework. En las sesiones creadas con esa tubería solo los juegos registrados reciben permiso de vibración GIP. Las herramientas del paquete tienen lectura. El cliente verifica ubicación y firma del servidor. Las firmas ad hoc permiten comprobar integridad local pero no certifican el equipo de distribución.

En sesiones de consola sin tubería, la lectura sigue disponible para el mismo UID. PULSO_RUMBLE_PID designa un proceso ya iniciado y se contrasta con su hora de creación y firma. Serve permanece en lectura y conserva el socket aunque pasen más de 15 segundos sin lectores. En sesiones existentes no se transfieren permisos entre lanzadores. No hay órdenes administrativas.

El diagnóstico Swift LocalDebug arranca apagado y usa 127.0.0.1. Sus datos son visibles a otros procesos locales cuando se activa.

La prueba de saturación reprodujo un bloqueo en send con MSG_DONTWAIT en macOS 27.3. Ambos extremos configurados usan además O_NONBLOCK. Un cliente que no consume se desconecta y el lector activo continúa. La prueba limita el tiempo de ejecución y comprueba POLLHUP y reconexión.

En v3 el cliente de salida comienza en 1 y continúa en orden, de UINT32_MAX a 1. Se cierra la conexión ante saltos o comandos inválidos. El lector restablece el tamaño de cabecera entre mensajes y descuenta el tiempo consumido del plazo monotónico.

El lector separa el tamaño esperado de los bytes recibidos. decode comprueba de nuevo cabecera, tipo y longitud, y solo modifica el destino tras validar todos los campos. Al cerrarse la tubería se revocan escritores de juegos registrados. El escritor directo vuelve a comprobar el inicio del proceso. Se limita a una salida cada 10 ms por conexión salvo la primera parada durante vibración.

Para pares internos, Security.framework contrasta la identidad del ejecutable activo con el requisito designado del instalado y exige el mismo equipo de firma que la imagen de Pulso cargada. La firma local sin equipo solo puede coincidir con otra sin equipo. Los juegos registrados se validan por la ruta concedida y su propia firma. Se probó con dos procesos locales, sin certificado de distribución.

El servidor reserva temporalmente la salida al cliente que inició el efecto y envía una parada si ese
cliente se desconecta mientras el efecto está vigente. La envolvente repetitiva de Xbox One de SDL
se convierte en un pulso finito de hasta un segundo. Las repeticiones arbitrarias se rechazan. Un efecto
largo puede acabar antes si el juego no lo renueva. La potencia del perfil escala los cuatro canales.

## Extensión de entrada de 64 botones

El cliente intenta primero el socket `v3-wide` de la sesión. Si no puede abrirlo, intenta `v3`.
Ambas rutas aplican el mismo control de acceso y comparten los límites de clientes y el propietario
de vibración. El estado ampliado usa tipo 5 y 21 bytes, con máscara LE64 y los mismos campos de
cruceta, ejes y gatillos. El socket anterior conserva el tipo 3, la máscara LE16 y los 15 bytes de
estado. El límite del reporte original sigue siendo 1024 bytes. La extensión no cambia la cantidad
de botones del protocolo físico del juego.

## Atajos y compatibilidad de entrada

Los atajos usan la entrada original. En GIP el observador reconstruye Share y Guía a partir de los informes del mando para que el mapeo de salida de un juego no dispare otra regla. Cada observador conserva su propio estado. Las acciones se resuelven en Pulso y el juego admite actualizaciones de perfil mediante el canal local de su sesión.

Se conserva la versión 3 para estos cambios. No se añaden órdenes de ejecución remota, rutas de aplicaciones ni eventos de teclado al socket. Los sensores con marca temporal, las capacidades dinámicas y los efectos avanzados requerirían negociación explícita por tipo, con límites independientes. No deben añadirse al final de una trama de entrada existente, cuyo resto ya pertenece al informe físico.
