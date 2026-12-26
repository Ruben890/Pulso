# Pulso

Aplicación para macOS que permite identificar, personalizar y probar mandos USB, guardar perfiles locales y compartir la lectura con aplicaciones compatibles.

![Inicio con un PowerA y el perfil Carreras](docs/images/inicio.png)

Las ilustraciones de esta guía muestran las vistas de Pulso con datos de ejemplo. Puedes cambiar el idioma entre español, inglés y el del sistema en **Ajustes**.

## Añadir un mando desde Inicio

![Botón Añadir mando en Inicio](docs/images/sin-mandos.png)

1. Para **usar un mando físico**, conecta el USB. Pulso revisa los dispositivos al iniciar y escucha nuevas conexiones si la detección está activa. Permite las notificaciones de macOS para recibir avisos. Pulso empieza sin mandos añadidos. Abre **Inicio → Añadir mando → Detectados por USB** y pulsa **Añadir** junto al mando. La marca USB se muestra encima del nombre. Puedes editarlo al añadirlo o usar el lápiz en Inicio. Deja el nombre vacío para recuperar el original. Al reconectarlo, Pulso recordará tu elección.
2. Para **diseñar sin conectar**, pulsa **Añadir mando**. Elige Xbox Series u otro modelo, acepta el nombre sugerido o escribe uno único de hasta 100 caracteres y pulsa **Guardar**.
3. Abre el diseño en **Guardados** para cambiar sus colores. Usa la papelera y confirma para quitarlo.

![Formulario para añadir un mando USB o crear un diseño](docs/images/mandos.png)

Los diseños guardados son independientes de las conexiones USB. Para personalizar un mando físico, selecciónalo y pulsa **Personalizar**.

![Cambiar el nombre sin alterar la marca](docs/images/nombre.png)

## Crear, cambiar y eliminar perfiles

1. Selecciona un mando compatible y abre **Configurar borrador** o **Perfiles**.
2. Escribe un nombre de 1 a 40 caracteres. Pulsa **Crear perfil** y confirma para activar la copia de los ajustes actuales.
3. En **Configurar**, ajusta el mapeo y la calibración. Guarda los cambios y abre **Probar**.
4. En **Perfiles**, usa **Usar** para alternar entre configuraciones. La papelera pide confirmación y conserva los ajustes en uso. Para retirar el dispositivo, haz clic derecho en la barra lateral, elige **Quitar de Mis mandos** y confirma. Puedes volver a añadirlo sin perder los perfiles ni la calibración.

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
- `shared/` contiene reglas de compatibilidad USB que no añaden mandos a Inicio. Los perfiles de usuario se administran desde la interfaz.

## Licencia

[GNU GPL v3](LICENSE). La biblioteca libusb conserva su licencia LGPL y se distribuye con su archivo COPYING. json-c conserva su licencia MIT.
