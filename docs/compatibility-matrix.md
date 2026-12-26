# Compatibilidad y evidencia

La evidencia se registra por modelo y transporte. Las pruebas de IOHID no acreditan compatibilidad en juegos concretos.

| Dispositivo o aplicación                       | Ruta                                | Estado y límite                                                                                                                                                    |
| ---------------------------------------------- | ----------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| PowerA 20D6:200C                               | GIP USB                             | Entrada y calibración con fixture de 36 bytes. El propietario confirmó la vibración por USB                                                                        |
| Xbox Wireless Controller 045E:0B13             | Bluetooth HID                       | Lectura física de cuatro ejes, botones, cruceta de ocho direcciones y ambos gatillos de 0 a 1023. Ajustes locales en Laboratorio.                                  |
| Xbox Series 045E:0B12                          | GIP USB                             | Perfil habilitado, negociación completa pendiente                                                                                                                  |
| Xbox 360                                       | USB                                 | Parser validado con fixtures. Activación según catálogo                                                                                                            |
| PDP Afterglow Wave, GameSir, otros Xbox One    | GIP                                 | Inicialización por modelo pendiente                                                                                                                                |
| 8BitDo y genéricos                             | HID USB o Bluetooth                 | Parser de campos variables validado con fixtures. Detección física pendiente                                                                                       |
| DualShock 3/4, DualSense, Switch Pro y Joy-Con | HID nativo si macOS los expone      | Sensores parciales y agrupación Joy-Con mediante SDL. Falta prueba física                                                                                          |
| Receptores propietarios                        | Radio                               | No compatibles con un transporte propio de Pulso                                                                                                                   |
| SDL3                                           | Joystick virtual de SDL y adaptador | Aislamiento de entradas y desconexión verificados con 1, 2, 4, 6, 8 y 16 mandos                                                                                    |
| SDL2 y SDL3 físicos                            | Enumeración                         | Xbox Bluetooth 045E:0B13 con intercambio A/B aceptado por SDL2, SDL3 y la biblioteca SDL3 de Ryujinx en procesos de prueba                                         |
| GameController, juegos nativos                 | GCController                        | Xbox Series USB con lectura de sticks y botones confirmada en el laboratorio. Pendiente por juego.                                                                 |
| IOKit, CoreHID                                 | Publicación virtual                 | CoreHID rechazó la creación en el probe. IOHIDUserDevice con firma autorizada pendiente                                                                            |
| Steam, RPCS3, RetroArch y PCSX2                | Según backend de cada aplicación    | Prueba individual pendiente                                                                                                                                        |
| Ryujinx 1.4.25 arm64                           | SDL3 incluida en la aplicación      | Enlace directo en proceso de prueba con 18 500 informes de 1 a 16 mandos virtuales. Pasaron aislamiento y desconexión. Atajos y entrada en una partida pendientes. |
| Navegadores                                    | Gamepad API                         | Pendiente en cada navegador                                                                                                                                        |

El adaptador libusb solo aplica a programas que admitan cargarlo. La prueba de SDL3 comprueba la entrega de entradas dentro del proceso de prueba. El reconocimiento por macOS y por cada juego se comprueba por separado.

## Comprobaciones de consolidación

macOS 27.3 arm64. Un Microsoft Xbox Wireless Controller 045E:0B13 por Bluetooth LE. Firmware sin identificar. IOHID enumeró una interfaz. La lectura de centro devolvió 93 muestras de cuatro ejes sin escribir preferencias. GameController enumeró uno, SDL2 y SDL3 enumeraron uno cada uno como gamepad. La prueba de creación virtual CoreHID fue rechazada. No se probó una segunda unidad en esta ejecución.

| Familia                          | Evidencia nueva                                        | Sin validar en esta ejecución                    |
| -------------------------------- | ------------------------------------------------------ | ------------------------------------------------ |
| Xbox BLE                         | Lectura de ejes y batería. Reconexión con USB          | Gatillos, cruceta y vibración desde juegos       |
| Sony 054C:05C4, 09CC, 0CE6, 0DF2 | Vectores DS4 y DualSense, incluidos reportes corruptos | Entrada física, sensores, panel táctil y salidas |
| Xbox 360 cableado                | Codificación de LED y motores                          | Transferencia, inicialización y recepción física |
| PowerA 20D6:200C                 | Reporte virtual experimental y vibración USB directa   | Autorización virtual y vibración desde juegos    |

Para cada modelo registrar firmware, versión del sistema, interfaz y controles. Repetir con dos unidades del mismo modelo. Asignar radios y mapas distintos, invertir el orden de reconexión y comprobar que cada perfil conserva su unidad. Registrar por separado Steam, Ryujinx, RPCS3, RetroArch, PCSX2 y navegador. En cada consumidor comprobar un único dispositivo por mando, movimiento, neutralidad al desconectar, restauración tras suspensión y ausencia de entradas dobles. Todos estos juegos y Gamepad API quedan pendientes en esta ronda.

## Alcance de las pruebas de protocolo

- Xbox BLE 045E:0B13. Probados el filtro de capacidad de salida, el pulso y el intento de parada ante error mediante pruebas unitarias. El propietario confirmó la vibración física desde el [laboratorio Bluetooth](bluetooth.md). Queda pendiente la vibración solicitada por juegos.
- DualShock 4 y DualSense. El monitor reconoce movimiento, dos contactos y nivel estimado de batería en reportes completos. Falta contrastar los datos en mandos reales por [USB y Bluetooth](protocols.md).
- GIP. El botón Guía conserva los ejes previos y se libera por sesión en las pruebas. Falta comprobar el botón físico y la publicación virtual.
- HID genérico. Los selectores de botones se leen por ID de reporte. El monitor conserva usos por encima de 16. El estado interno conserva hasta 64 botones. El IPC v3 clásico publica 16 y su extensión admite 64.

## Vibración por transporte

| Familia                                            | USB                                         | Bluetooth Classic y BLE                                                             | Receptor                                                   | Evidencia del laboratorio                                                 | Juegos                        |
| -------------------------------------------------- | ------------------------------------------- | ----------------------------------------------------------------------------------- | ---------------------------------------------------------- | ------------------------------------------------------------------------- | ----------------------------- |
| Xbox Series 045E:0B13                              | Evaluar por interfaz                        | Reporte 3 de 64 bits de datos                                                       | Sin validar                                                | Pulso de cuerpo confirmado por el propietario en BLE. Gatillos pendientes | Pendiente                     |
| Xbox One S, Elite 2                                | SDL3 si identifica la interfaz              | Variantes Microsoft 02E0, 02FD, 0B05, 0B20 y 0B22 con el mismo descriptor de salida | Sin validar                                                | Filtro de variantes y codificador probados en software                    | Pendiente                     |
| Xbox One, Elite 1, 360                             | SDL3 condicionado al controlador disponible | Sin ruta directa                                                                    | Xbox 360 · entrada, batería, LED y pulso por ranura en CLI | Pendiente                                                                 | Pendiente                     |
| PowerA 20D6:200C                                   | GIP directo y adaptador                     | Sin validar                                                                         | Sin validar                                                | Doble pulso confirmado físicamente por USB                                | Protocolo probado en software |
| DualShock 3                                        | SDL3 condicional                            | Según disponibilidad de SDL3                                                        | Sin validar                                                | Decodificación de entrada                                                 | Pendiente                     |
| DualShock 4, DualSense y Edge                      | SDL3 o salida directa según descriptor      | SDL3 o salida directa con CRC en el enlace compatible                               | Sin validar                                                | Pruebas de trama, CRC y parada. Falta hardware                            | Pendiente                     |
| Switch Pro y Joy-Con                               | SDL3 condicional                            | SDL3 condicional por unidad                                                         | Sin validar                                                | Pendiente. Sin controles HD específicos                                   | Pendiente                     |
| GameSir, Logitech, 8BitDo, PDP, PowerA y otros HID | SDL3 condicional                            | SDL3 condicional                                                                    | Solo interfaz HID individual                               | Pendiente por variante                                                    | Pendiente                     |

SDL3 condicional requiere coincidencia única de la ruta HID con el registro de macOS y capacidad
de vibración o de gatillos declarada por el controlador de SDL. Los canales de baja y alta frecuencia
pueden compartir un motor físico. La prueba automatizada utiliza dos mandos virtuales SDL3 y verifica
aislamiento, intensidades, cancelación y parada. No demuestra el funcionamiento físico de un modelo.
Una aplicación que usa su propia SDL controla sus efectos. La prueba del laboratorio no intercepta esos juegos.

## Recuperación USB

Pulso usa transferencias de interrupción asíncronas para entrada y salida. Ante una cancelación sin
respuesta, conserva el búfer, el contexto y el dispositivo hasta recibir la devolución de libusb.
Después de 150 ms de gracia, la sesión puede salir. Hay un límite de 128 transferencias simultáneas
por proceso, incluidas las que siguen esperando devolución. Si el sistema nunca responde, puede
ser necesario reiniciar el proceso. En el laboratorio compartido, Guía conserva los últimos ejes.

## Botones HID

El lector genérico y el laboratorio admiten los usos de botón del 1 al 64, incluso cuando llegan
en reportes diferentes. La línea de laboratorio conserva sus 15 campos originales y añade el sufijo
`2 máscaraAltaOriginal máscaraAltaCalibrada` cuando hay botones superiores al 16 activos. Las máscaras
altas contienen hasta 48 bits. Los perfiles conservan su formato. El dispositivo virtual y el IPC clásico
envían los 16 bits inferiores. Los clientes con v3-wide reciben los 64 bits.

## Sensores en el laboratorio

| Familia              | Reporte                                 | Lecturas                                                                      |
| -------------------- | --------------------------------------- | ----------------------------------------------------------------------------- |
| DualShock 4          | USB 1 de 64 bytes, Bluetooth 17 con CRC | Giroscopio, aceleración, hasta dos contactos y batería                        |
| DualSense y Edge     | USB 1 de 64 bytes, Bluetooth 49 con CRC | Giroscopio, aceleración, hasta dos contactos y batería                        |
| Switch Pro y Joy-Con | Bluetooth 48 en decimal                 | Última muestra del grupo de tres y batería. Orientación vertical para Joy-Con |

En **Probar**, abre **Sensores** cuando haya reportes extendidos. Las unidades son grados por segundo
y múltiplos de la gravedad. La inclinación combina la velocidad angular y la gravedad con un filtro
complementario. Una pausa superior a 100 ms reinicia la referencia. Se aplica una corrección lenta del sesgo en reposo. En Nintendo Bluetooth de primera generación se intenta leer la calibración de fábrica antes de usar las escalas nominales. Un reporte Nintendo puede contener ceros con la IMU apagada.
La recepción de reportes no confirma que el sensor esté activo. Pendiente de validación física.

### Prueba de salida directa

El PowerA 20D6:200C por USB y el Xbox 045E:0B13 por Bluetooth aceptaron por separado la orden
de 150 ms al 25 % y 20 % y su parada con el controlador 1.2.17. El propietario confirmó en ambos
mandos dos pulsos de 300 ms al 35 % y 30 % con una pausa de 100 ms. Primero se probó el PowerA y
tres segundos después el Xbox. La prueba usó la herramienta de Pulso y firmware sin identificar.
No se ha verificado la respuesta táctil de gatillos ni de juegos. Para probar GIP por USB, detén primero la lectura
del laboratorio y cierra cualquier juego que esté usando la interfaz. El controlador verifica
la sesión, el perfil habilitado, el protocolo y los endpoints antes de reclamar la interfaz.

El codificador USB admite además motores de gatillos en 045E:0B12 y la trama de cuerpo de
Xbox 360 045E:028E. Este último exige un perfil autorizado que no se distribuye por defecto.
Ambos requieren validación física.

## Receptores USB

| Familia                                           | Ruta                                                               | Evidencia                                                                                                   |
| ------------------------------------------------- | ------------------------------------------------------------------ | ----------------------------------------------------------------------------------------------------------- |
| Microsoft 045E:0719, 0291, 02A9                   | Interfaz FF/5D/81 con par de endpoints de interrupción por jugador | Presencia, capacidad de vibración declarada, entrada y desconexión en pruebas de protocolo. Falta hardware. |
| Xbox Wireless Adapter                             | Protocolo de radio distinto del receptor 360                       | Sin inicialización ni emparejamiento implementados                                                          |
| Logitech, GameSir, 8BitDo, PowerA y otros 2,4 GHz | Enumeración HID si el receptor expone un mando estándar            | Sin deducir jugadores ni comandos propietarios de la marca                                                  |

Para la prueba del receptor 360, consulta `controllerctl devices --all --json`. Usa el número
`receiverSlot` de la interfaz y los campos `connection` e `id` del receptor con
`controllerctl receiver-lab SLOT CONNECTION --device ID`. La prueba dura hasta 30 segundos, consulta
presencia y capacidades en ese puerto y devuelve entradas de laboratorio. No publica mandos ni
activa vibración. Se pueden abrir procesos separados por ranura. El perfil corresponde a la ranura del receptor y puede cambiar de jugador tras reconectar. El diagnóstico informa de la conexión, la desconexión y la batería inicial y sus cambios. El laboratorio recarga el perfil por ranura en segundo plano y aplica los cambios al siguiente informe de entrada tras la recarga. Para identificar al jugador, usa `controllerctl receiver-led SLOT CONNECTION --device ID`. Para solicitar un único pulso de 150 ms, usa `controllerctl receiver-pulse SLOT CONNECTION --device ID`. Exige que el receptor declare vibración. Los comandos se validaron con paquetes de prueba. La respuesta física y la publicación de mandos por jugador siguen pendientes.
La implementación se basa en SDL3, archivos SDL_hidapi_xbox360w.c y usb_ids.h de la revisión fijada.

## Lectura avanzada

DualShock 3 054C:0268 reconoce el reporte 1 de 49 bytes con botones, sticks y gatillos analógicos.
No se envía una orden para activar ese modo. En los reportes completos de Sony se conservan los
botones de sistema y panel táctil. Los reportes DualSense incluyen micrófono y los bits de función
y palancas usados por Edge. Si hay un segundo contacto se agregan sus dos coordenadas al final de la
muestra. Las pruebas cubren la decodificación y el contrato del laboratorio. Falta validación física.

Para Nintendo, Pulso descarta respuestas anteriores a la ventana y rechaza la repetición de cualquier
tick observado para el mismo subcomando durante el drenaje. El ACK no incluye el número de secuencia
del emisor. Un ACK tardío nunca visto puede resultar indistinguible de uno actual. Un tick repetido
también puede causar un tiempo de espera. Pulso no reenvía el comando automáticamente.

### Salida de Sony

La salida directa reconoce los formatos de DualShock 4 (05C4 y 09CC), DualSense (0CE6) y Edge (0DF2) de Sony 054C. Comprueba los tamaños del descriptor de entrada y salida. En USB emplea los reportes 05 y 02 respectivamente. En Bluetooth usa 11 y 31 en hexadecimal, 78 bytes y CRC de salida con prefijo A2. El alcance es vibración convencional. En una ruta independiente, el laboratorio permite probar durante 750 ms la luz que expone GameController y una resistencia limitada en los gatillos DualSense inicialmente inactivos. Falta la validación en hardware. Referencias de protocolo en SDL3, archivos SDL_hidapi_ps4.c y SDL_hidapi_ps5.c de la revisión fijada.

## Cambio de transporte y agrupación

El propietario comprobó sticks y botones con Xbox Series X|S 045E:0B12 mediante GameController en USB. Confirmó que se reanuda la prueba del laboratorio al pasar a 045E:0B13 por Bluetooth y al volver al cable. Se validó la correspondencia de serie entre ambas rutas. La deduplicación de inventarios superpuestos se prueba por separado con dos unidades iguales. Falta validar el cambio durante una partida.

Con un único Joy-Con izquierdo y uno derecho, el lanzador permite solicitar a SDL que los combine o los mantenga separados. Esta preferencia se aplica al iniciar la aplicación compatible. El ayudante de vibración los abre individualmente. Falta comprobar ambas rutas con mandos físicos.

## [Movimiento Nintendo](adr/0004-movimiento-nintendo.md)

| Mando                       | Transporte | Lector de Pulso                                 | Juegos SDL3                                       | Validación física |
| --------------------------- | ---------- | ----------------------------------------------- | ------------------------------------------------- | ----------------- |
| Switch Pro                  | Bluetooth  | Tres muestras, lectura de fábrica y activación  | Sensor nativo y perfil por registro               | Pendiente         |
| Switch Pro                  | USB        | Informe 0x30 si está disponible, escala nominal | Controlador SDL                                   | Pendiente         |
| Joy-Con izquierdo y derecho | Bluetooth  | Individual, par y promedio rígido por CLI       | Separados o combinados con selección de mano      | Pendiente         |
| Switch 2 Pro y Joy-Con 2    | USB        | Sin comandos propios                            | Controlador SDL3 con libusb, sujeto a enumeración | Pendiente         |
| Switch 2 Pro y Joy-Con 2    | Bluetooth  | Sin protocolo validado                          | Inicialización rechazada por SDL3                 | Sin soporte       |

## Movimiento por DSU

| Ruta                    | Evidencia disponible                                                  | Pendiente                                               |
| ----------------------- | --------------------------------------------------------------------- | ------------------------------------------------------- |
| Stick y gestos          | Pruebas de rotación, gravedad y recentrado en el núcleo de Pulso      | Sensibilidad y orientación en cada juego                |
| Sensor físico e híbrido | Procesamiento de muestras de prueba                                   | Contrastar la salida con cada mando físico              |
| Servidor local          | Cliente de prueba por UDP, comprobación de CRC y aislamiento de slots | Recepción en emuladores y partidas con varios jugadores |

La [guía de movimiento](motion-dsu.md) explica cómo comprobar cada etapa. Para reproducir la prueba de red local en macOS, ejecuta `make dsu-test`.
