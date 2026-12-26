# Mandos Bluetooth en Pulso

En **Inicio → Mis mandos**, Pulso muestra juntos los mandos conectados y los que macOS registra como gamepad o joystick **Sin conexión**. Los mandos del mismo nombre se numeran mientras están desconectados. Pulsa **Conectar…** para abrir los ajustes del Mac. El registro por sí solo no activa entradas ni crea perfiles.

Abre **Añadir mando → Buscar por Bluetooth**. La búsqueda dura diez segundos. Para repetirla, pon el mando en modo de emparejamiento y pulsa **Buscar**. Si la radio está apagada, Pulso espera a que la actives. Si macOS bloquea el acceso, revisa **Privacidad y seguridad → Bluetooth**.

**Conectados a macOS** reúne los mandos que el sistema expone como gamepad o joystick HID. Pulso incorpora el mando automáticamente al conectarse. El panel muestra las capacidades que anuncia el sistema y el porcentaje de batería solo si hay un valor válido.

**Enlazados y cercanos** permite localizar dispositivos Classic por clase y candidatos LE que anuncian el servicio HID y el nombre exacto de un modelo reconocido. Una marca o un servicio HID por sí solos no bastan. Estos últimos requieren confirmación por macOS. Los dispositivos que no anuncian su nombre o usan un protocolo propio pueden no aparecer en la búsqueda. Abre **Ajustes de Bluetooth** para completar el emparejamiento.

Para cortar la conexión de un mando Classic identificado, pulsa **Desconectar** y confirma. Si quieres borrar el vínculo del Mac, elige **Olvidar este dispositivo** en [los ajustes de Bluetooth de macOS](https://support.apple.com/es-es/guide/mac-help/blth1004/mac). Quitar el mando de Inicio conserva el vínculo con el Mac.

## Probar y configurar un Xbox Bluetooth

Enciende el Xbox Wireless Controller 045E:0B13, selecciónalo en Inicio y pulsa **Probar**. Inicia la lectura y mueve los sticks, pulsa botones, recorre la cruceta y aprieta ambos gatillos. **Comparar entrada** superpone la lectura original y la salida del perfil.

**Configurar** permite ajustar el mapa de botones, las zonas muertas y el recorrido. Guarda los cambios y reinicia la lectura para cargar el perfil. En **Gatillos** ajusta las curvas. **Personalizar** cambia el aspecto del mando en Pulso. Si el mando está apagado, enciéndelo antes de probar o calibrar.

La CLI admite `build/controllerctl bluetooth lab ID`, `bluetooth center ID` y `bluetooth circle ID` con el identificador de registro de la conexión activa. La captura de centro dura hasta cinco segundos y la de recorrido, ocho. Si el mando deja de emitir reportes en reposo, la calibración puede requerir otro intento.

## Juegos SDL

Guarda el perfil activo y usa **Inicio → Aplicaciones → Abrir con Pulso** con el juego cerrado. Para el Xbox 045E:0B13 con el identificador SDL HIDAPI reconocido en macOS, Pulso entrega las diez asignaciones de botones en el entorno de lanzamiento mediante `SDL_GAMECONTROLLERCONFIG`. Conserva cruceta, guía, sticks y gatillos nativos. Si los botones mantienen el orden original, deja intacto el mapa del juego.

SDL aplica un mapa por identificador de modelo. Dos Xbox del mismo tipo necesitan el mismo mapa de botones para abrir el juego desde Pulso. Si difieren, Pulso avisa antes de iniciar. Al cambiar el mapa vuelve a abrir el juego. Otros identificadores de firmware, juegos con su propia configuración y lectores directos de HID pueden ignorarlo. Las zonas muertas, el recorrido y las curvas de gatillos Bluetooth se aplican en el laboratorio y no se transfieren por esta vía.

## Límites de la integración

La ruta HID nativa evita publicar una segunda copia. Los juegos reciben la entrada de macOS. Los perfiles locales no modifican esa entrada globalmente. El identificador del registro dura una conexión. Sin serie estable los ajustes pueden quedar asociados a una sola conexión. No se unen dos mandos por compartir fabricante o nombre.

Consulta los mandos sin conexión con `build/controllerctl paired --json`. Pulso utiliza el informe Bluetooth de macOS, descarta otras categorías y sustituye cada dirección por una clave local derivada. El inventario activo se consulta con `build/controllerctl devices --json --identified --bluetooth`. Contiene identificadores locales, por lo que no debe publicarse sin revisarlo. Para observar un reporte utiliza `build/controllerctl native test ID` con el registryID correspondiente. La compatibilidad por modelo se comprueba por separado.
