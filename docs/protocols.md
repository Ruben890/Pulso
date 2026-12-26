# GIP USB

```mermaid
sequenceDiagram
participant P as Sesión
participant M as Mando
P->>M: Power START
opt Anuncio interno válido
M->>P: Announce
P->>M: ACK si se solicita
P->>M: START con nueva secuencia
end
M->>P: Input
P->>M: ACK si se solicita
```

Secuencia local por sesión sin cero. ACK refleja el número recibido. La captura permanece pasiva. La máquina admite mensajes cortos del cliente principal. El estado InputActive indica entrada válida. No se interpreta como negociación completa. Identify admite hasta 4096 bytes ordenados con plazo de dos segundos, ACK acumulativo y cierre vacío. La tabla de offsets se valida sin habilitar salidas. Quedan pendientes negociación activa de capacidades, accesorios, LED, keep-alive y verificación PDP. No se aplica un pulso de vibración para inicializar otros modelos. El generador de vibración se prueba con fixtures.

## HID genérico

El inventario nativo contrasta los elementos IOHID con los campos variables del descriptor en colecciones Application Game Pad y Joystick. El parser conserva desplazamientos por Report ID, rangos físicos y lógicos, signo, padding y campos relativos. Límites de 1024 campos, 32 niveles y 65536 bits de entrada por ID. Los arrays selectores, elementos largos y semántica de sensores propietarios quedan fuera. Un campo absoluto Z no implica por sí solo un gatillo. La detección no autoriza reclamar USB.

## Bluetooth y USB HID reconocidos

controllerctl native status expone registryID como texto. Ejecutar controllerctl native test ID para observar una lectura en cinco segundos o native monitor ID hasta desconexión. La selección no depende del inventario libusb y excluye los dispositivos virtuales de Pulso. Se muestra la trama original y, si coincide la longitud, cada usage y valor. El ID pertenece a la conexión actual. No empareja mandos, no envía órdenes Bluetooth y no implementa las extensiones propietarias de Sony, Nintendo o receptores.

Xbox 360 cableado cuenta con codificadores de vibración y LED probados por bytes. No se activan automáticamente ni se aplican a receptores. Se excluyen endpoints de dirección incorrecta o ambiguos. Los descriptores HID se rechazan si dejan rangos locales abiertos o sitúan una salida fuera de colección.

Tras Announce válido y reinicio, la sesión solicita Identify con hasta dos reintentos a los 2 y 6 segundos. Termina los reintentos cuando recibe identificación válida o se desconecta. Las tablas de capacidades entrantes y salientes se delimitan por desplazamiento y cantidad. No habilitan por sí mismas comandos de salida. El modo de captura sigue siendo pasivo.

## Diagnóstico de mandos Sony

Con DualShock 4, DualSense o DualSense Edge, usa `build/controllerctl native status` y luego
`build/controllerctl native monitor ID` con el identificador temporal. Prueba USB y Bluetooth por separado.
En reportes completos, gira cada eje y toca dos puntos del panel. Comprueba gyroRaw, accelerationRaw,
coordenadas y la desaparición de contactos al levantar los dedos. Compara batteryEstimate con el sistema.
Es una estimación por intervalos de carga. Los reportes Bluetooth básicos solo contienen controles.
Los valores de movimiento están en unidades del dispositivo. No compartas la captura sin depurarla.
