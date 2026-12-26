# Movimiento Nintendo en el laboratorio y en juegos SDL3

## Decisión

El lector HID de Pulso interpreta el informe completo de primera generación sin depender de SDL. La sesión de juego usa el controlador de SDL3 que ya posee el dispositivo. No se crea un segundo mando. La calibración local y la referencia angular del laboratorio permanecen separadas de la calibración del juego.

En Bluetooth de primera generación se solicita una lectura SPI fija de 24 bytes desde `0x6020` al abrir el lector. Se exige el descriptor esperado, el acuse `0x90`, la dirección y la longitud correctas, y escalas plausibles en los seis ejes. Un fallo conserva las escalas nominales. No se admite escribir la memoria ni elegir otra dirección. Cada sesión mantiene su propia calibración.

Se sigue el orden de muestras y las coordenadas del [controlador Switch de SDL](https://github.com/libsdl-org/SDL/blob/c7d312e3b2b3fc5cd68019c9e511631fc4ed1f25/src/joystick/hidapi/SDL_hidapi_switch.c). El lector considera los mandos en vertical. Estima intervalos de 5 ms usando el reloj monótono de recepción y los acorta si llegan ráfagas juntas. Son tiempos reconstruidos. Se conservan las pausas largas para que el filtro de inclinación pueda reiniciarse.

Para un par en soporte rígido, la herramienta de diagnóstico permite promediar las muestras alineadas con una diferencia de recepción máxima de 5 ms. Cada lote se consume una vez. Los dos mandos deben estar fijos y orientados igual. Si se mueven por separado, se elige una mano. En SDL se conserva la lectura lateral original de cada mano y se selecciona la fuente del sensor principal, por defecto la derecha.

## Configuración y límites

En **Probar → IMU**, activa el informe completo y la IMU de un mando Bluetooth de primera generación. Espera la confirmación. **Desactivar IMU** mantiene el informe completo para que sigan disponibles los botones. **Sensores → Calibrar giroscopio** mide el sesgo en reposo. **Recentrar** usa la inclinación actual como referencia.

Elige una aplicación o el perfil predeterminado. Ajusta sensibilidad e inversión de cada eje del giroscopio, suavizado y botones de activación. Los índices 0 a 31 corresponden a botones de joystick SDL. Selecciona solo índices presentes en el mando. Sin selección el giroscopio permanece activo. El acelerómetro conserva la gravedad. Vuelve a abrir el juego mediante **Abrir con Pulso** y activa el movimiento en el emulador.

El perfil se carga al abrir el joystick de SDL. Solo se transforma la ruta de registro HID coincidente o el par inequívoco de Joy-Con. Si el sistema no proporciona esa identidad o el juego usa otra biblioteca, no se garantiza la aplicación del perfil. Los mandos sin sensores mantienen la opción de movimiento por stick. La lectura propia no reenvía eventos a procesos arbitrarios.

El [controlador Switch 2 de SDL](https://github.com/libsdl-org/SDL/blob/main/src/joystick/hidapi/SDL_hidapi_switch2.c) requiere libusb para USB y rechaza la inicialización Bluetooth. Se comprobó la inclusión del controlador en el binario local. No se envían comandos de primera generación a Switch 2.

## Verificación

- `make portable-test` comprueba muestras, sesgo, escalas, orientación, sincronización y rechazo de paquetes.
- `make nintendo-motion-test` comprueba perfiles con ASan y UBSan. Un cliente independiente alimenta los dos sensores de un joystick virtual con un informe de prueba, verifica la consulta de valores, los eventos y sus tiempos y desactiva ambos sensores.
- El cliente también pasó enlazado con la biblioteca de Ryujinx 1.4.25, tanto sola como cargando la de Pulso mediante `SDL3_DYNAMIC_API`. Es una prueba de biblioteca. Quedan por comprobar la IMU física, los perfiles con registros reales y una partida con el emulador.
