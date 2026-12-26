# Mandos Bluetooth en Pulso

Abre **Bluetooth** desde la barra de menús, Inicio o Añadir mando. La búsqueda dura diez segundos. Para repetirla, pon el mando en modo de emparejamiento y pulsa **Buscar**. Si la radio está apagada, Pulso espera a que la actives. Si macOS bloquea el acceso, revisa **Privacidad y seguridad → Bluetooth**.

**Conectados a macOS** reúne los mandos que el sistema expone como gamepad o joystick HID. Pulsa **Añadir** para conservarlo en Inicio. El panel muestra las capacidades que anuncia el sistema y el porcentaje de batería solo si hay un valor válido.

**Enlazados y cercanos** permite localizar dispositivos Classic por clase y candidatos LE por el nombre anunciado. Estos últimos requieren confirmación por macOS. Los dispositivos que no anuncian su nombre o usan un protocolo propio pueden no aparecer en la búsqueda. Abre **Ajustes de Bluetooth** para completar el emparejamiento.

Para cortar la conexión de un mando Classic identificado, pulsa **Desconectar** y confirma. Si quieres borrar el vínculo del Mac, elige **Olvidar este dispositivo** en [los ajustes de Bluetooth de macOS](https://support.apple.com/es-es/guide/mac-help/blth1004/mac). Quitar el mando de Inicio conserva el vínculo con el Mac.

## Límites de la integración

La ruta HID nativa evita publicar una segunda copia. Los juegos reciben la entrada de macOS. Los perfiles locales no modifican esa entrada globalmente. El identificador del registro dura una conexión. Sin serie estable puede ser necesario añadir de nuevo el mando. No se unen dos mandos por compartir fabricante o nombre.

El inventario se consulta con `build/controllerctl devices --json --identified --bluetooth`. Contiene identificadores locales, por lo que no debe publicarse sin revisarlo. Para observar un reporte utiliza `build/controllerctl native test ID` con el registryID correspondiente. La compatibilidad por modelo se comprueba por separado.
