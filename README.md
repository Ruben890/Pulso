# Pulso

Pulso te permite configurar mandos USB y Bluetooth en macOS y usarlos con aplicaciones compatibles. Puedes cambiar de mando desde la barra de menús, guardar un perfil para cada juego y comprobar en el laboratorio cómo responde cada control antes y después de la calibración.

![Inicio con un PowerA y el perfil Carreras](docs/images/inicio.png)

## Primeros pasos

1. Conecta el mando y abre **Inicio → Mis mandos**.
2. Por USB, pulsa **Añadir**. Los mandos Bluetooth conectados se incorporan automáticamente.
3. En **Probar**, mueve los sticks, aprieta los gatillos y comprueba los botones. Si necesitas ajustar la respuesta, abre **Configurar**.
4. Para compartir la lectura, [abre el juego desde Pulso](#compartir-con-otras-aplicaciones).

Al iniciar sesión, Pulso puede quedarse en la barra de menús sin abrir ventanas. Haz clic en el icono del mando para ver el panel compacto. Con varios mandos, cada fila indica la conexión y, cuando está disponible, la batería. Selecciona una fila para probar o configurar ese mando. Para volver a Inicio, elige **Abrir Pulso**, haz clic derecho en el icono o abre la aplicación desde Spotlight.

En **Ajustes** puedes elegir español, inglés o el idioma del sistema. Pulso solicita el inicio automático la primera vez que se abre. Para cambiarlo, usa **Iniciar Pulso al iniciar sesión**. Si macOS solicita autorización, pulsa **Abrir ítems de inicio**. La detección USB se configura por separado.

## Conectar un mando Bluetooth

En **Inicio → Mis mandos** verás también los mandos enlazados que macOS identifica como **Sin conexión**. Para buscar uno nuevo abre **Añadir mando → Buscar por Bluetooth**. Si ya está conectado, selecciónalo para probarlo o personalizarlo. Para encontrar otro, activa Bluetooth, pon el mando en modo de emparejamiento y pulsa **Buscar**.

Consulta [cómo conectar, desconectar y desvincular mandos Bluetooth](docs/bluetooth.md).

## Añadir un mando desde Inicio

![Botón Añadir mando en Inicio](docs/images/sin-mandos.png)

### Conectar y nombrar un mando

Pulso revisa los dispositivos al abrirse. Si activas la detección USB, también reconoce nuevas conexiones mientras está en la barra de menús. Permite las notificaciones de macOS si quieres recibir avisos.

En **Mandos conectados**, la marca aparece encima del nombre. Puedes ponerle un nombre al añadirlo o cambiarlo después con el lápiz de Inicio. Deja el campo vacío para recuperar el original. Pulso recuerda tu elección cuando vuelves a conectar el mando.

### Guardar un diseño sin conectar el mando

En **Añadir mando**, elige Xbox Series u otro modelo. Acepta el nombre sugerido o escribe uno único de hasta 100 caracteres y pulsa **Guardar**. Abre el diseño en **Guardados** para cambiar los colores. Para eliminarlo, pulsa la papelera y confirma.

![Formulario para añadir un mando USB o crear un diseño](docs/images/mandos.png)

Los diseños guardados son independientes de las conexiones USB. Para personalizar un mando físico, selecciónalo y pulsa **Personalizar**.

![Cambiar el nombre sin alterar la marca](docs/images/nombre.png)

## Cambiar de mando desde la barra de menús

Con un mando, Pulso muestra una vista grande. Con dos o más, muestra dos columnas y hasta cuatro mandos a la vez. Cada punto verde indica una conexión. El borde azul y la marca identifican el mando que vas a probar o configurar. Seleccionar un mando mantiene conectados los demás.

1. Abre el panel y pulsa la miniatura del mando que quieres revisar. La selección azul se mueve a esa tarjeta.
2. Pulsa **Probar** para revisar sus sticks, botones y gatillos. Al cambiar de mando, Pulso reinicia la prueba del laboratorio.
3. Pulsa **Configurar** para ajustar el mando seleccionado. Guarda los cambios antes de pasar al siguiente. Para cambiar de perfil, entra en **Abrir Pulso → Perfiles** y elige una fila.
4. Repite los pasos con cualquier otro mando. La selección del panel no asigna jugadores. En el juego, elige un mando distinto para cada jugador.

![Selector de dos mandos en la barra de menús](docs/images/panel-2.png)

| Cuatro mandos conectados                                          | Seis mandos, con el sexto seleccionado                                  |
| ----------------------------------------------------------------- | ----------------------------------------------------------------------- |
| ![Cuatro mandos con PowerA seleccionado](docs/images/panel-4.png) | ![Últimas dos filas con GameCube seleccionado](docs/images/panel-6.png) |

Si tienes más de cuatro mandos, desplázate por la cuadrícula para ver el resto. El contador incluye todos los mandos registrados y conectados. Cada juego determina cuántos jugadores admite.

## Crear, cambiar y eliminar perfiles

Al añadir un mando USB, Pulso crea y activa un perfil con el mismo nombre. Al reconectarlo se conserva la última selección. Si lo quitas de Inicio y lo vuelves a añadir, se activa el principal. Si renombras el mando, su perfil principal cambia de nombre también. Selecciona el mando, abre **Perfiles** y pulsa la fila que quieras usar. La ventana se cierra y en Inicio aparece el perfil activo de ese mando. Los diseños sin conexión son solo visuales.

1. Para crear otro perfil, selecciona el mando y abre **Perfiles**.
2. Escribe un nombre de 1 a 40 caracteres. Pulsa **Crear perfil** y confirma para activar la copia de los ajustes actuales.
3. En **Configurar**, ajusta el mapeo y la calibración. Guarda los cambios y abre **Probar**.
4. El candado identifica el perfil principal. Puedes editarlo y calibrarlo. Pulso protege siempre el principal y el último perfil disponible.
5. Para borrar un perfil adicional, pulsa su papelera en **Perfiles** y confirma con **OK**. Si estaba activo, se recuperan los ajustes del principal.

Para eliminar el mando junto con todos sus perfiles y su calibración, pulsa **Eliminar mando** en Inicio y confirma. Pulso envía los archivos a la Papelera. Para conservar los datos de un mando USB, haz clic derecho en la barra lateral, elige **Quitar de Mis mandos** y confirma. Puedes volver a añadirlo sin perder los perfiles ni la calibración.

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

El nombre de la ventana de personalización identifica el mando seleccionado. El color se guarda automáticamente por mando. Si editaste el diseño cuando la ventana decía **Sin mandos**, puedes usar **Recuperar diseño anterior** en el modelo correspondiente.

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

En un Xbox Bluetooth compatible, Pulso aplica perfiles individuales de botones y calibración al abrir juegos SDL3 compatibles. Consulta los [límites por modelo](docs/bluetooth.md#juegos-sdl).

El control USB por aplicación requiere que el programa admita la carga de libusb compatible. El lector de Pulso distribuye los reportes mediante un socket local. La publicación HID para todo el sistema requiere un adaptador firmado con la autorización correspondiente de Apple. Mantén SIP activo.

En **Ajustes → Adaptador**, pulsa **Volver a comprobar** para verificar la firma. La hora de la última comprobación se actualiza al terminar. Si aparece **Firma local sin permiso HID**, puedes usar el control por aplicación con programas compatibles mientras obtienes el permiso de Apple.

## Compatibilidad

Pulso incluye perfiles USB para PowerA Enhanced Wired (`20D6:200C`) y Xbox Series X|S (`045E:0B12`). El perfil de Xbox Series por cable está pendiente de validación con el mando. La misma familia puede usar protocolos distintos por USB y Bluetooth.

Para saber qué funciones puedes usar, consulta la [matriz de compatibilidad](docs/compatibility-matrix.md). Si macOS ya reconoce el mando como HID, puedes [inspeccionar sus entradas por USB o Bluetooth](docs/protocols.md#bluetooth-y-usb-hid-reconocidos) desde la terminal.

## Compilar y probar en macOS

Usa un Mac Apple Silicon con Xcode, sus herramientas de línea de comandos y Homebrew. Conserva las bibliotecas de Homebrew instaladas para ejecutar la aplicación.

```sh
brew install libusb json-c cmake ninja
make -j4 pulso test BREW="$(brew --prefix)"
open build/preview.noindex/Pulso.app
```

Para usar un mando sin sensores en emuladores compatibles, consulta [Movimiento por DSU](docs/motion-dsu.md).

Para probar los protocolos y el movimiento sin compilar la app, ejecuta `make portable-test CXX=clang++`.
Por ahora, el [flujo automático](.github/workflows/tests.yml) solo ejecuta estas pruebas en los PR y en la rama principal.

La primera compilación descarga y verifica libusb. La [validación completa en macOS](docs/github.md)
se ejecuta manualmente desde **Actions → Pulso para macOS → Run workflow**. En `main` también puede
publicar una versión de desarrollo con firma ad hoc y sin notarización.

- `ui/` contiene la interfaz SwiftUI, recursos e idiomas.
- `driver/` contiene el lector, la corrección de entradas, la distribución local y los adaptadores.
- `shared/compatibility/` identifica el hardware por fabricante y producto USB. Las reglas incluidas permiten al controlador validar el protocolo y elegir valores iniciales. No registran mandos en Inicio. Crea los perfiles en **Inicio → Añadir mando** y administra cada uno desde **Perfiles**. No hace falta editar archivos del proyecto.

## Documentación técnica

- [Arquitectura](docs/architecture.md) y [protocolos de entrada](docs/protocols.md)
- [Incorporación de mandos](docs/controller-development.md) y [seguridad de la conexión local](docs/ipc-security.md)
- [Publicación HID](docs/virtual-hid.md) y [firma y permisos de Apple](docs/driverkit.md)
- [Pruebas](docs/testing.md)
- [Fuentes consultadas](docs/references.md)

## Licencia

[GNU GPL v3](LICENSE). La biblioteca libusb conserva su licencia LGPL y se distribuye con su archivo COPYING. json-c conserva su licencia MIT.

## Diagnóstico local

En **Ajustes → Informe de diagnóstico → Exportar informe…**, elige dónde guardar el JSON. El archivo incluye modelo, protocolo, transporte y permisos de la herramienta. No se envía automáticamente.

`build/controllerctl doctor` y `build/controllerctl export-diagnostics` producen JSON con interfaces reconocidas, modelos VID/PID, transporte, protocolo, perfiles habilitados y cantidad publicada. Se excluyen nombres, rutas, números de serie, direcciones, IDs de sesión y reportes. Revisa el resultado antes de compartirlo. `build/controllerctl permissions` solo inspecciona el permiso HID del proceso CLI. Para el helper utiliza la [guía de firma](docs/driverkit.md).

## Compatibilidad

Consulta la [matriz de compatibilidad](docs/compatibility-matrix.md), las [pruebas](docs/testing.md), y la [guía de firma y distribución](docs/driverkit.md). La detección en macOS y la compatibilidad con un juego se comprueban por separado. La publicación virtual requiere autorización y validación en el Mac de destino.
