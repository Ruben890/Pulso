# Pulso

Aplicación para macOS que permite identificar, personalizar y probar mandos USB, guardar perfiles locales y compartir la lectura con aplicaciones compatibles.

![Inicio con un PowerA y el perfil Carreras](docs/images/inicio.png)

Las ilustraciones de esta guía muestran las vistas de Pulso con datos de ejemplo. Puedes cambiar el idioma entre español, inglés y el del sistema en **Ajustes**.

Pulso solicita el inicio automático al abrirlo por primera vez. Al iniciar sesión se queda en la barra de menús sin abrir ventanas. Haz clic en el mando de la barra de menús para ver el panel en miniatura. Para abrir Inicio, elige **Abrir Pulso**, haz clic derecho en el icono o abre la aplicación desde Spotlight. Para cambiar el arranque automático, usa **Ajustes → Iniciar Pulso al iniciar sesión**. Si macOS requiere aprobación, pulsa **Abrir ítems de inicio** y autoriza Pulso. La detección USB se configura por separado.

## Añadir un mando desde Inicio

![Botón Añadir mando en Inicio](docs/images/sin-mandos.png)

1. Para **usar un mando físico**, conecta el USB. Pulso revisa los dispositivos al iniciar y escucha nuevas conexiones si la detección está activa. Permite las notificaciones de macOS para recibir avisos. Pulso empieza sin mandos añadidos. Abre **Inicio → Añadir mando → Detectados por USB** y pulsa **Añadir** junto al mando. La marca USB se muestra encima del nombre. Puedes editarlo al añadirlo o usar el lápiz en Inicio. Deja el nombre vacío para recuperar el original. Al reconectarlo, Pulso recordará tu elección.
2. Para **diseñar sin conectar**, pulsa **Añadir mando**. Elige Xbox Series u otro modelo, acepta el nombre sugerido o escribe uno único de hasta 100 caracteres y pulsa **Guardar**.
3. Abre el diseño en **Guardados** para cambiar sus colores. Usa la papelera y confirma para quitarlo.

![Formulario para añadir un mando USB o crear un diseño](docs/images/mandos.png)

Los diseños guardados son independientes de las conexiones USB. Para personalizar un mando físico, selecciónalo y pulsa **Personalizar**.

![Cambiar el nombre sin alterar la marca](docs/images/nombre.png)

## Cambiar de mando desde la barra de menús

Con un mando, Pulso muestra una vista grande. Con dos o más, muestra dos columnas y hasta cuatro mandos a la vez. Cada punto verde indica una conexión. El borde azul y la marca identifican el mando que vas a probar o configurar. Seleccionar un mando mantiene conectados los demás.

1. Abre el panel y pulsa la miniatura del mando que quieres revisar. La selección azul se mueve a esa tarjeta.
2. Pulsa **Probar** para revisar sus sticks, botones y gatillos. Al cambiar de mando, Pulso reinicia la prueba del laboratorio.
3. Pulsa **Configurar** para ajustar el mando seleccionado. Guarda los cambios antes de pasar al siguiente. Para cambiar de perfil, entra en **Abrir Pulso → Perfiles** y elige una fila.
4. Repite los pasos con cualquier otro mando. La selección del panel no asigna jugadores. En el juego, elige un mando distinto para cada jugador.

![Selector compacto con dos mandos simulados](docs/images/panel-2.png)

| Cuatro mandos conectados                                          | Seis mandos, con el sexto seleccionado                                  |
| ----------------------------------------------------------------- | ----------------------------------------------------------------------- |
| ![Cuatro mandos con PowerA seleccionado](docs/images/panel-4.png) | ![Últimas dos filas con GameCube seleccionado](docs/images/panel-6.png) |

Las capturas usan mandos simulados. Desplázate por la cuadrícula para acceder a los demás. El contador incluye todos los mandos registrados y conectados. Cada juego determina cuántos jugadores admite.

Para probar el aislamiento de entradas, instala SDL3 con `brew install sdl3` y ejecuta `make virtual-test`. La prueba crea cuatro y luego seis mandos virtuales dentro del proceso de prueba, comprueba los canales de Pulso y desconecta uno en cada grupo. Estos mandos de prueba solo existen durante la ejecución.

## Crear, cambiar y eliminar perfiles

Al añadir un mando USB, Pulso crea y activa un perfil con el mismo nombre. Al reconectarlo se conserva la última selección. Si lo quitas de Inicio y lo vuelves a añadir, se activa el principal. Si renombras el mando, su perfil principal cambia de nombre también. Selecciona el mando, abre **Perfiles** y pulsa la fila que quieras usar. La ventana se cierra y en Inicio aparece el perfil activo de ese mando. Los diseños sin conexión son solo visuales.

1. Para crear otro perfil, selecciona el mando y abre **Perfiles**.
2. Escribe un nombre de 1 a 40 caracteres. Pulsa **Crear perfil** y confirma para activar la copia de los ajustes actuales.
3. En **Configurar**, ajusta el mapeo y la calibración. Guarda los cambios y abre **Probar**.
4. El candado identifica el perfil principal. Puedes editarlo y calibrarlo. Pulso protege siempre el principal y el último perfil disponible.
5. Para borrar un perfil adicional, pulsa su papelera en **Perfiles** y confirma con **OK**. Si estaba activo, se recuperan los ajustes del principal.

Para eliminar el mando junto con todos sus perfiles y su calibración, pulsa **Eliminar mando** en Inicio y confirma. Pulso envía los archivos a la Papelera. Para conservar los datos, haz clic derecho en la barra lateral, elige **Quitar de Mis mandos** y confirma. Puedes volver a añadirlo sin perder los perfiles ni la calibración.

![Perfiles del mando](docs/images/perfiles.png)

Pulso guarda los perfiles del dispositivo en `~/Library/Application Support/UDC/` y los diseños en las preferencias locales. Los mandos sin protocolo de escritura compatible solo admiten personalización visual.

![Configuración del mando](docs/images/configurar.png)

## Probar y calibrar

Deja los sticks sueltos al medir el centro. En la calibración manual, gira cada stick por el borde y vuelve al centro. La zona muerta descarta pequeños movimientos involuntarios. Prueba cada gatillo por separado y luego ambos. Comprueba los botones y las cuatro direcciones de la cruceta.

![Laboratorio de mandos](docs/images/laboratorio.png)

El laboratorio distingue la entrada USB en naranja y la salida corregida en verde. Comprueba que al mover solo el izquierdo la salida derecha siga centrada. El intervalo entre reportes puede aumentar en reposo y no mide la latencia del juego. La depuración TCP es opcional y local, con puerto inicial 48731. Desactívala al terminar.

En **Gatillos…** elige la sensibilidad de cada lado, prueba ambos por separado y pulsa **Guardar en el perfil**.

![Sensibilidad de los gatillos](docs/images/gatillos.png)

## Personalización y temas

| Soldado en Xbox One                             | Soldado en Xbox Series                                    |
| ----------------------------------------------- | --------------------------------------------------------- |
| ![Soldado en Xbox One](docs/images/soldado.png) | ![Soldado en Xbox Series](docs/images/soldado-series.png) |

![Selector de modelos y temas](docs/images/temas.png)

Selecciona **Personalizar**, cambia de vista y elige los colores de carcasa y agarres o un tema incluido. Hay acabados de cristal, camuflaje azul, verde y Guardia, entre otros.

| Orbital                                    | 8 bits                                      | Sombra                                           |
| ------------------------------------------ | ------------------------------------------- | ------------------------------------------------ |
| ![Armadura verde](docs/images/orbital.png) | ![Plataformas retro](docs/images/pixel.png) | ![Capucha blanca y roja](docs/images/sombra.png) |

1. Descarga [Aurora](docs/themes/aurora.json). Puedes duplicarlo y cambiar su nombre y colores.
2. Abre **Personalizar → Temas → Importar tema…** y selecciona el JSON de hasta 16 KiB.
3. Comprueba la vista frontal, superior, trasera y lateral. Los cambios de apariencia se guardan automáticamente.

Usa `version` 1, `name` de 1 a 36 caracteres, colores `shell`, `grip` y `accent` en formato `#RRGGBB`, y `opacity` de 25 a 100. Para `pattern` elige `solid`, `camo`, `armor`, `pixels`, `chevron`, `stripes` o `glass`.

## Compartir con otras aplicaciones

En **Inicio → Aplicaciones → Añadir aplicación** elige una app abierta o búscala en disco. Guarda tu partida si la app ya estaba abierta, ciérrala y ábrela desde Pulso para cargar el adaptador. Una vez cargado, puedes abrir el laboratorio mientras la app sigue funcionando. Si otro proceso ocupa el USB en exclusiva, libera el mando antes de iniciar la sesión compartida.

El control por aplicación requiere que el programa admita la carga de libusb compatible. El lector de Pulso distribuye los reportes mediante un socket local. La publicación HID para todo el sistema requiere un adaptador firmado con la autorización correspondiente de Apple. Mantén SIP activo.

En **Ajustes → Adaptador**, pulsa **Volver a comprobar** para verificar la firma. La hora de la última comprobación se actualiza al terminar. Si aparece **Firma local sin permiso HID**, puedes usar el control por aplicación con programas compatibles mientras obtienes el permiso de Apple.

El PowerA USB `20D6:200C` es el dispositivo de prueba. Para Xbox Series X|S por cable se incluye la identidad `045E:0B12` del [controlador xpad de Linux](https://github.com/torvalds/linux/blob/master/drivers/input/joystick/xpad.c). Su funcionamiento físico queda por validar. Otros modelos o conexiones Bluetooth pueden usar identificadores y protocolos distintos.

## Compilar y probar en macOS

Usa un Mac Apple Silicon con Xcode, sus herramientas de línea de comandos y Homebrew. Conserva las bibliotecas de Homebrew instaladas para ejecutar la aplicación.

```sh
brew install libusb json-c
make -j4 pulso test BREW="$(brew --prefix)"
open build/preview.noindex/Pulso.app
```

La primera compilación descarga y verifica libusb. El [flujo de GitHub Actions](.github/workflows/macos.yml) compila, ejecuta pruebas, verifica la firma local y publica un ZIP con versión, compilación, arquitectura y suma SHA-256. Puedes iniciarlo desde **Actions → Pulso para macOS → Run workflow** o al subir una etiqueta que comience por `v`. Es una compilación de desarrollo con firma ad hoc, sin notarización.

- `ui/` contiene la interfaz SwiftUI, recursos e idiomas.
- `driver/` contiene el lector, la corrección de entradas, la distribución local y los adaptadores.
- `shared/compatibility/` identifica el hardware por fabricante y producto USB. Las reglas incluidas permiten al controlador validar el protocolo y elegir valores iniciales. No registran mandos en Inicio. Crea los perfiles en **Inicio → Añadir mando** y administra cada uno desde **Perfiles**. No hace falta editar archivos del proyecto.

## Licencia

[GNU GPL v3](LICENSE). La biblioteca libusb conserva su licencia LGPL y se distribuye con su archivo COPYING. json-c conserva su licencia MIT.
