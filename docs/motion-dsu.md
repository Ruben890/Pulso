# Giroscopio y movimiento por DSU en macOS

## Abrir Giroscopio

En la ficha del mando de **Inicio**, pulsa **Giroscopio**. También está en la barra superior de **Probar**. Son ventanas independientes que comparten el lector. Puedes cerrar Probar y seguir con Giroscopio. El botón **Detener** para la prueba en ambas.

![Acceso a Giroscopio y DSU desde Probar](images/laboratorio.png)

Las imágenes muestran vistas nativas con datos de ejemplo. Para ver tu mando, pulsa **Iniciar prueba**. Elige la fuente según lo que quieras comprobar.

| Fuente     | Comportamiento                                                                                                                                                            |
| ---------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Automática | Prioriza una lectura física de movimiento. Si el lector no recibe datos inerciales utilizables, usa el stick. Esto también puede suceder cuando una IMU está desactivada. |
| Físico     | Usa únicamente la lectura del sensor. Si no llega, comprueba la conexión y la IMU.                                                                                        |
| Virtual    | Convierte el desplazamiento de un stick en velocidad de giro.                                                                                                             |
| Híbrida    | Combina la lectura física con el giro del stick. Cuando falta una lectura física, usa el movimiento virtual.                                                              |

![Prueba de movimiento con el acabado del mando seleccionado y las dos gráficas de ejes](images/sensores.png)

### Probar los sticks y los gestos

1. Selecciona **Virtual** y pulsa **Iniciar prueba**. En **Ambos**, el stick con mayor desplazamiento controla el movimiento. Para aislar un lado, elige **Izquierdo** o **Derecho**.
2. Observa los porcentajes L y R. Miden la entrada original antes de la zona muerta. Si cambian pero la imagen sigue quieta, supera la zona muerta y revisa las ganancias del perfil predeterminado.
3. Con los ejes iniciales, mueve el stick en vertical para inclinar y en horizontal para girar alrededor del eje vertical. Un giro horizontal puro puede dejar la gravedad sin cambios. La cuadrícula en perspectiva permanece fija. Los aros marcan las rotaciones X (rojo), Y (verde) y Z (azul). El trazo discontinuo indica la parte posterior de cada aro. La flecha 3D usa la misma referencia para todos los mandos. La punta indica la dirección relativa al inicio de la prueba. El giro horizontal puede acumular deriva.
4. Suelta el stick y pulsa **Recentrar**. Prueba **Sacudir**, **Inclinar**, **Girar**, **Lanzar** y **Oscilar**. Estos gestos actúan sobre la vista previa local. Para enviarlos a un cliente, abre DSU y usa **Probar gesto**.
5. Compara las curvas X, Y y Z de las dos gráficas. El extremo derecho muestra la lectura más reciente. La aceleración incluye la gravedad. Una sacudida puede modificar la aceleración sin cambiar la inclinación.
6. **Exportar CSV** guarda una instantánea de hasta 120 lecturas con tiempos relativos. **Copiar CSV** coloca los mismos datos en el portapapeles.

El indicador DSU muestra el estado del servidor, la frecuencia configurada, el slot del mando y, mientras está activo, la cantidad de clientes del servidor. Púlsalo para abrir la ventana de configuración. La actividad de un cliente por sí sola no confirma que un juego esté usando este mando.

**Prueba con sensores físicos.** En Nintendo compatibles, abre **IMU → Activar IMU** y espera la confirmación. En modo automático, comprueba que aparezca **Sensor físico**. Si hay deriva, deja el mando quieto y pulsa **Calibrar giroscopio**. Luego colócalo en tu postura de juego y pulsa **Recentrar**. Consulta las [variantes de Nintendo](compatibility-matrix.md#movimiento-nintendo).

**Vista previa y salida.** Giroscopio utiliza los ejes, ganancias y filtros del perfil predeterminado al abrirse. La selección local de stick sirve para probar y no modifica el perfil del juego. La vista previa permite mover el stick sin mantener la combinación de activación. Para comprobar gestos, perfiles por aplicación y activación, usa la gráfica de **Salida DSU**. En aplicaciones SDL3 compatibles también puedes usar **Movimiento por stick** desde Probar.

## Preparar el mando

![DSU en el Mac con puerto 26760 y frecuencia de 100 Hz](images/dsu.png)

1. Selecciona un mando en Inicio y abre **Giroscopio → DSU…** o **Probar → DSU…**. Activa la detección de mandos en Pulso.
2. Junto a **Slot del mando**, pulsa **Sin asignar** y elige **Slot 0** si está libre. También puedes pulsar **Asignar Slot 0** en el panel derecho. El botón propone el primer número disponible del 0 al 3. Pulso guarda la selección automáticamente. Para un segundo mando, elige otro slot. Para liberar el del mando actual, vuelve a elegir **Sin asignar**. El icono ⓘ junto al selector explica estos pasos.
3. Deja el puerto en `26760` y empieza con 100 Hz. Pulsa **Iniciar**. Si el puerto está ocupado, elige otro entre 1024 y 65535 y cámbialo también en el cliente.
4. Los perfiles nuevos usan **Automática**. Los perfiles existentes conservan la fuente guardada. Elige **Stick** si quieres forzar la entrada virtual. **Sensor físico** necesita muestras inerciales. **Híbrida** añade rotación y gestos sobre los sensores y usa la orientación virtual cuando faltan.
5. En reposo, comprueba una aceleración de aproximadamente 1 g de magnitud y velocidad angular cercana a cero. Prueba un giro y pulsa **Recentrar**. Para corregir el sesgo del sensor físico usa **Giroscopio → Calibrar giroscopio**.
6. Mantén Pulso abierto. Puedes cerrar el laboratorio. El inicio automático es opcional y el servidor se puede detener desde el panel.

## Perfiles y gestos

**Predeterminado** se aplica a las aplicaciones sin perfil propio. Para guardar ajustes por juego, añade su aplicación a Inicio y selecciónala en DSU. Pulso cambia al perfil de la aplicación en primer plano. El perfil lógico recuerda el tipo de mando que debes seleccionar en el emulador. DSU no publica un Joy-Con de sistema.

Elige un stick y dos rotaciones. Un valor negativo invierte el eje. El modificador cambia el eje horizontal por el tercero. Sin botones de activación el stick siempre controla el movimiento. Para activarlo con varios botones, mantenlos pulsados a la vez.

**Probar gesto** usa el perfil activo. Puedes disparar el gesto con botones, LT, RT o el borde del stick. Para pulsación prolongada, doble o secuencia, crea un atajo con **Ejecutar gesto DSU**. Para usarlo durante una partida habilita también los atajos en segundo plano. Si asignas la misma combinación en ambos paneles, ambos pueden activarse. La salida DSU conserva la entrada original del juego.

![Opciones del perfil DSU con los tres ejes y el gesto Sacudir](images/movimiento.png)

### Mantener una inclinación con el stick

En **Aplicación**, elige el emulador y selecciona el stick que usarás para el movimiento.
Elige un perfil para la aplicación. Ambos conservan el stick elegido y las asignaciones de botones y gestos.

- **Equilibrio** usa Precisión con una base de 20° y hasta 45° al borde. Prueba este ajuste en los minijuegos de equilibrio de Mario Party. Selecciona la orientación que corresponda al mando emulado.
- **Aventura** usa Normal con una inclinación máxima de 45° y ejes sin rotar. Es un punto de partida para Super Mario Galaxy y otros juegos. La inclinación no emula un puntero infrarrojo.

En **Respuesta** puedes cambiar entre Precisión, Normal y Rápido (65°). Si ajustas los valores manualmente, Pulso muestra Personalizado cuando dejan de coincidir con un perfil. Al cambiar de juego dentro del mismo emulador, elige el perfil manualmente.

Con la posición vertical desactivada, **Orientación** permite elegir Joy-Con derecho horizontal, izquierdo horizontal, el par L + R o una posición sin rotación. El par utiliza una sola señal de inclinación. Para dos señales independientes, asigna dos mandos a slots diferentes. **Invertir X** e **Invertir Y** cambian cada dirección antes de la rotación.

Los selectores **Izquierda y derecha** y **Arriba y abajo** permiten elegir un eje de salida para cada dirección. Automática conserva el mapeo de la orientación seleccionada. Con Joy-Con derecho horizontal, prueba Pitch + Roll para el eje vertical si el juego ignora Roll. La combinación añade una componente de Pitch y puede producir movimiento cruzado en algunos juegos.

Cada aplicación tiene sus propios gestos. En el perfil del emulador, usa **Copiar gesto y botones del perfil predeterminado** o elige Girar y asigna RB en **Botones del gesto**. La copia conserva el stick y los ajustes de inclinación. El icono de copia del servidor coloca la dirección IPv4 local y el puerto en el portapapeles.

**Más inclinación al borde** conserva la curva inicial hasta el 75 % del recorrido. En el último cuarto aumenta progresivamente el límite hasta 25° adicionales, con un máximo de 90°. Se activa de forma predeterminada en Precisión.

Activa **Inclinación absoluta** para que el desplazamiento fije un ángulo en vez de seguir girando.
Al soltar el stick, la orientación vuelve al centro. **Inclinación máxima** permite elegir de 5° a 90°
respecto al centro, con 45° de forma predeterminada. El límite también se aplica en diagonal.

Activa **Posición inicial vertical (90°)** cuando el juego pida sostener el mando de pie.
Esta opción también funciona con giro continuo. **Recentrar** recupera la postura inicial elegida.
En **Automática**, el sensor físico tiene prioridad. Selecciona **Stick** para usar siempre la simulación.
El perfil específico se activa al traer el emulador al frente. Para comprobar la posición en reposo,
observa la aceleración, ya que la velocidad angular vuelve a cero al dejar de cambiar el ángulo.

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

| Síntoma                                | Qué comprobar                                                                                             |
| -------------------------------------- | --------------------------------------------------------------------------------------------------------- |
| Esperando datos del mando              | Mueve el stick elegido. Si seleccionaste sensor físico, comprueba primero que aparezca **Sensor físico**. |
| Hay curvas y cero clientes             | Activa Cemuhook en el emulador y compara dirección, puerto y slot.                                        |
| Hay clientes pero el personaje no gira | Comprueba qué jugador usa el slot, el tipo de mando y si el juego admite movimiento en esa escena.        |

El servidor solo escucha en el Mac. Cualquier aplicación local puede suscribirse mientras esté activo. Los identificadores de slot son locales y no exponen direcciones Bluetooth reales. Si el mando solo informa cambios, el slot conserva su conexión y el estado de botones y sticks durante el reposo. Tras 500 ms sin muestras físicas, DSU pone la velocidad angular física a cero y conserva la última aceleración. Al llegar un nuevo reporte, actualiza los valores. Una desconexión del lector o la retirada del dispositivo sí reinicia el slot. Si la identidad es ambigua, Pulso suspende el envío. Verifica el slot después de reconectar.

Para detalles técnicos consulta la [decisión de arquitectura](adr/0005-dsu.md).
