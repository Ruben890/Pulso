# Compatibilidad y evidencia

La evidencia se registra por modelo y transporte. Las pruebas de IOHID no acreditan compatibilidad en juegos concretos.

| Dispositivo o aplicación                       | Ruta                                | Estado y límite                                                                                                                   |
| ---------------------------------------------- | ----------------------------------- | --------------------------------------------------------------------------------------------------------------------------------- |
| PowerA 20D6:200C                               | GIP USB                             | Implementación parcial, fixture de 36 bytes y calibración. Hardware pendiente                                                     |
| Xbox Wireless Controller 045E:0B13             | Bluetooth HID                       | Lectura física de cuatro ejes, botones, cruceta de ocho direcciones y ambos gatillos de 0 a 1023. Ajustes locales en Laboratorio. |
| Xbox Series 045E:0B12                          | GIP USB                             | Perfil habilitado, negociación completa pendiente                                                                                 |
| Xbox 360                                       | USB                                 | Parser validado con fixtures. Activación según catálogo                                                                           |
| PDP Afterglow Wave, GameSir, otros Xbox One    | GIP                                 | Inicialización por modelo pendiente                                                                                               |
| 8BitDo y genéricos                             | HID USB o Bluetooth                 | Parser de campos variables validado con fixtures. Detección física pendiente                                                      |
| DualShock 3/4, DualSense, Switch Pro y Joy-Con | HID nativo si macOS los expone      | Observación parcial. Sensores, salidas propietarias y fusión Joy-Con pendientes                                                   |
| Receptores propietarios                        | Radio                               | No compatibles con un transporte propio de Pulso                                                                                  |
| SDL3                                           | Joystick virtual de SDL y adaptador | Aislamiento de entradas y desconexión verificados con 1, 2, 4, 6 y 8 mandos                                                       |
| SDL2 y SDL3 físicos                            | Enumeración                         | Xbox Bluetooth 045E:0B13 con intercambio A/B aceptado por SDL2, SDL3 y la biblioteca SDL3 de Ryujinx en procesos de prueba        |
| GameController, juegos nativos                 | GCController                        | Enumeración sin dispositivos. Reconocimiento pendiente                                                                            |
| IOKit, CoreHID                                 | Publicación virtual                 | CoreHID rechazó la creación en el probe. IOHIDUserDevice con firma autorizada pendiente                                           |
| Steam, Ryujinx, RPCS3, RetroArch y PCSX2       | Según backend de cada aplicación    | Prueba individual pendiente                                                                                                       |
| Navegadores                                    | Gamepad API                         | Pendiente en cada navegador                                                                                                       |

El adaptador libusb solo aplica a programas que admitan cargarlo. La prueba de SDL3 comprueba la entrega de entradas dentro del proceso de prueba. El reconocimiento por macOS y por cada juego se comprueba por separado.

## Comprobaciones de consolidación

macOS 27.3 arm64. Un Microsoft Xbox Wireless Controller 045E:0B13 por Bluetooth LE. Firmware sin identificar. IOHID enumeró una interfaz. La lectura de centro devolvió 93 muestras de cuatro ejes sin escribir preferencias. GameController enumeró uno, SDL2 y SDL3 enumeraron uno cada uno como gamepad. La prueba de creación virtual CoreHID fue rechazada. No se probó una segunda unidad en esta ejecución.

| Familia                          | Evidencia nueva                                        | Sin validar en esta ejecución                                                         |
| -------------------------------- | ------------------------------------------------------ | ------------------------------------------------------------------------------------- |
| Xbox BLE                         | Enumeración y lectura física de ejes                   | Botones, gatillos, cruceta, batería, desconexión, reconexión y vibración desde juegos |
| Sony 054C:05C4, 09CC, 0CE6, 0DF2 | Vectores DS4 y DualSense, incluidos reportes corruptos | Entrada física, sensores, panel táctil y salidas                                      |
| Xbox 360 cableado                | Codificación de LED y motores                          | Transferencia, inicialización y recepción física                                      |
| PowerA 20D6:200C                 | Validación del reporte virtual experimental            | Autorización, vibración y parada física                                               |

Para cada modelo registrar firmware, versión del sistema, interfaz y controles. Repetir con dos unidades del mismo modelo. Asignar radios y mapas distintos, invertir el orden de reconexión y comprobar que cada perfil conserva su unidad. Registrar por separado Steam, Ryujinx, RPCS3, RetroArch, PCSX2 y navegador. En cada consumidor comprobar un único dispositivo por mando, movimiento, neutralidad al desconectar, restauración tras suspensión y ausencia de entradas dobles. Todos estos juegos y Gamepad API quedan pendientes en esta ronda.

## Alcance de las pruebas de protocolo

- Xbox BLE 045E:0B13. Probados el filtro de capacidad de salida, el pulso y el intento de parada ante error mediante pruebas unitarias. El propietario confirmó la vibración física desde el [laboratorio Bluetooth](bluetooth.md). Queda pendiente la vibración solicitada por juegos.
- DualShock 4 y DualSense. El monitor reconoce movimiento, dos contactos y nivel estimado de batería en reportes completos. Falta contrastar los datos en mandos reales por [USB y Bluetooth](protocols.md).
- GIP. El botón Guía conserva los ejes previos y se libera por sesión en las pruebas. Falta comprobar el botón físico y la publicación virtual.
- HID genérico. Los selectores de botones se leen por ID de reporte. El monitor conserva usos por encima de 16. El estado de juego actual representa hasta 16 botones.
