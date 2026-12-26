# Movimiento por DSU en macOS

## Elegir la entrada

![Laboratorio de Pulso con el botón DSU junto a Iniciar prueba](images/laboratorio.png)

Las imágenes reproducen la interfaz con datos de ejemplo. **Iniciar prueba** abre la lectura del laboratorio. **DSU… → Iniciar** abre el servidor de movimiento. Son controles independientes.

- **Nintendo con IMU compatible**. En **Probar → IMU**, pulsa **Activar IMU** y espera la confirmación. Inicia la prueba. Cuando lleguen muestras, abre **Sensores**. Deja el mando quieto para calibrar el giro y después oriéntalo como jugarás antes de recentrar. Puedes apagar el sensor en **IMU → Desactivar IMU**. Consulta las [variantes de Nintendo](compatibility-matrix.md#movimiento-nintendo).
- **Mando sin sensores**. Elige **Stick** en DSU para producir rotación y aceleración virtuales. Para una aplicación que usa sensores SDL3 en lugar de DSU, consulta **Movimiento por stick** en el laboratorio. El servidor DSU funciona independientemente de SDL3.

![Lectura de ejemplo con gravedad en el eje Y y giro nulo](images/sensores.png)

## Preparar el mando

![DSU en el Mac con puerto 26760 y frecuencia de 100 Hz](images/dsu.png)

1. Selecciona un mando en Inicio y abre **Probar → DSU**. Activa la detección de mandos en Pulso.
2. Selecciona un slot libre entre 0 y 3. Para dos mandos, repite el proceso en la segunda ficha con otro slot.
3. Deja el puerto en `26760` y empieza con 100 Hz. Pulsa **Iniciar**. Si el puerto está ocupado, elige otro entre 1024 y 65535 y cámbialo también en el cliente.
4. Selecciona **Stick** para Xbox o PowerA sin IMU. **Sensor físico** necesita muestras inerciales. **Híbrida** añade rotación y gestos sobre los sensores y usa la orientación virtual cuando faltan.
5. En reposo, comprueba una aceleración de aproximadamente 1 g de magnitud y velocidad angular cercana a cero. Prueba un giro y pulsa **Recentrar**. Para corregir el sesgo del sensor físico usa **Sensores → Calibrar giroscopio**.
6. Mantén Pulso abierto. Puedes cerrar el laboratorio. El inicio automático es opcional y el servidor se puede detener desde el panel.

## Perfiles y gestos

**Predeterminado** se aplica a las aplicaciones sin perfil propio. Para guardar ajustes por juego, añade su aplicación a Inicio y selecciónala en DSU. Pulso cambia al perfil de la aplicación en primer plano. El perfil lógico recuerda el tipo de mando que debes seleccionar en el emulador. DSU no publica un Joy-Con de sistema.

Elige un stick y dos rotaciones. Un valor negativo invierte el eje. El modificador cambia el eje horizontal por el tercero. Sin botones de activación el stick siempre controla el movimiento. Para activarlo con varios botones, mantenlos pulsados a la vez.

**Probar gesto** usa el perfil activo. Puedes disparar el gesto con botones, LT, RT o el borde del stick. Para pulsación prolongada, doble o secuencia, crea un atajo con **Ejecutar gesto DSU**. Para usarlo durante una partida habilita también los atajos en segundo plano. Si asignas la misma combinación en ambos paneles, ambos pueden activarse. La salida DSU conserva la entrada original del juego.

![Opciones del perfil DSU con los tres ejes y el gesto Sacudir](images/movimiento.png)

### Ajustar el apuntado y compartirlo

1. Empieza con **Aplicación → Predeterminado**. Para guardar una variante, elige un juego de la lista antes de hacer cambios. Su perfil se activa cuando el juego pasa a primer plano.
2. Con **Pitch / Yaw**, mueve el stick en vertical para inclinar y en horizontal para girar. Si la mira tiembla en reposo, sube un poco la zona muerta. Si tarda en responder, reduce el suavizado.
3. Para repetir el ajuste en otro mando, usa **Transferir perfil → Copiar perfil DSU**. Selecciona el otro mando y la aplicación de destino, abre **Pegar perfil DSU…** y revisa la propuesta antes de pulsar **Reemplazar**. El portapapeles contiene el perfil en JSON. Asigna el slot del segundo mando por separado.

## Conectar un emulador

En las versiones de [Ryujinx que admiten CemuHook](https://docs.ryujinx.app/guides/setup-guide/), abre la configuración del jugador, elige el dispositivo y el tipo de mando, asigna los botones y activa el movimiento compatible con CemuHook. Usa `127.0.0.1`, el puerto de Pulso y el mismo slot. Evita enviar dos fuentes de movimiento al mismo jugador. Para [Cemu](https://github.com/cemu-project/Cemu/tree/main/src/input/api/DSU) y [Dolphin](https://github.com/dolphin-emu/dolphin/tree/master/Source/Core/InputCommon/ControllerInterface/DualShockUDPClient), comprueba que tu versión incluye un cliente DSU o DualShock UDP.

**Clientes activos** cuenta suscripciones recientes. Confirma la recepción en el propio emulador antes de probar el juego.

| Escenario pendiente          | Comprobación                                                                                   |
| ---------------------------- | ---------------------------------------------------------------------------------------------- |
| Super Mario Party y Jamboree | Seleccionar el Joy-Con requerido, mantener la inclinación, sacudir y volver al centro.         |
| Nintendo Switch Sports       | Comparar lanzamiento y giro en ambas direcciones. Repetir con dos jugadores y desconectar uno. |
| Apuntado                     | Revisar signos, sensibilidad, deriva en reposo y activación por combinación.                   |

La cámara infrarroja y otros accesorios específicos quedan fuera de DSU. La interoperabilidad con esos títulos y las versiones instaladas de los emuladores requiere pruebas reales.

## Diagnóstico

Con el servidor en marcha, alterna entre **Giroscopio** y **Aceleración**. Las curvas X, Y y Z muestran hasta 120 lecturas recientes, aproximadamente una cada 50 ms. **Copiar CSV** copia el tiempo relativo en milisegundos, el giro en °/s y la aceleración en g. Esta vista previa tiene su propia frecuencia de actualización. Para comprobar si un juego está usando los datos, revisa también su pantalla de entrada.

| Síntoma                                | Qué comprobar                                                                                        |
| -------------------------------------- | ---------------------------------------------------------------------------------------------------- |
| Esperando datos del mando              | Mueve el stick elegido. Si seleccionaste sensor físico, comprueba primero que aparezca **Sensores**. |
| Hay curvas y cero clientes             | Activa Cemuhook en el emulador y compara dirección, puerto y slot.                                   |
| Hay clientes pero el personaje no gira | Comprueba qué jugador usa el slot, el tipo de mando y si el juego admite movimiento en esa escena.   |

El servidor solo escucha en el Mac. Cualquier aplicación local puede suscribirse mientras esté activo. Los identificadores de slot son locales y no exponen direcciones Bluetooth reales. Tras 500 ms sin muestras, el slot deja de transmitir como conectado. Un mando que solo informa cambios puede necesitar nueva actividad. Si la identidad es ambigua, Pulso suspende el envío. Verifica el slot después de reconectar.

Para detalles técnicos consulta la [decisión de arquitectura](adr/0005-dsu.md).
