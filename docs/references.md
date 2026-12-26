# Referencias inspeccionadas

| Fuente                                                                                                                | Revisión                                 | Licencia inspeccionada                                | Uso                                   |
| --------------------------------------------------------------------------------------------------------------------- | ---------------------------------------- | ----------------------------------------------------- | ------------------------------------- |
| [OpenJoystickDriver](https://gitlab.com/xte/openjoystickdriver/OpenJoystickDriver)                                    | ada0ff1d2ddcd72ca566f118eba296dc2d45f169 | MIT OR Apache-2.0                                     | Perfiles HID, extensión y transporte  |
| [gip-pad](https://github.com/patodois/gip-pad)                                                                        | 690f8eaad1789474fa404e3257c0d11a00eed03a | MIT / Apache-2.0                                      | Startup, ACK y transporte             |
| [xpad](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/drivers/input/joystick/xpad.c) | a79543c10b2022bbe6bc557a4c2f945f3b959e9e | GPL-2.0-or-later (SPDX del archivo)                   | Variantes de inicialización           |
| [SDL](https://github.com/libsdl-org/SDL)                                                                              | c7d312e3b2b3fc5cd68019c9e511631fc4ed1f25 | Zlib                                                  | HIDAPI por familia                    |
| [xone](https://github.com/medusalix/xone)                                                                             | 3484f603484782dd7551c64e5a33fc602b127051 | GPL v2 en LICENSE, GPL-2.0-or-later en bus/protocol.c | Identificación y mensajes segmentados |

[Documentación de OJD](https://openjoystickdriver.net/docs/). El clon de https://github.com/Qrealab/OpenJoystickDriver devolvió Repository not found. No se atribuye licencia ni revisión a ese espejo.

## Transporte Bluetooth

| Fuente                                                          | Revisión                                 | Licencia                                     | Comparación con Pulso                                                                                                                          |
| --------------------------------------------------------------- | ---------------------------------------- | -------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------- |
| [HIDAPI](https://github.com/libusb/hidapi)                      | 2df47a9c5eb9e8d2ebd39aa2db9a64591eb2fff3 | GPLv3, BSD u original a elección             | mac/hid.c usa IOHID, identifica Bluetooth y registra retiradas. Pulso ya usa las mismas interfaces públicas y evita una dependencia adicional. |
| [xpadneo](https://github.com/atar-axis/xpadneo)                 | b4af7636ed62c952e8ac1c7e224cc57709afc01c | GPL-2.0-only en el módulo                    | hid-xpadneo/src/xpadneo/core.c diferencia motores y variantes. No trasladar lógica Linux ni inferir vibración de un VID.                       |
| [JoyShockLibrary](https://github.com/JibbSmart/JoyShockLibrary) | 023dfb6f83d27134bf0cb0be085bfab4a251ffa5 | MIT                                          | JoyShockLibrary/JoyShock.cpp mantiene acumuladores de movimiento. Reservar calibración y unidades por sensor.                                  |
| [Bluepad32](https://github.com/ricardoquesada/bluepad32)        | d49ff7afb30ea29317d913b1fdea4434515cfe6e | Apache-2.0, pila externa con licencia propia | src/components/bluepad32/bt/uni_bt_le.c gestiona HIDS por eventos. En macOS la pila y el emparejamiento pertenecen al sistema.                 |

En las revisiones anteriores de OJD y SDL se contrastaron BluetoothControllerDisconnector.swift, Switch2BluetoothLECentral.swift y los controladores HIDAPI de PS4, PS5, Switch y Xbox One. Las diferencias entre tipos de reporte y transporte impiden reutilizar la inicialización GIP por cable en un mando BLE. La desconexión Classic se limita a dispositivos de clase mando. La ruta nativa tiene prioridad sobre un acceso GATT adicional.

## Revisión de consolidación

Se consultaron de nuevo las copias locales de VirtualHIDProfile.swift de OpenJoystickDriver, xpad.c, bus/protocol.c de xone, startup.rs de gip-pad y el HIDAPI de SDL para Xbox, PS4 y PS5. Se contrastaron la retirada de dispositivos en HIDAPI para Mac, la gestión de vibración de xpadneo y Bluepad32 y las salidas Sony en JoyShockLibrary. No se importaron sus implementaciones. Se revisó IOHIDUserDevice.h del SDK instalado para el callback de salida antes de activar el dispositivo. Véase la [decisión sobre publicación](adr/0002-publicacion-en-espacio-de-usuario.md).
