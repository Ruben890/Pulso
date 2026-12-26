# Mandos Bluetooth en Pulso

## Pasar del cable a Bluetooth

Registra el mando por Bluetooth, conecta un cable de datos y abre **Probar**. Pulso da prioridad al cable cuando identifica el mismo mando. Si cambia el identificador de producto, busca una serie completa de al menos ocho bytes que coincida con una sola unidad del mismo fabricante. Dos conexiones USB que comparten una identidad ambigua permanecen separadas. Cuando el mando vuelve a aparecer dentro de 30 segundos, el laboratorio puede retomar la prueba y el perfil. La continuidad de una partida depende de que el juego admita la reconexión.

Si falta un identificador común, utiliza **Perfiles → Perfil Bluetooth por USB** en mandos HID nativos y GIP editables del mismo fabricante. El vínculo comparte el nombre, el diseño y el aviso de carga. Los mandos nativos usan el perfil local asociado. GIP conserva sus ajustes de entrada USB independientes para el controlador. En mandos sin serie, la elección queda asociada al puerto. Si conectas otro mando al mismo puerto, revisa la asociación o elige **Usar perfil USB independiente**. Para un primer enlace inalámbrico, selecciona **Enlazar en Bluetooth…** y completa el emparejamiento en macOS.

En Inicio y en el panel flotante, el rayo indica alimentación USB. Una batería con rayo indica carga confirmada por macOS. En **Perfiles → Aviso de carga** puedes elegir 80 % o 100 %. Se necesita una lectura válida y permiso para notificaciones. Pulso evita repetir el aviso si el porcentaje oscila alrededor del límite durante la misma sesión. El aviso no interrumpe la alimentación. El [kit recargable Xbox](https://www.xbox.com/en-US/accessories/batteries-chargers/play-and-charge-kit) admite jugar mientras se carga. El cable por sí solo no confirma que la batería se esté cargando.

## Mandos registrados

En **Inicio → Mis mandos**, Pulso muestra juntos los mandos conectados y los que macOS registra como gamepad o joystick **Sin conexión**. Los mandos del mismo nombre se numeran mientras están desconectados. Pulsa **Conectar…** para abrir los ajustes del Mac. El registro por sí solo no activa entradas ni crea perfiles.

Abre **Añadir mando → Buscar por Bluetooth**. La búsqueda dura diez segundos. Para repetirla, pon el mando en modo de emparejamiento y pulsa **Buscar**. Si la radio está apagada, Pulso espera a que la actives. Si macOS bloquea el acceso, revisa **Privacidad y seguridad → Bluetooth**.

**Conectados a macOS** reúne los mandos que el sistema expone como gamepad o joystick HID. Pulso incorpora el mando automáticamente al conectarse. El panel muestra las capacidades que anuncia el sistema y el porcentaje de batería solo si hay un valor válido.

**Enlazados y cercanos** permite localizar dispositivos Classic por clase y candidatos LE que anuncian el servicio HID y el nombre exacto de un modelo reconocido. Una marca o un servicio HID por sí solos no bastan. Estos últimos requieren confirmación por macOS. Los dispositivos que no anuncian su nombre o usan un protocolo propio pueden no aparecer en la búsqueda. Abre **Ajustes de Bluetooth** para completar el emparejamiento.

Inicio, Bluetooth y la barra de menús comparten el porcentaje de cada mando. Pulso consulta los accesorios de macOS cada 10 segundos mientras haya mandos Bluetooth activos, incluso con Inicio cerrado. Con permiso de Bluetooth, también lee el servicio de batería del mando y escucha sus avisos cuando están disponibles. La lectura directa caduca si deja de renovarse. Cuando hay varios mandos iguales, Pulso solo asigna lecturas que puede asociar con un mando concreto. Una raya en el panel compacto indica que todavía no hay una lectura fiable. Haz clic fuera del panel para cerrarlo.

Para cortar la conexión desde Inicio, pulsa **Desconectar** en el mando correspondiente y confirma. Pulso comprueba el resultado. Si macOS mantiene la conexión, abre **Ajustes de Bluetooth** desde el aviso y desconecta el mando allí. La desconexión conserva los perfiles y el vínculo. Si quieres borrar el vínculo del Mac, elige **Olvidar este dispositivo** en [los ajustes de Bluetooth de macOS](https://support.apple.com/es-es/guide/mac-help/blth1004/mac). Los detalles técnicos de conexión se consultan en **Ajustes → Adaptador**.

## Probar y configurar un Xbox Bluetooth

Enciende el Xbox Wireless Controller 045E:0B13, selecciónalo en Inicio y pulsa **Probar**. Inicia la lectura y mueve los sticks, pulsa botones, recorre la cruceta y aprieta ambos gatillos. **Comparar entrada** superpone la lectura original y la salida del perfil.

**Configurar** permite ajustar el mapa de botones, las zonas muertas y el recorrido. Guarda los cambios y reinicia la lectura para cargar el perfil. En **Gatillos** ajusta las curvas. **Personalizar** cambia el aspecto del mando en Pulso. Si el mando está apagado, enciéndelo antes de probar o calibrar.

La CLI admite `build/controllerctl bluetooth lab ID`, `bluetooth center ID` y `bluetooth circle ID` con el identificador de registro de la conexión activa. La captura de centro dura hasta cinco segundos y la de recorrido, ocho. En el Xbox 045E:0B13, Pulso consulta los cuatro ejes cada 50 ms durante la medición del centro. Si macOS aún no tiene valores válidos, mueve y suelta los sticks y repite la medición. Completar el recorrido en Probar y guardar la calibración del centro son pasos independientes.

## Juegos SDL

Enciende los mandos antes de abrir el juego. Selecciona cada Xbox en Inicio, guarda su calibración y activa el perfil correspondiente. Con el juego cerrado, pulsa **Inicio → Aplicaciones → Abrir con Pulso**.

### SDL3 con HIDAPI de Xbox

Para el Xbox Bluetooth 045E:0B13, Pulso puede cargar una compilación de SDL3 con el mismo cálculo de zonas muertas, recorrido, curvas de gatillos y mapa de diez botones que usa por USB. Cada mando conserva el perfil asociado a su serie. Al abrir el juego, Pulso vincula esos ajustes al identificador de la conexión HID actual. Dos mandos del mismo modelo pueden usar ajustes diferentes. El adaptador transforma los reportes del dispositivo existente y conserva la cruceta, Guía y Compartir.

Pulso detecta las bibliotecas SDL3 en Frameworks y junto al ejecutable. Usa la opción de arranque `SDL3_DYNAMIC_API` y envía hasta ocho perfiles mediante `PULSO_BLE_V1`, sin incluir nombres, direcciones ni series. La confirmación de carga indica que la biblioteca está en el proceso. Comprueba la respuesta en la pantalla de entradas del juego. Las aplicaciones con restricciones de carga, SDL integrado de forma estática u otros lectores pueden ignorar el adaptador.

Al cambiar perfiles o reconectar un mando, vuelve a abrir el juego para actualizar los identificadores y ajustes. Los reportes sin coincidencia conservan la entrada nativa. No se modifica la instalación del juego.

### Otros juegos SDL

La ruta de botones mediante `SDL_GAMECONTROLLERCONFIG` usa un mapa por modelo. Con mapas distintos, Pulso avisa antes de abrir el juego. Esta ruta no aplica la calibración individual.

## Límites de la integración

La ruta HID nativa evita publicar una segunda copia. Los juegos reciben la entrada de macOS. Los perfiles locales no modifican esa entrada globalmente. El identificador del registro dura una conexión. Sin serie estable los ajustes pueden quedar asociados a una sola conexión. No se unen dos mandos por compartir fabricante o nombre.

Consulta los mandos sin conexión con `build/controllerctl paired --json`. Pulso utiliza el informe Bluetooth de macOS, descarta otras categorías y sustituye cada dirección por una clave local derivada. El inventario activo se consulta con `build/controllerctl devices --json --identified --bluetooth`. Contiene identificadores locales, por lo que no debe publicarse sin revisarlo. Para observar un reporte utiliza `build/controllerctl native test ID` con el registryID correspondiente. La compatibilidad por modelo se comprueba por separado.

La captura Bluetooth nativa reconoce reportes simples de 10 bytes y extendidos de 78 de DualShock 4 y DualSense por VID/PID. Verifica CRC de entrada en extendidos. Probado con vectores sintéticos y valores CRC independientes. Requiere descriptor aceptado y validación física. No se activan sensores, audio ni gatillos adaptativos.

Las búsquedas descartan eventos tardíos con el adaptador apagado o de un temporizador anterior. Las filas ya conocidas pueden cambiar de estado incluso con 64 candidatos. Ajustes distingue comprobación, fallo y falta de autorización.

El lanzador exige una arquitectura Mach-O común entre ejecutable, biblioteca SDL3 y adaptador local antes de solicitar SDL3_DYNAMIC_API. Lee LC_ID_DYLIB sin cargar código del juego, valida el nombre y compara la versión mínima declarada por la biblioteca con la del adaptador. Exige SDL_DYNAPI_entry y comprueba que el adaptador incluya los símbolos públicos SDL de sección de la tabla Mach-O original. Una tabla ausente impide la sustitución. Este filtro no garantiza la equivalencia de firmas internas ni la carga efectiva. Se mantiene la comprobación posterior del proceso. Una biblioteca estática o no localizada utiliza la ruta alternativa de mapas compartidos cuando es posible.

## Nintendo Switch

El lector reconoce el reporte completo 0x30 de 49 bytes de Switch Pro y Joy-Con izquierdo y derecho de primera generación. Extrae botones, cruceta, sticks de 12 bits, gatillos digitales, nivel de batería por intervalos y tres muestras inerciales. El laboratorio procesa las tres y solicita la calibración de fábrica por Bluetooth. Consulta [movimiento Nintendo](adr/0004-movimiento-nintendo.md) para configurar la IMU y los perfiles por juego.

Para probar dos Joy-Con ya conectados, obtener sus identificadores con `controllerctl native status` y ejecutar `controllerctl joycon-lab ID_IZQUIERDO ID_DERECHO [left|right|rigid]`. Usa `rigid` solo con ambas mitades fijas. La prueba une sus entradas durante 30 segundos. El estado permanece neutro hasta recibir ambos lados, se neutraliza al retirar uno y las sesiones se separan al salir. No crea dispositivos en juegos. Si el firmware no entrega el reporte completo, la prueba devuelve un error. Se verificaron vectores y rechazo de identificadores repetidos. Falta hardware.

## Probar vibración

Abre **Probar → Vibración…** junto a **Gatillos…** o entra desde **Perfiles**. Ajusta la intensidad de los motores izquierdo y derecho, la duración
(50 a 1000 ms) y la cantidad de pulsos (1 a 3). Para probar un solo motor, deja el otro a cero.
**Detener**, cerrar el panel o suspender el Mac interrumpe la secuencia. La orden de parada se
reintenta una vez si falla. Un mando desconectado puede dejar de recibir órdenes. Cada efecto tiene
duración limitada. Consulta la [matriz de vibración](compatibility-matrix.md#vibración-por-transporte).

El laboratorio comprueba el descriptor en Xbox Bluetooth y consulta las capacidades de SDL3 para
otros mandos HID con identidad inequívoca. Un dispositivo sin ruta confirmada puede mostrar
**Vibración no disponible**. La prueba usa únicamente los dos motores principales.

Si SDL3 no anuncia vibración, Pulso comprueba si GameController reconoce un único mando físico con nombre coincidente y dos actuadores de empuñadura. En ese caso usa Core Haptics. Si esta opción tampoco está disponible, el laboratorio comprueba los formatos Sony conocidos. Un error de escritura interrumpe la prueba sin repetir el efecto por otra ruta.

En **Probar → Sensores → Calibrar giroscopio**, deja el mando quieto durante dos segundos. Pulso exige 40 muestras como mínimo, gravedad estable e intervalos inferiores o iguales a 100 ms. Si detecta movimiento conserva la compensación anterior. **Restablecer** elimina la compensación del mando seleccionado. Este ajuste afecta al laboratorio. Los juegos que leen directamente el sensor mantienen su propia calibración.

Para la prueba física, conecta dos unidades. Selecciona una, comprueba que solo esa unidad vibra y que
se detiene, y repite con la otra. Tras reconectar, vuelve a seleccionar el mando. Desde Terminal se puede
usar `build/controllerctl bluetooth pulse ID` con el identificador temporal de `native status`.
El propietario confirmó la vibración física del Xbox Bluetooth 045E:0B13 y el PowerA USB 20D6:200C. Firmware desconocido. Esta prueba no activa la vibración de juegos.

## Comandos de Nintendo por Bluetooth

Para Switch Pro y Joy-Con de primera generación, consulta el ID temporal con
`build/controllerctl native status`. Usa `build/controllerctl bluetooth COMANDO ID`
con un solo mando seleccionado y sin un juego activo. Cada orden requiere los reportes
de salida 1 y entrada 0x21 de 48 bytes de datos. Pulso espera la confirmación del
subcomando durante 750 ms después de escribir. Si falta la confirmación, comprueba el
estado físico antes de volver a intentar.

- `switch-full` solicita el modo 0x30. Comprueba ejes y botones en el laboratorio.
  `switch-simple` solicita el modo 0x3F.
- `motion-on` y `motion-off` habilitan o deshabilitan los sensores.
- `player-1`, `player-2`, `player-3` y `player-4` cambian las luces de jugador.
- `vibration-on` y `vibration-off` cambian la habilitación de vibración. No envían efectos.

Las órdenes que cambian el estado requieren una petición explícita. No se escribe en la memoria de calibración.
La respuesta física de estos modelos sigue pendiente de prueba.

### Confirmaciones de Nintendo

Pulso permite una sola operación de salida por registro HID entre sus procesos. Descarta respuestas
en cola durante los primeros 30 ms y acepta únicamente la primera respuesta del subcomando solicitado
en la ventana activa. El acuse no devuelve el contador de salida. Un acuse tardío del mismo subcomando
durante una nueva ventana aún puede ser ambiguo. Comprueba el efecto físico tras una desconexión.

### Movimiento por stick

Cuando el laboratorio no recibe sensores físicos, **Movimiento por stick** permite previsualizar
velocidades angulares. Elige un mando, una aplicación guardada, el stick, la sensibilidad, la zona
muerta y la inversión de cada eje. **Mantener pulsados** exige todos los botones elegidos. La vista
previa se activa temporalmente y guarda los ajustes por mando y aplicación.

En Xbox Bluetooth 045E:0B13 y en mandos HIDAPI identificados con seis ejes, botones estándar y sin sensores expuestos puedes activar **Enviar como giroscopio al abrir con SDL3**.
Al volver a abrir un juego compatible desde Pulso, el mismo mando ofrece velocidad angular derivada
del stick en radianes por segundo. El juego debe habilitar el giroscopio. El eje vertical controla
la inclinación y el horizontal el giro. La curva cuadrática suaviza el centro. Al volver al centro
la velocidad es cero. Una combinación puede alternar la salida con cada pulsación dentro del juego.
La vista previa usa pulsación mantenida. Evita combinaciones que el juego use para otras acciones.
Pulso usa el perfil predeterminado si no hay un ajuste específico.

La sensibilidad Y sigue a X hasta que la ajustes por separado. **Restaurar** devuelve el perfil de movimiento seleccionado a sus valores iniciales. **Suavizar movimiento en el juego** suaviza los cambios de velocidad con una constante de 25 ms. El stick vuelve a cero al soltarlo. En Xbox Bluetooth 045E:0B13 puedes activar **Reservar el stick para el giroscopio activo** para que el juego reciba ese stick centrado mientras controla el movimiento. Los botones de activación conservan su función.
Se verificaron la conversión y el aislamiento por sesión con pruebas automatizadas. Falta validar
la lectura en un juego real.

### Potencia por perfil

Cada perfil conserva el interruptor y la potencia de vibración de su mando. Los perfiles anteriores
usan 100 %. Desactivar mantiene la potencia elegida para la próxima activación. El adaptador de juegos
GIP USB vuelve a leer el perfil periódicamente. El adaptador SDL3 aplica la potencia a las solicitudes de vibración de HIDAPI cuando puede asociar el mando registrado con su identificador de sesión USB o Bluetooth al arrancar. Se rechazan identificadores duplicados. Esto requiere que SDL admita el efecto. Pulso vuelve a leer los perfiles mientras el juego sigue abierto. La potencia cambia en la siguiente solicitud de vibración tras la recarga. En Xbox BLE 045E:0B13 también se actualizan mapeo, zonas muertas, recorridos y curvas. Las opciones de movimiento se actualizan para sensores ya registrados. Abre de nuevo el juego si activas el sensor por primera vez, cambias de mando o el juego no permite leer la configuración local. Las rutas de mapeo SDL2 y los juegos que controlan el hardware directamente pueden
ignorar estos ajustes.

Selecciona **Suave**, **Equilibrado**, **Intenso** o **Doble pulso** y ajusta los canales que quieras.
La gráfica representa la orden prevista en el tiempo y refleja el porcentaje de potencia elegido.
**Probar vibración** utiliza el borrador. **Guardar en el perfil** conserva el interruptor, la potencia
y el patrón. **Cancelar** descarta el borrador. El patrón se usa para pruebas. En los juegos compatibles
el efecto lo decide el juego y Pulso ajusta su potencia.

### Recuperar un perfil

Para un mando USB GIP admitido sin serie, Pulso utiliza el puerto como identidad. Dos unidades en
puertos diferentes conservan ajustes independientes. Si intercambias los cables, los ajustes permanecen
en el puerto. En **Perfiles → Copiar perfil de…** puedes elegir otro puerto del mismo modelo y confirmar
la copia de su ajuste activo. También puedes recuperar el ajuste de una identidad Bluetooth anterior
del mismo modelo. La copia recibe un nombre nuevo, queda activa y conserva el original. No se puede
deducir qué unidad cambió de puerto cuando ambas carecen de serie.
