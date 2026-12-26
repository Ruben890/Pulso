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
| SDL2 y SDL3 físicos                            | Enumeración                         | Probes ejecutados sin dispositivos                                                                                                |
| GameController, juegos nativos                 | GCController                        | Enumeración sin dispositivos. Reconocimiento pendiente                                                                            |
| IOKit, CoreHID                                 | Publicación virtual                 | CoreHID rechazó la creación en el probe. IOHIDUserDevice con firma autorizada pendiente                                           |
| Steam, Ryujinx, RPCS3, RetroArch y PCSX2       | Según backend de cada aplicación    | Prueba individual pendiente                                                                                                       |
| Navegadores                                    | Gamepad API                         | Pendiente en cada navegador                                                                                                       |

El adaptador libusb solo aplica a programas que admitan cargarlo. La prueba de SDL3 comprueba la entrega de entradas dentro del proceso de prueba. El reconocimiento por macOS y por cada juego se comprueba por separado.
