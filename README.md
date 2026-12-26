# Pulso

Pulso te permite configurar mandos USB y Bluetooth en macOS y usarlos con aplicaciones compatibles. Puedes cambiar de mando desde la barra de menús, guardar un perfil para cada juego y comprobar en el laboratorio cómo responde cada control antes y después de la calibración.

[Conectar un mando](#primeros-pasos) · [Giroscopio y movimiento](#giroscopio-y-movimiento) · [Guía para emuladores](docs/motion-dsu.md) · [Compatibilidad](docs/compatibility-matrix.md)

![Inicio de Pulso con PowerA y Xbox Series conectados por USB](docs/images/inicio.png)

_Las imágenes muestran las vistas SwiftUI de Pulso con datos de ejemplo. La disponibilidad de cada control depende del mando y de la conexión._

## Descargar Pulso

Abre [Releases de Pulso](https://github.com/Ruben890/Pulso/releases) y busca la versión más reciente para tu Mac. En **Assets**, descarga el archivo `.dmg`, ábrelo y arrastra Pulso a Aplicaciones. También puedes descargar el ZIP que empieza por `Pulso-`. Los enlaces **Source code** contienen el código fuente.

Las versiones de desarrollo llevan firma ad hoc y carecen de notarización de Apple. Para verificar la integridad de la descarga, guarda el archivo `.sha256` correspondiente junto al instalador y sigue las instrucciones de la publicación.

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

### Conectar y nombrar un mando

Pulso revisa los dispositivos al abrirse. Si activas la detección USB, también reconoce nuevas conexiones mientras está en la barra de menús. Permite las notificaciones de macOS si quieres recibir avisos.

En **Mandos conectados**, la marca aparece encima del nombre. Puedes ponerle un nombre al añadirlo o cambiarlo después con el lápiz de Inicio. Deja el campo vacío para recuperar el original. Pulso recuerda tu elección cuando vuelves a conectar el mando.

### Guardar un diseño sin conectar el mando

En **Añadir mando**, elige Xbox Series u otro modelo. Acepta el nombre sugerido o escribe uno único de hasta 100 caracteres y pulsa **Guardar**. Abre el diseño en **Guardados** para cambiar los colores. Para eliminarlo, pulsa la papelera y confirma.

## Cambiar de mando desde la barra de menús

![Panel compacto con el PowerA seleccionado y un Xbox Series en la segunda fila](docs/images/panel.png)

La marca azul señala el mando que abrirás con **Probar** o **Configurar**. Puedes cambiar la selección sin desconectar a los demás. Cada juego asigna sus jugadores por separado.

El rayo indica alimentación por cable. Para saber si la batería está cargando, comprueba el estado que comunica el mando. En **Perfiles**, el reloj abre el historial de los últimos 64 cambios registrados. Los avisos de carga recuerdan cuándo desconectar el cable. El corte eléctrico depende del hardware.

## Crear, cambiar y eliminar perfiles

Al añadir un mando USB, Pulso crea y activa un perfil con el mismo nombre. Al reconectarlo se conserva la última selección. Si lo quitas de Inicio y lo vuelves a añadir, se activa el principal. Si renombras el mando, su perfil principal cambia de nombre también. Selecciona el mando, abre **Perfiles** y pulsa la fila que quieras usar. La ventana se cierra y en Inicio aparece el perfil activo de ese mando. Los diseños sin conexión son solo visuales.

1. Para crear otro perfil, selecciona el mando y abre **Perfiles**.
2. Escribe un nombre de 1 a 40 caracteres. Pulsa **Crear perfil** y confirma para activar la copia de los ajustes actuales.
3. En **Configurar**, ajusta el mapeo y la calibración. Guarda los cambios y abre **Probar**.
4. El candado identifica el perfil principal. Puedes editarlo y calibrarlo. Pulso protege siempre el principal y el último perfil disponible.
5. Para borrar un perfil adicional, pulsa su papelera en **Perfiles** y confirma con **OK**. Si estaba activo, se recuperan los ajustes del principal.

Para eliminar el mando junto con todos sus perfiles y su calibración, pulsa **Eliminar mando** en Inicio y confirma. Pulso envía los archivos a la Papelera. Para conservar los datos de un mando USB, haz clic derecho en la barra lateral, elige **Quitar de Mis mandos** y confirma. Puedes volver a añadirlo sin perder los perfiles ni la calibración.

Pulso guarda los perfiles del dispositivo en `~/Library/Application Support/UDC/` y los diseños en las preferencias locales. La vibración requiere una ruta de salida compatible.

En **Configurar → Mapeo → Atajos** puedes asignar combinaciones. Para usarlas mientras juegas, habilita los atajos en segundo plano y deja Pulso abierto.

![Mapeo de botones y acceso a Atajos](docs/images/configurar.png)

## Probar y calibrar

Deja los sticks sueltos al medir el centro. En la calibración manual, gira cada stick por el borde y vuelve al centro. La zona muerta descarta pequeños movimientos involuntarios. Prueba cada gatillo por separado y luego ambos. Comprueba los botones y las cuatro direcciones de la cruceta.

![Laboratorio de mandos](docs/images/laboratorio.png)

El laboratorio distingue la entrada USB en naranja y la salida corregida en verde. Comprueba que al mover solo el izquierdo la salida derecha siga centrada. El intervalo entre reportes puede aumentar en reposo y no mide la latencia del juego. La depuración TCP es opcional y local, con puerto inicial 48731. Desactívala al terminar.

En **Gatillos…** elige la sensibilidad de cada lado, prueba ambos por separado y pulsa **Guardar en el perfil**.

En **Vibración**, compara la salida prevista de ambos motores con lo que sientes. Ajusta la potencia del perfil o desactiva la vibración. Una gráfica de salida no confirma que el mando haya vibrado.

## Giroscopio y movimiento

En **Inicio → Mis mandos**, selecciona tu mando y pulsa **Giroscopio**, junto a **Probar**. Se abre una ventana independiente. También puedes llegar desde **Probar → Giroscopio**. Ambas ventanas comparten la lectura del mismo mando.

1. Pulsa **Iniciar prueba** y deja **Fuente → Automática**. Si Pulso recibe datos de movimiento, verás **Sensor físico**. En un Xbox sin IMU, verás **Giroscopio virtual**.
2. Elige **Virtual → Ambos** y mueve cualquiera de los sticks. La flecha 3D gira con la lectura. Su punta indica el rumbo y su base naranja ayuda a reconocer cuándo está invertida. Los indicadores L y R muestran cuánto se desplaza cada stick.
3. Compara las curvas de giro (°/s) y aceleración (g) de los tres ejes. Prueba **Sacudir**, **Inclinar**, **Girar**, **Lanzar** u **Oscilar** y pulsa **Recentrar** para nivelar el mando.
4. Usa **Exportar CSV** para guardar las lecturas recientes o **Copiar CSV** para pegarlas en una hoja de cálculo.

![Prueba de movimiento con cuadrícula en perspectiva, flecha 3D, lecturas por eje, gráficas simultáneas y gestos](docs/images/sensores.png)

El stick controla la velocidad de giro. Al soltarlo, el mando virtual conserva la inclinación alcanzada. La aceleración virtual indica cómo se reparte la gravedad entre los tres ejes. En un mando con IMU, deja el mando quieto y usa **Calibrar giroscopio** si deriva. En Nintendo compatibles, **IMU** permite activar el sensor.

### Enviar movimiento al juego

Para ver las gráficas locales basta con **Giroscopio**. Para un emulador compatible con Cemuhook, abre **DSU…** desde Giroscopio o Probar. La ventana separa los ajustes de conexión y perfiles de la gráfica de salida. Asigna un slot, pulsa **Iniciar** y configura el mismo puerto y slot en el emulador.

![Ventana DSU con configuración de conexión y perfil a la izquierda y salida a la derecha](docs/images/dsu.png)

Para aplicaciones SDL3 compatibles, abre **Probar → Movimiento por stick** y vuelve a abrir el juego desde Pulso. Comprueba siempre la respuesta en el juego.

Consulta la [guía de movimiento](docs/motion-dsu.md) para configurar dos jugadores, ajustar ejes y gestos por juego y revisar la salida con gráficas y CSV.

## Personalización y temas

En **Personalizar → Modelo**, desplázate al final para elegir los Joy-Con de Nintendo Switch o los Joy-Con 2 de Switch 2. Cada generación tiene tres diseños, izquierdo, derecho y pareja. También puedes elegirlos en **Añadir mando** para guardar un diseño sin conectar hardware.

![Modelos de Joy-Con y Joy-Con 2, individuales y en pareja](docs/images/joy.png)

Elegir L + R cambia la ilustración. Para usar dos Joy-Con como un mando, consulta la [guía de movimiento de Nintendo](docs/adr/0004-movimiento-nintendo.md). En **Giroscopio** todos los modelos comparten la misma flecha 3D.

![Personalización de carcasa, agarres y temas en Pulso](docs/images/temas.png)

Selecciona **Personalizar**, cambia de vista y elige los colores de carcasa y agarres o un tema incluido. Hay acabados de cristal, camuflaje azul, verde y Guardia, entre otros.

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

Pulso incluye perfiles USB para PowerA Enhanced Wired (`20D6:200C`) y Xbox Series X|S (`045E:0B12`). En Xbox Series se comprobó la respuesta de sticks y botones por USB en el laboratorio. La misma familia puede usar protocolos distintos por USB y Bluetooth.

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
El [flujo rápido](.github/workflows/tests.yml) ejecuta estas pruebas en los PR y en la rama principal.

La primera compilación descarga y verifica libusb. La [validación completa en macOS](docs/github.md) se ejecuta al integrar cambios de versión o del workflow de entrega en `main`. También puedes iniciarla desde **Actions → Pulso para macOS → Run workflow**.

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
